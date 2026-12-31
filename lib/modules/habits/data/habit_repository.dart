import 'package:sqflite/sqflite.dart';
import '../../../core/db/app_database.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';

class HabitRepository {
  Future<List<Habit>> allHabits() async {
    final db = await AppDatabase.instance.db;
    final rows = await db.query('habits', orderBy: 'sortOrder ASC');
    return rows.map(Habit.fromMap).toList();
  }

  Future<void> upsertHabit(Habit h) async {
    final db = await AppDatabase.instance.db;
    await db.insert('habits', h.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteHabit(String id) async {
    final db = await AppDatabase.instance.db;
    await db.delete('habits', where: 'id = ?', whereArgs: [id]);
    await db.delete('habit_logs', where: 'habitId = ?', whereArgs: [id]);
  }

  Future<List<HabitLog>> logsFor(String habitId) async {
    final db = await AppDatabase.instance.db;
    final rows = await db.query('habit_logs',
        where: 'habitId = ?', whereArgs: [habitId], orderBy: 'date ASC');
    return rows.map(HabitLog.fromMap).toList();
  }

  Future<HabitLog?> logFor(String habitId, String date) async {
    final db = await AppDatabase.instance.db;
    final rows = await db.query('habit_logs',
        where: 'habitId = ? AND date = ?', whereArgs: [habitId, date], limit: 1);
    if (rows.isEmpty) return null;
    return HabitLog.fromMap(rows.first);
  }

  Future<void> upsertLog(HabitLog log) async {
    final db = await AppDatabase.instance.db;
    await db.insert('habit_logs', log.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteLog(String habitId, String date) async {
    final db = await AppDatabase.instance.db;
    await db.delete('habit_logs',
        where: 'habitId = ? AND date = ?', whereArgs: [habitId, date]);
  }
}
