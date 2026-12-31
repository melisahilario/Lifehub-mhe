import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../data/habit_repository.dart';

class BackupService {
  BackupService._();
  static final BackupService instance = BackupService._();

  Future<File> export() async {
    final repo = HabitRepository();
    final habits = await repo.allHabits();
    final logs = <String, List<HabitLog>>{};
    for (final h in habits) {
      logs[h.id] = await repo.logsFor(h.id);
    }
    final payload = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'habits': habits.map((h) => h.toMap()).toList(),
      'logs': logs.map((k, v) =>
          MapEntry(k, v.map((l) => l.toMap()).toList())),
    };
    final dir = await getApplicationDocumentsDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final file = File(p.join(dir.path, 'lifehub_backup_$stamp.json'));
    await file.writeAsString(jsonEncode(payload));
    return file;
  }

  Future<int> importFile(File file) async {
    final raw = await file.readAsString();
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final repo = HabitRepository();
    final habits = (data['habits'] as List)
        .map((e) => Habit.fromMap(Map<String, Object?>.from(e as Map)))
        .toList();
    for (final h in habits) {
      await repo.upsertHabit(h);
    }
    final logs = data['logs'] as Map<String, dynamic>? ?? {};
    for (final entry in logs.entries) {
      for (final l in (entry.value as List)) {
        await repo.upsertLog(
          HabitLog.fromMap(Map<String, Object?>.from(l as Map)),
        );
      }
    }
    return habits.length;
  }
}
