import 'package:flutter/foundation.dart';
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
import 'package:manga_reader/blocks/progress_line.dart';
import 'package:manga_reader/blocks/segmented.dart';
import 'package:manga_reader/blocks/swatch_picker.dart';
import 'package:manga_reader/blocks/action_card.dart';
import 'package:manga_reader/blocks/cover_image.dart';
import 'package:manga_reader/blocks/field_row.dart';
import 'package:manga_reader/data/chapter.dart';
import 'package:manga_reader/data/manga.dart';
import 'package:manga_reader/screens/catalog_screen.dart';
import 'package:manga_reader/screens/reader_screen.dart';
import 'package:manga_reader/web/files.dart';
import 'package:manga_reader/web/storage_memory.dart';

import 'zip_test.dart' show buildZip;

const _black = Color(0xFF111113);

const _samples = [
  Manga(id: 'a', title: 'Hoshi no Michi', chapters: 24, current: 12, lists: ['fav', 'read'], created: 4),
  Manga(id: 'b', title: 'Umi to Kaze', chapters: 52, current: 48, lists: ['read'], created: 3),
  Manga(id: 'c', title: 'Kuro Neko', chapters: 9, current: 5, lists: ['fav', 'later'], created: 2),
  Manga(id: 'd', title: 'Tsuki Gari', chapters: 31, current: 1, lists: ['later'], created: 1),
];

/// A 1×1 PNG, as if picked from Photos.
final _png = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0xF8, 0xCF, 0xC0, 0xF0,
  0x1F, 0x00, 0x05, 0x00, 0x01, 0xFF, 0x89, 0x99, 0x3D, 0x1D, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45,
  0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);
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
    await tester.pumpWidget(const MangaApp(mangas: _samples));
    expect(find.text('Hoshi no Michi'), findsOneWidget);
  });

  testWidgets('An empty Library invites to add a manga', (tester) async {
    await tester.pumpWidget(const MangaApp());
    expect(find.text('No mangas yet. Tap + to add one.'), findsOneWidget);
    await tester.tap(_button('Add manga'));
    await tester.pumpAndSettle();
    expect(find.byType(ActionCard), findsNWidgets(2));
  });

  testWidgets('Create a manga: it shows in the Library and is stored', (tester) async {
    _resize(tester, 390, 1000);
    final storage = MemoryStorage();
    await tester.pumpWidget(MangaApp(storage: storage, pickImage: () async => _png));
    await tester.tap(_button('Create'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create manga'));
    await tester.pumpAndSettle();

    // Disabled until there is a name.
    expect(find.text('Write a name to continue.'), findsOneWidget);
    expect(tester.widget<BlockButton>(find.widgetWithText(BlockButton, 'Create manga')).onPressed, isNull);

    await tester.tap(find.text('Upload image'));
    await tester.pumpAndSettle();
    expect(find.text('New cover ready.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Kaze no Uta');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(BlockButton, 'Create manga'));
    await tester.pumpAndSettle();
    // Creating opens the new manga's view.
    expect(find.text('Kaze no Uta'), findsOneWidget);
    expect(find.text('No chapters yet'), findsOneWidget);

    final stored = await storage.list('manga');
    expect(stored, hasLength(1));
    final manga = Manga.fromJson(stored.single)!;
    expect(manga.title, 'Kaze no Uta');
    expect(await storage.getFile(manga.cover!), _png);

    await tester.tap(_button('Library'));
    await tester.pumpAndSettle();
    expect(find.text('Kaze no Uta'), findsOneWidget);
    expect(find.text('No chapters'), findsOneWidget);
    final card = tester.widget<CoverCard>(find.byType(CoverCard));
    expect(card.image, isA<MemoryImage>());

    // A new start with what was stored shows the same manga.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(MangaApp(storage: storage, mangas: [manga]));
    await tester.pumpAndSettle();
    expect(find.text('Kaze no Uta'), findsOneWidget);
    expect(tester.widget<CoverCard>(find.byType(CoverCard)).image, isA<MemoryImage>());
  });

  testWidgets('Edit a manga: name and cover change, the old cover is deleted', (tester) async {
    _resize(tester, 390, 1000);
    final storage = MemoryStorage();
    const old = Manga(id: 'x', title: 'Old name', cover: 'cover-x-1', created: 1);
    await storage.put('manga', 'x', old.toJson());
    await storage.putFile('cover-x-1', _png);
    await tester.pumpWidget(MangaApp(storage: storage, mangas: const [old], pickImage: () async => Uint8List.fromList([..._png])));
    await tester.pumpAndSettle();

    await tester.tap(_button('Create'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit manga'));
    await tester.pumpAndSettle();
    expect(find.text('0 chapters'), findsOneWidget);
    await tester.tap(find.text('Old name'));
    await tester.pumpAndSettle();
    expect(find.text('Current cover. Upload another to change it.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'New name');
    await tester.tap(find.text('Change image'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(BlockButton, 'Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Changes saved'), findsOneWidget);

    final saved = Manga.fromJson((await storage.get('manga', 'x'))!)!;
    expect(saved.title, 'New name');
    expect(saved.cover, isNot('cover-x-1'));
    expect(await storage.getFile('cover-x-1'), isNull);
    expect(await storage.getFile(saved.cover!), isNotNull);

    // Removing the cover deletes its file too.
    await tester.tap(find.text('Edit manga'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New name'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('No cover'), findsOneWidget);
    await tester.tap(find.widgetWithText(BlockButton, 'Save changes'));
    await tester.pumpAndSettle();
    expect(Manga.fromJson((await storage.get('manga', 'x'))!)!.cover, isNull);
    expect(await storage.getFile(saved.cover!), isNull);
  });

  testWidgets('A Library card opens the manga view; back returns', (tester) async {
    _resize(tester, 390, 1000);
    await tester.pumpWidget(const MangaApp(mangas: [Manga(id: 'm', title: 'Solo', created: 1)]));
    await tester.tap(find.text('Solo'));
    await tester.pumpAndSettle();
    expect(find.text('No chapters yet'), findsOneWidget);
    expect(find.text('No chapters yet. Tap «Create chapter» to add the first one.'), findsOneWidget);
    expect(find.textContaining('Continue'), findsNothing);
    expect(tester.widget<FloatingTabBar>(find.byType(FloatingTabBar)).index, 0);
    await tester.tap(_button('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(CoverCard), findsOneWidget);
  });

  testWidgets('The chapter list shows read, current and newest first', (tester) async {
    _resize(tester, 390, 1200);
    await tester.pumpWidget(const MangaApp(
      mangas: [Manga(id: 'm', title: 'Solo', current: 2, created: 1)],
      chapters: [
        Chapter(id: 'c1', mangaId: 'm', number: 1, pages: ['p1', 'p2']),
        Chapter(id: 'c3', mangaId: 'm', number: 3, title: 'Storm', pages: ['p']),
        Chapter(id: 'c2', mangaId: 'm', number: 2, pages: ['p1', 'p2', 'p3']),
        Chapter(id: 'x', mangaId: 'other', number: 9),
      ],
    ));
    expect(find.text('Ch. 2'), findsOneWidget); // Library card
    await tester.tap(find.text('Solo'));
    await tester.pumpAndSettle();
    expect(find.text('3 chapters · reading Ch. 2'), findsOneWidget);
    expect(find.text('Continue Ch. 2'), findsOneWidget);
    final ys = [for (final t in ['Chapter 3 · Storm', 'Chapter 2', 'Chapter 1']) tester.getTopLeft(find.text(t)).dy];
    expect(ys, orderedEquals([...ys]..sort()));
    expect(find.text('Reading'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(find.text('3 pages'), findsOneWidget);
    expect(find.text('1 page'), findsOneWidget);
    expect(_button('Edit chapter 1'), findsOneWidget);
    await tester.tap(find.text('Continue Ch. 2'));
    await tester.pumpAndSettle();
    expect(find.text('Page 1 of 3'), findsOneWidget);
    expect(find.text('Chapter 2'), findsOneWidget);
  });

  testWidgets('Edit manga from its view saves and returns to it', (tester) async {
    _resize(tester, 390, 1000);
    final storage = MemoryStorage();
    await tester.pumpWidget(MangaApp(storage: storage, mangas: const [Manga(id: 'm', title: 'Solo', created: 1)]));
    await tester.tap(find.text('Solo'));
    await tester.pumpAndSettle();
    await tester.tap(_button('Edit manga'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Duo');
    await tester.tap(find.widgetWithText(BlockButton, 'Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Changes saved'), findsOneWidget);
    expect(find.text('Duo'), findsOneWidget);
    expect(find.text('No chapters yet'), findsOneWidget);
    expect(Manga.fromJson((await storage.get('manga', 'm'))!)!.title, 'Duo');
  });

  testWidgets('From Edit manga, "See chapters" opens the view; back returns to the list', (tester) async {
    _resize(tester, 390, 1000);
    await tester.pumpWidget(const MangaApp(mangas: [Manga(id: 'm', title: 'Solo', created: 1)]));
    await tester.tap(_button('Create'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit manga'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Solo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('See chapters and add one'));
    await tester.pumpAndSettle();
    expect(find.text('No chapters yet'), findsOneWidget);
    expect(tester.widget<FloatingTabBar>(find.byType(FloatingTabBar)).index, 2);
    await tester.tap(_button('Back'));
    await tester.pumpAndSettle();
    expect(find.text('0 chapters'), findsOneWidget);
  });

  group('New chapter', () {
    /// Three different "images": the same PNG with one extra byte.
    List<PickedFile> images() => [
          for (final (i, name) in [(1, 'b.png'), (0, 'a.png'), (2, 'c.png')])
            PickedFile(name, 'image/png', Uint8List.fromList([..._png, i])),
        ];

    Future<MemoryStorage> open(WidgetTester tester, {List<Chapter> chapters = const [], FilePicker? picker}) async {
      _resize(tester, 390, 1500);
      final storage = MemoryStorage();
      for (final c in chapters) {
        await storage.put('chapter', c.id, c.toJson());
        for (final f in c.pages) {
          await storage.putFile(f, _png);
        }
      }
      await tester.pumpWidget(MangaApp(
        storage: storage,
        mangas: const [Manga(id: 'm', title: 'Solo', created: 1)],
        chapters: chapters,
        filePicker: picker ?? ({String accept = '', bool multiple = false}) async => images(),
      ));
      await tester.tap(find.text('Solo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create chapter'));
      await tester.pumpAndSettle();
      return storage;
    }

    testWidgets('From images: order, reverse, save', (tester) async {
      final storage = await open(tester);
      expect(find.text('New chapter'), findsOneWidget);
      await tester.tap(find.text('Images'));
      await tester.pumpAndSettle();
      expect(find.text('3 images'), findsOneWidget);
      expect(find.text('Pages · 3'), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField).first).controller!.text, '1');

      // a, b, c → move a to the end → b, c, a → reverse → a, c, b
      await tester.tap(_button('Page 1, First'));
      await tester.pumpAndSettle();
      expect(find.text('Page 1'), findsOneWidget);
      await tester.tap(_button('Move to end'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reverse'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(BlockButton, 'Save chapter'));
      await tester.pumpAndSettle();

      expect(find.text('Chapter 1 saved'), findsOneWidget);
      expect(find.text('Chapter 1'), findsOneWidget);
      expect(find.text('3 pages'), findsOneWidget);
      final stored = Chapter.fromJson((await storage.list('chapter')).single)!;
      expect([for (final f in stored.pages) (await storage.getFile(f))!.last], [0, 2, 1]);
    });

    testWidgets('A clash is announced and saving replaces the old chapter', (tester) async {
      final storage = await open(tester, chapters: const [Chapter(id: 'old', mangaId: 'm', number: 1, pages: ['old-p'])]);
      await tester.tap(find.text('Images'));
      await tester.pumpAndSettle();
      final number = find.byType(TextField).first;
      expect(tester.widget<TextField>(number).controller!.text, '2');
      await tester.enterText(number, '1');
      await tester.pumpAndSettle();
      expect(find.text('Chapter 1 already exists; saving replaces it.'), findsOneWidget);
      await tester.tap(find.widgetWithText(BlockButton, 'Save chapter'));
      await tester.pumpAndSettle();
      expect(await storage.getFile('old-p'), isNull);
      expect(await storage.get('chapter', 'old'), isNull);
      expect(await storage.list('chapter'), hasLength(1));
      expect(find.text('Chapter 1'), findsOneWidget);
    });

    testWidgets('Save is disabled without pages or number', (tester) async {
      await open(tester, picker: ({String accept = '', bool multiple = false}) async => images().take(1).toList());
      await tester.tap(find.text('Images'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '');
      await tester.pumpAndSettle();
      expect(find.text('Write a chapter number.'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, '4');
      await tester.tap(_button('Page 1, First'));
      await tester.pumpAndSettle();
      await tester.tap(_button('Remove page'));
      await tester.pumpAndSettle();
      expect(find.text('Add at least one page.'), findsOneWidget);
      expect(tester.widget<BlockButton>(find.widgetWithText(BlockButton, 'Save chapter')).onPressed, isNull);
    });

    testWidgets('A page can become the manga cover', (tester) async {
      final storage = await open(tester);
      await tester.tap(find.text('Images'));
      await tester.pumpAndSettle();
      await tester.tap(_button('Page 3, Last'));
      await tester.pumpAndSettle();
      await tester.tap(_button('Use as manga cover'));
      await tester.pumpAndSettle();
      expect(find.text('Page 3 is now the manga cover.'), findsOneWidget);
      final manga = Manga.fromJson((await storage.get('manga', 'm'))!)!;
      expect((await storage.getFile(manga.cover!))!.last, 2);
    });

    testWidgets('From a CBZ file', (tester) async {
      final cbz = buildZip([('p2.png', [..._png, 7], false), ('p10.png', [..._png, 8], true)]);
      final storage = await open(tester, picker: ({String accept = '', bool multiple = false}) async => [PickedFile('Vol 1.cbz', '', cbz)]);
      await tester.tap(find.text('CBZ or ZIP file'));
      await tester.pumpAndSettle();
      expect(find.text('Vol 1.cbz'), findsOneWidget);
      expect(find.text('2 pages'), findsOneWidget);
      await tester.tap(find.widgetWithText(BlockButton, 'Save chapter'));
      await tester.pumpAndSettle();
      final stored = Chapter.fromJson((await storage.list('chapter')).single)!;
      expect([for (final f in stored.pages) (await storage.getFile(f))!.last], [7, 8]);
    });

    testWidgets('A file that is not a ZIP shows a notice', (tester) async {
      await open(tester, picker: ({String accept = '', bool multiple = false}) async => [PickedFile('x.pdf', '', Uint8List(50))]);
      await tester.tap(find.text('CBZ or ZIP file'));
      await tester.pumpAndSettle();
      expect(find.text('That file could not be read. Choose images or a CBZ/ZIP file.'), findsOneWidget);
    });
  });

  group('Reader', () {
    const solo = Manga(id: 'm', title: 'Solo', created: 1);
    const chapters = [
      Chapter(id: 'c1', mangaId: 'm', number: 1, pages: ['c1-0', 'c1-1', 'c1-2']),
      Chapter(id: 'c2', mangaId: 'm', number: 2, pages: ['c2-0', 'c2-1']),
    ];

    /// Opens the reader on [chapter]. Without [files] the pages cannot be
    /// read and keep a screen-high placeholder.
    Future<MemoryStorage> open(WidgetTester tester, {Map<String, Object?> prefs = const {}, bool files = true, String chapter = 'Chapter 1'}) async {
      _resize(tester, 390, 800);
      final storage = MemoryStorage();
      await storage.put('manga', 'm', solo.toJson());
      if (files) {
        for (final c in chapters) {
          for (final f in c.pages) {
            await storage.putFile(f, _png);
          }
        }
      }
      await tester.pumpWidget(MangaApp(storage: storage, prefs: prefs, mangas: const [solo], chapters: chapters));
      await tester.tap(find.text('Solo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(chapter));
      await tester.pumpAndSettle();
      return storage;
    }

    bool controlsVisible(WidgetTester tester) => tester.widgetList<Hideable>(find.byType(Hideable)).every((h) => h.visible);

    testWidgets('Opens full screen; a tap shows or hides the controls', (tester) async {
      await open(tester);
      expect(find.byType(FloatingTabBar), findsNothing);
      expect(find.text('Page 1 of 3'), findsOneWidget);
      expect(find.text('Chapter 1'), findsOneWidget);
      expect(controlsVisible(tester), isTrue);
      await tester.tapAt(const Offset(195, 400));
      await tester.pumpAndSettle();
      expect(tester.widgetList<Hideable>(find.byType(Hideable)).any((h) => h.visible), isFalse);
      await tester.tapAt(const Offset(195, 400));
      await tester.pumpAndSettle();
      expect(controlsVisible(tester), isTrue);
      await tester.tap(_button('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(FloatingTabBar), findsOneWidget);
      expect(find.text('Continue Ch. 1'), findsOneWidget);
    });

    testWidgets('Manga goes right to left; Western left to right; the mode is kept', (tester) async {
      final storage = await open(tester);
      expect(tester.getCenter(_button('Next page')).dx, lessThan(tester.getCenter(_button('Previous page')).dx));
      expect(tester.widget<ProgressLine>(find.byType(ProgressLine)).reverse, isTrue);
      await tester.tap(_button('Next page'));
      await tester.pumpAndSettle();
      expect(find.text('Page 2 of 3'), findsOneWidget);
      // Swiping right also moves forward in Manga mode.
      await tester.drag(find.byType(PageView), const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(find.text('Page 3 of 3'), findsOneWidget);
      final barHeight = tester.getSize(find.byType(Segmented<ReaderMode>)).height;

      await tester.tap(find.text('Western'));
      await tester.pumpAndSettle();
      expect(find.text('Page 3 of 3'), findsOneWidget);
      expect(tester.getCenter(_button('Next page')).dx, greaterThan(tester.getCenter(_button('Previous page')).dx));
      expect(tester.widget<ProgressLine>(find.byType(ProgressLine)).reverse, isFalse);
      await tester.drag(find.byType(PageView), const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(find.text('Page 2 of 3'), findsOneWidget);
      expect(tester.getSize(find.byType(Segmented<ReaderMode>)).height, barHeight);
      expect((await storage.readPrefs())['reader'], 'western');
    });

    testWidgets('Past the last page opens the next chapter; the last one says so', (tester) async {
      await open(tester);
      for (var i = 0; i < 3; i++) {
        await tester.tap(_button('Next page'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Chapter 2'), findsNWidgets(2)); // top bar and announcement
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Page 1 of 2'), findsOneWidget);

      await tester.tap(_button('Previous page'));
      await tester.pumpAndSettle();
      expect(find.text('Page 3 of 3'), findsNothing); // announcement first
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Page 3 of 3'), findsOneWidget);

      await tester.tap(_button('Next page'));
      await tester.pumpAndSettle();
      await tester.tap(_button('Next page'));
      await tester.pumpAndSettle();
      await tester.tap(_button('Next page'));
      await tester.pumpAndSettle();
      expect(find.text('Last chapter'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Page 2 of 2'), findsOneWidget);
    });

    testWidgets('Progress is saved and Continue reopens that page', (tester) async {
      final storage = await open(tester);
      for (var i = 0; i < 4; i++) {
        await tester.tap(_button('Next page'));
        await tester.pumpAndSettle();
      }
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Page 2 of 2'), findsOneWidget);
      await tester.tap(_button('Back'));
      await tester.pumpAndSettle();

      expect(find.text('Continue Ch. 2'), findsOneWidget);
      expect(find.text('Reading'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      final saved = Manga.fromJson((await storage.get('manga', 'm'))!)!;
      expect([saved.current, saved.page], [2, 1]);

      await tester.tap(find.text('Continue Ch. 2'));
      await tester.pumpAndSettle();
      expect(find.text('Page 2 of 2'), findsOneWidget);
    });

    testWidgets('Scroll: pages one below another, no arrows, pull at the end for the next chapter', (tester) async {
      await open(tester, prefs: const {'reader': 'scroll'}, files: false);
      expect(find.byType(CustomScrollView), findsOneWidget);
      expect(_button('Next page'), findsNothing);
      expect(find.text('Page 1 of 3'), findsOneWidget);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(find.text('Page 3 of 3'), findsOneWidget);
      expect(find.text('Chapter 1'), findsOneWidget); // reaching the end does not change chapter

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.text('Chapter 2'), findsNWidgets(2));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Page 1 of 2'), findsOneWidget);
    });

    testWidgets('Manga records keep the page; old ones without it still load', (tester) async {
      final back = Manga.fromJson(const Manga(id: 'a', title: 'A', current: 3, page: 7).toJson())!;
      expect([back.current, back.page], [3, 7]);
      expect(Manga.fromJson({'id': 'a', 'title': 'A', 'current': 2})!.page, 0);
    });
  });

  testWidgets('Chapter records round trip; broken ones are skipped', (tester) async {
    const c = Chapter(id: 'c', mangaId: 'm', number: 4, title: 'T', pages: ['a', 'b'], created: 7);
    final back = Chapter.fromJson(c.toJson())!;
    expect([back.id, back.mangaId, back.number, back.title, back.pages, back.created], ['c', 'm', 4, 'T', ['a', 'b'], 7]);
    expect(Chapter.fromJson({'id': 'c', 'mangaId': 'm', 'number': '4'}), isNull);
  });

  testWidgets('Broken manga records are skipped', (tester) async {
    expect(Manga.fromJson({'title': 'No id'}), isNull);
    expect(Manga.fromJson({'id': 'a', 'title': 'Ok', 'lists': [1, 'fav'], 'chapters': 'x'})!.lists, ['fav']);
  });

  testWidgets('New blocks work on their own, without a Style above', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(MaterialApp(
      home: Material(
        child: Column(children: [
          const ActionCard(icon: Icons.add, title: 'Title', subtitle: 'Subtitle'),
          FieldRow(label: 'Name', controller: controller),
          const CoverImage(label: 'No cover'),
        ]),
      ),
    ));
    expect(find.text('Subtitle'), findsOneWidget);
    expect(find.text('No cover'), findsOneWidget);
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
    expect(await storage.readPrefs(), {'theme': 'dark', 'accent': 'orange', 'reader': 'manga'});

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
    expect(prefs, {'theme': 'light', 'accent': 'custom', 'color': '#008080', 'reader': 'manga'});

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
    await tester.pumpWidget(const MangaApp(mangas: _samples));
    expect(find.byType(RawScrollbar), findsNothing);
    expect(find.byType(Scrollbar), findsNothing);
    final before = tester.getTopLeft(find.byType(CoverCard).first).dy;
    await tester.drag(find.byType(CoverCard).first, const Offset(0, -80), kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(tester.getTopLeft(find.byType(CoverCard).first).dy, lessThan(before));
  }, variant: const TargetPlatformVariant({TargetPlatform.windows}));

  testWidgets('Library cards are not dimmed', (tester) async {
    await tester.pumpWidget(const MangaApp(mangas: _samples));
    final card = find.byType(CoverCard).first;
    // Cards open the manga now, so they are buttons: enabled, never dimmed.
    final fades = find.descendant(of: card, matching: find.byType(AnimatedOpacity));
    expect(fades.evaluate().map((e) => (e.widget as AnimatedOpacity).opacity), everyElement(1.0));
    expect(find.descendant(of: card, matching: find.text('Hoshi no Michi')), findsOneWidget);
  });

  testWidgets('Two columns on phones, more on wide windows', (tester) async {
    Future<int> columns(double width) async {
      _resize(tester, width);
      await tester.pumpWidget(const MangaApp(mangas: _samples));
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
    await tester.pumpWidget(const MangaApp(mangas: _samples));
    expect(tester.getTopRight(_button('Filters')), tester.getTopLeft(_button('Add manga')));
    await tester.tap(_button('Filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.byType(CoverCard), findsNWidgets(2));
  });
}
