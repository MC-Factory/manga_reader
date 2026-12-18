// WEB · Storage in the browser: IndexedDB through dart:js_interop.
//
// Database `manga_reader`, version 1:
//   prefs    key 'app' → JSON text
//   records  key '<kind>/<id>' → JSON text
//   files    key '<id>' → Blob

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'storage.dart';
import 'storage_memory.dart';

const _name = 'manga_reader';
const _version = 1;
const _stores = ['prefs', 'records', 'files'];

Future<Storage> open() async {
  try {
    final request = _indexedDB.open(_name, _version);
    request.onupgradeneeded = ((JSObject _) {
      final db = request.result as _Database;
      for (final s in _stores) {
        if (!db.objectStoreNames.contains(s)) db.createObjectStore(s);
      }
    }).toJS;
    final db = await _done(request) as _Database;
    return _BrowserStorage(db);
  } catch (e) {
    // ignore: avoid_print
    print('Storage not available, keeping data in memory: $e');
    return MemoryStorage();
  }
}

class _BrowserStorage implements Storage {
  _BrowserStorage(this._db);

  final _Database _db;

  @override
  bool get durable => true;

  @override
  Future<bool> persist() async {
    try {
      final storage = _navigator.storage;
      if (storage == null) return false;
      if ((await storage.persisted().toDart).toDart) return true;
      return (await storage.persist().toDart).toDart;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<Json> readPrefs() async {
    final v = await _read('prefs', 'app'.toJS);
    return v == null ? <String, Object?>{} : jsonDecode((v as JSString).toDart) as Json;
  }

  @override
  Future<void> writePrefs(Json prefs) => _write('prefs', (s) => s.put(jsonEncode(prefs).toJS, 'app'.toJS));

  @override
  Future<void> put(String kind, String id, Json record) =>
      _write('records', (s) => s.put(jsonEncode(record).toJS, '$kind/$id'.toJS));

  @override
  Future<Json?> get(String kind, String id) async {
    final v = await _read('records', '$kind/$id'.toJS);
    return v == null ? null : jsonDecode((v as JSString).toDart) as Json;
  }

  @override
  Future<List<Json>> list(String kind) async {
    // Every key that starts with '<kind>/'.
    final range = _KeyRange.bound('$kind/'.toJS, '$kind/\uffff'.toJS);
    final store = _db.transaction('records'.toJS, 'readonly').objectStore('records');
    final all = await _done(store.getAll(range)) as JSArray<JSString>;
    return [for (final v in all.toDart) jsonDecode(v.toDart) as Json];
  }

  @override
  Future<void> delete(String kind, String id) => _write('records', (s) => s.delete('$kind/$id'.toJS));

  @override
  Future<void> putFile(String id, Uint8List bytes, {String type = 'application/octet-stream'}) {
    final blob = _Blob([bytes.toJS].toJS, _BlobOptions(type: type));
    return _write('files', (s) => s.put(blob, id.toJS));
  }

  @override
  Future<Uint8List?> getFile(String id) async {
    final v = await _read('files', id.toJS);
    if (v == null) return null;
    final buffer = await (v as _Blob).arrayBuffer().toDart;
    return buffer.toDart.asUint8List();
  }

  @override
  Future<void> deleteFile(String id) => _write('files', (s) => s.delete(id.toJS));

  Future<JSAny?> _read(String store, JSAny key) =>
      _done(_db.transaction(store.toJS, 'readonly').objectStore(store).get(key));

  /// Runs one change and waits until it is written to disk.
  Future<void> _write(String store, void Function(_Store s) change) {
    final tx = _db.transaction(store.toJS, 'readwrite');
    final done = Completer<void>();
    tx.oncomplete = ((JSObject _) => done.complete()).toJS;
    tx.onerror = ((JSObject _) => done.completeError(StateError('IndexedDB: ${tx.error?.message}'))).toJS;
    tx.onabort = ((JSObject _) {
      if (!done.isCompleted) done.completeError(StateError('IndexedDB aborted: ${tx.error?.message}'));
    }).toJS;
    change(tx.objectStore(store));
    return done.future;
  }
}

/// Waits for an IndexedDB request.
Future<JSAny?> _done(_Request request) {
  final c = Completer<JSAny?>();
  request.onsuccess = ((JSObject _) => c.complete(request.result)).toJS;
  request.onerror = ((JSObject _) => c.completeError(StateError('IndexedDB: ${request.error?.message}'))).toJS;
  return c.future;
}

// ---- Bindings: only what this file uses. ----

@JS('indexedDB')
external _Factory get _indexedDB;

@JS('navigator')
external _Navigator get _navigator;

extension type _Factory._(JSObject _) implements JSObject {
  external _OpenRequest open(String name, int version);
}

extension type _Request._(JSObject _) implements JSObject {
  external JSAny? get result;
  external _DomError? get error;
  external set onsuccess(JSFunction f);
  external set onerror(JSFunction f);
}

extension type _OpenRequest._(JSObject _) implements _Request {
  external set onupgradeneeded(JSFunction f);
}

extension type _DomError._(JSObject _) implements JSObject {
  external String get message;
}

extension type _Database._(JSObject _) implements JSObject {
  external _StringList get objectStoreNames;
  external JSObject createObjectStore(String name);
  external _Transaction transaction(JSAny stores, String mode);
}

extension type _StringList._(JSObject _) implements JSObject {
  external bool contains(String s);
}

extension type _Transaction._(JSObject _) implements JSObject {
  external _Store objectStore(String name);
  external _DomError? get error;
  external set oncomplete(JSFunction f);
  external set onerror(JSFunction f);
  external set onabort(JSFunction f);
}

extension type _Store._(JSObject _) implements JSObject {
  external _Request put(JSAny value, JSAny key);
  external _Request get(JSAny key);
  external _Request getAll(JSAny query);
  external _Request delete(JSAny key);
}

@JS('IDBKeyRange')
extension type _KeyRange._(JSObject _) implements JSObject {
  external static _KeyRange bound(JSAny lower, JSAny upper);
}

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSAny> parts, _BlobOptions options);
  external JSPromise<JSArrayBuffer> arrayBuffer();
}

extension type _BlobOptions._(JSObject _) implements JSObject {
  external factory _BlobOptions({String type});
}

extension type _Navigator._(JSObject _) implements JSObject {
  external _StorageManager? get storage;
}

extension type _StorageManager._(JSObject _) implements JSObject {
  external JSPromise<JSBoolean> persisted();
  external JSPromise<JSBoolean> persist();
}
