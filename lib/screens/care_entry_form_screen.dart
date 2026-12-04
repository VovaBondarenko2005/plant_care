import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/models/care_entry.dart';
import '../core/state/plant_data_model.dart';

class CareEntryFormScreen extends StatefulWidget {
  final String? entryId;
  final String? initialPlantId;
  const CareEntryFormScreen({super.key, this.entryId, this.initialPlantId});

  @override
  State<CareEntryFormScreen> createState() => _CareEntryFormScreenState();
}

class _CareEntryFormScreenState extends State<CareEntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notes = TextEditingController();
  String? _plantId;
  String _type = PlantDataModel.careTypes.first;
  DateTime _performedAt = DateTime.now();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final model = context.read<PlantDataModel>();
    final previous = widget.entryId == null
        ? null
        : model.entryById(widget.entryId!);
    _plantId =
        previous?.plantId ??
        widget.initialPlantId ??
        (model.plants.isEmpty ? null : model.plants.first.id);
    if (previous != null) {
      _type = previous.type;
      _notes.text = previous.notes;
      _performedAt = previous.performedAt;
    }
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _performedAt,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (selected != null && mounted) setState(() => _performedAt = selected);
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate() || _plantId == null) {
      return;
    }
    final model = context.read<PlantDataModel>();
    final previous = widget.entryId == null
        ? null
        : model.entryById(widget.entryId!);
    final entry = CareEntry(
      id: previous?.id ?? model.newId(),
      plantId: _plantId!,
      type: _type,
      performedAt: _performedAt,
      notes: _notes.text.trim(),
    );
    setState(() => _saving = true);
    try {
      if (previous == null) {
        await model.addEntry(entry);
      } else {
        await model.updateEntry(entry);
      }
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Не вдалося зберегти процедуру: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<PlantDataModel>();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.entryId == null ? 'Додати процедуру' : 'Редагувати процедуру',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _plantId,
              decoration: const InputDecoration(labelText: 'Рослина *'),
              items: model.plants
                  .map(
                    (plant) => DropdownMenuItem(
                      value: plant.id,
                      child: Text(plant.name),
                    ),
                  )
                  .toList(),
              validator: (value) => value == null ? 'Оберіть рослину' : null,
              onChanged: (value) => setState(() => _plantId = value),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Тип процедури'),
              items: PlantDataModel.careTypes
                  .map(
                    (type) => DropdownMenuItem(value: type, child: Text(type)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _type = value);
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Дата виконання'),
              subtitle: Text(
                '${_performedAt.day}.${_performedAt.month}.${_performedAt.year}',
              ),
              trailing: const Icon(Icons.calendar_month),
              onTap: _chooseDate,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notes,
              maxLines: 4,
              maxLength: 1000,
              decoration: const InputDecoration(labelText: 'Примітка'),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: (model.plants.isEmpty || _saving) ? null : _save,
              icon: const Icon(Icons.save),
              label: Text(
                _saving
                    ? 'Збереження...'
                    : widget.entryId == null
                    ? 'Додати запис'
                    : 'Зберегти зміни',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
