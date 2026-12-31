import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/db/settings_repository.dart';

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.system) {
    _load();
  }

  final _repo = SettingsRepository();

  Future<void> _load() async {
    final v = await _repo.get('themeMode');
    if (v == null) return;
    final idx = int.tryParse(v);
    if (idx != null && idx >= 0 && idx < ThemeMode.values.length) {
      state = ThemeMode.values[idx];
    }
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    await _repo.set('themeMode', mode.index.toString());
  }
}

final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
        (ref) => ThemeModeNotifier());

class SeedColorNotifier extends StateNotifier<Color> {
  SeedColorNotifier() : super(const Color(0xFF2196F3)) {
    _load();
  }

  final _repo = SettingsRepository();

  Future<void> _load() async {
    final v = await _repo.get('seedColor');
    if (v == null) return;
    final value = int.tryParse(v);
    if (value != null) state = Color(value);
  }

  Future<void> set(Color color) async {
    state = color;
    await _repo.set('seedColor', color.toARGB32().toString());
  }
}

final seedColorProvider =
    StateNotifierProvider<SeedColorNotifier, Color>(
        (ref) => SeedColorNotifier());
