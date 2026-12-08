// Verifica las reglas de independencia del proyecto.
// Uso:  dart run tool/check_rules.dart
//
//  1. Un bloque (lib/blocks) solo importa Flutter/Dart y lib/base.
//     Nunca otro bloque, pantallas, datos ni app.
//  2. Una pantalla (lib/screens) no importa otra pantalla ni app.dart.
//  3. lib/base no importa nada del proyecto fuera de lib/base.
//  4. No hay paquetes externos: solo package:flutter/ y dart:.
//
// Sale con código 1 si encuentra una violación.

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
        errors.add('Paquete externo no permitido: $where');
      }
      final local = !uri.startsWith('package:') && !uri.startsWith('dart:');

      if (path.contains('/blocks/')) {
        if (uri.startsWith('package:manga_reader/') || (local && !uri.startsWith('../base/'))) {
          errors.add('Un bloque solo puede importar ../base/: $where');
        }
      } else if (path.contains('/screens/')) {
        if (local && (uri.startsWith('../screens/') || !uri.startsWith('../')) ) {
          errors.add('Una pantalla no puede importar otra pantalla: $where');
        }
        if (uri.endsWith('app.dart')) errors.add('Una pantalla no puede importar app.dart: $where');
      } else if (path.contains('/base/')) {
        if (local && uri.contains('/')) errors.add('base/ no puede importar fuera de base/: $where');
      }
    }
  }

  if (errors.isEmpty) {
    stdout.writeln('✔ Reglas OK: bloques independientes, sin paquetes externos.');
    return;
  }
  stderr.writeln('✘ ${errors.length} violación(es):');
  for (final e in errors) {
    stderr.writeln('  - $e');
  }
  exitCode = 1;
}

Iterable<File> _dartFiles(String dir) =>
    Directory(dir).listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
