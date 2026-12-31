import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_style.dart';

class StyleNotifier extends StateNotifier<AppStyle> {
  StyleNotifier() : super(AppStyle.classic);

  void set(AppStyle style) => state = style;
}

final styleProvider =
    StateNotifierProvider<StyleNotifier, AppStyle>((ref) => StyleNotifier());
