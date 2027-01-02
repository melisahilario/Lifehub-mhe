import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'db.dart';
import 'dialog.dart';

final entriesProvider = StreamProvider((ref) {
  final db = ref.watch(dbProvider);
  return db.select(db.entries).watch();
});

Widget entryTile(AppDb db, Entry e) => ListTile(
      title: Text(e.title),
      subtitle: Text('${e.day} · ${e.kind}\n${e.body}'),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        onPressed: () => db.delete(db.entries).delete(e),
      ),
    );

class EntriesPage extends ConsumerWidget {
  const EntriesPage(this.kind, this.title, this.detail, {super.key});
  final String kind, title, detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(dbProvider);
    final all = ref.watch(entriesProvider).value ?? <Entry>[];
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final r = await askText(context, detail);
          if (r == null) return;
          await db.into(db.entries).insert(EntriesCompanion.insert(
              kind: kind,
              title: r.$1,
              body: Value(r.$2),
              day: dayKey(DateTime.now())));
        },
        child: const Icon(Icons.add),
      ),
      body: ListView(children: [
        for (final e in all.reversed)
          if (e.kind == kind) entryTile(db, e),
      ]),
    );
  }
}

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});
  @override
  ConsumerState<CalendarPage> createState() => _CalendarState();
}

class _CalendarState extends ConsumerState<CalendarPage> {
  DateTime selected = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(dbProvider);
    final all = ref.watch(entriesProvider).value ?? <Entry>[];
    return Scaffold(
      appBar: AppBar(title: const Text('Calendario')),
      body: ListView(children: [
        CalendarDatePicker(
          initialDate: selected,
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
          onDateChanged: (d) => setState(() => selected = d),
        ),
        for (final e in all)
          if (e.day == dayKey(selected)) entryTile(db, e),
      ]),
    );
  }
}
