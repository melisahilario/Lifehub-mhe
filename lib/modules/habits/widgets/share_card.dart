import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/habit.dart';
import '../data/streak_calculator.dart';

class ShareCard extends StatelessWidget {
  const ShareCard({
    super.key,
    required this.habit,
    required this.stats,
  });

  final Habit habit;
  final StreakStats stats;

  @override
  Widget build(BuildContext context) {
    final color = Color(habit.color);
    return RepaintBoundary(
      key: const ValueKey('share_card'),
      child: Container(
        width: 320,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              habit.name,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _Mini(label: 'Racha', value: '${stats.current}'),
                _Mini(label: 'Mejor', value: '${stats.best}'),
                _Mini(label: 'Total', value: '${stats.total}'),
                _Mini(
                  label: 'Fuerza',
                  value: '${(stats.strength * 100).round()}%',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'LifeHub',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> share(BuildContext context, ShareCard card) async {
    final key = GlobalKey();
    // Se usa el RepaintBoundary existente vía findRenderObject
    final boundary = context.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    final image = await boundary.toImage(pixelRatio: 3);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return;
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/lifehub_share.png');
    await file.writeAsBytes(byteData.buffer.asUint8List());
    await Share.shareXFiles([XFile(file.path)], text: 'Mi progreso en LifeHub');
  }
}

class _Mini extends StatelessWidget {
  const _Mini({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
