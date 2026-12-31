import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../data/streak_calculator.dart';
import 'strength_bar.dart';
import 'week_strip.dart';

class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.logs,
    required this.doneToday,
    required this.onToggleToday,
    required this.strength,
    required this.currentStreak,
    this.chancesLeft = 0,
    this.onOpen,
    this.onToggleDay,
  });

  final Habit habit;
  final List<HabitLog> logs;
  final bool doneToday;
  final VoidCallback onToggleToday;
  final double strength;
  final int currentStreak;
  final int chancesLeft;
  final VoidCallback? onOpen;
  final void Function(DateTime date)? onToggleDay;

  Color get _color => Color(habit.color);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = _color;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      _iconFor(habit.icon),
                      color: color,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            if (currentStreak > 0) ...[
                              Icon(LucideIcons.flame, size: 14, color: color),
                              const SizedBox(width: 3),
                              Text(
                                '$currentStreak',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: color,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Expanded(
                              child: Text(
                                _subtitle(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  _TodayButton(
                    color: color,
                    done: doneToday,
                    onTap: onToggleToday,
                  ),
                ],
              ),
              if (habit.hasSubsteps) ...[
                const SizedBox(height: 12),
                Column(
                  children: [
                    for (final step in habit.substeps)
                      Row(
                        children: [
                          Icon(
                            doneToday
                                ? LucideIcons.checkCircle
                                : LucideIcons.circle,
                            size: 16,
                            color: doneToday
                                ? color
                                : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              step,
                              style: TextStyle(
                                fontSize: 13,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
              if (onToggleDay != null) ...[
                const SizedBox(height: 14),
                WeekStrip(
                  color: color,
                  logs: logs,
                  onToggleDay: onToggleDay!,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StrengthBar(
                      value: strength,
                      color: color,
                      track: scheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${(strength * 100).round()}%',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _subtitle() {
    final parts = <String>[];
    if (chancesLeft > 0) {
      parts.add('$chancesLeft ${chancesLeft == 1 ? 'chance' : 'chances'}');
    }
    final parts = <String>[];
    switch (habit.kind) {
      case 1:
        parts.add('Evitar');
        break;
      case 2:
        final unit = habit.unitLabel.isEmpty ? '' : ' ${habit.unitLabel}';
        parts.add('Meta ${habit.perDayTarget.toStringAsFixed(0)}$unit');
        break;
      default:
        parts.add('Positivo');
    }
    switch (habit.interval) {
      case 1:
        parts.add('${habit.targetFrequency}x semana');
        break;
      case 2:
        parts.add('${habit.targetFrequency}x mes');
        break;
      case 3:
        parts.add('Días ${habit.scheduleWeekdays.join(",")}');
        break;
      case 4:
        parts.add('Cada ${habit.scheduleEvery}');
        break;
      default:
        parts.add('Diario');
    }
    if (habit.hasReminder) {
      final h = habit.reminderHour.toString().padLeft(2, '0');
      final m = habit.reminderMinute.toString().padLeft(2, '0');
      parts.add('$h:$m');
    }
    return parts.join(' · ');
  }

  IconData _iconFor(String name) {
    switch (name) {
      case 'water':
        return LucideIcons.droplet;
      case 'book':
        return LucideIcons.bookOpen;
      case 'run':
        return LucideIcons.footprints;
      case 'sleep':
        return LucideIcons.moon;
      case 'food':
        return LucideIcons.utensils;
      case 'heart':
        return LucideIcons.heart;
      case 'star':
        return LucideIcons.star;
      case 'sun':
        return LucideIcons.sun;
      case 'music':
        return LucideIcons.music;
      case 'code':
        return LucideIcons.code;
      default:
        return LucideIcons.target;
    }
  }
}

class _TodayButton extends StatefulWidget {
  const _TodayButton({
    required this.color,
    required this.done,
    required this.onTap,
  });

  final Color color;
  final bool done;
  final VoidCallback onTap;

  @override
  State<_TodayButton> createState() => _TodayButtonState();
}

class _TodayButtonState extends State<_TodayButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );

  @override
  void didUpdateWidget(_TodayButton old) {
    super.didUpdateWidget(old);
    if (widget.done && !old.done) {
      _pop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _pop,
        builder: (context, child) {
          final t = _pop.value;
          final scale = 1 + 0.18 * (t < 0.5 ? t * 2 : (1 - t) * 2);
          return Transform.scale(scale: scale, child: child);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: widget.done
                ? widget.color
                : widget.color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
            border: widget.done
                ? null
                : Border.all(
                    color: widget.color.withValues(alpha: 0.5),
                    width: 1.6,
                  ),
          ),
          child: Icon(
            LucideIcons.check,
            size: 22,
            color: widget.done
                ? Colors.white
                : widget.color.withValues(alpha: 0.3),
          ),
        ),
      ),
    );
  }
}
