import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/db/settings_repository.dart';
import '../models/app_style.dart';

class StyleNotifier extends StateNotifier<AppStyle> {
  StyleNotifier() : super(AppStyle.classic) {
    _load();
  }

  final _repo = SettingsRepository();

  Future<void> _load() async {
    final v = await _repo.get('style');
    if (v == null) return;
    final idx = int.tryParse(v);
    if (idx != null && idx >= 0 && idx < AppStyle.values.length) {
      state = AppStyle.values[idx];
    }
  }

  Future<void> set(AppStyle style) async {
    state = style;
    await _repo.set('style', style.index.toString());
  }
}

final styleProvider =
    StateNotifierProvider<StyleNotifier, AppStyle>((ref) => StyleNotifier());
