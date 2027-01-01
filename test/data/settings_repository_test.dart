import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:first_seed/data/settings_repository.dart';
import '../helpers/hive_test_env.dart';

void main() {
  late HiveTestEnv env;
  late SettingsRepository repo;

  setUp(() async {
    env = await HiveTestEnv.create();
    final box = await Hive.openBox('settings');
    repo = SettingsRepository(box: box);
  });

  tearDown(() => env.dispose());

  test('defaults to light mode', () {
    expect(repo.isDarkMode, isFalse);
  });

  test('setDarkMode(true) switches to dark mode', () async {
    await repo.setDarkMode(true);
    expect(repo.isDarkMode, isTrue);
  });

  test('setDarkMode(false) switches back to light mode', () async {
    await repo.setDarkMode(true);
    await repo.setDarkMode(false);
    expect(repo.isDarkMode, isFalse);
  });
}
