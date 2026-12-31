import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/habit.dart';
import '../providers.dart';

class HabitsPage extends ConsumerWidget {
  const HabitsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Hábitos')),
      body: habits.when(
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('Sin hábitos todavía'));
          }
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) {
              final h = list[i];
              return ListTile(
                leading: Icon(Icons.circle, color: Color(h.color)),
                title: Text(h.name),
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
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
