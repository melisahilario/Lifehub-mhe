import 'package:flutter/material.dart';
import '../models/habit_log.dart';
import '../data/streak_calculator.dart';

class YearHeatmap extends StatelessWidget {
  const YearHeatmap({
    super.key,
    required this.color,
    required this.logs,
    this.year,
  });

  final Color color;
  final List<HabitLog> logs;
  final int? year;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final y = year ?? DateTime.now().year;
    final marked = logs.map((l) => l.date).toSet();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var m = 1; m <= 12; m++)
          Expanded(
            child: Column(
              children: [
                Text(
                  _monthName(m),
                  style: TextStyle(
                    fontSize: 8,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                _MonthGrid(
                  year: y,
                  month: m,
                  marked: marked,
                  color: color,
                  empty: scheme.surfaceContainerHighest,
                ),
              ],
            ),
          ),
      ],
    );
  }

  String _monthName(int m) {
    const names = [
      'E', 'F', 'M', 'A', 'M', 'J',
      'J', 'A', 'S', 'O', 'N', 'D',
    ];
    return names[m - 1];
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.year,
    required this.month,
    required this.marked,
    required this.color,
    required this.empty,
  });

  final int year;
  final int month;
  final Set<String> marked;
  final Color color;
  final Color empty;

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final firstWeekday = DateTime(year, month, 1).weekday;
    final cells = <Widget>[];
    for (var i = 1; i < firstWeekday; i++) {
      cells.add(const SizedBox.shrink());
    }
    for (var day = 1; day <= daysInMonth; day++) {
      final key = dayKey(DateTime(year, month, day));
      final done = marked.contains(key);
      cells.add(
        Container(
          margin: const EdgeInsets.all(0.5),
          decoration: BoxDecoration(
            color: done ? color : empty,
            borderRadius: BorderRadius.circular(1.5),
          ),
        ),
      );
    }
    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1,
      children: cells,
    );
  }
}
