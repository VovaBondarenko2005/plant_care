import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/state/plant_data_model.dart';
import '../core/widgets/plant_image.dart';
import 'plant_form_screen.dart';
import 'care_entry_form_screen.dart';

class PlantDetailScreen extends StatelessWidget {
  final String plantId;
  const PlantDetailScreen({super.key, required this.plantId});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<PlantDataModel>();
    final plant = model.plantById(plantId);
    if (plant == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Рослина')),
        body: const Center(child: Text('Рослину видалено')),
      );
    }
    final count = model.entries
        .where((entry) => entry.plantId == plantId)
        .length;
    return Scaffold(
      appBar: AppBar(title: Text(plant.name)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(child: PlantImage(url: plant.photoUrl, size: 180)),
          const SizedBox(height: 16),
          Text(
            plant.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 27),
          ),
          Text(plant.species, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          const Text(
            'Рекомендації з догляду',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          _detail(Icons.water_drop_outlined, 'Полив', plant.watering),
          _detail(Icons.wb_sunny_outlined, 'Освітлення', plant.light),
          _detail(Icons.thermostat_outlined, 'Температура', plant.temperature),
          _detail(Icons.water_outlined, 'Вологість', plant.humidity),
          const SizedBox(height: 12),
          Text('Примітки: ${plant.notes.isEmpty ? "Немає" : plant.notes}'),
          Text('Записів догляду: $count'),
          const SizedBox(height: 20),
          FilledButton.icon(
            icon: const Icon(Icons.edit),
            label: const Text('Редагувати рослину'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PlantFormScreen(plantId: plant.id),
              ),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Додати процедуру'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CareEntryFormScreen(initialPlantId: plant.id),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            label: const Text(
              'Видалити рослину',
              style: TextStyle(color: Colors.red),
            ),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('Видалити рослину?'),
                  content: const Text(
                    'Пов’язані записи журналу також буде видалено.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: const Text('Скасувати'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      child: const Text('Видалити'),
                    ),
                  ],
                ),
              );
              if (confirmed == true && context.mounted) {
                try {
                  await context.read<PlantDataModel>().deletePlant(plantId);
                  if (context.mounted) Navigator.pop(context);
                } catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Не вдалося видалити рослину: $error'),
                      ),
                    );
                  }
                }
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _detail(IconData icon, String title, String value) => Card(
    child: ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(value),
    ),
  );
}
