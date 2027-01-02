import 'dart:math' as math;
import 'package:flutter/material.dart';

class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({super.key, required this.trigger});
  final bool trigger;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );
  final _rand = math.Random();

  @override
  void didUpdateWidget(ConfettiOverlay old) {
    super.didUpdateWidget(old);
    if (widget.trigger && !old.trigger) {
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          if (_ctrl.value == 0) return const SizedBox.shrink();
          return CustomPaint(
            painter: _ConfettiPainter(_ctrl.value, _rand),
            size: MediaQuery.of(context).size,
          );
        },
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t, this.rand);
  final double t;
  final math.Random rand;

  @override
  void paint(Canvas canvas, Size size) {
    if (t == 0) return;
    final colors = [
      Colors.red, Colors.blue, Colors.green, Colors.orange,
      Colors.purple, Colors.teal, Colors.amber,
    ];
    for (var i = 0; i < 40; i++) {
      final x = rand.nextDouble() * size.width;
      final y = (rand.nextDouble() * size.height * 0.5) + t * size.height;
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: 1 - t);
      canvas.drawCircle(Offset(x, y), 4 * (1 - t * 0.5), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}
