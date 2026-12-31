import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import '../providers.dart';
import '../providers/theme_provider.dart';
import '../services/backup_service.dart';
import '../services/import_service.dart';
import '../widgets/style_selector.dart';

const _seedPalette = <int>[
  0xFF2196F3, 0xFF4CAF50, 0xFFF44336, 0xFFFF9800,
  0xFF9C27B0, 0xFF00BCD4, 0xFF795548, 0xFF607D8B,
];

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final seed = ref.watch(seedColorProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Estilo',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const StyleSelector(),
          const Divider(),
          const Text('Tema',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.light, label: Text('Claro')),
              ButtonSegment(value: ThemeMode.system, label: Text('Sistema')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Oscuro')),
            ],
            selected: {themeMode},
            onSelectionChanged: (s) =>
                ref.read(themeModeProvider.notifier).set(s.first),
          ),
          const SizedBox(height: 16),
          const Text('Color de acento',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final c in _seedPalette)
                GestureDetector(
                  onTap: () =>
                      ref.read(seedColorProvider.notifier).set(Color(c)),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Color(c),
                      shape: BoxShape.circle,
                      border: seed.value == c
                          ? Border.all(
                              color: Theme.of(context).colorScheme.onSurface,
                              width: 3,
                            )
                          : null,
                    ),
                  ),
                ),
            ],
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.upload_file),
            title: const Text('Exportar backup'),
            subtitle: const Text('Guarda un JSON con hábitos y registros'),
            onTap: () async {
              final file = await BackupService.instance.export();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Exportado: ${file.path}')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.table_chart),
            title: const Text('Importar CSV (Loop/HabitKit)'),
            subtitle: const Text('habit,date[,count]'),
            onTap: () async {
              final dir = await getApplicationDocumentsDirectory();
              final files = dir
                  .listSync()
                  .whereType<File>()
                  .where((f) => f.path.endsWith('.csv'))
                  .toList();
              if (files.isEmpty) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No hay CSV')),
                );
                return;
              }
              final picked = await showDialog<File>(
                context: context,
                builder: (ctx) => SimpleDialog(
                  title: const Text('Elige CSV'),
                  children: [
                    for (final f in files)
                      SimpleDialogOption(
                        onPressed: () => Navigator.pop(ctx, f),
                        child: Text(f.path.split('/').last),
                      ),
                  ],
                ),
              );
              if (picked == null) return;
              final count = await ImportService.instance.importCsv(picked);
              ref.invalidate(habitsProvider);
              ref.invalidate(allLogsProvider);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Importados $count registros')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.download),
            title: const Text('Importar backup'),
            subtitle: const Text('Carga un JSON exportado previamente'),
            onTap: () async {
              final dir = await getApplicationDocumentsDirectory();
              final files = dir
                  .listSync()
                  .whereType<File>()
                  .where((f) => f.path.endsWith('.json'))
                  .toList();
              if (files.isEmpty) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No hay backups')),
                );
                return;
              }
              final picked = await showDialog<File>(
                context: context,
                builder: (ctx) => SimpleDialog(
                  title: const Text('Elige backup'),
                  children: [
                    for (final f in files)
                      SimpleDialogOption(
                        onPressed: () => Navigator.pop(ctx, f),
                        child: Text(f.path.split('/').last),
                      ),
                  ],
                ),
              );
              if (picked == null) return;
              final count = await BackupService.instance.importFile(picked);
              ref.invalidate(habitsProvider);
              ref.invalidate(allLogsProvider);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Importados $count hábitos')),
              );
            },
          ),
        ],
      ),
    );
  }
}
