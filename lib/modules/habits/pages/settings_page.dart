import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import '../providers.dart';
import '../services/backup_service.dart';
import '../widgets/style_selector.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Estilo',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const StyleSelector(),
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
