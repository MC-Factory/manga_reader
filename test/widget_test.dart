import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/app.dart';
import 'package:manga_reader/base/style.dart';
import 'package:manga_reader/blocks/block_button.dart';
import 'package:manga_reader/screens/catalog_screen.dart';

void main() {
  testWidgets('La app arranca en la Biblioteca', (tester) async {
    await tester.pumpWidget(const MangaApp());
    expect(find.text('Hoshi no Michi'), findsOneWidget);
  });

  testWidgets('Un bloque funciona solo, sin Style arriba', (tester) async {
    var taps = 0;
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: BlockButton(label: 'Hola', onPressed: () => taps++)),
    ));
    await tester.tap(find.text('Hola'));
    expect(taps, 1);
  });

  testWidgets('El catálogo muestra todos los bloques', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Style(data: StyleData.dark(), child: const Scaffold(body: CatalogScreen()))));
    expect(find.text('Componentes'), findsOneWidget);
  });
}
