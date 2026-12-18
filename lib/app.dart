// APP · Root
// Holds the theme and accent color, provides `Style` to the whole tree
// and builds the main navigation. It is the only place that knows all
// the screens; screens do not know each other.

import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'base/style.dart';
import 'blocks/floating_tab_bar.dart';
import 'data/chapter.dart';
import 'data/manga.dart';
import 'data/page_order.dart';
import 'screens/catalog_screen.dart';
import 'screens/chapter_form_screen.dart';
import 'screens/create_screen.dart';
import 'screens/library_screen.dart';
import 'screens/manga_form_screen.dart';
import 'screens/manga_list_screen.dart';
import 'screens/manga_screen.dart';
import 'screens/placeholder_screen.dart';
import 'screens/reader_screen.dart';
import 'screens/settings_screen.dart';
import 'web/files.dart';
import 'web/storage.dart';
import 'web/storage_memory.dart';
import 'web/zip.dart';

/// Appearance preferences that change live.
class AppSettings extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;
  AccentPreset _accent = AccentPreset.blue;
  ReaderMode _reader = ReaderMode.manga;

  ThemeMode get mode => _mode;
  AccentPreset get accent => _accent;

  /// Reading mode, the same for all mangas.
  ReaderMode get reader => _reader;

  set reader(ReaderMode v) {
    if (v == _reader) return;
    _reader = v;
    notifyListeners();
  }

  set mode(ThemeMode v) {
    if (v == _mode) return;
    _mode = v;
    notifyListeners();
  }

  set accent(AccentPreset v) {
    if (v == _accent) return;
    _accent = v;
    notifyListeners();
  }

  /// Preferences as stored on the device.
  Map<String, Object?> toJson() => {
        'theme': _mode.name,
        'accent': _accent.id,
        if (_accent.picked != null) 'color': _hex(_accent.picked!),
        'reader': _reader.name,
      };

  /// Restores stored preferences. Anything unknown or broken keeps the default.
  void load(Map<String, Object?> json) {
    final theme = json['theme'];
    _mode = ThemeMode.values.firstWhere((m) => m.name == theme, orElse: () => ThemeMode.system);
    final reader = json['reader'];
    _reader = ReaderMode.values.firstWhere((m) => m.name == reader, orElse: () => ReaderMode.manga);
    final accent = json['accent'];
    final color = _parseHex(json['color']);
    _accent = accent == 'custom' && color != null
        ? AccentPreset.custom(color)
        : AccentPreset.all.firstWhere((a) => a.id == accent, orElse: () => AccentPreset.blue);
    notifyListeners();
  }

  static String _hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  static Color? _parseHex(Object? v) {
    if (v is! String || !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(v)) return null;
    return Color(0xFF000000 | int.parse(v.substring(1), radix: 16));
  }

  StyleData resolve(Brightness platform, {bool highContrast = false}) {
    final b = switch (_mode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      ThemeMode.system => platform,
    };
    final a = _accent.resolve(b);
    return b == Brightness.dark ? StyleData.dark(accent: a, highContrast: highContrast) : StyleData.light(accent: a, highContrast: highContrast);
  }
}

/// No scroll bars; lists can also be dragged with the mouse.
class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();

  @override
  Widget buildScrollbar(BuildContext context, Widget child, ScrollableDetails details) => child;
}

class MangaApp extends StatefulWidget {
  const MangaApp({
    super.key,
    this.installed = false,
    this.storage,
    this.prefs = const {},
    this.mangas = const [],
    this.chapters = const [],
    this.persistent = true,
    this.pickImage,
    this.filePicker,
  });

  /// True when the app runs from the Home Screen, not in a browser tab.
  final bool installed;

  /// Where preferences are saved; null keeps them in memory only.
  final Storage? storage;

  /// Preferences read from [storage] at start.
  final Map<String, Object?> prefs;

  /// Mangas read from [storage] at start.
  final List<Manga> mangas;

  /// Chapters read from [storage] at start.
  final List<Chapter> chapters;

  /// False when the system may clear the data to free space.
  final bool persistent;

  /// Chooses an image; by default the system picker. Tests replace it.
  final Future<Uint8List?> Function()? pickImage;

  /// Chooses files for a chapter; by default the system picker. Tests replace it.
  final FilePicker? filePicker;

  @override
  State<MangaApp> createState() => _MangaAppState();
}

class _MangaAppState extends State<MangaApp> {
  final _settings = AppSettings();

  @override
  void initState() {
    super.initState();
    _settings.load(widget.prefs);
    _settings.addListener(_save);
  }

  void _save() {
    widget.storage?.writePrefs(_settings.toJson()).catchError((Object e) {
      debugPrint('Could not save preferences: $e');
    });
  }

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settings,
      builder: (context, _) => MaterialApp(
        title: 'Manga Reader',
        debugShowCheckedModeBanner: false,
        scrollBehavior: const _AppScrollBehavior(),
        builder: (context, child) {
          final data = _settings.resolve(
            MediaQuery.platformBrightnessOf(context),
            highContrast: MediaQuery.highContrastOf(context),
          );
          return Style(
            data: data,
            child: Theme(
              data: ThemeData(
                brightness: data.brightness,
                scaffoldBackgroundColor: data.bg,
                colorScheme: ColorScheme.fromSeed(seedColor: data.accent, brightness: data.brightness),
                splashFactory: NoSplash.splashFactory,
                highlightColor: const Color(0x00000000),
                textSelectionTheme: TextSelectionThemeData(cursorColor: data.accent),
              ),
              child: child!,
            ),
          );
        },
        home: AppShell(
          settings: _settings,
          storage: widget.storage,
          mangas: widget.mangas,
          chapters: widget.chapters,
          installed: widget.installed,
          persistent: widget.persistent,
          pickImage: widget.pickImage,
          filePicker: widget.filePicker,
        ),
      ),
    );
  }
}

typedef FilePicker = Future<List<PickedFile>> Function({String accept, bool multiple});

/// Steps inside the Create tab.
enum _CreateStep { home, list, form }

/// Main navigation: tabs + floating bar. Also keeps the mangas and their
/// covers, and saves them through [storage].
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.settings,
    this.storage,
    this.mangas = const [],
    this.chapters = const [],
    this.installed = false,
    this.persistent = true,
    this.pickImage,
    this.filePicker,
  });

  final AppSettings settings;
  final Storage? storage;
  final List<Manga> mangas;
  final List<Chapter> chapters;
  final bool installed;
  final bool persistent;
  final Future<Uint8List?> Function()? pickImage;
  final FilePicker? filePicker;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  bool _catalog = false;

  late final Storage _storage = widget.storage ?? MemoryStorage();
  late List<Manga> _mangas = _sorted(widget.mangas);
  late final List<Chapter> _chapters = [...widget.chapters];

  /// Cover images by file id, loaded once.
  final _coverFiles = <String, ImageProvider>{};

  _CreateStep _step = _CreateStep.home;
  Manga? _editing;
  String? _notice;

  /// The manga whose view is open (over the Library or Create tab).
  String? _viewId;

  /// True while the edit form is open from the manga view.
  bool _viewEditing = false;
  String? _viewNotice;

  /// True while the New chapter form is open from the manga view.
  bool _viewChapter = false;

  /// Number of the chapter open in the reader, and its starting page.
  int? _reading;
  int _readingPage = 0;

  /// Progress not yet written to storage.
  Timer? _progressTimer;
  Manga? _unsaved;

  /// Bytes of the pages chosen in the New chapter form, by draft id.
  final _draftPages = <String, Uint8List>{};
  int _draftCounter = 0;

  static const _tabs = [
    TabItem(Icons.auto_stories_outlined, 'Library'),
    TabItem(Icons.home_outlined, 'Home'),
    TabItem(Icons.add_box_outlined, 'Create'),
    TabItem(Icons.tune_rounded, 'Settings'),
  ];

  void _refresh() => setState(() {});

  @override
  void initState() {
    super.initState();
    widget.settings.addListener(_refresh);
    _loadCovers();
  }

  @override
  void dispose() {
    widget.settings.removeListener(_refresh);
    _flushProgress();
    super.dispose();
  }

  static List<Manga> _sorted(List<Manga> list) => [...list]..sort((a, b) => b.created.compareTo(a.created));

  List<Chapter> _chaptersOf(String mangaId) => [for (final c in _chapters) if (c.mangaId == mangaId) c];

  /// Mangas as screens see them, with the chapter count filled in.
  List<Manga> get _shown => [for (final m in _mangas) m.copyWith(chapters: _chaptersOf(m.id).length)];

  Map<String, ImageProvider> get _covers => {
        for (final m in _mangas)
          if (m.cover != null && _coverFiles[m.cover] != null) m.id: _coverFiles[m.cover]!,
      };

  Future<void> _loadCovers() async {
    for (final m in _mangas) {
      final id = m.cover;
      if (id == null || _coverFiles.containsKey(id)) continue;
      final bytes = await _storage.getFile(id);
      if (bytes != null && mounted) setState(() => _coverFiles[id] = MemoryImage(bytes));
    }
  }

  Future<Uint8List?> _pickCover() async {
    if (widget.pickImage != null) return widget.pickImage!();
    final files = await pickFiles(accept: 'image/*');
    if (files.isEmpty) return null;
    return shrinkImage(files.first.bytes);
  }

  /// Writes a manga (new when [old] is null) and its cover; returns it.
  Future<Manga> _storeManga(Manga? old, MangaDraft draft) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = old?.id ?? _newId(now);
    var manga = old?.copyWith(title: draft.title, updated: now) ??
        Manga(id: id, title: draft.title, created: now, updated: now);

    final previous = old?.cover;
    if (draft.newCover != null) {
      final file = 'cover-$id-${now.toRadixString(36)}';
      await _storage.putFile(file, draft.newCover!, type: _imageType(draft.newCover!));
      _coverFiles[file] = MemoryImage(draft.newCover!);
      manga = manga.copyWith(cover: file);
    } else if (draft.removeCover) {
      manga = manga.copyWith(removeCover: true);
    }
    await _storage.put('manga', id, manga.toJson());
    // The record now points to the new cover; the old file can go.
    if (previous != null && previous != manga.cover) {
      await _storage.deleteFile(previous);
      _coverFiles.remove(previous);
    }
    _mangas = _sorted([for (final m in _mangas) if (m.id != id) m, manga]);
    return manga;
  }

  static String _newId(int now) => '${now.toRadixString(36)}${Random().nextInt(1 << 30).toRadixString(36)}';

  static String _imageType(Uint8List b) {
    bool at(int i, List<int> sig) => b.length >= i + sig.length && [for (var k = 0; k < sig.length; k++) b[i + k]].join(',') == sig.join(',');
    if (at(0, [0xFF, 0xD8])) return 'image/jpeg';
    if (at(0, [0x89, 0x50, 0x4E, 0x47])) return 'image/png';
    if (at(0, [0x47, 0x49, 0x46])) return 'image/gif';
    if (at(8, [0x57, 0x45, 0x42, 0x50])) return 'image/webp';
    return 'application/octet-stream';
  }

  Future<void> _saveManga(MangaDraft draft) async {
    final old = _editing;
    final manga = await _storeManga(old, draft);
    final id = manga.id;

    if (!mounted) return;
    setState(() {
      _editing = null;
      if (old == null) {
        // A new manga opens its view, still without chapters.
        _step = _CreateStep.home;
        _notice = null;
        _openView(id);
      } else if (_viewEditing) {
        _viewEditing = false;
        _viewNotice = 'Changes saved';
      } else {
        _step = _CreateStep.home;
        _notice = 'Changes saved';
      }
    });
  }

  void _openView(String id) {
    _viewId = id;
    _viewEditing = false;
    _viewChapter = false;
    _reading = null;
    _viewNotice = null;
    _draftPages.clear();
  }

  Future<List<PickedFile>> _pick({required String accept, bool multiple = false}) =>
      (widget.filePicker ?? pickFiles)(accept: accept, multiple: multiple);

  /// Keeps the bytes of a page in the draft and returns its grid entry.
  Future<DraftPage> _draft(String name, Uint8List bytes) async {
    final kept = await shrinkImage(bytes, maxSide: 3000, quality: 0.9, onlyIfLarger: true);
    final id = 'd${_draftCounter++}';
    _draftPages[id] = kept;
    return DraftPage(id: id, name: name, thumb: ResizeImage(MemoryImage(kept), width: 240, policy: ResizeImagePolicy.fit));
  }

  Future<PagesSource?> _pickImages() async {
    final files = [for (final f in await _pick(accept: 'image/*', multiple: true)) if (isImageName(f.name) || f.type.startsWith('image/')) f];
    if (files.isEmpty) return null;
    files.sort((a, b) => naturalCompare(a.name, b.name));
    _draftPages.clear();
    final pages = [for (final f in files) await _draft(f.name, f.bytes)];
    return PagesSource(pages.length == 1 ? '1 image' : '${pages.length} images', pages);
  }

  Future<PagesSource?> _pickZip() async {
    // No type filter: iOS does not know the CBZ type and would grey it out.
    final files = await _pick(accept: '*/*');
    if (files.isEmpty) return null;
    final images = await readZipImages(files.first.bytes);
    _draftPages.clear();
    final pages = [for (final z in images) await _draft(z.name, z.bytes)];
    return PagesSource(files.first.name, pages);
  }

  Future<void> _useAsCover(String mangaId, String pageId) async {
    final bytes = _draftPages[pageId];
    final manga = _mangas.where((m) => m.id == mangaId).firstOrNull;
    if (bytes == null || manga == null) return;
    final cover = await shrinkImage(bytes);
    await _storeManga(manga, MangaDraft(title: manga.title, newCover: cover));
    if (mounted) setState(() {});
  }

  Future<void> _saveChapter(Manga manga, ChapterDraft draft) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = _newId(now);
    final pages = <String>[];
    for (var i = 0; i < draft.pageIds.length; i++) {
      final bytes = _draftPages[draft.pageIds[i]]!;
      final file = 'page-$id-$i';
      await _storage.putFile(file, bytes, type: _imageType(bytes));
      pages.add(file);
    }
    final chapter = Chapter(id: id, mangaId: manga.id, number: draft.number, title: draft.title, pages: pages, created: now);
    await _storage.put('chapter', id, chapter.toJson());

    // A chapter with the same number is replaced: its record and pages go.
    final replaced = [for (final c in _chaptersOf(manga.id)) if (c.number == draft.number) c];
    for (final old in replaced) {
      await _storage.delete('chapter', old.id);
      for (final f in old.pages) {
        await _storage.deleteFile(f);
      }
    }
    if (!mounted) return;
    setState(() {
      _chapters
        ..removeWhere((c) => replaced.contains(c))
        ..add(chapter);
      _draftPages.clear();
      _viewChapter = false;
      _viewNotice = 'Chapter ${draft.number} saved';
    });
  }

  void _openReader(int number, int page) => setState(() {
        _reading = number;
        _readingPage = page;
        _viewNotice = null;
      });

  /// Keeps where the user is; writes it shortly after, not on every page.
  void _progress(String mangaId, Chapter chapter, int page) {
    final manga = _mangas.where((m) => m.id == mangaId).firstOrNull;
    if (manga == null || (manga.current == chapter.number && manga.page == page)) return;
    final updated = manga.copyWith(current: chapter.number, page: page);
    setState(() => _mangas = [for (final m in _mangas) m.id == mangaId ? updated : m]);
    _unsaved = updated;
    _progressTimer?.cancel();
    _progressTimer = Timer(const Duration(milliseconds: 600), _flushProgress);
  }

  void _flushProgress() {
    _progressTimer?.cancel();
    final manga = _unsaved;
    _unsaved = null;
    if (manga == null) return;
    _storage.put('manga', manga.id, manga.toJson()).catchError((Object e) {
      debugPrint('Could not save progress: $e');
    });
  }

  void _soon(String what) => setState(() => _viewNotice = '$what comes with a later update.');

  Widget? _view() {
    final id = _viewId;
    if (id == null) return null;
    final manga = _shown.where((m) => m.id == id).firstOrNull;
    if (manga == null) return null;
    if (_viewEditing) {
      return MangaFormScreen(
        key: ValueKey('view-edit-$id'),
        manga: manga,
        cover: _covers[id],
        onPickCover: _pickCover,
        onSave: (draft) {
          _editing = manga;
          return _saveManga(draft);
        },
        onBack: () => setState(() => _viewEditing = false),
      );
    }
    final reading = _reading;
    if (reading != null) {
      return ReaderScreen(
        key: ValueKey('reader-$id'),
        title: manga.title,
        chapters: _chaptersOf(id),
        chapter: reading,
        page: _readingPage,
        mode: widget.settings.reader,
        loadPage: _storage.getFile,
        onMode: (m) => widget.settings.reader = m,
        onProgress: (c, p) => _progress(id, c, p),
        onBack: () {
          _flushProgress();
          setState(() => _reading = null);
        },
      );
    }
    if (_viewChapter) {
      final numbers = {for (final c in _chaptersOf(id)) c.number};
      return ChapterFormScreen(
        key: ValueKey('new-chapter-$id'),
        mangaTitle: manga.title,
        existingNumbers: numbers,
        suggestedNumber: numbers.isEmpty ? 1 : numbers.reduce(max) + 1,
        onPickImages: _pickImages,
        onPickZip: _pickZip,
        onUseAsCover: (pageId) => _useAsCover(id, pageId),
        onSave: (draft) => _saveChapter(manga, draft),
        onBack: () => setState(() {
          _viewChapter = false;
          _draftPages.clear();
        }),
      );
    }
    return MangaScreen(
      manga: manga,
      cover: _covers[id],
      chapters: _chaptersOf(id),
      notice: _viewNotice,
      onBack: () => setState(() => _viewId = null),
      onEdit: () => setState(() {
        _viewEditing = true;
        _viewNotice = null;
      }),
      onContinue: () {
        final chapters = _chaptersOf(id);
        if (chapters.isEmpty) return;
        final current = manga.current;
        if (chapters.any((c) => c.number == current)) return _openReader(current, manga.page);
        _openReader(chapters.map((c) => c.number).reduce(min), 0);
      },
      onCreateChapter: () => setState(() {
        _viewChapter = true;
        _viewNotice = null;
      }),
      onOpenChapter: (c) => _openReader(c.number, c.number == manga.current ? manga.page : 0),
      onEditChapter: (_) => _soon('Editing chapters'),
    );
  }

  void _openTab(int i) => setState(() {
        _viewId = null;
        if (i == 2 && _tab != 2) {
          _step = _CreateStep.home;
          _notice = null;
        }
        _tab = i;
      });

  Widget _createTab() => switch (_step) {
        _CreateStep.home => CreateScreen(
            notice: _notice,
            onCreate: () => setState(() {
              _editing = null;
              _notice = null;
              _step = _CreateStep.form;
            }),
            onEdit: () => setState(() {
              _notice = null;
              _step = _CreateStep.list;
            }),
          ),
        _CreateStep.list => MangaListScreen(
            mangas: _shown,
            covers: _covers,
            onPick: (m) => setState(() {
              _editing = m;
              _step = _CreateStep.form;
            }),
            onBack: () => setState(() => _step = _CreateStep.home),
          ),
        _CreateStep.form => MangaFormScreen(
            key: ValueKey(_editing?.id ?? 'new'),
            manga: _editing,
            cover: _covers[_editing?.id],
            onPickCover: _pickCover,
            onSave: _saveManga,
            onBack: () => setState(() => _step = _editing == null ? _CreateStep.home : _CreateStep.list),
            onOpenChapters: _editing == null
                ? null
                : () => setState(() {
                      _step = _CreateStep.list;
                      _openView(_editing!.id);
                      _editing = null;
                    }),
          ),
      };

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    final pad = MediaQuery.paddingOf(context);
    final settings = widget.settings;

    if (_catalog) {
      return Scaffold(backgroundColor: s.bg, body: CatalogScreen(onBack: () => setState(() => _catalog = false)));
    }

    final Widget screen = _view() ?? switch (_tab) {
      0 => LibraryScreen(
          mangas: _shown,
          covers: _covers,
          onAdd: () => _openTab(2),
          onOpenManga: (m) => setState(() => _openView(m.id)),
        ),
      1 => const PlaceholderScreen(title: 'Home', note: 'Continue reading and recents. Built with CoverCard and ProgressLine.'),
      2 => _createTab(),
      _ => SettingsScreen(
          themeMode: settings.mode,
          onThemeMode: (m) => settings.mode = m,
          accent: settings.accent,
          onAccent: (a) => settings.accent = a,
          installed: widget.installed,
          persistent: widget.persistent,
          onOpenCatalog: () => setState(() => _catalog = true),
        ),
    };

    // The reader takes the whole screen, without the tab bar.
    if (_reading != null && _viewId != null) return Scaffold(backgroundColor: s.bg, body: screen);

    return Scaffold(
      backgroundColor: s.bg,
      body: Stack(
        children: [
          Positioned.fill(child: screen),
          Positioned(
            left: 0,
            right: 0,
            bottom: (pad.bottom - 4).clamp(12.0, 60.0),
            child: Center(
              child: FloatingTabBar(items: _tabs, index: _tab, onChanged: _openTab),
            ),
          ),
        ],
      ),
    );
  }
}
