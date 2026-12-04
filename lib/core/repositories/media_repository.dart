
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MediaRepository {
  MediaRepository._();

  static final MediaRepository instance =
  MediaRepository._();

  static const String bucketName = 'plant-images';

  static const String projectUrl =
      'https://rijjobjdqcyoumkfiibz.supabase.co';

  static const String _privateUrlPrefix =
      '$projectUrl/storage/v1/object/authenticated/$bucketName/';

  Future<String> uploadPlantPhoto(
      XFile photo,
      String plantId,
      ) {
    return _upload(photo, 'plants/$plantId');
  }

  Future<String> uploadProfilePhoto(XFile photo) {
    return _upload(photo, 'profile');
  }

  Future<String> _upload(
      XFile photo,
      String folder,
      ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('Користувач не авторизований');
    }

    final extension =
    photo.name.split('.').last.toLowerCase();

    final String mimeType = switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => throw FormatException(
        'Підтримуються лише JPG, PNG та WEBP',
      ),
    };

    final Uint8List bytes = await photo.readAsBytes();

    const int maxBytes = 5 * 1024 * 1024;

    if (bytes.isEmpty) {
      throw StateError('Вибране фото порожнє');
    }

    if (bytes.lengthInBytes > maxBytes) {
      throw StateError('Фото не повинно перевищувати 5 МБ');
    }

    final filename =
        '${DateTime.now().microsecondsSinceEpoch}.$extension';

    final path = '${user.uid}/$folder/$filename';

    await Supabase.instance.client.storage
        .from(bucketName)
        .uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(
        contentType: mimeType,
        upsert: false,
      ),
    );

    // Зберігаємо постійну адресу об'єкта,
    // а не тимчасове підписане посилання.
    return '$_privateUrlPrefix$path';
  }

  bool isPrivatePhoto(String url) {
    return url.startsWith(_privateUrlPrefix);
  }

  Future<String> getDisplayUrl(String url) async {
    if (!isPrivatePhoto(url)) {
      return url;
    }

    final path = url.substring(
      _privateUrlPrefix.length,
    );

    // Тимчасовий URL для перегляду приватного фото.
    return Supabase.instance.client.storage
        .from(bucketName)
        .createSignedUrl(path, 3600);
  }
}
