import 'package:flutter/material.dart';

import '../constants/plant_ui.dart';
import '../data/favorites_repository.dart';
import '../data/plant_repository.dart';
import '../data/progress_repository.dart';
import '../models/plant.dart';
import '../widgets/category_badge.dart';
import '../widgets/staggered_fade_in.dart';
import 'plant_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({
    super.key,
    required this.repository,
    required this.favoritesRepository,
    required this.progressRepository,
  });

  final PlantRepository repository;
  final FavoritesRepository favoritesRepository;
  final ProgressRepository progressRepository;

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Plant>? _plants;
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final plants = await widget.repository.loadAll();
      if (!mounted) return;
      setState(() {
        _plants = plants;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = true;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Favorites')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error) {
      return Scaffold(
        appBar: AppBar(title: const Text('Favorites')),
        body: const Center(child: Text("Couldn't load plants.")),
      );
    }

    final favoriteIds = widget.favoritesRepository.favoriteIds.toSet();
    final plants = (_plants ?? []).where((plant) => favoriteIds.contains(plant.id)).toList();

    if (plants.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Favorites')),
        body: const Center(child: Text('No favorites yet.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: ListView(
        children: [
          for (final plant in plants)
            StaggeredFadeIn(
              index: plants.indexOf(plant),
              child: ListTile(
                leading: CategoryBadge(
                  icon: plantIconFor(plant.icon),
                  colors: categoryGradients[plant.category] ?? categoryGradients['vegetable']!,
                  size: 48,
                ),
                title: Text(plant.name),
                subtitle: Text(plant.description),
                trailing: IconButton(
                  icon: const Icon(Icons.favorite, color: Colors.red),
                  onPressed: () {
                    widget.favoritesRepository.setFavorite(plant.id, false);
                    setState(() {});
                  },
                ),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PlantDetailScreen(
                        repository: widget.repository,
                        plantId: plant.id,
                        initialPlant: plant,
                        favoritesRepository: widget.favoritesRepository,
                        progressRepository: widget.progressRepository,
                      ),
                    ),
                  );
                  // The plant may have been un-favorited on the detail
                  // screen; rebuild so this list drops it on return.
                  if (mounted) setState(() {});
                },
              ),
            ),
        ],
      ),
    );
  }
}
