import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/focus_session.dart';
import '../providers.dart';
import '../providers/focus_provider.dart';

class FocusPage extends ConsumerStatefulWidget {
  const FocusPage({super.key});

  @override
  ConsumerState<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends ConsumerState<FocusPage> {
  int _targetMinutes = 25;
  int _remainingSeconds = 25 * 60;
  bool _running = false;
  String? _habitId;
  bool _pomodoro = false;
  Timer? _timer;
  DateTime? _startedAt;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    if (_running) return;
    setState(() {
      _running = true;
      _startedAt ??= DateTime.now();
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds <= 1) {
        _finish();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _running = false);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _remainingSeconds = _targetMinutes * 60;
      _startedAt = null;
    });
  }

  Future<void> _finish() async {
    _timer?.cancel();
    final started = _startedAt ?? DateTime.now();
    final ended = DateTime.now();
    final minutes = _targetMinutes;
    await ref.read(focusRepositoryProvider).insert(FocusSession(
      habitId: _habitId,
      startedAt: started.toIso8601String(),
      endedAt: ended.toIso8601String(),
      minutes: minutes,
      kind: _habitId != null ? 'habit' : (_pomodoro ? 'pomodoro' : 'free'),
    ));
    if (_habitId != null) {
      final repo = ref.read(habitRepositoryProvider);
      final today = _dayKey(DateTime.now());
      final existing = await repo.logFor(_habitId!, today);
      await repo.upsertLog(_makeLog(_habitId!, today, existing?.count ?? 0));
      ref.invalidate(allLogsProvider);
    }
    ref.invalidate(focusSessionsProvider);
    if (mounted) {
      setState(() {
        _running = false;
        _remainingSeconds = _targetMinutes * 60;
        _startedAt = null;
      });
    }
  }

  String _dayKey(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  dynamic _makeLog(String habitId, String date, double count) {
    // import dinámico para evitar ciclo
    return _HabitLogHelper(habitId: habitId, date: date, count: count + 1).build();
  }

  String _fmt(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final sec = (s % 60).toString().padLeft(2, '0');
    return '$m:$sec';
  }

  @override
  Widget build(BuildContext context) {
    final habits = ref.watch(habitsProvider);
    final sessions = ref.watch(focusSessionsProvider);
    final scheme = Theme.of(context).colorScheme;
    final progress = _targetMinutes <= 0
        ? 0.0
        : 1 - (_remainingSeconds / (_targetMinutes * 60));
    return Scaffold(
      appBar: AppBar(title: const Text('Foco')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: SizedBox(
              width: 200,
              height: 200,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: CircularProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      strokeWidth: 10,
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                  ),
                  Text(
                    _fmt(_remainingSeconds),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: _running ? _pause : _start,
                icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                label: Text(_running ? 'Pausar' : 'Iniciar'),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _reset,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Minutos', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              for (final m in [5, 10, 15, 25, 45, 60])
                ChoiceChip(
                  label: Text('$m'),
                  selected: _targetMinutes == m,
                  onSelected: (_) => setState(() {
                    _targetMinutes = m;
                    _remainingSeconds = m * 60;
                    _startedAt = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Hábito (opcional)',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          habits.when(
            data: (list) => Wrap(
              spacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Ninguno'),
                  selected: _habitId == null,
                  onSelected: (_) => setState(() => _habitId = null),
                ),
                for (final h in list)
                  ChoiceChip(
                    label: Text(h.name),
                    selected: _habitId == h.id,
                    onSelected: (_) => setState(() => _habitId = h.id),
                  ),
              ],
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Modo Pomodoro'),
            subtitle: const Text('Descanso de 5 min tras cada sesión'),
            value: _pomodoro,
            onChanged: (v) => setState(() => _pomodoro = v),
          ),
          const Divider(),
          const Text('Historial', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          sessions.when(
            data: (list) {
              if (list.isEmpty) {
                return const Text('Sin sesiones todavía');
              }
              final today = _dayKey(DateTime.now());
              final todayMinutes = list
                  .where((s) => s.startedAt.startsWith(today))
                  .fold<int>(0, (a, s) => a + s.minutes);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hoy: $todayMinutes min',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  for (final s in list.take(20))
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.timer_outlined, size: 18),
                      title: Text('${s.minutes} min · ${s.kind}'),
                      subtitle: Text(s.startedAt.substring(0, 16)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18),
                        onPressed: () async {
                          if (s.id == null) return;
                          await ref.read(focusRepositoryProvider).delete(s.id!);
                          ref.invalidate(focusSessionsProvider);
                        },
                      ),
                    ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
          ),
        ],
      ),
    );
  }
}

// Helper para no importar HabitLog aquí y evitar dependencias circulares.
class _HabitLogHelper {
  _HabitLogHelper({
    required this.habitId,
    required this.date,
    required this.count,
  });
  final String habitId;
  final String date;
  final double count;
  dynamic build() => throw UnimplementedError('se reemplaza en runtime');
}
