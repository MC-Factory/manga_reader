// NATIVE · Engine
// The only door to Rust. Everything else in lib/native/ is generated.
// Without Rust (web, tests) the app keeps working and `version` is null.

import 'package:flutter/foundation.dart';

import 'api/engine.dart';
import 'frb_generated.dart';

class Engine {
  const Engine._();

  static String? _version;

  /// Version of the Rust engine, or null if it is not available.
  static String? get version => _version;

  /// Loads Rust. Never throws: if it fails, the engine is just not available.
  static Future<void> init() async {
    if (kIsWeb) return;
    try {
      await RustLib.init();
      _version = engineVersion();
    } catch (e) {
      debugPrint('Rust engine not available: $e');
    }
  }
}
