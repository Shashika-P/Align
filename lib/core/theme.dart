import 'package:flutter/material.dart';

import 'session.dart';

/// The palette.
///
/// Six colours became ten, and the four new ones are all about **depth**. A
/// single flat background reads as unfinished; a background with a lift, an
/// aurora tint, a surface and a stroke reads as a place. None of them are
/// bright — the whole range still sits between `#0A0C0F` and `#E8E6E1`.
///
/// UX rule 8 stands: off-white on near-black, never pure white on pure black.
/// Full contrast on OLED haloes and is tiring to read for an hour.
@immutable
class Palette {
  const Palette({
    required this.background,
    required this.backgroundLift,
    required this.surface,
    required this.stroke,
    required this.accent,
    required this.accentDim,
    required this.aurora,
    required this.text,
    required this.textDim,
    required this.grid,
  });

  /// The floor of the screen.
  final Color background;

  /// A touch lighter, used at the top of the base gradient. Two values instead
  /// of one is the difference between a screen and a rectangle.
  final Color backgroundLift;

  /// Cards and fields sit on this.
  final Color surface;

  /// The line around them.
  final Color stroke;

  final Color accent;
  final Color accentDim;

  /// The second wash in the background. Never the same hue as [accent], or the
  /// aurora collapses into a single glow.
  final Color aurora;

  final Color text;
  final Color textDim;

  /// Inert cells, tracks, and anything that is present but not active.
  final Color grid;

  static const _bg = Color(0xFF0A0C0F);
  static const _bgLift = Color(0xFF11151B);
  static const _surface = Color(0xFF141920);
  static const _stroke = Color(0xFF212831);
  static const _text = Color(0xFFE8E6E1);
  static const _textDim = Color(0xFF8B929B);
  static const _grid = Color(0xFF1A1F27);

  /// Cool teal, and a deep sea-green aurora behind it. Down-regulating.
  static const buzzing = Palette(
    background: _bg,
    backgroundLift: _bgLift,
    surface: _surface,
    stroke: _stroke,
    accent: Color(0xFF64C6BC),
    accentDim: Color(0xFF2C5B58),
    aurora: Color(0xFF2E6E8E),
    text: _text,
    textDim: _textDim,
    grid: _grid,
  );

  /// Warm amber over a gold-brown aurora. Mildly activating.
  ///
  /// Amber, never red. The distinction is measured rather than eyeballed:
  /// `craft_test.dart` computes the hue of every accent and fails anything
  /// under 25°. The first draft of this aurora sat at 15° — rust, which reads
  /// as red at a glance on an OLED panel at night.
  static const foggy = Palette(
    background: _bg,
    backgroundLift: Color(0xFF15130F),
    surface: Color(0xFF1A1712),
    stroke: Color(0xFF2A2419),
    accent: Color(0xFFE5A85C),
    accentDim: Color(0xFF6B4E2A),
    aurora: Color(0xFF7A5F30),
    text: _text,
    textDim: _textDim,
    grid: Color(0xFF201C15),
  );

  /// Before the protocol has an opinion, and after it has finished having one.
  static const neutral = Palette(
    background: _bg,
    backgroundLift: _bgLift,
    surface: _surface,
    stroke: _stroke,
    accent: Color(0xFF8791A0),
    accentDim: Color(0xFF3A424C),
    aurora: Color(0xFF3B4A5E),
    text: _text,
    textDim: _textDim,
    grid: _grid,
  );

  /// The sport track. A colder, harder blue — the one palette in the app that
  /// is allowed to feel like it is about to start.
  static const sport = Palette(
    background: Color(0xFF080A0E),
    backgroundLift: Color(0xFF0E141C),
    surface: Color(0xFF121A24),
    stroke: Color(0xFF1E2A38),
    accent: Color(0xFF5FA8E0),
    accentDim: Color(0xFF27455F),
    aurora: Color(0xFF3E5FA8),
    text: _text,
    textDim: Color(0xFF8892A0),
    grid: Color(0xFF161E29),
  );

  static Palette of(Mood mood) => mood == Mood.buzzing ? buzzing : foggy;

  @override
  bool operator ==(Object other) =>
      other is Palette &&
      other.background == background &&
      other.accent == accent &&
      other.aurora == aurora;

  @override
  int get hashCode => Object.hash(background, accent, aurora);
}

/// Corner radii, in one place, so nothing is rounded by accident.
class Radii {
  static const chip = 14.0;
  static const card = 18.0;
  static const sheet = 26.0;
}

/// The type scale.
///
/// One family, four sizes, two weights. The expensive-looking part is not the
/// font — it is the line height and the letter spacing, which are set here per
/// size rather than left at whatever the framework defaults to. Display sizes
/// get negative tracking; body sizes get a little positive.
ThemeData buildTheme() {
  const text = Palette._text;
  const dim = Palette._textDim;

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: Palette._bg,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    colorScheme: const ColorScheme.dark(
      surface: Palette._bg,
      primary: Color(0xFF64C6BC),
      onSurface: text,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      selectionColor: Color(0x3364C6BC),
      selectionHandleColor: Color(0xFF64C6BC),
    ),
    textTheme: const TextTheme(
      // Headlines. Tight tracking, generous leading — the combination that
      // reads as editorial rather than as an app.
      displayLarge: TextStyle(
        fontSize: 40,
        height: 1.16,
        fontWeight: FontWeight.w300,
        letterSpacing: -0.9,
        color: text,
      ),
      displaySmall: TextStyle(
        fontSize: 29,
        height: 1.28,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.5,
        color: text,
      ),
      titleLarge: TextStyle(
        fontSize: 21,
        height: 1.42,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.2,
        color: text,
      ),
      bodyLarge: TextStyle(
        fontSize: 16.5,
        height: 1.58,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.05,
        color: text,
      ),
      bodyMedium: TextStyle(
        fontSize: 14.5,
        height: 1.55,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.1,
        color: dim,
      ),
      // Section labels. The only place small caps tracking appears.
      labelSmall: TextStyle(
        fontSize: 11.5,
        height: 1.4,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.5,
        color: dim,
      ),
    ),
  );
}

/// Kept for the files that still import the old names.
const Curve kAlignCurve = Cubic(0.16, 0.84, 0.24, 1.0);
const Duration kFade = Duration(milliseconds: 320);
