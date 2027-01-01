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

  test('every category gradient is dark enough for a white icon to stay legible at its center', () {
    // A badge's icon sits at the gradient's midpoint, not its lighter edge.
    // luminance <= 0.3 keeps white-on-background contrast at or above 3:1,
    // the WCAG minimum for graphics/icons.
    for (final category in allCategories) {
      final gradient = categoryGradients[category]!;
      final midpoint = Color.lerp(gradient.first, gradient.last, 0.5)!;
      expect(
        midpoint.computeLuminance(),
        lessThanOrEqualTo(0.3),
        reason: '$category gradient midpoint is too light for a white icon',
      );
    }
  });

  test('every bundled plant has a unique id (no Hero tag can collide)', () async {
    final repo = PlantRepository();
    final plants = await repo.loadAll();
    final ids = plants.map((p) => p.id).toList();
    expect(ids.toSet().length, ids.length);
  });
}
