import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'db.g.dart';

class Habits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
}

class HabitLogs extends Table {
  IntColumn get habitId => integer()();
  TextColumn get day => text()();
  @override
  Set<Column> get primaryKey => {habitId, day};
}

/// kind: nota, emocion, ejercicio, media
@DataClassName('Entry')
class Entries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => text()();
  TextColumn get title => text()();
  TextColumn get body => text().withDefault(const Constant(''))();
  TextColumn get day => text()();
}

@DriftDatabase(tables: [Habits, HabitLogs, Entries])
class AppDb extends _$AppDb {
  AppDb() : super(driftDatabase(name: 'lifehub'));
  @override
  int get schemaVersion => 1;
}

String dayKey(DateTime d) => d.toIso8601String().substring(0, 10);

final dbProvider = Provider<AppDb>((ref) {
  final db = AppDb();
  ref.onDispose(db.close);
  return db;
});
