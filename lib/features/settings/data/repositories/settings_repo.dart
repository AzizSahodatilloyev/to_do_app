import 'package:hive/hive.dart';

class SettingsRepo {
  static const String _boxName = 'settings';
  static const String _theme = 'theme_mode';
  static const String _language = 'language';

  Future<Box> get _box async => await Hive.openBox(_boxName);

  Future<void> saveThemeMode(String mode) async {
    final box = await _box;
    await box.put(_theme, mode);
  }

  Future<String> getThemeMode() async {
    final box = await _box;
    return box.get(_theme, defaultValue: 'light');
  }

  Future<void> saveLanguage(String language) async {
    final box = await _box;
    await box.put(_language, language);
  }

  Future<String> getLanguage() async {
    final box = await _box;
    return box.get(_language, defaultValue: 'uz');
  }
}
