import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/constants/plant_ui.dart';
import 'package:first_seed/data/plant_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('allCategories lists exactly the 3 fixed categories in order', () {
    expect(allCategories, ['vegetable', 'fruit', 'tree']);
  });

  test('every category has a display name and an icon', () {
    for (final category in allCategories) {
      expect(categoryDisplayNames[category], isNotNull);
      expect(categoryIcons[category], isNotNull);
    }
  });

  test('categoryDisplayNames maps to the expected labels', () {
    expect(categoryDisplayNames['vegetable'], 'Vegetables');
    expect(categoryDisplayNames['fruit'], 'Fruits');
    expect(categoryDisplayNames['tree'], 'Trees');
  });

  test('plantIconFor falls back to a default icon for an unknown key', () {
    expect(plantIconFor('not_a_real_icon_key'), isA<IconData>());
  });

  test('every category has a 2-color gradient', () {
    for (final category in allCategories) {
      expect(categoryGradients[category]?.length, 2);
    }
  });

  test('every category gradient is dark enough for a white icon to stay legible', () {
    for (final category in allCategories) {
      final darker = categoryGradients[category]!.last;
      expect(darker.computeLuminance(), lessThan(0.5));
    }
  });

  test('every bundled plant has a unique id (no Hero tag can collide)', () async {
    final repo = PlantRepository();
    final plants = await repo.loadAll();
    final ids = plants.map((p) => p.id).toList();
    expect(ids.toSet().length, ids.length);
  });
}
