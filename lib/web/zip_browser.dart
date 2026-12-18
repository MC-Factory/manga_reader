// WEB · ZIP inflate in the browser: DecompressionStream('deflate-raw').

import 'dart:js_interop';
import 'dart:typed_data';

Future<Uint8List> inflateRaw(Uint8List data) async {
  final stream = _Blob([data.toJS].toJS).stream().pipeThrough(_DecompressionStream('deflate-raw'));
  final buffer = await _Response(stream).arrayBuffer().toDart;
  return buffer.toDart.asUint8List();
}

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSAny> parts);
  external _Stream stream();
}

extension type _Stream._(JSObject _) implements JSObject {
  external _Stream pipeThrough(JSObject transform);
}

@JS('DecompressionStream')
extension type _DecompressionStream._(JSObject _) implements JSObject {
  external factory _DecompressionStream(String format);
}

@JS('Response')
extension type _Response._(JSObject _) implements JSObject {
  external factory _Response(_Stream body);
  external JSPromise<JSArrayBuffer> arrayBuffer();
}
