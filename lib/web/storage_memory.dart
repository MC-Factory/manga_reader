// WEB · Storage in memory: for tests, the Dart VM, and as the fallback
// when the browser refuses IndexedDB.

import 'dart:convert';
import 'dart:typed_data';

import 'storage.dart';

Future<Storage> open() async => MemoryStorage();

class MemoryStorage implements Storage {
  String _prefs = '{}';
  final _records = <String, String>{};
  final _files = <String, Uint8List>{};

  @override
  bool get durable => false;

  @override
  Future<bool> persist() async => false;

  @override
  Future<Json> readPrefs() async => jsonDecode(_prefs) as Json;

  @override
  Future<void> writePrefs(Json prefs) async => _prefs = jsonEncode(prefs);

  @override
  Future<void> put(String kind, String id, Json record) async => _records['$kind/$id'] = jsonEncode(record);

  @override
  Future<Json?> get(String kind, String id) async {
    final v = _records['$kind/$id'];
    return v == null ? null : jsonDecode(v) as Json;
  }

  @override
  Future<List<Json>> list(String kind) async => [
        for (final e in _records.entries)
          if (e.key.startsWith('$kind/')) jsonDecode(e.value) as Json,
      ];

  @override
  Future<void> delete(String kind, String id) async => _records.remove('$kind/$id');

  @override
  Future<void> putFile(String id, Uint8List bytes, {String type = 'application/octet-stream'}) async =>
      _files[id] = Uint8List.fromList(bytes);

  @override
  Future<Uint8List?> getFile(String id) async => _files[id];

  @override
  Future<void> deleteFile(String id) async => _files.remove(id);
}
