import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../models/app_style.dart';
import '../providers.dart';
import '../providers/style_provider.dart';
import '../providers/todo_provider.dart';
import '../data/streak_calculator.dart';
import '../services/widget_service.dart';
import '../widgets/habit_card.dart';
import '../widgets/minimal_habit_card.dart';
import '../widgets/express_habit_card.dart';
import '../widgets/confetti.dart';
import 'habit_form_page.dart';

class HabitsPage extends ConsumerStatefulWidget {
  const HabitsPage({super.key});
  @override
  ConsumerState<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends ConsumerState<HabitsPage> {
  bool _confetti = false;
  @override
  Widget build(BuildContext context) {
    final habits = ref.watch(habitsProvider);
    final allLogs = ref.watch(allLogsProvider);
    final todosAsync = ref.watch(todosProvider);
    final style = ref.watch(styleProvider);
    final todos = todosAsync.asData?.value ?? const [];
    return Scaffold(
      appBar: AppBar(title: const Text('Hábitos')),
      body: Stack(children: [habits.when(
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('Sin hábitos todavía'));
          }
          final logs = allLogs.asData?.value ?? const {};
          return ReorderableListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            onReorder: (oldIndex, newIndex) async {
              if (newIndex > oldIndex) newIndex -= 1;
              final moved = list.removeAt(oldIndex);
              list.insert(newIndex, moved);
              final repo = ref.read(habitRepositoryProvider);
              for (var i = 0; i < list.length; i++) {
                final h = list[i];
                await repo.upsertHabit(Habit(
                  id: h.id, name: h.name, icon: h.icon,
                  category: h.category, description: h.description,
                  color: h.color, sortOrder: i,
                  perDayTarget: h.perDayTarget, interval: h.interval,
                  targetFrequency: h.targetFrequency,
                  scheduleWeekdays: h.scheduleWeekdays,
                  scheduleEvery: h.scheduleEvery,
                  scheduleUnit: h.scheduleUnit, kind: h.kind,
                  unitLabel: h.unitLabel, incrementAmount: h.incrementAmount,
                  quantKind: h.quantKind, createdAt: h.createdAt,
                  archivedAt: h.archivedAt, restDays: h.restDays,
                  reminderHour: h.reminderHour, reminderMinute: h.reminderMinute,
                  substeps: h.substeps, vacationStart: h.vacationStart,
                  vacationEnd: h.vacationEnd, keepReminding: h.keepReminding,
                  reminderWeekdays: h.reminderWeekdays,
                  todoLink: h.todoLink,
                ));
              }
              ref.invalidate(habitsProvider);
            },
            itemBuilder: (_, i) {
              final h = list[i];
              final hl = logs[h.id] ?? const <HabitLog>[];
              final today = dayKey(DateTime.now());
              final todayLog = hl.where((l) => l.date == today).firstOrNull;
              var doneToday = todayLog != null;
              if (h.todoLink.isNotEmpty) {
                final projectTodos = todos.where((t) => t.project == h.todoLink).toList();
                if (projectTodos.isNotEmpty) {
                  doneToday = projectTodos.every((t) => t.done);
                }
              }
              final stats = computeStats(h, hl);

              Future<void> toggleToday() async {
                final repo = ref.read(habitRepositoryProvider);
                if (doneToday) {
                  await repo.deleteLog(h.id, today);
                } else {
                  await repo.upsertLog(HabitLog(
                    habitId: h.id,
                    date: today,
                    count: 1,
                    hour: DateTime.now().hour,
                    minute: DateTime.now().minute,
                  ));
                }
                ref.invalidate(allLogsProvider);
                final all = ref.read(allLogsProvider).asData?.value ?? {};
                WidgetService.instance.update(list, all);
              }

              Future<void> addProgress() async {
                final repo = ref.read(habitRepositoryProvider);
                final current = todayLog?.count ?? 0;
                await repo.upsertLog(HabitLog(
                  habitId: h.id,
                  date: today,
                  count: current + h.incrementAmount,
                ));
                ref.invalidate(allLogsProvider);
                final all = ref.read(allLogsProvider).asData?.value ?? {};
                WidgetService.instance.update(list, all);
              }

              Future<void> relapse() async {
                final repo = ref.read(habitRepositoryProvider);
                if (todayLog != null) {
                  await repo.deleteLog(h.id, today);
                } else {
                  await repo.upsertLog(HabitLog(
                    habitId: h.id,
                    date: today,
                    count: 1,
                  ));
                }
                ref.invalidate(allLogsProvider);
                final all = ref.read(allLogsProvider).asData?.value ?? {};
                WidgetService.instance.update(list, all);
              }

              Future<void> toggleStep(String step) async {
                final repo = ref.read(habitRepositoryProvider);
                final current = todayLog;
                final steps = <String>{...?current?.steps};
                if (steps.contains(step)) {
                  steps.remove(step);
                } else {
                  steps.add(step);
                }
                await repo.upsertLog(HabitLog(
                  habitId: h.id,
                  date: today,
                  count: current?.count ?? 1,
                  steps: steps.toList(),
                ));
                ref.invalidate(allLogsProvider);
                final all = ref.read(allLogsProvider).asData?.value ?? {};
                WidgetService.instance.update(list, all);
              }

              Widget card;
              switch (style) {
                case AppStyle.minimal:
                  card = MinimalHabitCard(
                    habit: h,
                    logs: hl,
                    doneToday: doneToday,
                    onToggleToday: toggleToday,
                    onOpen: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => HabitFormPage(existing: h),
                        ),
                      );
                      ref.invalidate(habitsProvider);
                      ref.invalidate(allLogsProvider);
                final all = ref.read(allLogsProvider).asData?.value ?? {};
                WidgetService.instance.update(list, all);
                    },
                  );
                  break;
                case AppStyle.express:
                  card = ExpressHabitCard(
                    habit: h,
                    doneToday: doneToday,
                    onToggleToday: toggleToday,
                    onOpen: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => HabitFormPage(existing: h),
                        ),
                      );
                      ref.invalidate(habitsProvider);
                      ref.invalidate(allLogsProvider);
                final all = ref.read(allLogsProvider).asData?.value ?? {};
                WidgetService.instance.update(list, all);
                    },
                  );
                  break;
                default:
                  card = HabitCard(
                    habit: h,
                    logs: hl,
                    doneToday: doneToday,
                    strength: stats.strength,
                    currentStreak: stats.current,
                    chancesLeft: stats.chancesLeft,
                    todayLog: todayLog,
                    onToggleToday: toggleToday,
                    onAddProgress: addProgress,
                    onRelapse: relapse,
                    onToggleStep: toggleStep,
                    onOpen: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => HabitFormPage(existing: h),
                        ),
                      );
                      ref.invalidate(habitsProvider);
                      ref.invalidate(allLogsProvider);
                final all = ref.read(allLogsProvider).asData?.value ?? {};
                WidgetService.instance.update(list, all);
                    },
                    onLongPressDay: (d) async {
                      final repo = ref.read(habitRepositoryProvider);
                      final key = dayKey(d);
                      final existing = hl.where((l) => l.date == key).firstOrNull;
                      final ctrl = TextEditingController(text: existing?.note ?? '');
                      final note = await showDialog<String>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text('Nota del ${d.day}/${d.month}'),
                          content: TextField(
                            controller: ctrl,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              hintText: '¿Qué pasó?',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, null),
                              child: const Text('Cancelar'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, ctrl.text),
                              child: const Text('Guardar'),
                            ),
                          ],
                        ),
                      );
                      if (note == null) return;
                      await repo.upsertLog(HabitLog(
                        habitId: h.id,
                        date: key,
                        count: existing?.count ?? 1,
                        steps: existing?.steps ?? const [],
                        note: note,
                      ));
                      ref.invalidate(allLogsProvider);
                final all = ref.read(allLogsProvider).asData?.value ?? {};
                WidgetService.instance.update(list, all);
                    },
                    onToggleDay: (d) async {
                      final repo = ref.read(habitRepositoryProvider);
                      final key = dayKey(d);
                      final exists = hl.any((l) => l.date == key);
                      if (exists) {
                        await repo.deleteLog(h.id, key);
                      } else {
                        await repo.upsertLog(HabitLog(
                          habitId: h.id,
                          date: key,
                          count: 1,
                        ));
                      }
                      ref.invalidate(allLogsProvider);
                final all = ref.read(allLogsProvider).asData?.value ?? {};
                WidgetService.instance.update(list, all);
                    },
                  );
              }

              return Padding(
                key: ValueKey(h.id),
                padding: const EdgeInsets.only(bottom: 12),
                child: card,
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ), ConfettiOverlay(trigger: _confetti)]),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const HabitFormPage(),
            ),
          );
          ref.invalidate(habitsProvider);
          ref.invalidate(allLogsProvider);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
