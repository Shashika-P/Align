import 'package:flutter/material.dart';

import '../activation/corsi_engine.dart';
import '../core/theme.dart';

/// The 4×4 grid. Rounded squares, no gridlines, no numbers, no labels.
///
/// A lit cell is a soft fill plus a halo — never a hard flash. A tapped cell is
/// a quiet outline. There is no colour that means "wrong": UX rule 4, and
/// nothing in this app is ever red.
class GridPainter extends CustomPainter {
  GridPainter({
    required this.palette,
    required this.lit,
    required this.tapped,
    required this.dimmed,
  });

  final Palette palette;
  final Set<int> lit;
  final Set<int> tapped;
  final bool dimmed;

  static const int n = CorsiEngine.gridSize;
  static const double _gapFraction = 0.10;

  static Rect cellRect(int index, double side) {
    final step = side / n;
    final pad = step * _gapFraction;
    final row = index ~/ n;
    final col = index % n;
    return Rect.fromLTWH(
      col * step + pad,
      row * step + pad,
      step - pad * 2,
      step - pad * 2,
    );
  }

  /// Hit-testing for taps. Returns null for the gaps between cells, so a
  /// clumsy tap on the edge does nothing rather than something wrong.
  static int? cellAt(Offset p, double side) {
    final step = side / n;
    final col = (p.dx / step).floor();
    final row = (p.dy / step).floor();
    if (col < 0 || col >= n || row < 0 || row >= n) return null;
    final index = row * n + col;
    return cellRect(index, side).contains(p) ? index : null;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.width;
    final radius = Radius.circular(side / n * 0.22);

    for (var i = 0; i < n * n; i++) {
      final rect = cellRect(i, side);
      final rrect = RRect.fromRectAndRadius(rect, radius);

      final isLit = lit.contains(i);
      final isTapped = tapped.contains(i);

      final base = Paint()
        ..color = palette.grid.withValues(alpha: dimmed ? 0.75 : 1.0);
      canvas.drawRRect(rrect, base);

      if (isLit) {
        final halo = Paint()
          ..color = palette.accent.withValues(alpha: 0.22)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
        canvas.drawRRect(rrect, halo);
        canvas.drawRRect(
          rrect,
          Paint()..color = palette.accent.withValues(alpha: 0.85),
        );
      } else if (isTapped) {
        canvas.drawRRect(
          rrect,
          Paint()..color = palette.accentDim.withValues(alpha: 0.55),
        );
        canvas.drawRRect(
          rrect,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = palette.accent.withValues(alpha: 0.45),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant GridPainter old) =>
      old.lit != lit || old.tapped != tapped || old.dimmed != dimmed;
}
