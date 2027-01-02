import 'package:flutter/material.dart';
import '../../../core/theme/streak_theme.dart';

class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = dark ? kBg : const Color(0xFFF6F6F8);
    return ColoredBox(
      color: bg,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _DotsPainter(
                dark ? const Color(0xFF1E1E1E) : const Color(0xFFE0E0E0),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var x = 0.0; x < size.width; x += 22) {
      for (var y = 0.0; y < size.height; y += 22) {
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotsPainter old) => old.color != color;
}
