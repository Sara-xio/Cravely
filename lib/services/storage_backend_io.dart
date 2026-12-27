import 'dart:convert';
import 'dart:io';

/// Local file-backed JSON key-value store for IO platforms (Android, iOS, Desktop).
class PlatformStorageBackend {
  PlatformStorageBackend({this.customFilePath}) : _inMemory = false;

  PlatformStorageBackend.inMemory()
      : customFilePath = null,
        _inMemory = true;

  final String? customFilePath;
  final bool _inMemory;
  final Map<String, String> _memory = {};
  Future<void> _writeQueue = Future.value();

  File _resolveFile() {
    if (customFilePath != null && customFilePath!.isNotEmpty) {
      return File(customFilePath!);
    }
    final dirPath = '${Directory.systemTemp.path}${Platform.pathSeparator}cravely_data';
    return File('$dirPath${Platform.pathSeparator}cravely_store.json');
  }

  Future<Map<String, String>> _readAll() async {
    try {
      final file = _resolveFile();
      if (!await file.exists()) return {};
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return {};
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return decoded.map(
        (key, value) => MapEntry(key.toString(), value.toString()),
      );
    } catch (_) {
      // Safely ignore missing or corrupted local storage files.
      return {};
    }
  }

  Future<String?> readRaw(String key) async {
    if (_inMemory) return _memory[key];
    final map = await _readAll();
    return map[key];
  }

  Future<void> writeRaw(String key, String value) {
    if (_inMemory) {
      _memory[key] = value;
      return Future.value();
    }
    _writeQueue = _writeQueue.then((_) async {
      try {
        final file = _resolveFile();
        await file.parent.create(recursive: true);
        final map = await _readAll();
        map[key] = value;
        await file.writeAsString(jsonEncode(map), flush: true);
      } catch (_) {
        // Ignore transient disk write failures to keep UI responsive.
      }
    });
    return _writeQueue;
  }
}
