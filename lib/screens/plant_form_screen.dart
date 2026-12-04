import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../core/models/plant.dart';
import '../core/state/media_upload_model.dart';
import '../core/state/plant_data_model.dart';
import '../core/widgets/plant_image.dart';

class PlantFormScreen extends StatefulWidget {
  final String? plantId;
  const PlantFormScreen({super.key, this.plantId});
  @override
  State<PlantFormScreen> createState() => _PlantFormScreenState();
}

class _PlantFormScreenState extends State<PlantFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _species = TextEditingController();
  final _photo = TextEditingController();
  final _notes = TextEditingController();
  final _watering = TextEditingController();
  final _light = TextEditingController();
  final _temperature = TextEditingController();
  final _humidity = TextEditingController();
  DateTime _addedAt = DateTime.now();
  XFile? _pickedImage;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final plant = widget.plantId == null
        ? null
        : context.read<PlantDataModel>().plantById(widget.plantId!);
    if (plant != null) {
      _name.text = plant.name;
      _species.text = plant.species;
      _photo.text = plant.photoUrl;
      _notes.text = plant.notes;
      _watering.text = plant.watering;
      _light.text = plant.light;
      _temperature.text = plant.temperature;
      _humidity.text = plant.humidity;
      _addedAt = plant.addedAt;
    } else {
      _watering.text = 'Раз на тиждень';
      _light.text = 'Розсіяне світло';
      _temperature.text = '18–25 °C';
      _humidity.text = 'Помірна';
    }
    _photo.addListener(_refreshPhoto);
  }

  void _refreshPhoto() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _photo.removeListener(_refreshPhoto);
    for (final controller in [
      _name,
      _species,
      _photo,
      _notes,
      _watering,
      _light,
      _temperature,
      _humidity,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _choosePhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Галерея'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Камера'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      final image = await ImagePicker().pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
      );
      if (image != null && mounted) setState(() => _pickedImage = image);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Помилка вибору фото: $error')));
      }
    }
  }

  Future<void> _chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _addedAt,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected != null && mounted) setState(() => _addedAt = selected);
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final model = context.read<PlantDataModel>();
    final previous = widget.plantId == null
        ? null
        : model.plantById(widget.plantId!);
    final id = previous?.id ?? model.newId();
    setState(() => _saving = true);
    try {
      String photoUrl = _photo.text.trim();
      if (_pickedImage != null) {
        photoUrl = await context.read<MediaUploadModel>().uploadPlantPhoto(
          _pickedImage!,
          id,
        );
      }
      final plant = Plant(
        id: id,
        name: _name.text.trim(),
        species: _species.text.trim(),
        photoUrl: photoUrl,
        notes: _notes.text.trim(),
        addedAt: _addedAt,
        watering: _watering.text.trim(),
        light: _light.text.trim(),
        temperature: _temperature.text.trim(),
        humidity: _humidity.text.trim(),
      );
      if (previous == null) {
        await model.addPlant(plant);
      } else {
        await model.updatePlant(plant);
      }
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Не вдалося зберегти рослину: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.plantId != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Редагувати рослину' : 'Додати рослину'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: _pickedImage == null
                  ? PlantImage(url: _photo.text, size: 120)
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.file(
                        File(_pickedImage!.path),
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Вибрати фото (галерея/камера)'),
              onPressed: _saving ? null : _choosePhoto,
            ),
            const SizedBox(height: 10),
            _field(_name, 'Назва рослини *', required: true),
            _field(_species, 'Вид (латинська назва) *', required: true),
            _field(
              _photo,
              'HTTPS-посилання на фотографію (або виберіть фото)',
              photo: true,
            ),
            _field(_watering, 'Рекомендації щодо поливу *', required: true),
            _field(_light, 'Освітлення *', required: true),
            _field(_temperature, 'Температура *', required: true),
            _field(_humidity, 'Вологість *', required: true),
            _field(_notes, 'Нотатки', maxLines: 3),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Дата додавання'),
              subtitle: Text(
                '${_addedAt.day.toString().padLeft(2, '0')}.${_addedAt.month.toString().padLeft(2, '0')}.${_addedAt.year}',
              ),
              trailing: const Icon(Icons.calendar_month),
              onTap: _saving ? null : _chooseDate,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save),
              label: Text(
                _saving
                    ? 'Збереження...'
                    : editing
                    ? 'Зберегти зміни'
                    : 'Створити рослину',
              ),
            ),
            if (_saving)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    bool photo = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(labelText: label),
        validator: (value) {
          final text = (value ?? '').trim();
          if (required && text.isEmpty) return 'Заповніть поле';
          if (photo && text.isNotEmpty) {
            final uri = Uri.tryParse(text);
            if (uri == null || uri.scheme != 'https' || !uri.hasAuthority) {
              return 'Введіть коректне HTTPS-посилання';
            }
          }
          return null;
        },
      ),
    );
  }
}
