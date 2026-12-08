import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/app.dart';
import 'package:manga_reader/base/style.dart';
import 'package:manga_reader/blocks/block_button.dart';
import 'package:manga_reader/screens/catalog_screen.dart';

void main() {
  testWidgets('The app starts on the Library', (tester) async {
    await tester.pumpWidget(const MangaApp());
    expect(find.text('Hoshi no Michi'), findsOneWidget);
  });

  testWidgets('A block works on its own, without a Style above', (tester) async {
    var taps = 0;
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: BlockButton(label: 'Hello', onPressed: () => taps++)),
    ));
    await tester.tap(find.text('Hello'));
    expect(taps, 1);
  });

  testWidgets('The catalog shows all the blocks', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Style(data: StyleData.dark(), child: const Scaffold(body: CatalogScreen()))));
    expect(find.text('Components'), findsOneWidget);
  });
}
