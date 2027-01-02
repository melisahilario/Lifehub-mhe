import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'db.dart';
import 'dialog.dart';

final habitsProvider = StreamProvider(
    (ref) => ref.watch(dbProvider).select(ref.watch(dbProvider).habits).watch());
final logsProvider = StreamProvider((ref) =>
    ref.watch(dbProvider).select(ref.watch(dbProvider).habitLogs).watch());

class HabitsPage extends ConsumerWidget {
  const HabitsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(dbProvider);
    final habits = ref.watch(habitsProvider).value ?? [];
    final done = {
      for (final l in ref.watch(logsProvider).value ?? <HabitLog>[])
        '${l.habitId}|${l.day}'
    };
    final now = DateTime.now();
    // Lunes de hace 14 semanas.
    final start = DateTime(now.year, now.month, now.day - now.weekday + 1 - 98);

    Future<void> toggle(int id, String day) async {
      final row = HabitLogsCompanion.insert(habitId: id, day: day);
      if (done.contains('$id|$day')) {
        await db.delete(db.habitLogs).delete(row);
      } else {
        await db.into(db.habitLogs).insert(row);
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Hábitos')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final r = await askText(context);
          if (r != null) {
            await db.into(db.habits)
                .insert(HabitsCompanion.insert(name: r.$1));
          }
        },
        child: const Icon(Icons.add),
      ),
      body: ListView(children: [
        for (final h in habits)
          Card(
            child: Column(children: [
              ListTile(
                title: Text(h.name),
                trailing: IconButton(
                  icon: Icon(done.contains('${h.id}|${dayKey(now)}')
                      ? Icons.check_circle
                      : Icons.circle_outlined),
                  onPressed: () => toggle(h.id, dayKey(now)),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                padding: const EdgeInsets.all(8),
                child: Row(children: [
                  for (var w = 0; w < 15; w++)
                    Column(children: [
                      for (var d = 0; d < 7; d++)
                        _cell(
                            context,
                            DateTime(start.year, start.month,
                                start.day + w * 7 + d),
                            now,
                            h.id,
                            done,
                            toggle),
                    ]),
                ]),
              ),
            ]),
          ),
      ]),
    );
  }

  Widget _cell(BuildContext context, DateTime date, DateTime now, int id,
      Set<String> done, Future<void> Function(int, String) toggle) {
    final key = dayKey(date);
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: date.isAfter(now) ? null : () => toggle(id, key),
      child: Container(
        width: 18,
        height: 18,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: done.contains('$id|$key')
              ? scheme.primary
              : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}
