import 'package:flutter/material.dart';

import '../constants/plant_ui.dart';
import '../data/plant_repository.dart';
import 'plant_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.repository});

  final PlantRepository repository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('First Seed')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final category in allCategories)
            Card(
              child: ListTile(
                leading: Icon(categoryIcons[category]),
                title: Text(categoryDisplayNames[category]!),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PlantListScreen(
                      repository: repository,
                      category: category,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
