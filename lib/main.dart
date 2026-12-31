import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'modules/habits/pages/habits_page.dart';

void main() {
  runApp(const ProviderScope(child: LifeHubApp()));
}

class LifeHubApp extends StatelessWidget {
  const LifeHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LifeHub',
      theme: ThemeData(useMaterial3: true),
      home: const HabitsPage(),
    );
  }
}
