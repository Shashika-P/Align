import 'package:flutter/material.dart';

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
    colorScheme: ColorScheme.dark(
      surface: Palette._bg,
      primary: Palette.neutral.accent,
      onSurface: text,
    ),
    textSelectionTheme: TextSelectionThemeData(
      selectionColor: Palette.neutral.accent.withValues(alpha: 0.2),
      selectionHandleColor: Palette.neutral.accent,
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
