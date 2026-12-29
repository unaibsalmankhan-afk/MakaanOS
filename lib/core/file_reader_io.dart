import 'dart:io';

class DrawingFileReader {
  DrawingFileReader._();

  static Future<List<int>?> readBytes(String path) async {
    try {
      final file = File(path);
      if (!await file.exists()) return null;
      return await file.readAsBytes();
    } catch (_) {
      return null;
    }
  }
}
