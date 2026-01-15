abstract class SettingsEvent {}

class SettingsLoad extends SettingsEvent {}

class SettingsThemeChanged extends SettingsEvent {
  final String themeMode;

  SettingsThemeChanged({required this.themeMode});
}

class SettingsLanguageChanged extends SettingsEvent {
  final String language;

  SettingsLanguageChanged({required this.language});
}
