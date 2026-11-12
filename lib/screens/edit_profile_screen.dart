
import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/custom_text_field.dart';
import '../core/widgets/primary_button.dart';
import '../core/repositories/auth_repository.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _photoUrl = TextEditingController();

  bool _loading = false;

  @override
  void initState() {
    super.initState();

    final user = AuthRepository.instance.currentUser;

    _name.text = user?.displayName ?? '';
    _photoUrl.text = user?.photoURL ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _photoUrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_loading || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _loading = true);

    try {
      await AuthRepository.instance.updateProfile(
        name: _name.text,
        photoUrl: _photoUrl.text,
      );

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Профіль успішно оновлено'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authErrorMessage(error))),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Widget _photoPreview(String value) {
    final url = value.trim();
    final uri = Uri.tryParse(url);

    if (uri == null ||
        uri.scheme != 'https' ||
        !uri.hasAuthority) {
      return const CircleAvatar(
        radius: 48,
        backgroundColor: AppTheme.lightGreen,
        child: Icon(
          Icons.person,
          size: 52,
          color: AppTheme.primary,
        ),
      );
    }

    return ClipOval(
      child: Image.network(
        url,
        width: 96,
        height: 96,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) {
          return const CircleAvatar(
            radius: 48,
            child: Icon(Icons.broken_image_outlined),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Редагування профілю'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _photoUrl,
                  builder: (context, value, child) {
                    return Center(
                      child: _photoPreview(value.text),
                    );
                  },
                ),
                const SizedBox(height: 12),
                const Text(
                  'Фотографія профілю',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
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
                  label: 'HTTPS-посилання на фото',
                  controller: _photoUrl,
                  icon: Icons.image_outlined,
                  keyboardType: TextInputType.url,
                  validator: (value) {
                    final url = (value ?? '').trim();

                    if (url.isEmpty) return null;

                    final uri = Uri.tryParse(url);

                    if (uri == null ||
                        uri.scheme != 'https' ||
                        !uri.hasAuthority) {
                      return 'Введіть коректне HTTPS-посилання';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                const Text(
                  'Вставте пряме HTTPS-посилання на '
                      'доступне зображення. Поле можна залишити '
                      'порожнім для стандартного аватара.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 28),
                PrimaryButton(
                  text: _loading
                      ? 'Збереження...'
                      : 'Зберегти профіль',
                  onPressed: _loading ? null : _saveProfile,
                ),
                if (_loading) ...[
                  const SizedBox(height: 16),
                  const Center(
                    child: CircularProgressIndicator(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
