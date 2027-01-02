import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/streak_theme.dart';
import 'modules/habits/pages/habits_page.dart';
import 'modules/habits/pages/progress_page.dart';
import 'modules/habits/pages/today_page.dart';
import 'modules/habits/pages/settings_page.dart';
import 'modules/habits/pages/focus_page.dart';
import 'modules/habits/pages/todos_page.dart';
import 'modules/habits/providers/theme_provider.dart';
import 'modules/habits/providers/profile_provider.dart';
import 'modules/habits/services/reminder_service.dart';
import 'modules/habits/services/reminder_actions.dart';
import 'modules/habits/widgets/app_background.dart';
import 'modules/habits/widgets/floating_nav.dart';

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
    final mode = ref.watch(themeModeProvider);
    final bg = ref.watch(backgroundProvider);
    return MaterialApp(
      title: 'LifeHub',
      themeMode: mode,
      theme: streakTheme(Brightness.light),
      darkTheme: streakTheme(Brightness.dark),
      home: AppBackground(index: bg, child: const HomeShell()),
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
      TodosPage(),
      FocusPage(),
      ProgressPage(),
      SettingsPage(),
    ];
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: pages[_index],
      bottomNavigationBar: FloatingNav(
        index: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
