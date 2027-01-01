import 'package:flutter/material.dart';

import 'data/plant_repository.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(FirstSeedApp(repository: PlantRepository()));
}

class FirstSeedApp extends StatelessWidget {
  const FirstSeedApp({super.key, required this.repository});

  final PlantRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'First Seed',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.green),
      home: HomeScreen(repository: repository),
    );
  }
}
