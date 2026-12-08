// Checks the project's independence rules.
// Usage:  dart run tool/check_rules.dart
//
//  1. A block (lib/blocks) only imports Flutter/Dart and lib/base.
//     Never another block, screens, data or app.
//  2. A screen (lib/screens) does not import another screen or app.dart.
//  3. lib/base imports nothing from the project outside lib/base.
//  4. No external packages: only package:flutter/ and dart:.
//
// Exits with code 1 if it finds a violation.

import 'dart:io';

final _import = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''', multiLine: true);

void main() {
  final errors = <String>[];

  for (final f in _dartFiles('lib')) {
    final path = f.path.replaceAll('\\', '/');
    final src = f.readAsStringSync();
    for (final m in _import.allMatches(src)) {
      final uri = m.group(1)!;
      final where = '$path → $uri';

      if (uri.startsWith('package:') && !uri.startsWith('package:flutter/') && !uri.startsWith('package:manga_reader/')) {
        errors.add('External package not allowed: $where');
      }
      final local = !uri.startsWith('package:') && !uri.startsWith('dart:');

      if (path.contains('/blocks/')) {
        if (uri.startsWith('package:manga_reader/') || (local && !uri.startsWith('../base/'))) {
          errors.add('A block may only import ../base/: $where');
        }
      } else if (path.contains('/screens/')) {
        if (local && (uri.startsWith('../screens/') || !uri.startsWith('../')) ) {
          errors.add('A screen may not import another screen: $where');
        }
        if (uri.endsWith('app.dart')) errors.add('A screen may not import app.dart: $where');
      } else if (path.contains('/base/')) {
        if (local && uri.contains('/')) errors.add('base/ may not import outside base/: $where');
      }
    }
  }

  if (errors.isEmpty) {
    stdout.writeln('✔ Rules OK: independent blocks, no external packages.');
    return;
  }
  stderr.writeln('✘ ${errors.length} violation(s):');
  for (final e in errors) {
    stderr.writeln('  - $e');
  }
  exitCode = 1;
}

Iterable<File> _dartFiles(String dir) =>
    Directory(dir).listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
