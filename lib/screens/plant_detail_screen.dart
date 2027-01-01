import 'package:flutter/material.dart';

import '../constants/plant_ui.dart';
import '../data/favorites_repository.dart';
import '../data/plant_repository.dart';
import '../models/plant.dart';
import '../widgets/category_badge.dart';

class PlantDetailScreen extends StatefulWidget {
  const PlantDetailScreen({
    super.key,
    required this.repository,
    required this.plantId,
    required this.favoritesRepository,
    this.initialPlant,
  });

  final PlantRepository repository;
  final String plantId;
  final FavoritesRepository favoritesRepository;

  /// When the caller already has the [Plant] in hand (e.g. from the list
  /// screen that navigated here), passing it in lets the badge render on
  /// the very first frame, which is what a Hero flight needs to find its
  /// partner when the route is pushed.
  final Plant? initialPlant;

  @override
  State<PlantDetailScreen> createState() => _PlantDetailScreenState();
}

class _PlantDetailScreenState extends State<PlantDetailScreen> {
  Plant? _plant;
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    final initialPlant = widget.initialPlant;
    if (initialPlant != null) {
      _plant = initialPlant;
      _loading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final plant = await widget.repository.getPlantById(widget.plantId);
      if (!mounted) return;
      setState(() {
        _plant = plant;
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
        appBar: AppBar(title: const Text('Plant')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error) {
      return Scaffold(
        appBar: AppBar(title: const Text('Plant')),
        body: const Center(child: Text("Couldn't load plant.")),
      );
    }

    final plant = _plant;
    if (plant == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Plant')),
        body: const Center(child: Text('Plant not found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(plant.name),
        actions: [
          IconButton(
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
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: CategoryBadge(
                icon: plantIconFor(plant.icon),
                colors: categoryGradients[plant.category] ?? categoryGradients['vegetable']!,
                size: 96,
                heroTag: 'plant-icon-${plant.id}',
              ),
            ),
            const SizedBox(height: 16),
            Text(plant.description, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 16),
            for (var i = 0; i < plant.steps.length; i++)
              ListTile(
                leading: CircleAvatar(child: Text('${i + 1}')),
                title: Text(plant.steps[i]),
              ),
          ],
        ),
      ),
    );
  }
}
