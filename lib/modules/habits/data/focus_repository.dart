import 'package:sqflite/sqflite.dart';
import '../../../core/db/app_database.dart';
import '../models/focus_session.dart';

class FocusRepository {
  Future<List<FocusSession>> all() async {
    final db = await AppDatabase.instance.db;
    final rows = await db.query('focus_sessions', orderBy: 'startedAt DESC');
    return rows.map(FocusSession.fromMap).toList();
  }

  Future<void> insert(FocusSession s) async {
    final db = await AppDatabase.instance.db;
    await db.insert('focus_sessions', s.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> delete(int id) async {
    final db = await AppDatabase.instance.db;
    await db.delete('focus_sessions', where: 'id = ?', whereArgs: [id]);
  }
}
