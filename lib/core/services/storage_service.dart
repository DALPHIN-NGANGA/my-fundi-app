import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadPortfolioMedia({
    required String userId,
    required File file,
    required bool isVideo,
  }) async {
    try {
      final String id = const Uuid().v4();
      final String extension = isVideo ? 'mp4' : 'jpg';
      final String folder = isVideo ? 'videos' : 'images';
      final ref = _storage.ref().child(
        'portfolios/$userId/$folder/$id.$extension',
      );

      final SettableMetadata metadata = SettableMetadata(
        contentType: isVideo ? 'video/mp4' : 'image/jpeg',
      );

      final UploadTask task = ref.putFile(file, metadata);
      final TaskSnapshot snapshot = await task;

      final String url = await snapshot.ref.getDownloadURL();
      return url;
    } catch (e) {
      throw Exception('Media upload failed: $e');
    }
  }

  Future<void> deleteImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      // Ignore if not found, but log
      print('Error deleting image: $e');
    }
  }
}
