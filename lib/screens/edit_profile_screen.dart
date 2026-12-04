import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/custom_text_field.dart';
import '../core/widgets/primary_button.dart';
import '../core/state/profile_model.dart';
import '../core/state/media_upload_model.dart';
import '../core/widgets/plant_image.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _photoUrl = TextEditingController();

  XFile? _picked;
  bool _saving = false;

  @override
  void initState() {
    super.initState();

    final user = context.read<ProfileModel>().user;

    _name.text = user?.displayName ?? '';
    _photoUrl.text = user?.photoURL ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _photoUrl.dispose();
    super.dispose();
  }

  // Вибір фотографії з галереї або камери
  Future<void> _pickPhoto() async {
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

      if (image != null && mounted) {
        setState(() {
          _picked = image;
        });
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Помилка вибору фото: $error')));
    }
  }

  // Збереження даних профілю
  Future<void> _saveProfile() async {
    if (_saving || !_formKey.currentState!.validate()) {
      return;
    }

    final profile = context.read<ProfileModel>();

    setState(() {
      _saving = true;
    });

    try {
      var url = _photoUrl.text.trim();

      // Якщо вибрано нове фото, завантажуємо його
      // до Supabase Storage через MediaUploadModel.
      if (_picked != null) {
        url = await context.read<MediaUploadModel>().uploadProfilePhoto(
          _picked!,
        );
      }

      // Зберігаємо ім'я та адресу фотографії
      // у Firebase Authentication.
      final success = await profile.save(
        name: _name.text.trim(),
        photoUrl: url,
      );

      if (!mounted) return;

      if (success) {
        final messenger = ScaffoldMessenger.of(context);

        Navigator.pop(context);

        messenger.showSnackBar(
          const SnackBar(content: Text('Профіль оновлено')),
        );
      } else {
        throw StateError(profile.errorMessage ?? 'Не вдалося зберегти профіль');
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Помилка оновлення профілю: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  // Відображення фотографії профілю
  Widget _avatar() {
    // 1. Нове фото, щойно вибране на пристрої
    if (_picked != null) {
      return ClipOval(
        child: Image.file(
          File(_picked!.path),
          width: 96,
          height: 96,
          fit: BoxFit.cover,
        ),
      );
    }

    // 2. Фото, збережене у профілі
    final url = _photoUrl.text.trim();
    final uri = Uri.tryParse(url);

    // 3. Якщо фотографії немає
    if (uri == null || uri.scheme != 'https' || !uri.hasAuthority) {
      return const CircleAvatar(
        radius: 48,
        backgroundColor: AppTheme.lightGreen,
        child: Icon(Icons.person, size: 52, color: AppTheme.primary),
      );
    }

    // 4. Фото із Supabase Storage або звичайного HTTPS
    return ClipOval(child: PlantImage(url: url, size: 96));
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<ProfileModel>().isLoading || _saving;

    return Scaffold(
      appBar: AppBar(title: const Text('Редагування профілю')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: _avatar()),

                const SizedBox(height: 12),

                TextButton.icon(
                  onPressed: loading ? null : _pickPhoto,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Вибрати фото (галерея/камера)'),
                ),

                const SizedBox(height: 20),

                CustomTextField(
                  label: "Ім'я користувача",
                  controller: _name,
                  icon: Icons.person_outline,
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return "Введіть ім'я";
                    }

                    if (value!.trim().length > 100) {
                      return 'Максимум 100 символів';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                CustomTextField(
                  label: 'HTTPS-посилання на фото (або виберіть фото)',
                  controller: _photoUrl,
                  icon: Icons.image_outlined,
                  keyboardType: TextInputType.url,
                  validator: (value) {
                    final url = (value ?? '').trim();

                    if (url.isEmpty) {
                      return null;
                    }

                    final uri = Uri.tryParse(url);

                    if (uri == null ||
                        uri.scheme != 'https' ||
                        !uri.hasAuthority) {
                      return 'Введіть коректне HTTPS-посилання';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 24),

                PrimaryButton(
                  text: loading ? 'Збереження...' : 'Зберегти профіль',
                  onPressed: loading ? null : _saveProfile,
                ),

                if (loading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
