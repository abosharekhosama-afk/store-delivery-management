import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

class SmartCompressionCache {
  static final Map<String, Uint8List> _cache = {};

  static bool has(String hash) => _cache.containsKey(hash);

  static Uint8List? get(String hash) => _cache[hash];

  static void set(String hash, Uint8List bytes) {
    _cache[hash] = bytes;
  }

  static void clear() {
    _cache.clear();
  }

  static Future<Uint8List> smartCompressImage(
    Uint8List bytes,
    String hash,
  ) async {
    try {
      // =========================
      // 1. Check Cache
      // =========================
      if (SmartCompressionCache.has(hash)) {
        return SmartCompressionCache.get(hash)!;
      }

      final sizeInKB = bytes.length / 1024;

      // =========================
      // 2. Small Image → No Compression
      // =========================
      if (sizeInKB <= 150) {
        SmartCompressionCache.set(hash, bytes);
        return bytes;
      }

      // =========================
      // 3. First Compression Attempt (High Quality)
      // =========================
      Uint8List result = await _compress(bytes, 85);

      // =========================
      // 4. If still large → iterative compression
      // =========================
      int quality = 85;

      while (result.length / 1024 > 150 && quality > 30) {
        quality -= 10;
        result = await _compress(bytes, quality);
      }

      // =========================
      // 5. Final Safety Clamp
      // =========================
      if (result.length / 1024 > 200) {
        result = await _compress(bytes, 60);
      }

      // =========================
      // 6. Save to Cache
      // =========================
      SmartCompressionCache.set(hash, result);

      return result;
    } catch (e) {
      debugPrint("⚠️ SmartCompress failed: $e");
      return bytes;
    }
  }

  static Future<Uint8List> _compress(Uint8List bytes, int quality) async {
    final compressed = await FlutterImageCompress.compressWithList(
      bytes,
      minWidth: 1024,
      minHeight: 1280,
      quality: quality,
      format: CompressFormat.jpeg,
      autoCorrectionAngle: true,
      keepExif: false,
    );

    return Uint8List.fromList(compressed);
  }
}
