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
    this.onLongPressDay,
    this.onAddProgress,
    this.onRelapse,
    this.onToggleStep,
    this.todayLog,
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
  final void Function(DateTime date)? onLongPressDay;
  final VoidCallback? onAddProgress;
  final VoidCallback? onRelapse;
  final void Function(String step)? onToggleStep;
  final HabitLog? todayLog;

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
                    child: Icon(_iconFor(habit.icon), color: color, size: 24),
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
                            if (chancesLeft > 0) ...[
                              Text(
                                '$chancesLeft ${chancesLeft == 1 ? 'chance' : 'chances'}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: scheme.onSurfaceVariant,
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
                  _ActionButton(
                    habit: habit,
                    doneToday: doneToday,
                    todayLog: todayLog,
                    color: color,
                    onToggleToday: onToggleToday,
                    onAddProgress: onAddProgress,
                    onRelapse: onRelapse,
                  ),
                ],
              ),
              if (habit.hasSubsteps) ...[
                const SizedBox(height: 12),
                Column(
                  children: [
                    for (final step in habit.substeps)
                      InkWell(
                        onTap: onToggleStep == null
                            ? null
                            : () => onToggleStep!(step),
                        child: Row(
                          children: [
                            Icon(
                              (todayLog?.steps.contains(step) ?? false)
                                  ? LucideIcons.checkCircle
                                  : LucideIcons.circle,
                              size: 16,
                              color: (todayLog?.steps.contains(step) ?? false)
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
                  onLongPressDay: onLongPressDay,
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
    switch (habit.kind) {
      case 1:
        parts.add('Evitar');
        break;
      case 2:
        final unit = habit.unitLabel.isEmpty ? '' : ' ${habit.unitLabel}';
        final count = todayLog?.count ?? 0;
        parts.add('$count/${habit.perDayTarget.toStringAsFixed(0)}$unit');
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

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.habit,
    required this.doneToday,
    required this.todayLog,
    required this.color,
    required this.onToggleToday,
    this.onAddProgress,
    this.onRelapse,
  });

  final Habit habit;
  final bool doneToday;
  final HabitLog? todayLog;
  final Color color;
  final VoidCallback onToggleToday;
  final VoidCallback? onAddProgress;
  final VoidCallback? onRelapse;

  @override
  Widget build(BuildContext context) {
    if (habit.isNegative) {
      final relapsed = todayLog != null;
      return GestureDetector(
        onTap: onRelapse,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: relapsed ? Colors.red : color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
            border: relapsed ? null : Border.all(color: color, width: 1.6),
          ),
          child: Icon(
            relapsed ? LucideIcons.x : LucideIcons.shield,
            color: relapsed ? Colors.white : color,
            size: 22,
          ),
        ),
      );
    }
    if (habit.isQuantitative) {
      final count = todayLog?.count ?? 0;
      final target = habit.perDayTarget;
      final reached = target <= 0 ? count > 0 : count >= target;
      return GestureDetector(
        onTap: onAddProgress,
        onLongPress: onToggleToday,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: reached ? color : color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
            border: reached ? null : Border.all(color: color, width: 1.6),
          ),
          alignment: Alignment.center,
          child: reached
              ? const Icon(LucideIcons.check, color: Colors.white, size: 22)
              : Text(
                  '+${habit.incrementAmount.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
        ),
      );
    }
    return GestureDetector(
      onTap: onToggleToday,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: doneToday ? color : color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(14),
          border: doneToday ? null : Border.all(color: color, width: 1.6),
        ),
        child: Icon(
          LucideIcons.check,
          size: 22,
          color: doneToday ? Colors.white : color.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}
