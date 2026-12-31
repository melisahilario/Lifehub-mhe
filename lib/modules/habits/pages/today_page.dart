import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../providers.dart';
import '../data/streak_calculator.dart';
import '../widgets/habit_card.dart';
import 'habit_form_page.dart';

class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsProvider);
    final allLogs = ref.watch(allLogsProvider);
    final today = dayKey(DateTime.now());
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Hoy')),
      body: habits.when(
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('Sin hábitos todavía'));
          }
          final logs = allLogs.asData?.value ?? const {};
          final active = list.where((h) => h.archivedAt == null).toList();
          final doneCount = active.where((h) {
            final hl = logs[h.id] ?? const <HabitLog>[];
            return hl.any((l) => l.date == today);
          }).length;
          final progress = active.isEmpty ? 0.0 : doneCount / active.length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _dateLabel(),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$doneCount / ${active.length}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: scheme.surfaceContainerHighest,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              for (final h in active) ...[
                _TodayCard(habit: h, logs: logs[h.id] ?? const []),
                const SizedBox(height: 12),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const HabitFormPage(),
            ),
          );
          ref.invalidate(habitsProvider);
          ref.invalidate(allLogsProvider);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  String _dateLabel() {
    const days = [
      'lunes', 'martes', 'miércoles', 'jueves',
      'viernes', 'sábado', 'domingo',
    ];
    const months = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
    ];
    final now = DateTime.now();
    return '${days[now.weekday - 1]}, ${now.day} de ${months[now.month - 1]}';
  }
}

class _TodayCard extends ConsumerWidget {
  const _TodayCard({required this.habit, required this.logs});
  final Habit habit;
  final List<HabitLog> logs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = dayKey(DateTime.now());
    final doneToday = logs.any((l) => l.date == today);
    final stats = computeStats(habit, logs);
    return HabitCard(
      habit: habit,
      logs: logs,
      doneToday: doneToday,
      strength: stats.strength,
      currentStreak: stats.current,
      chancesLeft: stats.chancesLeft,
      onOpen: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => HabitFormPage(existing: habit),
          ),
        );
        ref.invalidate(habitsProvider);
        ref.invalidate(allLogsProvider);
      },
      onToggleToday: () async {
        final repo = ref.read(habitRepositoryProvider);
        if (doneToday) {
          await repo.deleteLog(habit.id, today);
        } else {
          await repo.upsertLog(HabitLog(
            habitId: habit.id,
            date: today,
            count: 1,
            hour: DateTime.now().hour,
            minute: DateTime.now().minute,
          ));
        }
        ref.invalidate(allLogsProvider);
      },
      onToggleDay: (d) async {
        final repo = ref.read(habitRepositoryProvider);
        final key = dayKey(d);
        final exists = logs.any((l) => l.date == key);
        if (exists) {
          await repo.deleteLog(habit.id, key);
        } else {
          await repo.upsertLog(HabitLog(
            habitId: habit.id,
            date: key,
            count: 1,
          ));
        }
        ref.invalidate(allLogsProvider);
      },
    );
  }
}
