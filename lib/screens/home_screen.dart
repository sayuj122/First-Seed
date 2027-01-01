import 'package:flutter/material.dart';

import '../constants/plant_ui.dart';
import '../data/favorites_repository.dart';
import '../data/plant_repository.dart';
import '../widgets/category_badge.dart';
import '../widgets/staggered_fade_in.dart';
import 'plant_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.repository, required this.favoritesRepository});

  final PlantRepository repository;
  final FavoritesRepository favoritesRepository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _HeaderBanner(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final category in allCategories)
                    StaggeredFadeIn(
                      index: allCategories.indexOf(category),
                      child: Card(
                        child: ListTile(
                          leading: CategoryBadge(
                            icon: categoryIcons[category]!,
                            colors: categoryGradients[category]!,
                          ),
                          title: Text(categoryDisplayNames[category]!),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PlantListScreen(
                                repository: repository,
                                category: category,
                                favoritesRepository: favoritesRepository,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1B5E20), Color(0xFF0D3B12)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'First Seed',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Grow something new today',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
