import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/todo_repository.dart';
import '../models/todo.dart';

final todoRepositoryProvider = Provider((ref) => TodoRepository());

final todosProvider = FutureProvider<List<Todo>>((ref) async {
  return ref.read(todoRepositoryProvider).all();
});
