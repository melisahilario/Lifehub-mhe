class FocusSession {
  FocusSession({
    this.id,
    this.habitId,
    required this.startedAt,
    required this.endedAt,
    required this.minutes,
    this.kind = 'free',
  });

  final int? id;
  final String? habitId;
  final String startedAt;
  final String endedAt;
  final int minutes;
  final String kind; // free | habit | pomodoro

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'habitId': habitId,
    'startedAt': startedAt,
    'endedAt': endedAt,
    'minutes': minutes,
    'kind': kind,
  };

  factory FocusSession.fromMap(Map<String, Object?> m) => FocusSession(
    id: (m['id'] as num?)?.toInt(),
    habitId: m['habitId'] as String?,
    startedAt: m['startedAt'] as String,
    endedAt: m['endedAt'] as String,
    minutes: (m['minutes'] as num).toInt(),
    kind: (m['kind'] ?? 'free') as String,
  );
}
