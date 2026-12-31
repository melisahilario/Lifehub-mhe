import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../data/streak_calculator.dart';
import '../models/habit_log.dart';
import '../widgets/habit_heatmap.dart';
import '../widgets/year_heatmap.dart';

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
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final h = list[i];
              final hl = logsMap[h.id] ?? const <HabitLog>[];
              final stats = computeStats(hl);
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
                      YearHeatmap(
                        color: Color(h.color),
                        logs: hl,
                      ),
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
