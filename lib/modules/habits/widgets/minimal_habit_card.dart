import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';

class MinimalHabitCard extends StatelessWidget {
  const MinimalHabitCard({
    super.key,
    required this.habit,
    required this.logs,
    required this.doneToday,
    required this.onToggleToday,
    this.onOpen,
  });

  final Habit habit;
  final List<HabitLog> logs;
  final bool doneToday;
  final VoidCallback onToggleToday;
  final VoidCallback? onOpen;

  Color get _color => Color(habit.color);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = _color;
    return InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(_iconFor(habit.icon), color: color, size: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                habit.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '${logs.length}',
              style: TextStyle(
                fontSize: 12,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onToggleToday,
              child: Icon(
                doneToday ? LucideIcons.checkCircle : LucideIcons.circle,
                color: doneToday ? color : scheme.onSurfaceVariant,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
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
