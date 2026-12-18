import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Yalla Go mark: a map pin holding a fork & knife.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.32),
        gradient: const LinearGradient(
          colors: [AppColors.mutedPurple, AppColors.deepPlum],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPlum.withValues(alpha: 0.25),
            blurRadius: size * 0.3,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Solid map pin (same shape as the launcher icon; the Material icon has a hole).
          CustomPaint(size: Size.square(size * 0.72), painter: const _PinPainter(AppColors.warmCream)),
          Padding(
            padding: EdgeInsets.only(bottom: size * 0.12),
            child: Icon(Icons.restaurant_rounded, size: size * 0.26, color: AppColors.deepPlum),
          ),
        ],
      ),
    );
  }
}

/// Draws the 24x24 Material "location_on" outline without its inner hole.
class _PinPainter extends CustomPainter {
  const _PinPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final path = Path()
      ..moveTo(12 * s, 2 * s)
      ..cubicTo(8.13 * s, 2 * s, 5 * s, 5.13 * s, 5 * s, 9 * s)
      ..cubicTo(5 * s, 14.25 * s, 12 * s, 22 * s, 12 * s, 22 * s)
      ..cubicTo(12 * s, 22 * s, 19 * s, 14.25 * s, 19 * s, 9 * s)
      ..cubicTo(19 * s, 5.13 * s, 15.87 * s, 2 * s, 12 * s, 2 * s)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PinPainter old) => old.color != color;
}
