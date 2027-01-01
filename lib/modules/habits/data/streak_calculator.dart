import '../models/habit.dart';
import '../models/habit_log.dart';

class StreakStats {
  const StreakStats({
    required this.current,
    required this.best,
    required this.total,
    required this.strength,
    required this.chancesLeft,
    required this.savedDays,
  });
  final int current;
  final int best;
  final int total;
  final double strength;
  final int chancesLeft;
  final List<String> savedDays;
}

String dayKey(DateTime d) {
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$m-$day';
}

DateTime _parse(String s) {
  final p = s.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

bool _isRestDay(Habit h, DateTime d) => h.restDays.contains(d.weekday);

bool _isVacation(Habit h, DateTime d) {
  if (!h.hasVacation) return false;
  final start = _parse(h.vacationStart!);
  final end = _parse(h.vacationEnd!);
  return !d.isBefore(start) && !d.isAfter(end);
}

bool _isOffDay(Habit h, DateTime d) =>
    _isRestDay(h, d) || _isVacation(h, d);

StreakStats computeStats(
  Habit habit,
  List<HabitLog> logs, {
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  final dates = logs.map((l) => l.date).toSet();
  final total = dates.length;

  // Chances reales: cada 30 días con al menos un log, +1 chance (máx 3)
  final savedDays = <String>[];
  var chancesLeft = 0;
  if (habit.kind == 0 || habit.kind == 2) {
    var bank = 0;
    final start = _parse(habit.createdAt.split('T').first);
    var d = start;
    var daysWithLog = 0;
    while (!d.isAfter(today)) {
      if (dates.contains(dayKey(d))) {
        daysWithLog++;
        if (daysWithLog % 30 == 0 && bank < 3) {
          bank++;
        }
      }
      d = d.add(const Duration(days: 1));
    }
    chancesLeft = bank;
  }

  // Hábitos negativos
  if (habit.isNegative) {
    var current = 0;
    var cursor = today;
    while (true) {
      if (_isOffDay(habit, cursor)) {
        cursor = cursor.subtract(const Duration(days: 1));
        continue;
      }
      if (dates.contains(dayKey(cursor))) break;
      current++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var best = 0;
    var run = 0;
    var d = _parse(habit.createdAt.split('T').first);
    while (!d.isAfter(today)) {
      if (!_isOffDay(habit, d)) {
        if (dates.contains(dayKey(d))) {
          run = 0;
        } else {
          run++;
          if (run > best) best = run;
        }
      }
      d = d.add(const Duration(days: 1));
    }
    var count30 = 0;
    for (var i = 0; i < 30; i++) {
      final dd = today.subtract(Duration(days: i));
      if (!_isOffDay(habit, dd) && !dates.contains(dayKey(dd))) count30++;
    }
    return StreakStats(
      current: current,
      best: best,
      total: total,
      strength: count30 / 30.0,
      chancesLeft: 0,
      savedDays: const [],
    );
  }

  // Frecuencia semanal/mensual
  if (habit.interval == 1 || habit.interval == 2) {
    final isWeekly = habit.interval == 1;
    final periodLen = isWeekly ? 7 : 30;
    final target = habit.targetFrequency <= 0 ? 1 : habit.targetFrequency;
    var current = 0;
    var cursor = today;
    while (true) {
      final start = cursor.subtract(Duration(days: periodLen - 1));
      var count = 0;
      var d = start;
      while (!d.isAfter(cursor)) {
        if (dates.contains(dayKey(d))) count++;
        d = d.add(const Duration(days: 1));
      }
      if (count >= target) {
        current++;
        cursor = start.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    var best = 0;
    var run = 0;
    var d = _parse(habit.createdAt.split('T').first);
    while (!d.isAfter(today)) {
      final end = d.add(Duration(days: periodLen - 1));
      var count = 0;
      var c = d;
      while (!c.isAfter(end) && !c.isAfter(today)) {
        if (dates.contains(dayKey(c))) count++;
        c = c.add(const Duration(days: 1));
      }
      if (count >= target) {
        run++;
        if (run > best) best = run;
      } else {
        run = 0;
      }
      d = end.add(const Duration(days: 1));
    }
    var count30 = 0;
    for (var i = 0; i < 30; i++) {
      final dd = today.subtract(Duration(days: i));
      if (dates.contains(dayKey(dd))) count30++;
    }
    return StreakStats(
      current: current,
      best: best,
      total: total,
      strength: (count30 / 30.0).clamp(0.0, 1.0),
      chancesLeft: chancesLeft,
      savedDays: const [],
    );
  }

  // Diario / días concretos con chances reales
  var current = 0;
  var cursor = today;
  var usedChances = 0;
  while (true) {
    if (_isOffDay(habit, cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
      continue;
    }
    if (dates.contains(dayKey(cursor))) {
      current++;
      cursor = cursor.subtract(const Duration(days: 1));
    } else if (usedChances < chancesLeft) {
      usedChances++;
      savedDays.add(dayKey(cursor));
      cursor = cursor.subtract(const Duration(days: 1));
    } else {
      break;
    }
  }

  var best = 0;
  var run = 0;
  var d = _parse(habit.createdAt.split('T').first);
  while (!d.isAfter(today)) {
    if (_isOffDay(habit, d)) {
      d = d.add(const Duration(days: 1));
      continue;
    }
    if (dates.contains(dayKey(d))) {
      run++;
      if (run > best) best = run;
    } else {
      run = 0;
    }
    d = d.add(const Duration(days: 1));
  }

  var count30 = 0;
  for (var i = 0; i < 30; i++) {
    final dd = today.subtract(Duration(days: i));
    if (dates.contains(dayKey(dd))) count30++;
  }

  return StreakStats(
    current: current,
    best: best,
    total: total,
    strength: count30 / 30.0,
    chancesLeft: chancesLeft,
    savedDays: savedDays,
  );
}

// Perfect day streak: días en que TODOS los hábitos activos tienen log
int perfectDayStreak(List<Habit> habits, Map<String, List<HabitLog>> logs) {
  final active = habits.where((h) => h.archivedAt == null).toList();
  if (active.isEmpty) return 0;
  final today = DateTime.now();
  var cursor = DateTime(today.year, today.month, today.day);
  var streak = 0;
  while (true) {
    final key = dayKey(cursor);
    final allDone = active.every((h) =>
        (logs[h.id] ?? const []).any((l) => l.date == key));
    if (allDone) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    } else {
      break;
    }
  }
  return streak;
}

// Consistencia por horas: devuelve [0..23] con el conteo de logs por hora
List<int> consistencyByHour(List<HabitLog> logs) {
  final hours = List<int>.filled(24, 0);
  for (final l in logs) {
    if (l.hour != null && l.hour! >= 0 && l.hour! < 24) {
      hours[l.hour!]++;
    }
  }
  return hours;
}

// Completions per month: devuelve 12 enteros con los completados de cada mes del año
List<int> completionsPerMonth(List<HabitLog> logs, {int? year}) {
  final y = year ?? DateTime.now().year;
  final months = List<int>.filled(12, 0);
  for (final l in logs) {
    if (l.date.length >= 7 && l.date.startsWith('$y-')) {
      final m = int.tryParse(l.date.substring(5, 7));
      if (m != null && m >= 1 && m <= 12) {
        months[m - 1]++;
      }
    }
  }
  return months;
}
