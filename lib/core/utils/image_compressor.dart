import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

/// Compresses images before uploading to Firebase Storage
/// to stay within the free tier 5GB limit
class ImageCompressor {
  ImageCompressor._();

  /// Compress image bytes for upload
  /// Returns compressed JPEG at 70% quality, max 1024px width
  static Future<Uint8List?> compress(Uint8List imageBytes,
      {int quality = 70, int minWidth = 1024, int minHeight = 1024}) async {
    try {
      if (kIsWeb) {
        // flutter_image_compress has limited web support,
        // return original on web
        return imageBytes;
      }

      final compressed = await FlutterImageCompress.compressWithList(
        imageBytes,
        quality: quality,
        minWidth: minWidth,
        minHeight: minHeight,
        format: CompressFormat.jpeg,
      );

      return compressed;
    } catch (e) {
      debugPrint('Image compression failed: $e');
      return imageBytes; // Return original if compression fails
    }
  }

  /// Compress image for thumbnail (smaller size)
  static Future<Uint8List?> compressThumbnail(Uint8List imageBytes) async {
    return compress(imageBytes, quality: 50, minWidth: 300, minHeight: 300);
  }
}
