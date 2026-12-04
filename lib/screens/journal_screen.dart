import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/state/plant_data_model.dart';
import 'care_entry_detail_screen.dart';
import 'care_entry_form_screen.dart';

class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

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
                    'Журнал догляду',
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: model.journalType,
                          items: ['Усі', ...PlantDataModel.careTypes]
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(item),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) model.setJournalType(value);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: 'Нова процедура',
                        icon: const Icon(Icons.add),
                        onPressed: model.plants.isEmpty
                            ? null
                            : () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const CareEntryFormScreen(),
                                ),
                              ),
                      ),
                    ],
                  ),
                  DropdownButton<String>(
                    isExpanded: true,
                    value: model.journalPlantId,
                    items: [
                      const DropdownMenuItem(
                        value: 'all',
                        child: Text('Усі рослини'),
                      ),
                      ...model.plants.map(
                        (plant) => DropdownMenuItem(
                          value: plant.id,
                          child: Text(plant.name),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) model.setJournalPlant(value);
                    },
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
                  : model.filteredEntries.isEmpty
                  ? const Center(
                      child: Text('Записів не знайдено. Додайте процедуру.'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: model.filteredEntries.length,
                      itemBuilder: (context, index) {
                        final entry = model.filteredEntries[index];
                        final plant = model.plantById(entry.plantId);
                        return Card(
                          child: ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.water_drop_outlined),
                            ),
                            title: Text(
                              '${entry.type} — ${plant?.name ?? "Видалена рослина"}',
                            ),
                            subtitle: Text(
                              '${entry.performedAt.day.toString().padLeft(2, '0')}.${entry.performedAt.month.toString().padLeft(2, '0')}.${entry.performedAt.year}',
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    CareEntryDetailScreen(entryId: entry.id),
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
