import 'package:flutter/material.dart';

import 'session.dart';

/// Palette derived from the user's one choice.
///
/// UX rule 8: off-white on near-black, never pure white on pure black —
/// full-contrast text on OLED black haloes and is tiring to read.
class Palette {
  const Palette({
    required this.background,
    required this.accent,
    required this.accentDim,
    required this.text,
    required this.textDim,
    required this.grid,
  });

  final Color background;
  final Color accent;
  final Color accentDim;
  final Color text;
  final Color textDim;
  final Color grid;

  static const _bg = Color(0xFF0B0D10);
  static const _text = Color(0xFFE6E4DF);
  static const _textDim = Color(0xFF8A8F96);
  static const _grid = Color(0xFF1A1E24);

  /// Cool teal. Down-regulating.
  static const buzzing = Palette(
    background: _bg,
    accent: Color(0xFF5FB8B0),
    accentDim: Color(0xFF2E5A57),
    text: _text,
    textDim: _textDim,
    grid: _grid,
  );

  /// Warm amber. Mildly activating. Amber, never red — nothing in this app is
  /// ever red.
  static const foggy = Palette(
    background: _bg,
    accent: Color(0xFFE0A458),
    accentDim: Color(0xFF6B4F2B),
    text: _text,
    textDim: _textDim,
    grid: _grid,
  );

  static Palette of(Mood mood) =>
      mood == Mood.buzzing ? buzzing : foggy;

  /// Neutral palette for the mood question and the lockout screen, before or
  /// after the protocol has an opinion.
  static const neutral = Palette(
    background: _bg,
    accent: Color(0xFF7E8894),
    accentDim: Color(0xFF3A4048),
    text: _text,
    textDim: _textDim,
    grid: _grid,
  );
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: Palette._bg,
    colorScheme: const ColorScheme.dark(
      surface: Palette._bg,
      primary: Color(0xFF5FB8B0),
      onSurface: Palette._text,
    ),
    textTheme: const TextTheme(
      // One weight throughout. Generous line height. Large.
      displaySmall: TextStyle(
        fontSize: 30,
        height: 1.35,
        fontWeight: FontWeight.w400,
        color: Palette._text,
        letterSpacing: 0.2,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: Palette._text,
      ),
      bodyLarge: TextStyle(
        fontSize: 17,
        height: 1.6,
        fontWeight: FontWeight.w400,
        color: Palette._text,
      ),
      bodyMedium: TextStyle(
        fontSize: 15,
        height: 1.6,
        fontWeight: FontWeight.w400,
        color: Palette._textDim,
      ),
    ),
  );
}

/// Every animation in the app uses this curve. Sinusoidal, no overshoot.
/// UX rule 5: overshoot reads as excitement, and we are going the other way.
const Curve kAlignCurve = Curves.easeInOutSine;
const Duration kFade = Duration(milliseconds: 300);
