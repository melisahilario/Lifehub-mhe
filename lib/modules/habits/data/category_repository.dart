import 'package:sqflite/sqflite.dart';
import '../../../core/db/app_database.dart';
import '../models/category.dart';

class CategoryRepository {
  Future<List<Category>> all() async {
    final db = await AppDatabase.instance.db;
    final rows = await db.query('categories', orderBy: 'name ASC');
    return rows.map(Category.fromMap).toList();
  }

  Future<int> insert(Category c) async {
    final db = await AppDatabase.instance.db;
    return db.insert('categories', c.toMap());
  }

  Future<void> delete(int id) async {
    final db = await AppDatabase.instance.db;
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }
}
