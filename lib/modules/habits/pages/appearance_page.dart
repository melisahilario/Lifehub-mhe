import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/theme_provider.dart';
import '../providers/profile_provider.dart';

class AppearancePage extends ConsumerWidget {
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final bg = ref.watch(backgroundProvider);
    final seed = ref.watch(seedColorProvider);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Apariencia'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'TEMA, ACENTO Y FONDO',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.brightness_6_outlined),
                  title: const Text('Tema'),
                  trailing: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                          value: ThemeMode.system, label: Text('Sistema')),
                      ButtonSegment(
                          value: ThemeMode.light, label: Text('Claro')),
                      ButtonSegment(
                          value: ThemeMode.dark, label: Text('Oscuro')),
                    ],
                    selected: {mode},
                    onSelectionChanged: (s) =>
                        ref.read(themeModeProvider.notifier).set(s.first),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: const Text('Color de acento'),
                  trailing: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: seed,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.image_outlined),
                  title: const Text('Fondo'),
                  trailing: Text(_bgLabel(bg)),
                  onTap: () => _pickBg(context, ref, bg),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _bgLabel(int i) {
    switch (i) {
      case 1:
        return 'Degradado';
      case 2:
        return 'Puntos';
      case 3:
        return 'OLED';
      case 4:
        return 'Foto';
      default:
        return 'Sólido';
    }
  }

  Future<void> _pickBg(BuildContext context, WidgetRef ref, int current) async {
    final idx = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 5; i++)
              ListTile(
                title: Text(_bgLabel(i)),
                trailing: i == current ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(ctx, i),
              ),
          ],
        ),
      ),
    );
    if (idx != null) ref.read(backgroundProvider.notifier).set(idx);
  }
}
