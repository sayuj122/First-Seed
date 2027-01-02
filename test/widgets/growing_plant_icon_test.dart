import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/widgets/growing_plant_icon.dart';

void main() {
  testWidgets('renders at the default size', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: GrowingPlantIcon())),
    );
    await tester.pump();

    final size = tester.getSize(find.byType(GrowingPlantIcon));
    expect(size, const Size(72, 72));
  });

  testWidgets('renders at a custom size', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: GrowingPlantIcon(size: 48))),
    );
    await tester.pump();

    final size = tester.getSize(find.byType(GrowingPlantIcon));
    expect(size, const Size(48, 48));
  });

  testWidgets('displays the growing plant animation asset', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: GrowingPlantIcon())),
    );
    await tester.pump();

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, isA<AssetImage>());
    expect(
      (image.image as AssetImage).assetName,
      'assets/animations/growing_plant.gif',
    );
  });
}
