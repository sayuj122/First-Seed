import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/data/plant_repository.dart';
import 'package:first_seed/main.dart';
import 'fixtures/sample_plants.dart';

void main() {
  testWidgets('full flow: home -> category -> plant -> planting steps', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(FirstSeedApp(repository: repo));
    await tester.pumpAndSettle();
    expect(find.text('Vegetables'), findsOneWidget);

    await tester.tap(find.text('Vegetables'));
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsOneWidget);

    await tester.tap(find.text('Tomato'));
    await tester.pumpAndSettle();
    expect(find.text('Sow seeds 1cm deep'), findsOneWidget);
    expect(find.text('Harvest in 60-80 days'), findsOneWidget);
  });
}
