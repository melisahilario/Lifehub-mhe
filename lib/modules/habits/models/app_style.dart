enum AppStyle { classic, minimal, express }

extension AppStyleLabel on AppStyle {
  String get label => switch (this) {
    AppStyle.classic => 'Classic',
    AppStyle.minimal => 'Minimal',
    AppStyle.express => 'Express',
  };
}
