import 'package:flutter/material.dart';
import '../models/habit_log.dart';
import '../data/streak_calculator.dart';

class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.color,
    required this.logs,
    required this.onToggleDay,
    this.onLongPressDay,
  });
  final Color color;
  final List<HabitLog> logs;
  final void Function(DateTime date) onToggleDay;
  final void Function(DateTime date)? onLongPressDay;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final today = DateTime.now();
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final marked = logs.map((l) => l.date).toSet();
    const names = ['LUN', 'MAR', 'MIÉ', 'JUE', 'VIE', 'SÁB', 'DOM'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < 7; i++)
          Builder(builder: (context) {
            final d = monday.add(Duration(days: i));
            final key = dayKey(d);
            final done = marked.contains(key);
            final isToday = dayKey(today) == key;
            final isFuture = d.isAfter(today);
            return GestureDetector(
              onTap: isFuture ? null : () => onToggleDay(d),
              onLongPress: isFuture ? null : () => onLongPressDay?.call(d),
              child: Container(
                width: 42,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: done
                      ? color
                      : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                  border: isToday
                      ? Border.all(color: color, width: 2)
                      : null,
                ),
                child: Column(
                  children: [
                    Text(
                      '${d.day}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: done ? Colors.white : scheme.onSurface,
                      ),
                    ),
                    Text(
                      names[i],
                      style: TextStyle(
                        fontSize: 8,
                        color: done
                            ? Colors.white70
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
