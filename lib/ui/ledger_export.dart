import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/ledger.dart';
import '../core/strings.dart';
import '../core/theme.dart';

/// The shareable artefact.
///
/// Nobody screenshots a timer, and nobody screenshots somebody else's streak.
/// People do screenshot a month of things they learned — so the one thing this
/// app makes that is worth posting is the Ledger, and it is worth building the
/// composition properly rather than screenshotting a list view.
///
/// Deliberately a **film strip**: sprocket holes down the left edge, frames
/// stacked, grain over the whole thing. It carries three signals at a glance —
/// this is a record, it covers a stretch of time, and it was made by something
/// with taste. The word "Align" appears once, small, at the bottom. An export
/// that shouts its own branding is an advertisement, and people do not post
/// advertisements.
class LedgerExport {
  /// Renders the card off-screen and hands it to the share sheet.
  ///
  /// Everything here can fail on a device — no temp directory, no share
  /// handler, a render that never completes. All of it degrades to nothing
  /// happening, because a failed share is not worth an error dialog.
  static Future<bool> share({
    required GlobalKey boundaryKey,
    required int entryCount,
  }) async {
    try {
      final context = boundaryKey.currentContext;
      if (context == null) return false;
      final boundary =
          context.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return false;

      // Three times logical pixels: sharp on every phone made this decade,
      // and still a file small enough to send over a slow connection.
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) return false;

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/align-ledger.png');
      await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);

      // `Share.shareXFiles` is the current API in share_plus 10.x, which is
      // what this pubspec pins. The `SharePlus.instance.share(ShareParams(…))`
      // form arrived in 11.0 — upgrading is worth doing, but as its own change
      // rather than bundled into a first compile.
      await Share.shareXFiles(
        [XFile(file.path)],
        // No hashtags, no call to action, no link. Whatever the person wants
        // to say about it is better than whatever we would put here.
        text: S.exportTitle,
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// The card itself. Fixed aspect so it composes the same on every device —
/// a share image that reflows to the phone that made it is a share image that
/// looks different every time somebody posts one.
class LedgerCard extends StatelessWidget {
  const LedgerCard({
    super.key,
    required this.entries,
    required this.blocks,
    required this.minutes,
    required this.nowMs,
  });

  final List<LedgerEntry> entries;
  final int blocks;
  final int minutes;
  final int nowMs;

  /// Six frames is the most that stays readable at share size. More than that
  /// and every line shrinks until the picture is about the quantity rather
  /// than about any of the sentences.
  static const int maxFrames = 6;

  static const double width = 360;
  static const double height = 640;

  @override
  Widget build(BuildContext context) {
    const palette = Palette.buzzing;
    final shown = entries.take(maxFrames).toList();

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: _Backdrop(palette)),
          Padding(
            padding: const EdgeInsets.fromLTRB(30, 30, 26, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  S.exportTitle,
                  style: TextStyle(
                    fontSize: 25,
                    height: 1.2,
                    letterSpacing: -0.5,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFFE8E6E1),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _range(shown, nowMs),
                  style: const TextStyle(
                    fontSize: 10.5,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF8B929B),
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Sprockets. The only decorative element in the app, and
                      // it is here because this is the only image that leaves it.
                      const _Sprockets(),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final e in shown)
                              Expanded(
                                child: _Frame(entry: e, nowMs: nowMs),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$blocks · ${_time(minutes)}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF8B929B),
                      ),
                    ),
                    Text(
                      S.exportFooter,
                      style: TextStyle(
                        fontSize: 10.5,
                        letterSpacing: 3,
                        fontWeight: FontWeight.w500,
                        color: palette.accent.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _time(int minutes) {
    if (minutes < 90) return '$minutes minutes';
    return '${minutes ~/ 60} hours';
  }

  static String _range(List<LedgerEntry> entries, int nowMs) {
    if (entries.isEmpty) return '';
    const day = 24 * 60 * 60 * 1000;
    final oldest = entries.last.atMs;
    final days = ((nowMs - oldest) / day).ceil();
    if (days <= 1) return 'TODAY';
    if (days <= 7) return 'THIS WEEK';
    if (days <= 31) return 'THE LAST $days DAYS';
    return 'THE LAST ${(days / 7).floor()} WEEKS';
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.entry, required this.nowMs});
  final LedgerEntry entry;
  final int nowMs;

  @override
  Widget build(BuildContext context) {
    const day = 24 * 60 * 60 * 1000;
    final days = ((nowMs - entry.atMs) / day).floor();
    final when = days <= 0
        ? 'TODAY'
        : days == 1
            ? 'YESTERDAY'
            : '$days DAYS AGO';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            when,
            style: const TextStyle(
              fontSize: 8.5,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w500,
              color: Color(0xFF6A727C),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            entry.text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              height: 1.42,
              letterSpacing: -0.1,
              fontWeight: FontWeight.w400,
              color: Color(0xFFE8E6E1),
            ),
          ),
        ],
      ),
    );
  }
}

class _Sprockets extends StatelessWidget {
  const _Sprockets();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 10,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < 11; i++)
          Container(
            width: 10,
            height: 14,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2.5),
              color: const Color(0xFF1A1F27),
            ),
          ),
      ],
    ),
  );
}

/// A still version of the app's own background, so the export looks like it
/// came out of the app rather than out of a template.
class _Backdrop extends CustomPainter {
  const _Backdrop(this.palette);
  final Palette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF11151B), Color(0xFF08090C)],
        ).createShader(rect),
    );

    for (final (pos, colour, alpha, scale) in [
      (const Offset(0.18, 0.12), palette.accent, 0.16, 0.85),
      (const Offset(0.88, 0.72), palette.aurora, 0.14, 1.0),
    ]) {
      final centre = Offset(pos.dx * size.width, pos.dy * size.height);
      final radius = size.shortestSide * scale;
      canvas.drawCircle(
        centre,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              colour.withValues(alpha: alpha),
              colour.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: centre, radius: radius)),
      );
    }

    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 0.9,
          colors: [
            const Color(0x00000000),
            Colors.black.withValues(alpha: 0.4),
          ],
          stops: const [0.5, 1.0],
        ).createShader(rect),
    );

    // Grain, drawn directly rather than tiled — this paints once, so the cost
    // of a few thousand dots does not matter and the result is finer than a
    // repeated texture at this size.
    final rng = math.Random(4242);
    final speck = Paint();
    for (var i = 0; i < 2600; i++) {
      final v = (rng.nextDouble() + rng.nextDouble()) * 0.5;
      speck.color = Colors.white.withValues(alpha: 0.03 * v);
      canvas.drawRect(
        Rect.fromLTWH(
          rng.nextDouble() * size.width,
          rng.nextDouble() * size.height,
          1.1,
          1.1,
        ),
        speck,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _Backdrop old) => false;
}

/// Not used by the card, but kept beside it: the same bytes without the share
/// sheet, for anyone who wants to write the file somewhere else.
typedef LedgerPng = Uint8List;
