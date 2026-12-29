import 'dart:convert';
import 'dart:io';

class LocalStorage {
  LocalStorage._();

  static File _dataFile() {
    final dir = Directory('${Directory.systemTemp.path}/tameer_pro_storage');
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return File('${dir.path}/app_state_v1.json');
  }

  static Future<Map<String, dynamic>?> readState() async {
    try {
      final file = _dataFile();
      if (!file.existsSync()) return null;
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return null;
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<void> writeState(Map<String, dynamic> data) async {
    try {
      final file = _dataFile();
      await file.writeAsString(jsonEncode(data), flush: true);
    } catch (_) {
      // Fail gracefully on restricted environments without breaking UI.
    }
  }
}
