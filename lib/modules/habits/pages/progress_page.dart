import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../data/streak_calculator.dart';
import '../models/habit_log.dart';
import '../widgets/habit_heatmap.dart';
import '../widgets/year_heatmap.dart';
import '../widgets/stat_donut.dart';
import '../widgets/stat_line.dart';
import '../widgets/stat_gauge.dart';
import '../widgets/stat_bars.dart';
import '../widgets/month_calendar.dart';

class ProgressPage extends ConsumerWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsProvider);
    final allLogs = ref.watch(allLogsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Progreso')),
      body: habits.when(
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('Sin hábitos'));
          }
          final logsMap = allLogs.asData?.value ?? const {};
          final perfect = perfectDayStreak(list, logsMap);
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length + 1,
            itemBuilder: (_, i) {
              if (i == 0) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.emoji_events, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Perfect day streak',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '$perfect ${perfect == 1 ? 'día' : 'días'} seguidos completando todo',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '$perfect',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              final h = list[i - 1];
              final hl = logsMap[h.id] ?? const <HabitLog>[];
              final stats = computeStats(h, hl);
              final lineValues = _last14(hl);
              final barValues = _last7(hl);
              final hourValues = consistencyByHour(hl).map((e) => e.toDouble()).toList();
              final monthValues = completionsPerMonth(hl).map((e) => e.toDouble()).toList();
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.circle, color: Color(h.color), size: 12),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              h.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _Stat(label: 'Actual', value: '${stats.current}'),
                          _Stat(label: 'Mejor', value: '${stats.best}'),
                          _Stat(label: 'Total', value: '${stats.total}'),
                          _Stat(
                            label: 'Fuerza',
                            value: '${(stats.strength * 100).round()}%',
                          ),
                        ],
                      ),
                      if (stats.chancesLeft > 0) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Chances: ${stats.chancesLeft} (días salvados: ${stats.savedDays.length})',
                          style: TextStyle(
                            fontSize: 11,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          StatGauge(
                            value: stats.strength,
                            color: Color(h.color),
                            label: 'Fuerza',
                          ),
                          StatDonut(
                            value: _completionRate(hl),
                            color: Color(h.color),
                            label: 'Cumplido',
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Últimos 7 días',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      StatBars(values: barValues, color: Color(h.color)),
                      const SizedBox(height: 16),
                      Text(
                        'Últimos 14 días',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      StatLine(values: lineValues, color: Color(h.color)),
                      const SizedBox(height: 16),
                      Text(
                        'Consistencia por horas',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      StatBars(values: hourValues, color: Color(h.color)),
                      const SizedBox(height: 16),
                      Text(
                        'Completados por mes',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      StatBars(values: monthValues, color: Color(h.color)),
                      const SizedBox(height: 16),
                      MonthCalendar(
                        color: Color(h.color),
                        logs: hl,
                        onToggleDay: (d) async {
                          final repo = ref.read(habitRepositoryProvider);
                          final key = dayKey(d);
                          final exists = hl.any((l) => l.date == key);
                          if (exists) {
                            await repo.deleteLog(h.id, key);
                          } else {
                            await repo.upsertLog(HabitLog(
                              habitId: h.id,
                              date: key,
                              count: 1,
                            ));
                          }
                          ref.invalidate(allLogsProvider);
                        },
                      ),
                      const SizedBox(height: 16),
                      HabitHeatmap(
                        color: Color(h.color),
                        logs: hl,
                        onToggleDay: (d) async {
                          final repo = ref.read(habitRepositoryProvider);
                          final key = dayKey(d);
                          final exists = hl.any((l) => l.date == key);
                          if (exists) {
                            await repo.deleteLog(h.id, key);
                          } else {
                            await repo.upsertLog(HabitLog(
                              habitId: h.id,
                              date: key,
                              count: 1,
                            ));
                          }
                          ref.invalidate(allLogsProvider);
                        },
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Año',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      YearHeatmap(color: Color(h.color), logs: hl),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  List<double> _last14(List<HabitLog> logs) {
    final marked = logs.map((l) => l.date).toSet();
    final now = DateTime.now();
    final out = <double>[];
    for (var i = 13; i >= 0; i--) {
      final d = now.subtract(Duration(days: i));
      out.add(marked.contains(dayKey(d)) ? 1.0 : 0.0);
    }
    return out;
  }

  List<double> _last7(List<HabitLog> logs) {
    final marked = logs.map((l) => l.date).toSet();
    final now = DateTime.now();
    final out = <double>[];
    for (var i = 6; i >= 0; i--) {
      final d = now.subtract(Duration(days: i));
      out.add(marked.contains(dayKey(d)) ? 1.0 : 0.0);
    }
    return out;
  }

  double _completionRate(List<HabitLog> logs) {
    if (logs.isEmpty) return 0;
    final marked = logs.map((l) => l.date).toSet();
    final now = DateTime.now();
    var count = 0;
    for (var i = 0; i < 30; i++) {
      final d = now.subtract(Duration(days: i));
      if (marked.contains(dayKey(d))) count++;
    }
    return count / 30.0;
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
