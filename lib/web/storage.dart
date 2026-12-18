// WEB · Storage
// Everything the app keeps on the device: preferences, records (mangas,
// chapters…) as JSON, and files (page images) as bytes. In the browser it
// lives in IndexedDB; outside it (tests on the Dart VM) and when the
// browser refuses storage, it lives in memory and is lost on reload.

import 'dart:typed_data';

import 'storage_memory.dart' if (dart.library.js_interop) 'storage_browser.dart' as impl;

typedef Json = Map<String, Object?>;

abstract class Storage {
  /// Opens the device storage. Never throws: if the browser refuses it
  /// (private browsing, blocked), it returns an in-memory storage.
  static Future<Storage> open() => impl.open();

  /// True when the data survives a reload (IndexedDB opened).
  bool get durable;

  /// Asks the system not to evict the data when space is low.
  /// Returns whether it is granted. Never throws.
  Future<bool> persist();

  Future<Json> readPrefs();
  Future<void> writePrefs(Json prefs);

  /// Records of one kind (`manga`, `chapter`…), stored as JSON by id.
  Future<void> put(String kind, String id, Json record);
  Future<Json?> get(String kind, String id);
  Future<List<Json>> list(String kind);
  Future<void> delete(String kind, String id);

  /// Files (page images) by id.
  Future<void> putFile(String id, Uint8List bytes, {String type = 'application/octet-stream'});
  Future<Uint8List?> getFile(String id);
  Future<void> deleteFile(String id);
}
