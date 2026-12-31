import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data/habit_repository.dart';
import 'models/habit.dart';
import 'models/habit_log.dart';

final habitRepositoryProvider = Provider((ref) => HabitRepository());

final habitsProvider = FutureProvider<List<Habit>>((ref) async {
  return ref.read(habitRepositoryProvider).allHabits();
});

final habitLogsProvider =
    FutureProvider.family<List<HabitLog>, String>((ref, habitId) async {
  return ref.read(habitRepositoryProvider).logsFor(habitId);
});
