import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_style.dart';
import '../providers/style_provider.dart';

class StyleSelector extends ConsumerWidget {
  const StyleSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(styleProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Wrap(
        spacing: 8,
        children: [
          for (final s in AppStyle.values)
            ChoiceChip(
              label: Text(s.label),
              selected: current == s,
              onSelected: (_) =>
                  ref.read(styleProvider.notifier).set(s),
            ),
        ],
      ),
    );
  }
}
