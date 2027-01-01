import 'package:flutter/material.dart';

import '../constants/plant_ui.dart';
import '../data/favorites_repository.dart';
import '../data/plant_repository.dart';
import '../data/progress_repository.dart';
import '../widgets/category_badge.dart';
import '../widgets/staggered_fade_in.dart';
import 'favorites_screen.dart';
import 'plant_list_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    required this.favoritesRepository,
    required this.progressRepository,
    required this.isDarkMode,
    required this.onDarkModeChanged,
  });

  final PlantRepository repository;
  final FavoritesRepository favoritesRepository;
  final ProgressRepository progressRepository;
  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _HeaderBanner(
              isDarkMode: isDarkMode,
              onDarkModeChanged: onDarkModeChanged,
              onSearchTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SearchScreen(
                    repository: repository,
                    favoritesRepository: favoritesRepository,
                    progressRepository: progressRepository,
                  ),
                ),
              ),
            ),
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
                                progressRepository: progressRepository,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  StaggeredFadeIn(
                    index: allCategories.length,
                    child: Card(
                      child: ListTile(
                        leading: const CategoryBadge(
                          icon: Icons.favorite,
                          colors: [Color(0xFFE57373), Color(0xFFB71C1C)],
                        ),
                        title: const Text('Favorites'),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FavoritesScreen(
                              repository: repository,
                              favoritesRepository: favoritesRepository,
                              progressRepository: progressRepository,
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
  const _HeaderBanner({
    required this.isDarkMode,
    required this.onDarkModeChanged,
    required this.onSearchTap,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;
  final VoidCallback onSearchTap;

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
      child: Row(
        children: [
          Expanded(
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
          ),
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: onSearchTap,
          ),
          IconButton(
            icon: Icon(
              isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: Colors.white,
            ),
            onPressed: () => onDarkModeChanged(!isDarkMode),
          ),
        ],
      ),
    );
  }
}
