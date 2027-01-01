import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/data/plant_repository.dart';
import '../fixtures/sample_plants.dart';

void main() {
  test('loadAll parses all plants from the loader', () async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    final plants = await repo.loadAll();
    expect(plants.length, 2);
    expect(plants.map((p) => p.id), containsAll(['tomato', 'mango']));
  });

  test('loadAll caches: the loader is only called once across multiple calls', () async {
    var calls = 0;
    final repo = PlantRepository(jsonLoader: () async {
      calls++;
      return samplePlantsJson;
    });
    await repo.loadAll();
    await repo.loadAll();
    expect(calls, 1);
  });

  test('getPlantsByCategory returns only matching plants', () async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    final vegetables = await repo.getPlantsByCategory('vegetable');
    expect(vegetables.map((p) => p.id), ['tomato']);
  });

  test('getPlantsByCategory returns an empty list for a category with no plants', () async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    final trees = await repo.getPlantsByCategory('tree');
    expect(trees, isEmpty);
  });

  test('getPlantsByCategory returns an empty list for an unknown category', () async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    final result = await repo.getPlantsByCategory('not_a_real_category');
    expect(result, isEmpty);
  });

  test('getPlantById finds the matching plant', () async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    final plant = await repo.getPlantById('mango');
    expect(plant?.name, 'Mango');
  });

  test('getPlantById returns null for an unknown id', () async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    final plant = await repo.getPlantById('does_not_exist');
    expect(plant, isNull);
  });

  test('loadAll propagates a FormatException for malformed JSON', () async {
    final repo = PlantRepository(jsonLoader: () async => 'not valid json');
    expect(repo.loadAll(), throwsFormatException);
  });

  test('search matches plant names case-insensitively', () async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    final results = await repo.search('mango');
    expect(results.map((p) => p.id), ['mango']);
  });

  test('search matches a substring anywhere in the name', () async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    final results = await repo.search('AT');
    expect(results.map((p) => p.id), ['tomato']);
  });

  test('search returns an empty list for an empty query', () async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    final results = await repo.search('');
    expect(results, isEmpty);
  });

  test('search returns an empty list when nothing matches', () async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    final results = await repo.search('xyz');
    expect(results, isEmpty);
  });
}
