class LocalStorage {
  LocalStorage._();

  static Map<String, dynamic>? _memoryCache;

  static Future<Map<String, dynamic>?> readState() async => _memoryCache;

  static Future<void> writeState(Map<String, dynamic> data) async {
    _memoryCache = data;
  }
}
