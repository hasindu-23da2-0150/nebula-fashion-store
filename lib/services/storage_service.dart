import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:html' as html;

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String?> pickAndUploadProfileImage(String userId) async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile == null) return null;

    final originalName = pickedFile.name;
    final extension = originalName.contains('.')
        ? originalName.substring(originalName.lastIndexOf('.'))
        : '.jpg';
    final fileName =
        'profile_${DateTime.now().millisecondsSinceEpoch}$extension';

    String contentType;
    switch (extension.toLowerCase()) {
      case '.jpg':
      case '.jpeg':
        contentType = 'image/jpeg';
        break;
      case '.png':
        contentType = 'image/png';
        break;
      case '.webp':
        contentType = 'image/webp';
        break;
      default:
        contentType = 'image/jpeg';
    }

    try {
      final ref = _storage.ref().child('profile_images/$userId/$fileName');
      final bytes = await pickedFile.readAsBytes();

      if (kIsWeb) {
        final blob = html.Blob([bytes], contentType);
        await ref.putBlob(blob);
      } else {
        await ref.putData(bytes, SettableMetadata(contentType: contentType));
      }

      final downloadUrl = await ref.getDownloadURL();
      print('✅ Upload success: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      print('❌ Upload error: $e');
      return null;
    }
  }

  // Delete profile image by URL
  Future<void> deleteProfileImageByUrl(String imageUrl) async {
    if (imageUrl.isEmpty) return;
    try {
      final ref = FirebaseStorage.instance.refFromURL(imageUrl);
      await ref.delete();
      print('✅ Old profile image deleted');
    } catch (e) {
      print('❌ Error deleting old image: $e');
    }
  }
}
