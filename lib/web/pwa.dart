// WEB · PWA
// The only door to the browser. Only main.dart and app.dart import it,
// and only lib/web/ uses dart:js_interop. Outside a browser (tests on
// the Dart VM) it answers with safe defaults.

import 'pwa_vm.dart' if (dart.library.js_interop) 'pwa_browser.dart' as impl;

class Pwa {
  const Pwa._();

  /// True when the app runs from the Home Screen (standalone), not in a
  /// browser tab.
  static bool get installed => impl.installed();
}
