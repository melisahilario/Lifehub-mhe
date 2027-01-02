import 'package:flutter/material.dart';
import '../../../core/theme/streak_theme.dart';

class FloatingNav extends StatelessWidget {
  const FloatingNav({
    super.key,
    required this.index,
    required this.onTap,
  });
  final int index;
  final void Function(int) onTap;

  static const _items = [
    (Icons.home_outlined, 'Hoy'),
    (Icons.checklist_outlined, 'Tareas'),
    (Icons.calendar_month_outlined, 'Plan'),
    (Icons.bar_chart_outlined, 'Progreso'),
    (Icons.settings_outlined, 'Ajustes'),
  ];

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF141414) : Colors.white,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: dark ? kCardBorder : Colors.black12,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < _items.length; i++)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: index == i
                          ? kAccent.withValues(alpha: 0.18)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _items[i].$1,
                          size: 22,
                          color: index == i ? kAccent : kMuted,
                        ),
                        Text(
                          _items[i].$2,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: index == i
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: index == i ? kAccent : kMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
