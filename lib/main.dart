import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'entries.dart';
import 'habits.dart';

void main() => runApp(const ProviderScope(child: LifeHub()));

class LifeHub extends StatelessWidget {
  const LifeHub({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'LifeHub',
        theme: ThemeData(colorSchemeSeed: Colors.teal),
        darkTheme: ThemeData(
            colorSchemeSeed: Colors.teal, brightness: Brightness.dark),
        home: const Home(),
      );
}

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    final modules = <(String, IconData, Widget)>[
      ('Hábitos', Icons.grid_view, const HabitsPage()),
      ('Ejercicios', Icons.fitness_center,
          const EntriesPage('ejercicio', 'Ejercicios', 'Series o tiempo')),
      ('Notas', Icons.note,
          const EntriesPage('nota', 'Notas', 'Texto')),
      ('Emociones', Icons.mood,
          const EntriesPage('emocion', 'Emociones', '¿Por qué?')),
      ('Pelis y streamers', Icons.movie,
          const EntriesPage('media', 'Pelis y streamers', 'Estado o canal')),
      ('Calendario', Icons.calendar_month, const CalendarPage()),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('LifeHub')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(12),
        children: [
          for (final (name, icon, page) in modules)
            Card(
              child: InkWell(
                onTap: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => page)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [Icon(icon, size: 40), Text(name)],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
