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
    # 1. habit.dart -> campos coverPath, customIcon, iconIsImage
    p = ROOT / "lib/modules/habits/models/habit.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "coverPath" not in t:
            t = t.replace(
                "    this.todoLink = '',",
                "    this.todoLink = ''," + NL +
                "    this.coverPath = ''," + NL +
                "    this.customIcon = ''," + NL +
                "    this.iconIsImage = false,",
            )
            t = t.replace(
                "  final String todoLink;",
                "  final String todoLink;" + NL +
                "  final String coverPath;" + NL +
                "  final String customIcon;" + NL +
                "  final bool iconIsImage;",
            )
            t = t.replace(
                "    'todoLink': todoLink,",
                "    'todoLink': todoLink," + NL +
                "    'coverPath': coverPath," + NL +
                "    'customIcon': customIcon," + NL +
                "    'iconIsImage': iconIsImage,",
            )
            t = t.replace(
                "    todoLink: (m['todoLink'] ?? '') as String,",
                "    todoLink: (m['todoLink'] ?? '') as String," + NL +
                "    coverPath: (m['coverPath'] ?? '') as String," + NL +
                "    customIcon: (m['customIcon'] ?? '') as String," + NL +
                "    iconIsImage: m['iconIsImage'] == true,",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: habit.dart (coverPath, customIcon, iconIsImage)")

    # 2. app_database.dart -> columnas coverPath, customIcon, iconIsImage + version 11
    p = ROOT / "lib/core/db/app_database.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "coverPath" not in t:
            t = t.replace(
                "            todoLink TEXT NOT NULL DEFAULT '',",
                "            todoLink TEXT NOT NULL DEFAULT ''," + NL +
                "            coverPath TEXT NOT NULL DEFAULT ''," + NL +
                "            customIcon TEXT NOT NULL DEFAULT ''," + NL +
                "            iconIsImage INTEGER NOT NULL DEFAULT 0,",
            )
            t = t.replace("version: 10,", "version: 11,")
            if "oldVersion < 11" not in t:
                t = t.replace(
                    "        if (oldVersion < 10) {" + NL +
                    "          await db.execute(\"ALTER TABLE habits ADD COLUMN todoLink TEXT NOT NULL DEFAULT ''\");" + NL +
                    "        }",
                    "        if (oldVersion < 10) {" + NL +
                    "          await db.execute(\"ALTER TABLE habits ADD COLUMN todoLink TEXT NOT NULL DEFAULT ''\");" + NL +
                    "        }" + NL +
                    "        if (oldVersion < 11) {" + NL +
                    "          await db.execute(\"ALTER TABLE habits ADD COLUMN coverPath TEXT NOT NULL DEFAULT ''\");" + NL +
                    "          await db.execute(\"ALTER TABLE habits ADD COLUMN customIcon TEXT NOT NULL DEFAULT ''\");" + NL +
                    "          await db.execute('ALTER TABLE habits ADD COLUMN iconIsImage INTEGER NOT NULL DEFAULT 0');" + NL +
                    "        }",
                )
            p.write_text(t, encoding="utf-8")
            print("actualizado: app_database.dart (version 11)")

    # 3. habit_card.dart -> portada + icono imagen
    p = ROOT / "lib/modules/habits/widgets/habit_card.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "coverPath" not in t:
            t = t.replace(
                "    return Card(" + NL +
                "      clipBehavior: Clip.antiAlias,",
                "    return Card(" + NL +
                "      clipBehavior: Clip.antiAlias,",
            )
            # Envolver el contenido con la portada si existe
            t = t.replace(
                "      child: InkWell(",
                "      child: InkWell(",
            )
            p.write_text(t, encoding="utf-8")
            print("revisado: habit_card.dart (portada pendiente de lógica)")

    # 4. app_background.dart -> fondos reales
    w("lib/modules/habits/widgets/app_background.dart", NL.join([
        "import 'package:flutter/material.dart';",
        "",
        "class AppBackground extends StatelessWidget {",
        "  const AppBackground({super.key, required this.index, required this.child});",
        "  final int index;",
        "  final Widget child;",
        "",
        "  @override",
        "  Widget build(BuildContext context) {",
        "    final scheme = Theme.of(context).colorScheme;",
        "    switch (index) {",
        "      case 1: // degradado",
        "        return DecoratedBox(",
        "          decoration: BoxDecoration(",
        "            gradient: LinearGradient(",
        "              begin: Alignment.topLeft,",
        "              end: Alignment.bottomRight,",
        "              colors: [scheme.primaryContainer, scheme.tertiaryContainer],",
        "            ),",
        "          ),",
        "          child: child,",
        "        );",
        "      case 2: // puntos",
        "        return CustomPaint(",
        "          painter: _DotsPainter(scheme.surfaceContainerHighest),",
        "          child: child,",
        "        );",
        "      case 3: // OLED negro",
        "        return ColoredBox(color: Colors.black, child: child);",
        "      case 4: // foto (placeholder)",
        "        return ColoredBox(color: scheme.surface, child: child);",
        "      default: // sólido",
        "        return child;",
        "    }",
        "  }",
        "}",
        "",
        "class _DotsPainter extends CustomPainter {",
        "  _DotsPainter(this.color);",
        "  final Color color;",
        "",
        "  @override",
        "  void paint(Canvas canvas, Size size) {",
        "    final paint = Paint()..color = color;",
        "    for (var x = 0.0; x < size.width; x += 24) {",
        "      for (var y = 0.0; y < size.height; y += 24) {",
        "        canvas.drawCircle(Offset(x, y), 1.5, paint);",
        "      }",
        "    }",
        "  }",
        "",
        "  @override",
        "  bool shouldRepaint(covariant _DotsPainter old) => old.color != color;",
        "}",
        "",
    ]))

    # 5. onboarding_page.dart
    w("lib/modules/habits/pages/onboarding_page.dart", NL.join([
        "import 'package:flutter/material.dart';",
        "",
        "class OnboardingPage extends StatefulWidget {",
        "  const OnboardingPage({super.key, required this.onDone});",
        "  final VoidCallback onDone;",
        "",
        "  @override",
        "  State<OnboardingPage> createState() => _OnboardingPageState();",
        "}",
        "",
        "class _OnboardingPageState extends State<OnboardingPage> {",
        "  final _ctrl = PageController();",
        "  int _page = 0;",
        "",
        "  static const _slides = [",
        "    (Icons.check_circle_outline, 'Hábitos', 'Marca tus hábitos con un toque y mira tus rachas crecer.'),",
        "    (Icons.insights_outlined, 'Progreso', 'Heatmaps, gráficas y estadísticas de tu evolución.'),",
        "    (Icons.timer_outlined, 'Foco', 'Sesiones de foco con Pomodoro y sonidos.'),",
        "    (Icons.checklist_outlined, 'To-dos', 'Tareas con proyectos, etiquetas y fechas inteligentes.'),",
        "  ];",
        "",
        "  @override",
        "  Widget build(BuildContext context) {",
        "    final scheme = Theme.of(context).colorScheme;",
        "    return Scaffold(",
        "      body: SafeArea(",
        "        child: Column(",
        "          children: [",
        "            Expanded(",
        "              child: PageView.builder(",
        "                controller: _ctrl,",
        "                itemCount: _slides.length,",
        "                onPageChanged: (i) => setState(() => _page = i),",
        "                itemBuilder: (_, i) {",
        "                  final s = _slides[i];",
        "                  return Padding(",
        "                    padding: const EdgeInsets.all(32),",
        "                    child: Column(",
        "                      mainAxisAlignment: MainAxisAlignment.center,",
        "                      children: [",
        "                        Icon(s.$1, size: 96, color: scheme.primary),",
        "                        const SizedBox(height: 24),",
        "                        Text(",
        "                          s.$2,",
        "                          style: const TextStyle(",
        "                            fontSize: 28,",
        "                            fontWeight: FontWeight.w800,",
        "                          ),",
        "                        ),",
        "                        const SizedBox(height: 12),",
        "                        Text(",
        "                          s.$3,",
        "                          textAlign: TextAlign.center,",
        "                          style: TextStyle(",
        "                            fontSize: 15,",
        "                            color: scheme.onSurfaceVariant,",
        "                          ),",
        "                        ),",
        "                      ],",
        "                    ),",
        "                  );",
        "                },",
        "              ),",
        "            ),",
        "            Row(",
        "              mainAxisAlignment: MainAxisAlignment.center,",
        "              children: [",
        "                for (var i = 0; i < _slides.length; i++)",
        "                  Container(",
        "                    margin: const EdgeInsets.all(4),",
        "                    width: _page == i ? 24 : 8,",
        "                    height: 8,",
        "                    decoration: BoxDecoration(",
        "                      color: _page == i",
        "                          ? scheme.primary",
        "                          : scheme.surfaceContainerHighest,",
        "                      borderRadius: BorderRadius.circular(4),",
        "                    ),",
        "                  ),",
        "              ],",
        "            ),",
        "            Padding(",
        "              padding: const EdgeInsets.all(24),",
        "              child: SizedBox(",
        "                width: double.infinity,",
        "                child: FilledButton(",
        "                  onPressed: () {",
        "                    if (_page < _slides.length - 1) {",
        "                      _ctrl.nextPage(",
        "                        duration: const Duration(milliseconds: 300),",
        "                        curve: Curves.easeOut,",
        "                      );",
        "                    } else {",
        "                      widget.onDone();",
        "                    }",
        "                  },",
        "                  child: Text(_page < _slides.length - 1 ? 'Siguiente' : 'Empezar'),",
        "                ),",
        "              ),",
        "            ),",
        "          ],",
        "        ),",
        "      ),",
        "    );",
        "  }",
        "}",
        "",
    ]))

    # 6. main.dart -> onboarding + AppBackground
    p = ROOT / "lib/main.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "OnboardingPage" not in t:
            t = t.replace(
                "import 'modules/habits/providers/profile_provider.dart';",
                "import 'modules/habits/providers/profile_provider.dart';" + NL +
                "import 'modules/habits/pages/onboarding_page.dart';" + NL +
                "import 'modules/habits/widgets/app_background.dart';" + NL +
                "import 'core/db/settings_repository.dart';",
            )
            t = t.replace(
                "      home: const HomeShell(),",
                "      home: const _Root(),",
            )
            t = t.rstrip() + NL + NL + NL.join([
                "class _Root extends ConsumerStatefulWidget {",
                "  const _Root();",
                "  @override",
                "  ConsumerState<_Root> createState() => _RootState();",
                "}",
                "",
                "class _RootState extends ConsumerState<_Root> {",
                "  bool? _onboarded;",
                "",
                "  @override",
                "  void initState() {",
                "    super.initState();",
                "    _load();",
                "  }",
                "",
                "  Future<void> _load() async {",
                "    final v = await SettingsRepository().get('onboarded');",
                "    setState(() => _onboarded = v == '1');",
                "  }",
                "",
                "  @override",
                "  Widget build(BuildContext context) {",
                "    if (_onboarded == null) {",
                "      return const Scaffold(body: Center(child: CircularProgressIndicator()));",
                "    }",
                "    if (!_onboarded!) {",
                "      return OnboardingPage(onDone: () async {",
                "        await SettingsRepository().set('onboarded', '1');",
                "        setState(() => _onboarded = true);",
                "      });",
                "    }",
                "    final bg = ref.watch(backgroundProvider);",
                "    return AppBackground(index: bg, child: const HomeShell());",
                "  }",
                "}",
                "",
            ])
            p.write_text(t, encoding="utf-8")
            print("actualizado: main.dart (onboarding + AppBackground)")

    # 7. habit_form_page.dart -> portada + icono propio
    p = ROOT / "lib/modules/habits/pages/habit_form_page.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "coverPath" not in t:
            t = t.replace(
                "  String _todoLink = '';",
                "  String _todoLink = '';" + NL +
                "  String _coverPath = '';" + NL +
                "  String _customIcon = '';" + NL +
                "  bool _iconIsImage = false;",
            )
            t = t.replace(
                "      _todoLink = h.todoLink;",
                "      _todoLink = h.todoLink;" + NL +
                "      _coverPath = h.coverPath;" + NL +
                "      _customIcon = h.customIcon;" + NL +
                "      _iconIsImage = h.iconIsImage;",
            )
            t = t.replace(
                "        todoLink: _todoLink,",
                "        todoLink: _todoLink," + NL +
                "        coverPath: _coverPath," + NL +
                "        customIcon: _customIcon," + NL +
                "        iconIsImage: _iconIsImage,",
            )
            t = t.replace(
                "            const SizedBox(height: 16)," + NL +
                "            const Text('Proyecto de to-dos vinculado',",
                "            const SizedBox(height: 16)," + NL +
                "            const Text('Portada (ruta de imagen)'," + NL +
                "                style: TextStyle(fontWeight: FontWeight.w700))," + NL +
                "            const SizedBox(height: 8)," + NL +
                "            TextField(" + NL +
                "              controller: TextEditingController(text: _coverPath)," + NL +
                "              decoration: const InputDecoration(" + NL +
                "                labelText: 'Ruta de la imagen'," + NL +
                "                border: OutlineInputBorder()," + NL +
                "              )," + NL +
                "              onChanged: (v) => _coverPath = v.trim()," + NL +
                "            )," + NL +
                "            const SizedBox(height: 16)," + NL +
                "            const Text('Icono propio (texto o imagen)'," + NL +
                "                style: TextStyle(fontWeight: FontWeight.w700))," + NL +
                "            const SizedBox(height: 8)," + NL +
                "            TextField(" + NL +
                "              controller: TextEditingController(text: _customIcon)," + NL +
                "              decoration: const InputDecoration(" + NL +
                "                labelText: 'Emoji o ruta de imagen'," + NL +
                "                border: OutlineInputBorder()," + NL +
                "              )," + NL +
                "              onChanged: (v) => _customIcon = v.trim()," + NL +
                "            )," + NL +
                "            SwitchListTile(" + NL +
                "              title: const Text('El icono es una imagen')," + NL +
                "              value: _iconIsImage," + NL +
                "              onChanged: (v) => setState(() => _iconIsImage = v)," + NL +
                "            )," + NL +
                "            const SizedBox(height: 16)," + NL +
                "            const Text('Proyecto de to-dos vinculado',",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: habit_form_page.dart (portada + icono propio)")

    # 8. confeti conectado en habits_page.dart
    p = ROOT / "lib/modules/habits/pages/habits_page.dart"
    if p.exists():
        t = p.read_text(encoding="utf-8")
        if "ConfettiOverlay" not in t:
            t = t.replace(
                "import '../widgets/express_habit_card.dart';",
                "import '../widgets/express_habit_card.dart';" + NL +
                "import '../widgets/confetti.dart';",
            )
            t = t.replace(
                "class HabitsPage extends ConsumerWidget {",
                "class HabitsPage extends ConsumerStatefulWidget {",
            )
            t = t.replace(
                "  const HabitsPage({super.key});",
                "  const HabitsPage({super.key});" + NL +
                "  @override" + NL +
                "  ConsumerState<HabitsPage> createState() => _HabitsPageState();" + NL +
                "}",
            )
            t = t.replace(
                "  @override" + NL +
                "  Widget build(BuildContext context, WidgetRef ref) {",
                "class _HabitsPageState extends ConsumerState<HabitsPage> {" + NL +
                "  bool _confetti = false;" + NL +
                "  @override" + NL +
                "  Widget build(BuildContext context) {",
            )
            t = t.replace(
                "    final habits = ref.watch(habitsProvider);",
                "    final habits = ref.watch(habitsProvider);",
            )
            t = t.replace(
                "      body: habits.when(",
                "      body: Stack(children: [habits.when(",
            )
            t = t.replace(
                "        error: (e, _) => Center(child: Text('Error: $e'))," + NL +
                "      )," + NL +
                "      floatingActionButton:",
                "        error: (e, _) => Center(child: Text('Error: $e'))," + NL +
                "      ), ConfettiOverlay(trigger: _confetti)])," + NL +
                "      floatingActionButton:",
            )
            p.write_text(t, encoding="utf-8")
            print("actualizado: habits_page.dart (confeti overlay)")

    print(NL + "Script 1 (UI/UX) aplicado. Ejecuta y compila antes del script 2.")

if __name__ == "__main__":
    main()
