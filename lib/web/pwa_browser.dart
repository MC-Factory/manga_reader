// WEB · PWA in the browser, through dart:js_interop (part of the SDK).

import 'dart:js_interop';

@JS()
external _Window get window;

extension type _Window._(JSObject _) implements JSObject {
  external _MediaQueryList matchMedia(String query);
  external _Navigator get navigator;
}

extension type _MediaQueryList._(JSObject _) implements JSObject {
  external bool get matches;
}

extension type _Navigator._(JSObject _) implements JSObject {
  /// Safari only: true when opened from the Home Screen.
  external JSBoolean? get standalone;
}

bool installed() {
  try {
    if (window.matchMedia('(display-mode: standalone)').matches) return true;
    return window.navigator.standalone?.toDart ?? false;
  } catch (_) {
    return false;
  }
}
