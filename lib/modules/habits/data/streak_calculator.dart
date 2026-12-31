import '../models/habit.dart';
import '../models/habit_log.dart';

class StreakStats {
  const StreakStats({
    required this.current,
    required this.best,
    required this.total,
    required this.strength,
    required this.chancesLeft,
  });
  final int current;
  final int best;
  final int total;
  final double strength;
  final int chancesLeft;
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

bool _isRestDay(Habit h, DateTime d) {
  return h.restDays.contains(d.weekday);
}

bool _isVacation(Habit h, DateTime d) {
  if (!h.hasVacation) return false;
  final start = _parse(h.vacationStart!);
  final end = _parse(h.vacationEnd!);
  return !d.isBefore(start) && !d.isAfter(end);
}

bool _isOffDay(Habit h, DateTime d) {
  return _isRestDay(h, d) || _isVacation(h, d);
}

StreakStats computeStats(
  Habit habit,
  List<HabitLog> logs, {
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  final dates = logs.map((l) => l.date).toSet();
  final total = dates.length;
  final todayKey = dayKey(today);

  // Hábitos negativos: racha = días limpios (sin log)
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
    // Mejor racha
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
    );
  }

  // Frecuencia semanal/mensual
  if (habit.interval == 1 || habit.interval == 2) {
    final isWeekly = habit.interval == 1;
    final periodLen = isWeekly ? 7 : 30;
    final target = habit.targetFrequency <= 0 ? 1 : habit.targetFrequency;
    // Racha actual: periodos consecutivos cumplidos hacia atrás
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
    // Mejor racha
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
      chancesLeft: 0,
    );
  }

  // Diario / días concretos: racha = días consecutivos con log,
  // saltando días de descanso y vacaciones
  var current = 0;
  var cursor = today;
  while (true) {
    if (_isOffDay(habit, cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
      continue;
    }
    if (dates.contains(dayKey(cursor))) {
      current++;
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
    chancesLeft: 0,
  );
}
