import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/db/settings_repository.dart';

class ProfileNotifier extends StateNotifier<String> {
  ProfileNotifier() : super('') {
    _load();
  }
  final _repo = SettingsRepository();
  Future<void> _load() async {
    state = await _repo.get('profileName') ?? '';
  }
  Future<void> set(String name) async {
    state = name;
    await _repo.set('profileName', name);
  }
}

final profileProvider =
    StateNotifierProvider<ProfileNotifier, String>((ref) => ProfileNotifier());

class BackgroundNotifier extends StateNotifier<int> {
  BackgroundNotifier() : super(0) {
    _load();
  }
  final _repo = SettingsRepository();
  Future<void> _load() async {
    final v = await _repo.get('appBackground');
    state = int.tryParse(v ?? '0') ?? 0;
  }
  Future<void> set(int idx) async {
    state = idx;
    await _repo.set('appBackground', idx.toString());
  }
}

final backgroundProvider =
    StateNotifierProvider<BackgroundNotifier, int>(
        (ref) => BackgroundNotifier());
