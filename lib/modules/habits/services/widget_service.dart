import 'package:home_widget/home_widget.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../data/streak_calculator.dart';

class WidgetService {
  WidgetService._();
  static final WidgetService instance = WidgetService._();

  static const _androidName = 'HabitWidget';

  Future<void> update(List<Habit> habits, Map<String, List<HabitLog>> logs) async {
    final today = dayKey(DateTime.now());
    final lines = <String>[];
    for (final h in habits) {
      if (h.archivedAt != null) continue;
      final hl = logs[h.id] ?? const <HabitLog>[];
      final done = hl.any((l) => l.date == today);
      final stats = computeStats(h, hl);
      lines.add('${done ? '✓' : '○'} ${h.name} · ${stats.current}');
    }
    await HomeWidget.saveWidgetData<String>('habits_text', lines.join('\n'));
    await HomeWidget.saveWidgetData<int>('habits_count', habits.length);
    await HomeWidget.updateWidget(androidName: _androidName);
  }
}
