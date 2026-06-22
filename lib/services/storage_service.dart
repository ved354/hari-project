import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload image bytes to Firebase Storage and return download URL
  /// [path] - Storage path like 'products/{productId}/image_0.jpg'
  /// [data] - Compressed image bytes
  Future<String> uploadImage(String path, Uint8List data) async {
    final ref = _storage.ref().child(path);
    final metadata = SettableMetadata(
      contentType: 'image/jpeg',
      cacheControl: 'public, max-age=31536000', // Cache 1 year
    );

    await ref.putData(data, metadata);
    return await ref.getDownloadURL();
  }

  /// Upload multiple images and return list of download URLs
  Future<List<String>> uploadImages(
      String basePath, List<Uint8List> images) async {
    final urls = <String>[];
    for (int i = 0; i < images.length; i++) {
      final url = await uploadImage('$basePath/image_$i.jpg', images[i]);
      urls.add(url);
    }
    return urls;
  }

  /// Delete an image from Firebase Storage by URL
  Future<void> deleteImageByUrl(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } catch (e) {
      // Image may already be deleted or URL invalid
    }
  }

  /// Delete all images in a directory (e.g., all product images)
  Future<void> deleteDirectory(String path) async {
    try {
      final ref = _storage.ref().child(path);
      final list = await ref.listAll();
      for (var item in list.items) {
        await item.delete();
      }
    } catch (e) {
      // Directory may not exist
    }
  }

  /// Upload category image
  Future<String> uploadCategoryImage(
      String categoryId, Uint8List data) async {
    return await uploadImage('categories/$categoryId.jpg', data);
  }

  /// Upload promotion banner image
  Future<String> uploadPromotionBanner(
      String promoId, Uint8List data) async {
    return await uploadImage('promotions/$promoId.jpg', data);
  }

  /// Upload hero banner image
  Future<String> uploadHeroBanner(Uint8List data) async {
    return await uploadImage('settings/hero_banner.jpg', data);
  }
}
