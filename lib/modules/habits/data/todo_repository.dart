import 'package:sqflite/sqflite.dart';
import '../../../core/db/app_database.dart';
import '../models/todo.dart';

class TodoRepository {
  Future<List<Todo>> all() async {
    final db = await AppDatabase.instance.db;
    final rows = await db.query('todos', orderBy: 'pinned DESC, createdAt DESC');
    return rows.map(Todo.fromMap).toList();
  }

  Future<int> insert(Todo t) async {
    final db = await AppDatabase.instance.db;
    return db.insert('todos', t.toMap());
  }

  Future<void> update(Todo t) async {
    final db = await AppDatabase.instance.db;
    if (t.id == null) return;
    await db.update('todos', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
  }

  Future<void> delete(int id) async {
    final db = await AppDatabase.instance.db;
    await db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }
}
