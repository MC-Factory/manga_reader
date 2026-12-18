import 'package:flutter/widgets.dart';

import 'app.dart';
import 'web/pwa.dart';
import 'web/storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await Storage.open();
  var prefs = const <String, Object?>{};
  try {
    prefs = await storage.readPrefs();
  } catch (e) {
    debugPrint('Could not read preferences: $e');
  }
  final persistent = await storage.persist();
  runApp(MangaApp(
    installed: Pwa.installed,
    storage: storage,
    prefs: prefs,
    persistent: persistent,
  ));
}
