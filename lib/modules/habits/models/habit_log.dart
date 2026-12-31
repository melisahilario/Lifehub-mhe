class HabitLog {
  HabitLog({
    this.id,
    required this.habitId,
    required this.date,
    this.count = 1,
    this.hour,
    this.minute,
    this.marks = const [],
    this.steps = const [],
    this.spent = 0,
    this.note = '',
  });

  final int? id;
  final String habitId;
  final String date;
  final double count;
  final int? hour;
  final int? minute;
  final List<int> marks;
  final List<String> steps;
  final double spent;
  final String note;

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'habitId': habitId,
    'date': date,
    'count': count,
    'hour': hour,
    'minute': minute,
    'marks': marks.toString(),
    'steps': steps.toString(),
    'spent': spent,
    'note': note,
  };

  factory HabitLog.fromMap(Map<String, Object?> m) => HabitLog(
    id: (m['id'] as num?)?.toInt(),
    habitId: m['habitId'] as String,
    date: m['date'] as String,
    count: ((m['count'] ?? 1) as num).toDouble(),
    hour: (m['hour'] as num?)?.toInt(),
    minute: (m['minute'] as num?)?.toInt(),
    marks: _parseIntList(m['marks']),
    steps: _parseStringList(m['steps']),
    spent: ((m['spent'] ?? 0) as num).toDouble(),
    note: (m['note'] ?? '') as String,
  );

  static List<int> _parseIntList(Object? v) {
    if (v == null) return const [];
    final s = v.toString().replaceAll('[', '').replaceAll(']', '');
    if (s.trim().isEmpty) return const [];
    return s.split(',').map((e) => int.tryParse(e.trim()) ?? 0).toList();
  }

  static List<String> _parseStringList(Object? v) {
    if (v == null) return const [];
    final s = v.toString().replaceAll('[', '').replaceAll(']', '');
    if (s.trim().isEmpty) return const [];
    return s.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }
}
