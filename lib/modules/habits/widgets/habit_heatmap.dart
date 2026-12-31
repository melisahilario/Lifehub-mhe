import 'package:flutter/material.dart';
import '../models/habit_log.dart';
import '../data/streak_calculator.dart';

class HabitHeatmap extends StatelessWidget {
  const HabitHeatmap({
    super.key,
    required this.color,
    required this.logs,
    required this.onToggleDay,
    this.month,
  });

  final Color color;
  final List<HabitLog> logs;
  final void Function(DateTime date) onToggleDay;
  final DateTime? month;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final now = month ?? DateTime.now();
    final first = DateTime(now.year, now.month, 1);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final startWeekday = first.weekday; // 1=lunes
    final marked = logs.map((l) => l.date).toSet();

    final cells = <Widget>[];
    // huecos antes del día 1
    for (var i = 1; i < startWeekday; i++) {
      cells.add(const SizedBox.shrink());
    }
    for (var day = 1; day <= daysInMonth; day++) {
      final d = DateTime(now.year, now.month, day);
      final key = dayKey(d);
      final done = marked.contains(key);
      final isFuture = d.isAfter(DateTime.now());
      cells.add(
        GestureDetector(
          onTap: isFuture ? null : () => onToggleDay(d),
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: done
                  ? color
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${_monthName(now.month)} ${now.year}',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1,
          children: cells,
        ),
      ],
    );
  }

  String _monthName(int m) {
    const names = [
      'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
      'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic',
    ];
    return names[m - 1];
  }
}
