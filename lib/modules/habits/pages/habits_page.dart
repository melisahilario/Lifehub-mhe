import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../models/app_style.dart';
import '../providers.dart';
import '../providers/style_provider.dart';
import '../data/streak_calculator.dart';
import '../widgets/habit_card.dart';
import '../widgets/minimal_habit_card.dart';
import '../widgets/express_habit_card.dart';
import 'habit_form_page.dart';

class HabitsPage extends ConsumerWidget {
  const HabitsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsProvider);
    final allLogs = ref.watch(allLogsProvider);
    final style = ref.watch(styleProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Hábitos')),
      body: habits.when(
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('Sin hábitos todavía'));
          }
          final logs = allLogs.asData?.value ?? const {};
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final h = list[i];
              final hl = logs[h.id] ?? const <HabitLog>[];
              final today = dayKey(DateTime.now());
              final doneToday = hl.any((l) => l.date == today);
              final stats = computeStats(h, hl);

              Widget card;
              switch (style) {
                case AppStyle.minimal:
                  card = MinimalHabitCard(
                    habit: h,
                    logs: hl,
                    doneToday: doneToday,
                    onToggleToday: () async {
                      final repo = ref.read(habitRepositoryProvider);
                      if (doneToday) {
                        await repo.deleteLog(h.id, today);
                      } else {
                        await repo.upsertLog(HabitLog(
                          habitId: h.id,
                          date: today,
                          count: 1,
                        ));
                      }
                      ref.invalidate(allLogsProvider);
                    },
                    onOpen: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => HabitFormPage(existing: h),
                        ),
                      );
                      ref.invalidate(habitsProvider);
                      ref.invalidate(allLogsProvider);
                    },
                  );
                  break;
                case AppStyle.express:
                  card = ExpressHabitCard(
                    habit: h,
                    doneToday: doneToday,
                    onToggleToday: () async {
                      final repo = ref.read(habitRepositoryProvider);
                      if (doneToday) {
                        await repo.deleteLog(h.id, today);
                      } else {
                        await repo.upsertLog(HabitLog(
                          habitId: h.id,
                          date: today,
                          count: 1,
                        ));
                      }
                      ref.invalidate(allLogsProvider);
                    },
                    onOpen: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => HabitFormPage(existing: h),
                        ),
                      );
                      ref.invalidate(habitsProvider);
                      ref.invalidate(allLogsProvider);
                    },
                  );
                  break;
                default:
                  card = HabitCard(
                    habit: h,
                    logs: hl,
                    doneToday: doneToday,
                    strength: stats.strength,
                    currentStreak: stats.current,
                    chancesLeft: stats.chancesLeft,
                    onOpen: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => HabitFormPage(existing: h),
                        ),
                      );
                      ref.invalidate(habitsProvider);
                      ref.invalidate(allLogsProvider);
                    },
                    onToggleToday: () async {
                      final repo = ref.read(habitRepositoryProvider);
                      if (doneToday) {
                        await repo.deleteLog(h.id, today);
                      } else {
                        await repo.upsertLog(HabitLog(
                          habitId: h.id,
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
                  );
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: card,
              );
            },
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
}
