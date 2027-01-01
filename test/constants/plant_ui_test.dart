import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/constants/plant_ui.dart';

void main() {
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
}
