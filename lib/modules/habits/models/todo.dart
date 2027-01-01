class Todo {
  Todo({
    this.id,
    required this.title,
    this.notes = '',
    this.project = '',
    this.tags = const [],
    this.done = false,
    this.dueDate,
    this.repeat = '', // '', daily, weekly, monthly
    this.pinned = false,
    required this.createdAt,
  });

  final int? id;
  final String title;
  final String notes;
  final String project;
  final List<String> tags;
  final bool done;
  final String? dueDate;
  final String repeat;
  final bool pinned;
  final String createdAt;

  Todo copyWith({
    String? title,
    String? notes,
    String? project,
    List<String>? tags,
    bool? done,
    String? dueDate,
    String? repeat,
    bool? pinned,
  }) => Todo(
    id: id,
    title: title ?? this.title,
    notes: notes ?? this.notes,
    project: project ?? this.project,
    tags: tags ?? this.tags,
    done: done ?? this.done,
    dueDate: dueDate ?? this.dueDate,
    repeat: repeat ?? this.repeat,
    pinned: pinned ?? this.pinned,
    createdAt: createdAt,
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'title': title,
    'notes': notes,
    'project': project,
    'tags': tags.join(','),
    'done': done ? 1 : 0,
    'dueDate': dueDate,
    'repeat': repeat,
    'pinned': pinned ? 1 : 0,
    'createdAt': createdAt,
  };

  factory Todo.fromMap(Map<String, Object?> m) => Todo(
    id: (m['id'] as num?)?.toInt(),
    title: m['title'] as String,
    notes: (m['notes'] ?? '') as String,
    project: (m['project'] ?? '') as String,
    tags: (m['tags'] as String? ?? '')
        .split(',')
        .where((e) => e.trim().isNotEmpty)
        .toList(),
    done: (m['done'] as num? ?? 0) == 1,
    dueDate: m['dueDate'] as String?,
    repeat: (m['repeat'] ?? '') as String,
    pinned: (m['pinned'] as num? ?? 0) == 1,
    createdAt: m['createdAt'] as String,
  );
}
