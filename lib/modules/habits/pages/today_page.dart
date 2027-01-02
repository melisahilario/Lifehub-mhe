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
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: habits.when(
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
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: [
                Row(
                  children: [
                    const Text(
                      'Hoy',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const HabitFormPage(),
                        ),
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Nuevo'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _dateLabel(),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '$doneCount de ${active.length} completados',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 64,
                          height: 64,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: progress,
                                strokeWidth: 7,
                                backgroundColor:
                                    scheme.surfaceContainerHighest,
                              ),
                              Text(
                                '${(progress * 100).round()}%',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      for (final label in const ['Semana', 'Mes', 'Año'])
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: label == 'Semana'
                                  ? scheme.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              label,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: label == 'Semana'
                                    ? Colors.white
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                    ],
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
