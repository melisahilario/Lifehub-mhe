class Habit {
  Habit({
    required this.id,
    required this.name,
    this.icon = 'target',
    this.category = '',
    this.description = '',
    required this.color,
    this.sortOrder = 0,
    this.perDayTarget = 1,
    this.interval = 0,
    this.targetFrequency = 1,
    this.scheduleWeekdays = const [],
    this.scheduleEvery = 2,
    this.scheduleUnit = 0,
    this.kind = 0,
    this.unitLabel = '',
    this.incrementAmount = 1,
    this.quantKind = 0,
    required this.createdAt,
    this.archivedAt,
    this.restDays = const [],
    this.reminderHour,
    this.reminderMinute,
    this.keepReminding = false,
    this.reminderWeekdays = const [],
    this.substeps = const [],
    this.todoLink = '',
    this.coverPath = '',
    this.customIcon = '',
    this.iconIsImage = false,
    this.pastGoals = const {},
    this.missReasons = const {},
    this.fromLastDone = false,
    this.vacationStart,
    this.vacationEnd,
  });

  final String id;
  final String name;
  final String icon;
  final String category;
  final String description;
  final int color;
  final int sortOrder;
  final double perDayTarget;
  final int interval;
  final int targetFrequency;
  final List<int> scheduleWeekdays;
  final int scheduleEvery;
  final int scheduleUnit;
  final int kind;
  final String unitLabel;
  final double incrementAmount;
  final int quantKind;
  final String createdAt;
  final String? archivedAt;
  final List<int> restDays;
  final int? reminderHour;
  final int? reminderMinute;
  final bool keepReminding;
  final List<int> reminderWeekdays;
  final List<String> substeps;
  final String todoLink;
  final String coverPath;
  final String customIcon;
  final bool iconIsImage;
  final Map<String, double> pastGoals;
  final Map<String, String> missReasons;
  final bool fromLastDone;
  final String? vacationStart;
  final String? vacationEnd;

  bool get hasReminder =>
      reminderHour != null && reminderMinute != null;
  bool get hasSubsteps => substeps.isNotEmpty;
  bool get isNegative => kind == 1;
  bool get isQuantitative => kind == 2;
  bool get hasVacation =>
      vacationStart != null && vacationEnd != null;

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'icon': icon,
    'category': category,
    'description': description,
    'color': color,
    'sortOrder': sortOrder,
    'perDayTarget': perDayTarget,
    'interval': interval,
    'targetFrequency': targetFrequency,
    'scheduleWeekdays': scheduleWeekdays.toString(),
    'scheduleEvery': scheduleEvery,
    'scheduleUnit': scheduleUnit,
    'kind': kind,
    'unitLabel': unitLabel,
    'incrementAmount': incrementAmount,
    'quantKind': quantKind,
    'createdAt': createdAt,
    'archivedAt': archivedAt,
    'restDays': restDays.toString(),
    'reminderHour': reminderHour,
    'reminderMinute': reminderMinute,
    'keepReminding': keepReminding,
    'reminderWeekdays': reminderWeekdays.toString(),
    'substeps': substeps.join('|'),
    'todoLink': todoLink,
    'coverPath': coverPath,
    'customIcon': customIcon,
    'iconIsImage': iconIsImage,
    'pastGoals': pastGoals.toString(),
    'missReasons': missReasons.toString(),
    'fromLastDone': fromLastDone,
    'vacationStart': vacationStart,
    'vacationEnd': vacationEnd,
  };

  factory Habit.fromMap(Map<String, Object?> m) => Habit(
    id: m['id'] as String,
    name: m['name'] as String,
    icon: (m['icon'] ?? 'target') as String,
    category: (m['category'] ?? '') as String,
    description: (m['description'] ?? '') as String,
    color: (m['color'] as num).toInt(),
    sortOrder: ((m['sortOrder'] ?? 0) as num).toInt(),
    perDayTarget: ((m['perDayTarget'] ?? 1) as num).toDouble(),
    interval: ((m['interval'] ?? 0) as num).toInt(),
    targetFrequency: ((m['targetFrequency'] ?? 1) as num).toInt(),
    scheduleWeekdays: _parseIntList(m['scheduleWeekdays']),
    scheduleEvery: ((m['scheduleEvery'] ?? 2) as num).toInt(),
    scheduleUnit: ((m['scheduleUnit'] ?? 0) as num).toInt(),
    kind: ((m['kind'] ?? 0) as num).toInt(),
    unitLabel: (m['unitLabel'] ?? '') as String,
    incrementAmount: ((m['incrementAmount'] ?? 1) as num).toDouble(),
    quantKind: ((m['quantKind'] ?? 0) as num).toInt(),
    createdAt: m['createdAt'] as String,
    archivedAt: m['archivedAt'] as String?,
    restDays: _parseIntList(m['restDays']),
    reminderHour: (m['reminderHour'] as num?)?.toInt(),
    reminderMinute: (m['reminderMinute'] as num?)?.toInt(),
    keepReminding: m['keepReminding'] == true,
    reminderWeekdays: _parseIntList(m['reminderWeekdays']),
    substeps: _parseStringList(m['substeps']),
    todoLink: (m['todoLink'] ?? '') as String,
    coverPath: (m['coverPath'] ?? '') as String,
    customIcon: (m['customIcon'] ?? '') as String,
    iconIsImage: m['iconIsImage'] == true,
    pastGoals: _parseDoubleMap(m['pastGoals']),
    missReasons: _parseStringMap(m['missReasons']),
    fromLastDone: m['fromLastDone'] == true,
    vacationStart: m['vacationStart'] as String?,
    vacationEnd: m['vacationEnd'] as String?,
  );

  static List<int> _parseIntList(Object? v) {
    if (v == null) return const [];
    final s = v.toString().replaceAll('[', '').replaceAll(']', '');
    if (s.trim().isEmpty) return const [];
    return s.split(',').map((e) => int.tryParse(e.trim()) ?? 0).toList();
  }

  static Map<String, double> _parseDoubleMap(Object? v) {
    if (v == null) return const {};
    final s = v.toString().replaceAll('{', '').replaceAll('}', '');
    if (s.trim().isEmpty) return const {};
    final out = <String, double>{};
    for (final e in s.split(',')) {
      final p = e.split(':');
      if (p.length == 2) {
        final d = double.tryParse(p[1].trim());
        if (d != null) out[p[0].trim()] = d;
      }
    }
    return out;
  }

  static Map<String, String> _parseStringMap(Object? v) {
    if (v == null) return const {};
    final s = v.toString().replaceAll('{', '').replaceAll('}', '');
    if (s.trim().isEmpty) return const {};
    final out = <String, String>{};
    for (final e in s.split(',')) {
      final p = e.split(':');
      if (p.length == 2) out[p[0].trim()] = p[1].trim();
    }
    return out;
  }

  static List<String> _parseStringList(Object? v) {
    if (v == null) return const [];
    final s = v.toString();
    if (s.trim().isEmpty) return const [];
    return s.split('|').where((e) => e.trim().isNotEmpty).toList();
  }
}
