enum AppTheme { Light, Dark }

extension AppThemes on AppTheme {
  String get value {
    switch (this) {
      case AppTheme.Light:
        return 'light';
      case AppTheme.Dark:
        return 'dark';
    }
  }
}
