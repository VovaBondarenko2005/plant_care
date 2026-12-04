import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/state/plant_data_model.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/plant_image.dart';
import 'plant_detail_screen.dart';
import 'plant_form_screen.dart';

class PlantsScreen extends StatelessWidget {
  const PlantsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlantDataModel>(
      builder: (context, model, child) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Мої рослини',
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Пошук за назвою або видом',
                    ),
                    onChanged: model.setSearch,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text('Сортування: '),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: model.plantSort,
                          items: const [
                            DropdownMenuItem(
                              value: 'name',
                              child: Text('За назвою'),
                            ),
                            DropdownMenuItem(
                              value: 'recent',
                              child: Text('Нещодавно додані'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) model.setPlantSort(value);
                          },
                        ),
                      ),
                      IconButton.filled(
                        tooltip: 'Додати рослину',
                        icon: const Icon(Icons.add),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PlantFormScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (model.errorMessage != null)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  model.errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            Expanded(
              child: model.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : model.filteredPlants.isEmpty
                  ? const Center(
                      child: Text('Рослин не знайдено. Додайте першу рослину.'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      itemCount: model.filteredPlants.length,
                      itemBuilder: (context, index) {
                        final plant = model.filteredPlants[index];
                        return Card(
                          child: ListTile(
                            leading: PlantImage(url: plant.photoUrl),
                            title: Text(
                              plant.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(plant.species),
                            trailing: const Icon(
                              Icons.chevron_right,
                              color: AppTheme.primary,
                            ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    PlantDetailScreen(plantId: plant.id),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
