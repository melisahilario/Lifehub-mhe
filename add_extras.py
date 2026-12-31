#!/usr/bin/env python3
# -*- coding: utf-8 -*-
from pathlib import Path

ROOT = Path(".")
NL = chr(10)

def w(rel, content):
    p = ROOT / rel
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(content, encoding="utf-8")
    print("escrito:", p)

def main():
    # 1. import_service.dart (Loop/HabitKit CSV)
    w("lib/modules/habits/services/import_service.dart", NL.join([
        "import 'dart:io';",
        "import '../models/habit.dart';",
        "import '../models/habit_log.dart';",
        "import '../data/habit_repository.dart';",
        "",
        "class ImportService {",
        "  ImportService._();",
        "  static final ImportService instance = ImportService._();",
        "",
        "  /// Importa un CSV con formato: habit,date[,count]",
        "  /// Compatible con Loop Habit Tracker y HabitKit (columnas básicas).",
        "  Future<int> importCsv(File file) async {",
        "    final lines = await file.readAsLines();",
        "    if (lines.isEmpty) return 0;",
        "    final repo = HabitRepository();",
        "    final habitsByName = <String, Habit>{};",
        "    final existing = await repo.allHabits();",
        "    for (final h in existing) {",
        "      habitsByName[h.name] = h;",
        "    }",
        "    var imported = 0;",
        "    for (var i = 0; i < lines.length; i++) {",
        "      final line = lines[i].trim();",
        "      if (line.isEmpty) continue;",
        "      if (i == 0 && line.toLowerCase().startsWith('habit')) continue;",
        "      final parts = line.split(',');",
        "      if (parts.length < 2) continue;",
        "      final name = parts[0].trim();",
        "      final date = parts[1].trim();",
        "      final count = parts.length > 2",
        "          ? (double.tryParse(parts[2].trim()) ?? 1.0)",
        "          : 1.0;",
        "      var habit = habitsByName[name];",
        "      if (habit == null) {",
        "        habit = Habit(",
        "          id: DateTime.now().microsecondsSinceEpoch.toString(),",
        "          name: name,",
        "          color: 0xFF2196F3,",
        "          createdAt: DateTime.now().toIso8601String(),",
        "        );",
        "        await repo.upsertHabit(habit);",
        "        habitsByName[name] = habit;",
        "      }",
        "      await repo.upsertLog(HabitLog(",
        "        habitId: habit.id,",
        "        date: date,",
        "        count: count,",
        "      ));",
        "      imported++;",
        "    }",
        "    return imported;",
        "  }",
        "}",
        "",
    ]))

    # 2. share_card.dart (compartir tarjeta como imagen usando RepaintBoundary)
    w("lib/modules/habits/widgets/share_card.dart", NL.join([
        "import 'dart:io';",
        "import 'dart:ui' as ui;",
        "import 'package:flutter/material.dart';",
        "import 'package:flutter/rendering.dart';",
        "import 'package:path_provider/path_provider.dart';",
        "import 'package:share_plus/share_plus.dart';",
        "import '../models/habit.dart';",
        "import '../data/streak_calculator.dart';",
        "",
        "class ShareCard extends StatelessWidget {",
        "  const ShareCard({",
        "    super.key,",
        "    required this.habit,",
        "    required this.stats,",
        "  });",
        "",
        "  final Habit habit;",
        "  final StreakStats stats;",
        "",
        "  @override",
        "  Widget build(BuildContext context) {",
        "    final color = Color(habit.color);",
        "    return RepaintBoundary(",
        "      key: const ValueKey('share_card'),",
        "      child: Container(",
        "        width: 320,",
        "        padding: const EdgeInsets.all(24),",
        "        decoration: BoxDecoration(",
        "          color: color.withValues(alpha: 0.15),",
        "          borderRadius: BorderRadius.circular(24),",
        "          border: Border.all(color: color, width: 2),",
        "        ),",
        "        child: Column(",
        "          mainAxisSize: MainAxisSize.min,",
        "          children: [",
        "            Text(",
        "              habit.name,",
        "              style: TextStyle(",
        "                fontSize: 20,",
        "                fontWeight: FontWeight.w800,",
        "                color: color,",
        "              ),",
        "            ),",
        "            const SizedBox(height: 16),",
        "            Row(",
        "              mainAxisAlignment: MainAxisAlignment.spaceAround,",
        "              children: [",
        "                _Mini(label: 'Racha', value: '${stats.current}'),",
        "                _Mini(label: 'Mejor', value: '${stats.best}'),",
        "                _Mini(label: 'Total', value: '${stats.total}'),",
        "                _Mini(",
        "                  label: 'Fuerza',",
        "                  value: '${(stats.strength * 100).round()}%',",
        "                ),",
        "              ],",
        "            ),",
        "            const SizedBox(height: 12),",
        "            Text(",
        "              'LifeHub',",
        "              style: TextStyle(",
        "                fontSize: 11,",
        "                fontWeight: FontWeight.w700,",
        "                color: color,",
        "              ),",
        "            ),",
        "          ],",
        "        ),",
        "      ),",
        "    );",
        "  }",
        "",
        "  static Future<void> share(BuildContext context, ShareCard card) async {",
        "    final key = GlobalKey();",
        "    // Se usa el RepaintBoundary existente vía findRenderObject",
        "    final boundary = context.findRenderObject() as RenderRepaintBoundary?;",
        "    if (boundary == null) return;",
        "    final image = await boundary.toImage(pixelRatio: 3);",
        "    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);",
        "    if (byteData == null) return;",
        "    final dir = await getTemporaryDirectory();",
        "    final file = File('${dir.path}/lifehub_share.png');",
        "    await file.writeAsBytes(byteData.buffer.asUint8List());",
        "    await Share.shareXFiles([XFile(file.path)], text: 'Mi progreso en LifeHub');",
        "  }",
        "}",
        "",
        "class _Mini extends StatelessWidget {",
        "  const _Mini({required this.label, required this.value});",
        "  final String label;",
        "  final String value;",
        "",
        "  @override",
        "  Widget build(BuildContext context) {",
        "    return Column(",
        "      mainAxisSize: MainAxisSize.min,",
        "      children: [",
        "        Text(",
        "          value,",
        "          style: const TextStyle(",
        "            fontSize: 18,",
        "            fontWeight: FontWeight.w800,",
        "          ),",
        "        ),",
        "        Text(",
        "          label,",
        "          style: const TextStyle(",
        "            fontSize: 10,",
        "          ),",
        "        ),",
        "      ],",
        "    );",
        "  }",
        "}",
        "",
    ]))

    # 3. pubspec.yaml -> share_plus
    pub = ROOT / "pubspec.yaml"
    if pub.exists():
        t = pub.read_text(encoding="utf-8")
        if "share_plus:" not in t:
            t = t.replace(
                "  permission_handler: ^11.3.1",
                "  permission_handler: ^11.3.1" + NL + "  share_plus: ^10.0.2",
            )
            pub.write_text(t, encoding="utf-8")
            print("actualizado: pubspec.yaml (share_plus)")

    # 4. settings_page.dart -> añadir import CSV
    p = ROOT / "lib/modules/habits/pages/settings_page.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "ImportService" not in t:
            t = t.replace(
                "import '../services/backup_service.dart';",
                "import '../services/backup_service.dart';" + NL +
                "import '../services/import_service.dart';",
            )
            t = t.replace(
                "          ListTile(" + NL +
                "            leading: const Icon(Icons.download),",
                "          ListTile(" + NL +
                "            leading: const Icon(Icons.table_chart)," + NL +
                "            title: const Text('Importar CSV (Loop/HabitKit)')," + NL +
                "            subtitle: const Text('habit,date[,count]')," + NL +
                "            onTap: () async {" + NL +
                "              final dir = await getApplicationDocumentsDirectory();" + NL +
                "              final files = dir" + NL +
                "                  .listSync()" + NL +
                "                  .whereType<File>()" + NL +
                "                  .where((f) => f.path.endsWith('.csv'))" + NL +
                "                  .toList();" + NL +
                "              if (files.isEmpty) {" + NL +
                "                if (!context.mounted) return;" + NL +
                "                ScaffoldMessenger.of(context).showSnackBar(" + NL +
                "                  const SnackBar(content: Text('No hay CSV'))," + NL +
                "                );" + NL +
                "                return;" + NL +
                "              }" + NL +
                "              final picked = await showDialog<File>(" + NL +
                "                context: context," + NL +
                "                builder: (ctx) => SimpleDialog(" + NL +
                "                  title: const Text('Elige CSV')," + NL +
                "                  children: [" + NL +
                "                    for (final f in files)" + NL +
                "                      SimpleDialogOption(" + NL +
                "                        onPressed: () => Navigator.pop(ctx, f)," + NL +
                "                        child: Text(f.path.split('/').last)," + NL +
                "                      )," + NL +
                "                  ]," + NL +
                "                )," + NL +
                "              );" + NL +
                "              if (picked == null) return;" + NL +
                "              final count = await ImportService.instance.importCsv(picked);" + NL +
                "              ref.invalidate(habitsProvider);" + NL +
                "              ref.invalidate(allLogsProvider);" + NL +
                "              if (!context.mounted) return;" + NL +
                "              ScaffoldMessenger.of(context).showSnackBar(" + NL +
                "                SnackBar(content: Text('Importados $count registros'))," + NL +
                "              );" + NL +
                "            }," + NL +
                "          )," + NL +
                "          ListTile(" + NL +
                "            leading: const Icon(Icons.download),",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: settings_page.dart (import CSV)")

    print(NL + "Import CSV + compartir tarjeta + share_plus preparados.")
    print("Widgets Android: pendientes de iteración aparte (Kotlin nativo).")

if __name__ == "__main__":
    main()
