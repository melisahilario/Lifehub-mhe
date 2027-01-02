class SmartDateResult {
  SmartDateResult({this.date, this.repeat});
  final String? date;
  final String? repeat;
}

/// Detecta "mañana", "hoy", "cada lunes", "every monday", etc.
SmartDateResult? parseSmartDate(String input) {
  final s = input.toLowerCase();
  final today = DateTime.now();
  String fmt(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }
  if (s.contains('hoy') || s.contains('today')) {
    return SmartDateResult(date: fmt(today));
  }
  if (s.contains('mañana') || s.contains('tomorrow')) {
    return SmartDateResult(date: fmt(today.add(const Duration(days: 1))));
  }
  const weekdays = {
    'lunes': 1, 'martes': 2, 'miércoles': 3, 'miercoles': 3,
    'jueves': 4, 'viernes': 5, 'sábado': 6, 'sabado': 6,
    'domingo': 7,
  };
  for (final e in weekdays.entries) {
    if (s.contains('cada ${e.key}') || s.contains('every ${e.key}')) {
      return SmartDateResult(repeat: 'weekly', date: null);
    }
  }
  if (s.contains('cada día') || s.contains('every day')) {
    return SmartDateResult(repeat: 'daily');
  }
  return null;
}
