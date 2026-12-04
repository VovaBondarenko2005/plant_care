import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../repositories/media_repository.dart';

/// Separate ChangeNotifier for upload status and errors (Lab 6 requirement 8).
class MediaUploadModel extends ChangeNotifier {
  final MediaRepository _repository = MediaRepository.instance;
  bool isUploading = false;
  String? errorMessage;

  Future<String> uploadPlantPhoto(XFile photo, String plantId) =>
      _upload(() => _repository.uploadPlantPhoto(photo, plantId));

  Future<String> uploadProfilePhoto(XFile photo) =>
      _upload(() => _repository.uploadProfilePhoto(photo));

  Future<String> _upload(Future<String> Function() task) async {
    if (isUploading) throw StateError('Завантаження вже виконується');
    isUploading = true;
    errorMessage = null;
    notifyListeners();
    try {
      return await task();
    } catch (error) {
      errorMessage = error.toString();
      rethrow;
    } finally {
      isUploading = false;
      notifyListeners();
    }
  }
}
