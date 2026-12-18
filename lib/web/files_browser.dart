// WEB · Files in the browser, through dart:js_interop.

import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;
import 'dart:typed_data';

import 'files.dart';

Future<List<PickedFile>> pickFiles({required String accept, required bool multiple}) {
  final done = Completer<List<PickedFile>>();
  final input = _document.createElement('input') as _Input
    ..type = 'file'
    ..accept = accept
    ..multiple = multiple;
  input.style.display = 'none';
  _document.body.appendChild(input);

  void finish(List<PickedFile> files) {
    if (done.isCompleted) return;
    input.remove();
    done.complete(files);
  }

  input.addEventListener(
    'change',
    ((JSObject _) async {
      final list = input.files;
      final files = <PickedFile>[];
      for (var i = 0; i < (list?.length ?? 0); i++) {
        final f = list!.item(i)!;
        final buffer = await f.arrayBuffer().toDart;
        files.add(PickedFile(f.name, f.type, buffer.toDart.asUint8List()));
      }
      finish(files);
    }).toJS,
  );
  input.addEventListener('cancel', ((JSObject _) => finish(const [])).toJS);
  input.click();
  return done.future;
}

Future<Uint8List> shrinkImage(Uint8List bytes, {required int maxSide, required double quality, required bool onlyIfLarger}) async {
  try {
    final bitmap = await _createImageBitmap(_Blob([bytes.toJS].toJS)).toDart;
    final scale = math.min(1.0, maxSide / math.max(bitmap.width, bitmap.height));
    if (onlyIfLarger && scale >= 1) {
      bitmap.close();
      return bytes;
    }
    final w = math.max(1, (bitmap.width * scale).round());
    final h = math.max(1, (bitmap.height * scale).round());
    final canvas = _document.createElement('canvas') as _Canvas
      ..width = w
      ..height = h;
    canvas.getContext('2d').drawImage(bitmap, 0, 0, w, h);
    bitmap.close();
    final blob = Completer<_Blob?>();
    canvas.toBlob(((_Blob? b) => blob.complete(b)).toJS, 'image/jpeg', quality);
    final result = await blob.future;
    if (result == null) return bytes;
    return (await result.arrayBuffer().toDart).toDart.asUint8List();
  } catch (_) {
    return bytes;
  }
}

// ---- Bindings: only what this file uses. ----

@JS('document')
external _Document get _document;

@JS('createImageBitmap')
external JSPromise<_Bitmap> _createImageBitmap(_Blob blob);

extension type _Document._(JSObject _) implements JSObject {
  external JSObject createElement(String tag);
  external _Element get body;
}

extension type _Element._(JSObject _) implements JSObject {
  external _CssStyle get style;
  external void appendChild(JSObject child);
  external void remove();
  external void addEventListener(String type, JSFunction listener);
}

extension type _CssStyle._(JSObject _) implements JSObject {
  external set display(String v);
}

extension type _Input._(JSObject _) implements _Element {
  external set type(String v);
  external set accept(String v);
  external set multiple(bool v);
  external _FileList? get files;
  external void click();
}

extension type _FileList._(JSObject _) implements JSObject {
  external int get length;
  external _File? item(int i);
}

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSAny> parts);
  external JSPromise<JSArrayBuffer> arrayBuffer();
}

extension type _File._(JSObject _) implements _Blob {
  external String get name;
  external String get type;
}

extension type _Bitmap._(JSObject _) implements JSObject {
  external int get width;
  external int get height;
  external void close();
}

extension type _Canvas._(JSObject _) implements _Element {
  external set width(int v);
  external set height(int v);
  external _Context2D getContext(String kind);
  external void toBlob(JSFunction callback, String type, double quality);
}

extension type _Context2D._(JSObject _) implements JSObject {
  external void drawImage(_Bitmap image, int x, int y, int w, int h);
}
