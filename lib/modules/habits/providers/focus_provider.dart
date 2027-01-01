import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/focus_repository.dart';
import '../models/focus_session.dart';

final focusRepositoryProvider = Provider((ref) => FocusRepository());

final focusSessionsProvider = FutureProvider<List<FocusSession>>((ref) async {
  return ref.read(focusRepositoryProvider).all();
});
