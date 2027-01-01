import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/plant.dart';

class PlantRepository {
  PlantRepository({Future<String> Function()? jsonLoader})
      : _jsonLoader = jsonLoader ?? _defaultLoader;

  final Future<String> Function() _jsonLoader;

  List<Plant>? _cache;

  static Future<String> _defaultLoader() =>
      rootBundle.loadString('assets/data/plants.json');

  Future<List<Plant>> loadAll() async {
    final cached = _cache;
    if (cached != null) return cached;
    final raw = await _jsonLoader();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final plants = (decoded['plants'] as List)
        .map((entry) => Plant.fromJson(entry as Map<String, dynamic>))
        .toList();
    _cache = plants;
    return plants;
  }

  Future<List<String>> getCategories() async {
    final plants = await loadAll();
    final categories = plants.map((plant) => plant.category).toSet().toList();
    categories.sort();
    return categories;
  }

  Future<List<Plant>> getPlantsByCategory(String category) async {
    final plants = await loadAll();
    return plants.where((plant) => plant.category == category).toList();
  }

  Future<Plant?> getPlantById(String id) async {
    final plants = await loadAll();
    for (final plant in plants) {
      if (plant.id == id) return plant;
    }
    return null;
  }
}
