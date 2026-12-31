import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/habit.dart';

class ExpressHabitCard extends StatelessWidget {
  const ExpressHabitCard({
    super.key,
    required this.habit,
    required this.doneToday,
    required this.onToggleToday,
    this.onOpen,
  });

  final Habit habit;
  final bool doneToday;
  final VoidCallback onToggleToday;
  final VoidCallback? onOpen;

  Color get _color => Color(habit.color);

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return GestureDetector(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: doneToday ? 0.18 : 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withValues(alpha: doneToday ? 0.6 : 0.3),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                habit.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
            GestureDetector(
              onTap: onToggleToday,
              child: Icon(
                doneToday ? LucideIcons.checkCircle : LucideIcons.circle,
                color: color,
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
