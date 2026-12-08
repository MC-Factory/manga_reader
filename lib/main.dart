import 'package:flutter/widgets.dart';

import 'app.dart';
import 'native/engine.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Engine.init();
  runApp(MangaApp(engineVersion: Engine.version));
}
