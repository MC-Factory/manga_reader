// Builds the installable web app into build/web.
// Usage:  dart run tool/build_web.dart [--base-href /manga_reader/]
//
// 1. flutter build web, with CanvasKit served from our own files so the
//    app works offline (no Google CDN).
// 2. Fills web/sw.js with the list of files to precache and a version taken
//    from their contents, so every change publishes a new cache.

import 'dart:convert';
import 'dart:io';

Future<void> main(List<String> args) async {
  final i = args.indexOf('--base-href');
  final baseHref = i >= 0 && i + 1 < args.length ? args[i + 1] : '/';

  final flutter = Platform.isWindows ? 'flutter.bat' : 'flutter';
  final build = await Process.start(
    flutter,
    ['build', 'web', '--release', '--no-web-resources-cdn', '--base-href', baseHref],
    mode: ProcessStartMode.inheritStdio,
    runInShell: Platform.isWindows,
  );
  if (await build.exitCode != 0) {
    stderr.writeln('✘ flutter build web failed');
    exit(1);
  }

  final dir = Directory('build/web');
  const skip = {'sw.js', 'flutter_service_worker.js', '.last_build_id', 'version.json', 'assets/NOTICES'};
  final files = <String>[];
  var hash = 0;
  for (final f in dir.listSync(recursive: true).whereType<File>()) {
    final rel = f.path.substring(dir.path.length + 1).replaceAll('\\', '/');
    if (skip.contains(rel) || rel.endsWith('.map') || rel.endsWith('.symbols')) continue;
    // Precache only the renderer Safari uses (canvaskit/canvaskit.*). The
    // variants for Chrome are still cached the first time they are used.
    if (rel.startsWith('canvaskit/') && !rel.startsWith('canvaskit/canvaskit.')) continue;
    files.add(rel);
  }
  files.sort();
  for (final rel in files) {
    for (final b in utf8.encode(rel)) {
      hash = _mix(hash, b);
    }
    for (final b in File('${dir.path}/$rel').readAsBytesSync()) {
      hash = _mix(hash, b);
    }
  }
  final version = hash.toRadixString(16).padLeft(8, '0');

  final sw = File('${dir.path}/sw.js');
  final list = jsonEncode(['./', ...files.where((f) => f != 'index.html'), 'index.html']);
  sw.writeAsStringSync(sw.readAsStringSync().replaceFirst("'__VERSION__'", "'$version'").replaceFirst('__FILES__', list));

  stdout.writeln('✔ build/web ready · version $version · ${files.length} files cached for offline use');
}

/// FNV-1a, 32 bits.
int _mix(int h, int byte) => ((h == 0 ? 0x811c9dc5 : h) ^ byte) * 0x01000193 & 0xffffffff;
