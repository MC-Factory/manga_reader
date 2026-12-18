import 'package:flutter/widgets.dart';

import 'app.dart';
import 'data/chapter.dart';
import 'data/manga.dart';
import 'web/pwa.dart';
import 'web/storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await Storage.open();
  var prefs = const <String, Object?>{};
  var mangas = const <Manga>[];
  var chapters = const <Chapter>[];
  try {
    prefs = await storage.readPrefs();
    mangas = [
      for (final json in await storage.list('manga'))
        if (Manga.fromJson(json) case final m?) m,
    ];
    chapters = [
      for (final json in await storage.list('chapter'))
        if (Chapter.fromJson(json) case final c?) c,
    ];
  } catch (e) {
    debugPrint('Could not read stored data: $e');
  }
  final persistent = await storage.persist();
  runApp(MangaApp(
    installed: Pwa.installed,
    storage: storage,
    prefs: prefs,
    mangas: mangas,
    chapters: chapters,
    persistent: persistent,
  ));
}
