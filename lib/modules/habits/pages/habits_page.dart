import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../providers.dart';
import '../widgets/habit_card.dart';

class HabitsPage extends ConsumerWidget {
  const HabitsPage({super.key});

  String _today() {
    final d = DateTime.now();
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  double _strength(List<HabitLog> logs) {
    // Fuerza simple: proporción de días con log en los últimos 30 días.
    final now = DateTime.now();
    var count = 0;
    for (var i = 0; i < 30; i++) {
      final d = now.subtract(Duration(days: i));
      final m = d.month.toString().padLeft(2, '0');
      final day = d.day.toString().padLeft(2, '0');
      final key = '${d.year}-$m-$day';
      if (logs.any((l) => l.date == key)) count++;
    }
    return count / 30.0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsProvider);
    final allLogs = ref.watch(allLogsProvider);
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
              final doneToday = hl.any((l) => l.date == _today());
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: HabitCard(
                  habit: h,
                  logs: hl,
                  doneToday: doneToday,
                  strength: _strength(hl),
                  onToggleToday: () async {
                    final repo = ref.read(habitRepositoryProvider);
                    final today = _today();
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
                    ref.invalidate(habitsProvider);
                    ref.invalidate(allLogsProvider);
                  },
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final repo = ref.read(habitRepositoryProvider);
          await repo.upsertHabit(Habit(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            name: 'Hábito de prueba',
            color: 0xFF2196F3,
            createdAt: DateTime.now().toIso8601String(),
          ));
          ref.invalidate(habitsProvider);
          ref.invalidate(allLogsProvider);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
