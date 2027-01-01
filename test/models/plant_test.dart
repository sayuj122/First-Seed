import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/models/plant.dart';

void main() {
  test('Plant.fromJson parses a complete plant entry', () {
    final json = {
      'id': 'tomato',
      'name': 'Tomato',
      'category': 'vegetable',
      'icon': 'eco',
      'description': 'A common garden vegetable.',
      'steps': ['Sow seeds 1cm deep', 'Water daily', 'Harvest in 60-80 days'],
    };
    final plant = Plant.fromJson(json);
    expect(plant.id, 'tomato');
    expect(plant.name, 'Tomato');
    expect(plant.category, 'vegetable');
    expect(plant.icon, 'eco');
    expect(plant.description, 'A common garden vegetable.');
    expect(plant.steps, ['Sow seeds 1cm deep', 'Water daily', 'Harvest in 60-80 days']);
  });

  test('Plant.fromJson throws FormatException naming the first missing required field', () {
    final json = {'id': 'tomato', 'name': 'Tomato'};
    expect(
      () => Plant.fromJson(json),
      throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('category'))),
    );
  });
}
