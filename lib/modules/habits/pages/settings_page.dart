import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import '../providers.dart';
import '../providers/profile_provider.dart';
import '../services/backup_service.dart';
import 'appearance_page.dart';
import 'preferences_page.dart';
import 'style_page.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(profileProvider);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
          children: [
            const Text(
              'Ajustes',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 24),
            Center(
              child: CircleAvatar(
                radius: 44,
                backgroundColor: scheme.primaryContainer,
                child: Icon(
                  Icons.person,
                  size: 44,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                name.isEmpty ? 'Sin nombre' : name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () async {
                  final ctrl = TextEditingController(text: name);
                  final v = await showDialog<String>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Editar perfil'),
                      content: TextField(controller: ctrl),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Cancelar'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
                          child: const Text('Guardar'),
                        ),
                      ],
                    ),
                  );
                  if (v != null) ref.read(profileProvider.notifier).set(v);
                },
                child: const Text('Editar perfil'),
              ),
            ),
            const SizedBox(height: 16),
            _SettingsGroup(children: [
              _SettingsRow(
                icon: Icons.smartphone_outlined,
                title: 'Estilo de la app',
                trailing: 'Clásico',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const StylePage()),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            _SettingsGroup(children: [
              _SettingsRow(
                icon: Icons.palette_outlined,
                title: 'Apariencia',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AppearancePage()),
                ),
              ),
              _SettingsRow(
                icon: Icons.tune_outlined,
                title: 'Preferencias',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PreferencesPage()),
                ),
              ),
              _SettingsRow(
                icon: Icons.storage_outlined,
                title: 'Datos',
                onTap: () => _showData(context, ref),
              ),
              _SettingsRow(
                icon: Icons.favorite_outline,
                title: 'Apoyo',
                onTap: () {},
              ),
            ]),
            const SizedBox(height: 12),
            _SettingsGroup(children: [
              _SettingsRow(
                icon: Icons.info_outline,
                title: 'Acerca de esta app',
                onTap: () {},
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Future<void> _showData(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.upload_file),
              title: const Text('Exportar backup'),
              onTap: () async {
                final file = await BackupService.instance.export();
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Exportado: ${file.path}')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.download),
              title: const Text('Importar backup'),
              onTap: () async {
                final dir = await getApplicationDocumentsDirectory();
                final files = dir
                    .listSync()
                    .whereType<File>()
                    .where((f) => f.path.endsWith('.json'))
                    .toList();
                if (files.isEmpty) {
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  return;
                }
                final picked = await showDialog<File>(
                  context: ctx,
                  builder: (d) => SimpleDialog(
                    title: const Text('Elige backup'),
                    children: [
                      for (final f in files)
                        SimpleDialogOption(
                          onPressed: () => Navigator.pop(d, f),
                          child: Text(f.path.split('/').last),
                        ),
                    ],
                  ),
                );
                if (picked == null) return;
                final count = await BackupService.instance.importFile(picked);
                ref.invalidate(habitsProvider);
                ref.invalidate(allLogsProvider);
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Importados $count hábitos')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Column(children: children),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    this.trailing,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 20),
      ),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailing != null)
            Text(
              trailing!,
              style: TextStyle(
                fontSize: 13,
                color: scheme.onSurfaceVariant,
              ),
            ),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right,
              size: 20, color: scheme.onSurfaceVariant),
        ],
      ),
      onTap: onTap,
    );
  }
}
