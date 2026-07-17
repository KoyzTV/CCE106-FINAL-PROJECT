import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

class CloudinaryService {
  final CloudinaryPublic _cloudinary = CloudinaryPublic(
    'r6nuuhzd',
    'MiniMarket',
    cache: false,
  );

  final ImagePicker _picker = ImagePicker();

  /// Picks an image from the gallery or camera and uploads it to Cloudinary.
  ///
  /// Returns the secure URL, or null when the user dismissed the picker or the
  /// upload failed. Bytes are read via [XFile.readAsBytes] rather than a
  /// `dart:io` File so this works identically on web, mobile and desktop —
  /// on web the picked path is a blob URL that File() cannot open.
  Future<String?> pickAndUploadImage({required ImageSource source}) async {
    try {
      final XFile? pickedFile =
          await _picker.pickImage(source: source, imageQuality: 80);
      if (pickedFile == null) return null;

      final bytes = await pickedFile.readAsBytes();

      final response = await _cloudinary.uploadFile(
        CloudinaryFile.fromBytesData(
          bytes,
          identifier: pickedFile.name,
          resourceType: CloudinaryResourceType.Image,
        ),
      );

      return response.secureUrl;
    } catch (e) {
      debugPrint('Cloudinary upload error: $e');
      return null;
    }
  }
}
