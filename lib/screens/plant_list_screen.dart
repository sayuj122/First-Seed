import 'package:flutter/material.dart';

import '../constants/plant_ui.dart';
import '../data/favorites_repository.dart';
import '../data/plant_repository.dart';
import '../data/progress_repository.dart';
import '../models/plant.dart';
import '../widgets/category_badge.dart';
import '../widgets/staggered_fade_in.dart';
import 'plant_detail_screen.dart';

class PlantListScreen extends StatefulWidget {
  const PlantListScreen({
    super.key,
    required this.repository,
    required this.category,
    required this.favoritesRepository,
    required this.progressRepository,
  });

  final PlantRepository repository;
  final String category;
  final FavoritesRepository favoritesRepository;
  final ProgressRepository progressRepository;

  @override
  State<PlantListScreen> createState() => _PlantListScreenState();
}

class _PlantListScreenState extends State<PlantListScreen> {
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
      final plants = await widget.repository.getPlantsByCategory(widget.category);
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
    final title = categoryDisplayNames[widget.category] ?? widget.category;

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const Center(child: Text("Couldn't load plants.")),
      );
    }

    final plants = _plants ?? [];
    if (plants.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const Center(child: Text('No plants yet in this category.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(title)),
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
                  heroTag: 'plant-icon-${plant.id}',
                ),
                title: Text(plant.name),
                subtitle: Text(plant.description),
                trailing: IconButton(
                  icon: Icon(
                    widget.favoritesRepository.isFavorite(plant.id) ? Icons.favorite : Icons.favorite_border,
                    color: widget.favoritesRepository.isFavorite(plant.id) ? Colors.red : null,
                  ),
                  onPressed: () {
                    widget.favoritesRepository.setFavorite(
                      plant.id,
                      !widget.favoritesRepository.isFavorite(plant.id),
                    );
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
                  // The favorite star may have been toggled on the detail
                  // screen; rebuild so this row reflects it on return.
                  if (mounted) setState(() {});
                },
              ),
            ),
        ],
      ),
    );
  }
}
