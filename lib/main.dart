import 'package:flutter/widgets.dart';

import 'app.dart';
import 'web/pwa.dart';

void main() {
  runApp(MangaApp(installed: Pwa.installed));
}
