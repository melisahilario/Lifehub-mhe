import '../models/habit_log.dart';

class StreakStats {
  const StreakStats({
    required this.current,
    required this.best,
    required this.total,
    required this.strength,
  });
  final int current;
  final int best;
  final int total;
  final double strength;
}

String dayKey(DateTime d) {
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$m-$day';
}

StreakStats computeStats(List<HabitLog> logs, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final dates = logs.map((l) => l.date).toSet();
  final total = dates.length;

  // Racha actual: días consecutivos hacia atrás desde hoy
  var current = 0;
  var cursor = DateTime(today.year, today.month, today.day);
  while (dates.contains(dayKey(cursor))) {
    current++;
    cursor = cursor.subtract(const Duration(days: 1));
  }

  // Mejor racha: recorrer fechas ordenadas
  final sorted = dates.toList()..sort();
  var best = 0;
  var run = 0;
  DateTime? prev;
  for (final s in sorted) {
    final parts = s.split('-');
    final d = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
    if (prev != null && d.difference(prev).inDays == 1) {
      run++;
    } else {
      run = 1;
    }
    if (run > best) best = run;
    prev = d;
  }

  // Fuerza: proporción de días con log en los últimos 30 días
  var count30 = 0;
  for (var i = 0; i < 30; i++) {
    final d = today.subtract(Duration(days: i));
    if (dates.contains(dayKey(d))) count30++;
  }
  final strength = count30 / 30.0;

  return StreakStats(
    current: current,
    best: best,
    total: total,
    strength: strength,
  );
}
