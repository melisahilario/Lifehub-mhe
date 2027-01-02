import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'modules/habits/pages/habits_page.dart';
import 'modules/habits/pages/progress_page.dart';
import 'modules/habits/pages/today_page.dart';
import 'modules/habits/pages/settings_page.dart';
import 'modules/habits/pages/focus_page.dart';
import 'modules/habits/pages/todos_page.dart';
import 'modules/habits/providers/theme_provider.dart';
import 'modules/habits/providers/profile_provider.dart';
import 'modules/habits/pages/onboarding_page.dart';
import 'modules/habits/widgets/app_background.dart';
import 'core/db/settings_repository.dart';
import 'modules/habits/services/reminder_service.dart';
import 'modules/habits/services/reminder_actions.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ReminderService.instance.init();
  ReminderActions.instance.register();
  runApp(const ProviderScope(child: LifeHubApp()));
}

class LifeHubApp extends ConsumerWidget {
  const LifeHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final seed = ref.watch(seedColorProvider);
    final bg = ref.watch(backgroundProvider);
    return MaterialApp(
      title: 'LifeHub',
      themeMode: themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
      ),
      builder: (context, child) {
        Color? color;
        switch (bg) {
          case 3:
            color = Colors.black;
            break;
          default:
            color = null;
        }
        if (color == null) return child!;
        return ColoredBox(color: color, child: child);
      },
      home: const _Root(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = const [
      TodayPage(),
      HabitsPage(),
      ProgressPage(),
      FocusPage(),
      TodosPage(),
      SettingsPage(),
    ];
    final wide = MediaQuery.of(context).size.width > 720;
    final destinations = const [
      NavigationRailDestination(icon: Icon(Icons.today_outlined), label: Text('Hoy')),
      NavigationRailDestination(icon: Icon(Icons.check_circle_outline), label: Text('Hábitos')),
      NavigationRailDestination(icon: Icon(Icons.insights_outlined), label: Text('Progreso')),
      NavigationRailDestination(icon: Icon(Icons.timer_outlined), label: Text('Foco')),
      NavigationRailDestination(icon: Icon(Icons.checklist_outlined), label: Text('To-dos')),
      NavigationRailDestination(icon: Icon(Icons.settings_outlined), label: Text('Ajustes')),
    ];
    final bottomDestinations = const [
      NavigationDestination(icon: Icon(Icons.today_outlined), label: 'Hoy'),
      NavigationDestination(icon: Icon(Icons.check_circle_outline), label: 'Hábitos'),
      NavigationDestination(icon: Icon(Icons.insights_outlined), label: 'Progreso'),
      NavigationDestination(icon: Icon(Icons.timer_outlined), label: 'Foco'),
      NavigationDestination(icon: Icon(Icons.checklist_outlined), label: 'To-dos'),
      NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Ajustes'),
    ];
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              labelType: NavigationRailLabelType.all,
              destinations: destinations,
            ),
            Expanded(child: pages[_index]),
          ],
        ),
      );
    }
    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: bottomDestinations,
      ),
    );
  }
}

class _Root extends ConsumerStatefulWidget {
  const _Root();
  @override
  ConsumerState<_Root> createState() => _RootState();
}

class _RootState extends ConsumerState<_Root> {
  bool? _onboarded;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final v = await SettingsRepository().get('onboarded');
    setState(() => _onboarded = v == '1');
  }

  @override
  Widget build(BuildContext context) {
    if (_onboarded == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!_onboarded!) {
      return OnboardingPage(onDone: () async {
        await SettingsRepository().set('onboarded', '1');
        setState(() => _onboarded = true);
      });
    }
    final bg = ref.watch(backgroundProvider);
    return AppBackground(index: bg, child: const HomeShell());
  }
}
