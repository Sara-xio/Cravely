/// Web/non-IO in-memory storage backend fallback.
class PlatformStorageBackend {
  PlatformStorageBackend({String? customFilePath});
  PlatformStorageBackend.inMemory();

  final Map<String, String> _memory = {};

  Future<String?> readRaw(String key) async => _memory[key];

  Future<void> writeRaw(String key, String value) async {
    _memory[key] = value;
  }
}
