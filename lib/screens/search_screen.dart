import 'package:flutter/material.dart';

import '../constants/plant_ui.dart';
import '../data/favorites_repository.dart';
import '../data/plant_repository.dart';
import '../data/progress_repository.dart';
import '../models/plant.dart';
import '../widgets/category_badge.dart';
import 'plant_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.repository,
    required this.favoritesRepository,
    required this.progressRepository,
  });

  final PlantRepository repository;
  final FavoritesRepository favoritesRepository;
  final ProgressRepository progressRepository;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';
  List<Plant> _results = [];

  Future<void> _onQueryChanged(String query) async {
    setState(() => _query = query);
    final results = await widget.repository.search(query);
    if (!mounted || query != _query) return;
    setState(() => _results = results);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search plants',
            border: InputBorder.none,
          ),
          onChanged: _onQueryChanged,
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_query.trim().isEmpty) {
      return const Center(child: Text('Type to search'));
    }

    if (_results.isEmpty) {
      return const Center(child: Text('No plants found.'));
    }

    return ListView(
      children: [
        for (final plant in _results)
          ListTile(
            leading: CategoryBadge(
              icon: plantIconFor(plant.icon),
              colors: categoryGradients[plant.category] ?? categoryGradients['vegetable']!,
              size: 48,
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
              if (mounted) setState(() {});
            },
          ),
      ],
    );
  }
}
