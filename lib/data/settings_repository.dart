import 'package:hive_ce/hive.dart';

class SettingsRepository {
  SettingsRepository({required Box box}) : _box = box;
  final Box _box;

  static const _darkModeKey = 'dark_mode';

  bool get isDarkMode => (_box.get(_darkModeKey, defaultValue: false) as bool?) ?? false;

  Future<void> setDarkMode(bool value) => _box.put(_darkModeKey, value);
}
