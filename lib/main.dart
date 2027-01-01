import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider/path_provider.dart';

import 'data/favorites_repository.dart';
import 'data/plant_repository.dart';
import 'data/progress_repository.dart';
import 'data/settings_repository.dart';
import 'screens/welcome_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dir = await getApplicationDocumentsDirectory();
  Hive.init(dir.path);
  final favoritesBox = await Hive.openBox<bool>('favorites');
  final settingsBox = await Hive.openBox('settings');
  final progressBox = await Hive.openBox<bool>('progress');

  runApp(FirstSeedApp(
    repository: PlantRepository(),
    favoritesRepository: FavoritesRepository(box: favoritesBox),
    settingsRepository: SettingsRepository(box: settingsBox),
    progressRepository: ProgressRepository(box: progressBox),
  ));
}

class FirstSeedApp extends StatefulWidget {
  const FirstSeedApp({
    super.key,
    required this.repository,
    required this.favoritesRepository,
    required this.settingsRepository,
    required this.progressRepository,
  });

  final PlantRepository repository;
  final FavoritesRepository favoritesRepository;
  final SettingsRepository settingsRepository;
  final ProgressRepository progressRepository;

  @override
  State<FirstSeedApp> createState() => _FirstSeedAppState();
}

class _FirstSeedAppState extends State<FirstSeedApp> {
  late ThemeMode _themeMode = widget.settingsRepository.isDarkMode ? ThemeMode.dark : ThemeMode.light;

  void _setDarkMode(bool isDark) {
    widget.settingsRepository.setDarkMode(isDark);
    setState(() => _themeMode = isDark ? ThemeMode.dark : ThemeMode.light);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'First Seed',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.green),
      darkTheme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.green, brightness: Brightness.dark),
      themeMode: _themeMode,
      home: WelcomeScreen(
        repository: widget.repository,
        favoritesRepository: widget.favoritesRepository,
        progressRepository: widget.progressRepository,
        isDarkMode: _themeMode == ThemeMode.dark,
        onDarkModeChanged: _setDarkMode,
      ),
    );
  }
}
