abstract class SettingsState {}

class SettingsInit extends SettingsState {}

class SettingsLoading extends SettingsState {}

class SettingsLoaded extends SettingsState {
  final String themeMode;
  final String language;

  SettingsLoaded({required this.themeMode, required this.language});
}