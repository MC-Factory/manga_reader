import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/app.dart';
import 'package:manga_reader/base/style.dart';
import 'package:manga_reader/blocks/block_button.dart';
import 'package:manga_reader/blocks/color_picker.dart';
import 'package:manga_reader/blocks/cover_card.dart';
import 'package:manga_reader/blocks/floating_tab_bar.dart';
import 'package:manga_reader/blocks/hideable.dart';
import 'package:manga_reader/blocks/segmented.dart';
import 'package:manga_reader/blocks/swatch_picker.dart';
import 'package:manga_reader/screens/catalog_screen.dart';
import 'package:manga_reader/web/storage_memory.dart';

const _black = Color(0xFF111113);
const _white = Color(0xFFFFFFFF);

void _resize(WidgetTester tester, double width, [double height = 800]) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.reset);
}

Finder _button(String label) => find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label);

StyleData _style(WidgetTester tester) => Style.of(tester.element(find.byType(FloatingTabBar)));

Future<void> _openSettings(WidgetTester tester, [Widget app = const MangaApp()]) async {
  await tester.pumpWidget(app);
  await tester.tap(_button('Settings'));
  await tester.pumpAndSettle();
}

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
    _resize(tester, 360, 6000);
    await tester.pumpWidget(MaterialApp(home: Style(data: StyleData.dark(), child: const Scaffold(body: CatalogScreen()))));
    expect(find.text('Components'), findsOneWidget);
    for (final name in [
      'BlockButton', 'CircleIconButton', 'Segmented', 'ChipBar', 'SearchField', 'Surface', 'GroupedList', 'CoverCard',
      'ProgressLine', 'SwatchPicker', 'ColorPicker', 'PageThumb', 'Notice', 'EdgeFade', 'Hideable', 'FloatingTabBar',
    ]) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
  });

  test('Text on the accent color', () {
    const light = {'blue': _white, 'pink': _white, 'green': _white, 'orange': _black, 'purple': _white, 'mono': _white};
    const dark = {'blue': _white, 'pink': _white, 'green': _black, 'orange': _black, 'purple': _white, 'mono': _black};
    for (final a in AccentPreset.all) {
      expect(StyleData.light(accent: a.light).onAccent, light[a.id], reason: '${a.id} light');
      expect(StyleData.dark(accent: a.dark).onAccent, dark[a.id], reason: '${a.id} dark');
    }
  });

  test('A free color is only adjusted where it would not be visible', () {
    final white = AccentPreset.custom(_white);
    expect(white.light, isNot(_white));
    expect(white.dark, _white);
    final black = AccentPreset.custom(const Color(0xFF000000));
    expect(black.light, const Color(0xFF000000));
    expect(black.dark, isNot(const Color(0xFF000000)));
    final teal = AccentPreset.custom(const Color(0xFF008080));
    expect([teal.light, teal.dark], everyElement(const Color(0xFF008080)));
  });

  testWidgets('Seven colors in one row on a 360 px screen', (tester) async {
    _resize(tester, 360);
    await _openSettings(tester);
    final tops = [
      for (final label in [for (final a in AccentPreset.all) a.name, 'Custom color']) tester.getTopLeft(_button(label)).dy,
    ];
    expect(tops, hasLength(7));
    expect(tops.toSet(), hasLength(1));
  });

  testWidgets('Monochrome and a free color change the accent', (tester) async {
    _resize(tester, 390);
    await _openSettings(tester);
    await tester.tap(_button('Monochrome'));
    await tester.pumpAndSettle();
    expect(_style(tester).accent, _black);
    expect(find.byType(ColorPicker), findsNothing);

    await tester.tap(_button('Custom color'));
    await tester.pumpAndSettle();
    expect(tester.widget<SwatchPicker>(find.byType(SwatchPicker)).selected, 6);

    final hex = find.descendant(of: find.byType(ColorPicker), matching: find.byType(TextField));
    await tester.enterText(hex, '#008080');
    await tester.pumpAndSettle();
    expect(_style(tester).accent, const Color(0xFF008080));

    // Dragging down the square darkens the color and does not scroll the list.
    final square = tester.getRect(_button('Saturation and brightness'));
    await tester.dragFrom(square.topRight + const Offset(-1, 1), Offset(0, square.height / 2));
    await tester.pumpAndSettle();
    expect(tester.getRect(_button('Saturation and brightness')), square);
    expect(HSVColor.fromColor(_style(tester).accent).value, closeTo(0.5, 0.02));
    expect(tester.widget<TextField>(hex).controller!.text, isNot('#008080'));
  });

  testWidgets('Settings shows the version and whether the app is installed', (tester) async {
    _resize(tester, 360, 1200);
    await _openSettings(tester); // tests run outside a browser
    expect(find.text('0.1.0'), findsOneWidget);
    expect(find.text('In the browser'), findsOneWidget);
    expect(find.text('Engine'), findsNothing);

    await tester.pumpWidget(const MangaApp(installed: true));
    expect(find.text('Installed'), findsOneWidget);
    expect(find.text('In the browser'), findsNothing);
  });

  testWidgets('Theme and accent color are saved and come back', (tester) async {
    _resize(tester, 390, 1200);
    final storage = MemoryStorage();
    await _openSettings(tester, MangaApp(storage: storage));
    await tester.tap(find.text('Dark'));
    await tester.tap(_button('Orange'));
    await tester.pumpAndSettle();
    expect(await storage.readPrefs(), {'theme': 'dark', 'accent': 'orange'});

    // A new start with what was stored.
    await tester.pumpWidget(const SizedBox());
    await _openSettings(tester, MangaApp(storage: storage, prefs: await storage.readPrefs()));
    expect(_style(tester).brightness, Brightness.dark);
    expect(_style(tester).accent, AccentPreset.orange.dark);
  });

  testWidgets('A custom color comes back with the same hex', (tester) async {
    _resize(tester, 390, 1200);
    final storage = MemoryStorage();
    await _openSettings(tester, MangaApp(storage: storage, prefs: const {'theme': 'light'}));
    await tester.tap(_button('Custom color'));
    await tester.pumpAndSettle();
    final hex = find.descendant(of: find.byType(ColorPicker), matching: find.byType(TextField));
    await tester.enterText(hex, '#008080');
    await tester.pumpAndSettle();
    final prefs = await storage.readPrefs();
    expect(prefs, {'theme': 'light', 'accent': 'custom', 'color': '#008080'});

    await tester.pumpWidget(const SizedBox());
    await _openSettings(tester, MangaApp(prefs: prefs));
    expect(_style(tester).accent, const Color(0xFF008080));
    expect(tester.widget<SwatchPicker>(find.byType(SwatchPicker)).selected, 6);
  });

  testWidgets('Broken stored preferences fall back to the defaults', (tester) async {
    await _openSettings(tester, const MangaApp(prefs: {'theme': 'neon', 'accent': 'custom', 'color': 'teal'}));
    expect(_style(tester).accent, AccentPreset.blue.light);
    expect(tester.widget<Segmented<ThemeMode>>(find.byType(Segmented<ThemeMode>)).value, ThemeMode.system);
  });

  testWidgets('Settings says when the system may clear the data', (tester) async {
    _resize(tester, 390, 1200);
    await _openSettings(tester);
    expect(find.text('Only on this device'), findsOneWidget);
    await _openSettings(tester, const MangaApp(persistent: false));
    expect(find.text('May be cleared'), findsOneWidget);
  });

  testWidgets('The theme selector is 44 px high', (tester) async {
    await _openSettings(tester);
    expect(tester.getSize(find.byType(Segmented<ThemeMode>)).height, 44);
  });

  testWidgets('With Reduce Motion nothing animates', (tester) async {
    Widget app({required bool visible, required int index}) => MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Column(children: [
              Hideable(visible: visible, child: const Text('Controls')),
              FloatingTabBar(items: const [TabItem(Icons.add, 'A'), TabItem(Icons.add, 'B')], index: index, onChanged: (_) {}),
              Segmented<int>(options: const [SegmentOption(0, 'X'), SegmentOption(1, 'Y')], value: index, onChanged: (_) {}),
            ]),
          ),
        );
    await tester.pumpWidget(app(visible: true, index: 0));
    await tester.pumpWidget(app(visible: false, index: 1));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    for (final w in tester.widgetList<ImplicitlyAnimatedWidget>(find.byWidgetPredicate((w) => w is ImplicitlyAnimatedWidget))) {
      expect(w.duration, Duration.zero);
    }
  });

  testWidgets('With Increase Contrast the line uses the text color', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(highContrast: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const MangaApp());
    expect(_style(tester).line, _style(tester).fg);
  });

  testWidgets('No scroll bars, and the mouse can drag the list', (tester) async {
    _resize(tester, 360, 500);
    await tester.pumpWidget(const MangaApp());
    expect(find.byType(RawScrollbar), findsNothing);
    expect(find.byType(Scrollbar), findsNothing);
    final before = tester.getTopLeft(find.byType(CoverCard).first).dy;
    await tester.drag(find.byType(CoverCard).first, const Offset(0, -80), kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(tester.getTopLeft(find.byType(CoverCard).first).dy, lessThan(before));
  }, variant: const TargetPlatformVariant({TargetPlatform.windows}));

  testWidgets('Library cards are not dimmed', (tester) async {
    await tester.pumpWidget(const MangaApp());
    final card = find.byType(CoverCard).first;
    expect(find.descendant(of: card, matching: find.byType(AnimatedOpacity)), findsNothing);
    expect(find.descendant(of: card, matching: find.text('Hoshi no Michi')), findsOneWidget);
  });

  testWidgets('Two columns on phones, more on wide windows', (tester) async {
    Future<int> columns(double width) async {
      _resize(tester, width);
      await tester.pumpWidget(const MangaApp());
      await tester.pumpAndSettle();
      final cards = find.byType(CoverCard);
      expect(tester.getSize(cards.first).width, lessThanOrEqualTo(220));
      final top = tester.getTopLeft(cards.first).dy;
      return [for (var i = 0; i < cards.evaluate().length; i++) tester.getTopLeft(cards.at(i)).dy].where((y) => y == top).length;
    }

    expect(await columns(360), 2);
    expect(await columns(440), 2);
    expect(await columns(1280), 4); // all four sample mangas fit in one row
  });

  testWidgets('Filters and Add manga share a pill', (tester) async {
    _resize(tester, 360);
    await tester.pumpWidget(const MangaApp());
    expect(tester.getTopRight(_button('Filters')), tester.getTopLeft(_button('Add manga')));
    await tester.tap(_button('Filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.byType(CoverCard), findsNWidgets(2));
  });
}
