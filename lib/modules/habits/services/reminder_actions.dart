import '../data/habit_repository.dart';
import '../models/habit_log.dart';
import '../services/reminder_service.dart';

class ReminderActions {
  ReminderActions._();
  static final ReminderActions instance = ReminderActions._();

  void register() {
    ReminderService.instance.setActionHandler(_handle);
  }

  Future<void> _handle(String habitId, String action) async {
    final repo = HabitRepository();
    final now = DateTime.now();
    final key = _dayKey(now);
    final existing = await repo.logFor(habitId, key);
    switch (action) {
      case 'done':
        await repo.upsertLog(HabitLog(
          habitId: habitId,
          date: key,
          count: existing?.count ?? 1,
          hour: now.hour,
          minute: now.minute,
        ));
        break;
      case 'snooze':
        // Reprogamar en 5 minutos (simple: una notificación nueva)
        final later = now.add(const Duration(minutes: 5));
        await ReminderService.instance.scheduleDaily(
          id: (habitId.hashCode + 1000),
          title: 'LifeHub',
          body: 'Snooze: recuerda tu hábito',
          hour: later.hour,
          minute: later.minute,
          payload: '$habitId|done',
        );
        break;
      case 'add':
        await repo.upsertLog(HabitLog(
          habitId: habitId,
          date: key,
          count: (existing?.count ?? 0) + 1,
        ));
        break;
    }
  }

  String _dayKey(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }
}
