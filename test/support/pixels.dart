import 'dart:typed_data';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:align/core/motion.dart';
import 'package:align/core/theme.dart';
import 'package:align/ui/fx/atmosphere.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG 2.x relative luminance of an opaque colour.
double luminance(Color c) {
  double lin(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b);
}

/// WCAG contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final la = luminance(a);
  final lb = luminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

/// [fg] laid over the opaque [bg]; the result is opaque.
Color over(Color fg, Color bg) {
  final a = fg.a;
  return Color.from(
    alpha: 1,
    red: fg.r * a + bg.r * (1 - a),
    green: fg.g * a + bg.g * (1 - a),
    blue: fg.b * a + bg.b * (1 - a),
  );
}

/// A captured frame: the real pixels a screen reader user's eyes would get.
class Pixels {
  Pixels(this.width, this.height, this._data);

  final int width;
  final int height;
  final ByteData _data;

  static Future<Pixels> of(ui.Image image) async {
    final data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    return Pixels(image.width, image.height, data);
  }

  Color at(int x, int y) {
    final cx = x.clamp(0, width - 1);
    final cy = y.clamp(0, height - 1);
    final o = (cy * width + cx) * 4;
    return Color.fromARGB(
      255,
      _data.getUint8(o),
      _data.getUint8(o + 1),
      _data.getUint8(o + 2),
    );
  }

  bool sameAs(Pixels other) {
    if (width != other.width || height != other.height) return false;
    for (var i = 0; i < _data.lengthInBytes; i++) {
      if (_data.getUint8(i) != other._data.getUint8(i)) return false;
    }
    return true;
  }
}

/// How many points of the 24 s drift cycle are sampled for the animated
/// background.
const driftSamples = 12;

/// The background alone, [driftSamples] frames across one drift cycle, rendered
/// by the real [Atmosphere] at [size]. Text sits over these pixels.
///
/// The view must already be [size] at device pixel ratio 1 or the caller must
/// pass the ratio it uses; this renders at logical resolution.
Future<List<Pixels>> atmosphereFrames(
  WidgetTester tester, {
  required Size size,
  required double energy,
}) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: RepaintBoundary(
            key: key,
            child: Atmosphere(
              palette: Palette.neutral,
              energy: energy,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    ),
  );
  final frames = <Pixels>[];
  final step = Motion.drift ~/ driftSamples;
  for (var i = 0; i < driftSamples; i++) {
    if (i > 0) await tester.pump(step);
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = (await tester.runAsync(() => boundary.toImage()))!;
    frames.add((await tester.runAsync(() => Pixels.of(image)))!);
  }
  await tester.pumpWidget(const SizedBox());
  return frames;
}

/// One piece of visible text on a screen: where it is, what colour it is drawn
/// in and what is drawn behind it besides the background.
class TextSample {
  TextSample({
    required this.text,
    required this.lines,
    required this.colour,
    required this.fontSize,
    required this.bold,
    required this.fills,
    required this.opacity,
  });

  final String text;

  /// Global boxes of the lines of text.
  final List<Rect> lines;
  final Color colour;
  final double fontSize;
  final bool bold;

  /// Fills between the background and the text, outermost first.
  final List<Color> fills;
  final double opacity;

  /// Large text per WCAG: 18 pt (24 px) or 14 pt bold (18.66 px).
  bool get large => fontSize >= 24 || (bold && fontSize >= 18.66);

  double get required => large ? 3.0 : 4.5;
}

List<Color> _fillsAbove(Element element) {
  final fills = <Color>[];
  element.visitAncestorElements((a) {
    final w = a.widget;
    // The background is drawn by Atmosphere: only fills below it sit in front
    // of it. The Scaffold's own colour is behind it.
    if (w is Atmosphere) return false;
    if (w is DecoratedBox) {
      final d = w.decoration;
      if (d is BoxDecoration && d.color != null) fills.add(d.color!);
    } else if (w is ColoredBox) {
      fills.add(w.color);
    }
    return true;
  });
  return fills.reversed.toList();
}

double _opacityAbove(Element element) {
  var o = 1.0;
  element.visitAncestorElements((a) {
    final w = a.widget;
    if (w is Opacity) o *= w.opacity;
    if (w is FadeTransition) o *= w.opacity.value;
    return true;
  });
  return o;
}

/// All visible text in the current tree, with the colour it is painted in.
List<TextSample> textSamples(WidgetTester tester, Size screen) {
  final out = <TextSample>[];
  final bounds = Offset.zero & screen;

  void add(
    Element element,
    RenderBox box,
    String text,
    TextStyle? style,
    List<Rect> lines,
  ) {
    if (text.trim().isEmpty || style?.color == null) return;
    final clipped = [
      for (final r in lines)
        if (r.overlaps(bounds)) r.intersect(bounds),
    ];
    if (clipped.isEmpty) return;
    out.add(
      TextSample(
        text: text,
        lines: clipped,
        colour: style!.color!,
        fontSize: style.fontSize ?? 14,
        bold: (style.fontWeight?.value ?? 400) >= 700,
        fills: _fillsAbove(element),
        opacity: _opacityAbove(element),
      ),
    );
  }

  for (final element in find.byType(RichText).evaluate()) {
    final ro = element.renderObject;
    if (ro is! RenderParagraph) continue;
    final text = ro.text.toPlainText();
    final boxes = ro.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: text.length),
    );
    final origin = ro.localToGlobal(Offset.zero);
    add(
      element,
      ro,
      text,
      ro.text.style,
      [for (final b in boxes) b.toRect().shift(origin)],
    );
  }
  for (final element in find.byType(EditableText).evaluate()) {
    final w = element.widget as EditableText;
    final ro = ((element as StatefulElement).state as EditableTextState)
        .renderEditable;
    final origin = ro.localToGlobal(Offset.zero);
    add(
      element,
      ro,
      w.controller.text,
      w.style,
      [origin & ro.size],
    );
  }
  return out;
}

class ContrastFinding {
  const ContrastFinding(this.screen, this.text, this.ratio, this.required);

  final String screen;
  final String text;
  final double ratio;
  final double required;

  bool get fails => ratio < required;

  @override
  String toString() =>
      '$screen: "${text.length > 40 ? '${text.substring(0, 40)}...' : text}" '
      '${ratio.toStringAsFixed(2)}:1 (needs ${required.toStringAsFixed(1)})';
}

/// The lowest contrast of each text on the screen, over every sampled frame of
/// the background and several points inside each line of text.
List<ContrastFinding> contrastOf(
  String screen,
  List<TextSample> samples,
  List<Pixels> frames,
) {
  final out = <ContrastFinding>[];
  for (final s in samples) {
    var worst = double.infinity;
    for (final line in s.lines) {
      final xs = [line.left, line.center.dx, line.right - 1];
      final ys = [line.top, line.center.dy, line.bottom - 1];
      for (final frame in frames) {
        for (final x in xs) {
          for (final y in ys) {
            var bg = frame.at(x.round(), y.round());
            for (final f in s.fills) {
              bg = over(f, bg);
            }
            final fg =
                over(s.colour.withValues(alpha: s.colour.a * s.opacity), bg);
            worst = math.min(worst, contrast(fg, bg));
          }
        }
      }
    }
    out.add(ContrastFinding(screen, s.text, worst, s.required));
  }
  return out;
}
