import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/state/plant_data_model.dart';
import 'care_entry_form_screen.dart';

class CareEntryDetailScreen extends StatelessWidget {
  final String entryId;
  const CareEntryDetailScreen({super.key, required this.entryId});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<PlantDataModel>();
    final entry = model.entryById(entryId);
    if (entry == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Процедура')),
        body: const Center(child: Text('Запис видалено')),
      );
    }
    final plant = model.plantById(entry.plantId);
    return Scaffold(
      appBar: AppBar(title: const Text('Деталі процедури')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Рослина'),
                  subtitle: Text(plant?.name ?? 'Видалена рослина'),
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Процедура'),
                  subtitle: Text(entry.type),
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Дата'),
                  subtitle: Text(
                    '${entry.performedAt.day}.${entry.performedAt.month}.${entry.performedAt.year}',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Нотатка'),
                  subtitle: Text(
                    entry.notes.isEmpty ? 'Відсутня' : entry.notes,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            icon: const Icon(Icons.edit),
            label: const Text('Редагувати'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CareEntryFormScreen(entryId: entry.id),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            label: const Text(
              'Видалити запис',
              style: TextStyle(color: Colors.red),
            ),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('Видалити процедуру?'),
                  content: const Text(
                    'Запис буде видалено з Firestore. Цю дію не можна скасувати.',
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
                  await context.read<PlantDataModel>().deleteEntry(entryId);
                  if (context.mounted) Navigator.pop(context);
                } catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Не вдалося видалити запис: $error'),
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
}
