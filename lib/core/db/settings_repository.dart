import 'package:sqflite/sqflite.dart';
import 'app_database.dart';

class SettingsRepository {
  Future<String?> get(String key) async {
    final db = await AppDatabase.instance.db;
    final rows = await db.query('settings',
        where: 'key = ?', whereArgs: [key], limit: 1);
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  Future<void> set(String key, String value) async {
    final db = await AppDatabase.instance.db;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
