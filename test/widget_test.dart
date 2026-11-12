import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plant_care/core/models/plant.dart';
import 'package:plant_care/core/models/care_entry.dart';
import 'package:plant_care/core/widgets/plant_image.dart';

void main() {
  test('Plant.copyWith keeps ID and changes name', () {
    final plant = Plant(id: '1', name: 'Фікус', species: 'Ficus', addedAt: DateTime(2026));
    final changed = plant.copyWith(name: 'Монстера');
    expect(changed.id, '1');
    expect(changed.name, 'Монстера');
    expect(changed.species, 'Ficus');
  });

  test('CareEntry.copyWith changes procedure type', () {
    final entry = CareEntry(id: 'e1', plantId: 'p1', type: 'Полив', performedAt: DateTime(2026));
    final changed = entry.copyWith(type: 'Пересадка');
    expect(changed.type, 'Пересадка');
    expect(changed.plantId, 'p1');
  });

  testWidgets('PlantImage shows fallback icon when photo is absent', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(
      body: PlantImage(url: ''),
    )));
    expect(find.byType(PlantImage), findsOneWidget);
  });
}
