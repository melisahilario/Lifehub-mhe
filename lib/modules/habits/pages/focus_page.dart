import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../models/focus_session.dart';
import '../models/habit_log.dart';
import '../providers.dart';
import '../providers/focus_provider.dart';

enum ClockStyle { circle, flip, dots }
enum SceneStyle { solid, gradient, dots, oled, photo }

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
  ClockStyle _clock = ClockStyle.circle;
  SceneStyle _scene = SceneStyle.solid;
  String? _sound;
  final _player = AudioPlayer();

  static const _sounds = ['rain', 'brown', 'fire'];

  @override
  void dispose() {
    _timer?.cancel();
    _player.dispose();
    WakelockPlus.disable();
    super.dispose();
  }

  Future<void> _toggleSound(String? s) async {
    setState(() => _sound = s);
    await _player.stop();
    if (s == null) return;
    // Placeholder: los assets reales se añadirían en assets/audio/
    // await _player.setSource(AssetSource('audio/$s.mp3'));
    // await _player.resume();
  }

  void _start() {
    if (_running) return;
    setState(() {
      _running = true;
      _startedAt ??= DateTime.now();
    });
    WakelockPlus.enable();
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
    WakelockPlus.disable();
    setState(() => _running = false);
  }

  void _reset() {
    _timer?.cancel();
    WakelockPlus.disable();
    setState(() {
      _running = false;
      _remainingSeconds = _targetMinutes * 60;
      _startedAt = null;
    });
  }

  Future<void> _finish() async {
    _timer?.cancel();
    WakelockPlus.disable();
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
      await repo.upsertLog(HabitLog(
        habitId: _habitId!,
        date: today,
        count: (existing?.count ?? 0) + 1,
      ));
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

  Future<void> _toggleStep(String step) async {
    if (_habitId == null) return;
    final repo = ref.read(habitRepositoryProvider);
    final today = _dayKey(DateTime.now());
    final existing = await repo.logFor(_habitId!, today);
    final steps = <String>{...?existing?.steps};
    if (steps.contains(step)) {
      steps.remove(step);
    } else {
      steps.add(step);
    }
    await repo.upsertLog(HabitLog(
      habitId: _habitId!,
      date: today,
      count: existing?.count ?? 1,
      steps: steps.toList(),
    ));
    ref.invalidate(allLogsProvider);
  }

  String _dayKey(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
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
          _sceneWidget(context, progress),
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
          const Text('Reloj', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              for (final c in ClockStyle.values)
                ChoiceChip(
                  label: Text(c.name),
                  selected: _clock == c,
                  onSelected: (_) => setState(() => _clock = c),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Escena', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              for (final s in SceneStyle.values)
                ChoiceChip(
                  label: Text(s.name),
                  selected: _scene == s,
                  onSelected: (_) => setState(() => _scene = s),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Sonido', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              ChoiceChip(
                label: const Text('Ninguno'),
                selected: _sound == null,
                onSelected: (_) => _toggleSound(null),
              ),
              for (final s in _sounds)
                ChoiceChip(
                  label: Text(s),
                  selected: _sound == s,
                  onSelected: (_) => _toggleSound(s),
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
          if (_habitId != null) ...[
            const SizedBox(height: 16),
            const Text('Subpasos', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            habits.when(
              data: (list) {
                final h = list.where((e) => e.id == _habitId).firstOrNull;
                if (h == null || h.substeps.isEmpty) {
                  return const SizedBox.shrink();
                }
                return ref.watch(allLogsProvider).when(
                  data: (logs) {
                    final today = _dayKey(DateTime.now());
                    final log = (logs[h.id] ?? const <HabitLog>[])
                        .where((l) => l.date == today)
                        .firstOrNull;
                    return Column(
                      children: [
                        for (final step in h.substeps)
                          InkWell(
                            onTap: () => _toggleStep(step),
                            child: Row(
                              children: [
                                Icon(
                                  (log?.steps.contains(step) ?? false)
                                      ? Icons.check_circle
                                      : Icons.circle,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Expanded(child: Text(step)),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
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

  Widget _sceneWidget(BuildContext context, double progress) {
    final scheme = Theme.of(context).colorScheme;
    Color bg;
    switch (_scene) {
      case SceneStyle.solid:
        bg = scheme.surface;
        break;
      case SceneStyle.gradient:
        bg = scheme.primaryContainer;
        break;
      case SceneStyle.dots:
        bg = scheme.surfaceContainerHighest;
        break;
      case SceneStyle.oled:
        bg = Colors.black;
        break;
      case SceneStyle.photo:
        bg = scheme.surface;
        break;
    }
    final child = Container(
      height: 220,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
        gradient: _scene == SceneStyle.gradient
            ? LinearGradient(
                colors: [scheme.primaryContainer, scheme.tertiaryContainer],
              )
            : null,
      ),
      alignment: Alignment.center,
      child: _clockWidget(context, progress),
    );
    return child;
  }

  Widget _clockWidget(BuildContext context, double progress) {
    final scheme = Theme.of(context).colorScheme;
    final text = _fmt(_remainingSeconds);
    switch (_clock) {
      case ClockStyle.circle:
        return SizedBox(
          width: 180,
          height: 180,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 180,
                height: 180,
                child: CircularProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  strokeWidth: 10,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
              Text(
                text,
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        );
      case ClockStyle.flip:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w800,
              fontFamily: 'monospace',
              color: Colors.white,
            ),
          ),
        );
      case ClockStyle.dots:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final d in text.split(''))
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  d,
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
          ],
        );
    }
  }
}
