import 'dart:io';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../data/habit_repository.dart';

class ImportService {
  ImportService._();
  static final ImportService instance = ImportService._();

  /// Importa un CSV con formato: habit,date[,count]
  /// Compatible con Loop Habit Tracker y HabitKit (columnas básicas).
  Future<int> importCsv(File file) async {
    final lines = await file.readAsLines();
    if (lines.isEmpty) return 0;
    final repo = HabitRepository();
    final habitsByName = <String, Habit>{};
    final existing = await repo.allHabits();
    for (final h in existing) {
      habitsByName[h.name] = h;
    }
    var imported = 0;
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;
      if (i == 0 && line.toLowerCase().startsWith('habit')) continue;
      final parts = line.split(',');
      if (parts.length < 2) continue;
      final name = parts[0].trim();
      final date = parts[1].trim();
      final count = parts.length > 2
          ? (double.tryParse(parts[2].trim()) ?? 1.0)
          : 1.0;
      var habit = habitsByName[name];
      if (habit == null) {
        habit = Habit(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: name,
          color: 0xFF2196F3,
          createdAt: DateTime.now().toIso8601String(),
        );
        await repo.upsertHabit(habit);
        habitsByName[name] = habit;
      }
      await repo.upsertLog(HabitLog(
        habitId: habit.id,
        date: date,
        count: count,
      ));
      imported++;
    }
    return imported;
  }
}
