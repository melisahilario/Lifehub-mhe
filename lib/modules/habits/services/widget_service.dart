import 'package:home_widget/home_widget.dart';
import '../models/habit.dart';
import '../models/todo.dart';
import '../models/habit_log.dart';
import '../data/streak_calculator.dart';

class WidgetService {
  WidgetService._();
  static final WidgetService instance = WidgetService._();

  static const _androidName = 'HabitWidget';
  static const _androidTodoName = 'ToDoWidget';

  Future<void> update(List<Habit> habits, Map<String, List<HabitLog>> logs) async {
    final today = dayKey(DateTime.now());
    final lines = <String>[];
    for (final h in habits) {
      if (h.archivedAt != null) continue;
      final hl = logs[h.id] ?? const <HabitLog>[];
      final done = hl.any((l) => l.date == today);
      final stats = computeStats(h, hl);
      lines.add('${done ? '✓' : '○'
  Future<void> updateTodos(List<Todo> todos) async {
    final pending = todos.where((t) => !t.done).toList();
    final lines = pending.map((t) => '○ ${t.title}').join('\n');
    await HomeWidget.saveWidgetData<String>('todos_text',
        lines.isEmpty ? 'Sin tareas' : lines);
    await HomeWidget.updateWidget(androidName: _androidTodoName);
  }
}
 ${h.name
  Future<void> updateTodos(List<Todo> todos) async {
    final pending = todos.where((t) => !t.done).toList();
    final lines = pending.map((t) => '○ ${t.title}').join('\n');
    await HomeWidget.saveWidgetData<String>('todos_text',
        lines.isEmpty ? 'Sin tareas' : lines);
    await HomeWidget.updateWidget(androidName: _androidTodoName);
  }
}
 · ${stats.current
  Future<void> updateTodos(List<Todo> todos) async {
    final pending = todos.where((t) => !t.done).toList();
    final lines = pending.map((t) => '○ ${t.title}').join('\n');
    await HomeWidget.saveWidgetData<String>('todos_text',
        lines.isEmpty ? 'Sin tareas' : lines);
    await HomeWidget.updateWidget(androidName: _androidTodoName);
  }
}
');
    
  Future<void> updateTodos(List<Todo> todos) async {
    final pending = todos.where((t) => !t.done).toList();
    final lines = pending.map((t) => '○ ${t.title}').join('\n');
    await HomeWidget.saveWidgetData<String>('todos_text',
        lines.isEmpty ? 'Sin tareas' : lines);
    await HomeWidget.updateWidget(androidName: _androidTodoName);
  }
}

    await HomeWidget.saveWidgetData<String>('habits_text', lines.join('\n'));
    await HomeWidget.saveWidgetData<int>('habits_count', habits.length);
    await HomeWidget.updateWidget(androidName: _androidName);
  
  Future<void> updateTodos(List<Todo> todos) async {
    final pending = todos.where((t) => !t.done).toList();
    final lines = pending.map((t) => '○ ${t.title}').join('\n');
    await HomeWidget.saveWidgetData<String>('todos_text',
        lines.isEmpty ? 'Sin tareas' : lines);
    await HomeWidget.updateWidget(androidName: _androidTodoName);
  }
}


  Future<void> updateTodos(List<Todo> todos) async {
    final pending = todos.where((t) => !t.done).toList();
    final lines = pending.map((t) => '○ ${t.title}').join('\n');
    await HomeWidget.saveWidgetData<String>('todos_text',
        lines.isEmpty ? 'Sin tareas' : lines);
    await HomeWidget.updateWidget(androidName: _androidTodoName);
  }
}
