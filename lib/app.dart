// APP · Root
// Holds the theme and accent color, provides `Style` to the whole tree
// and builds the main navigation. It is the only place that knows all
// the screens; screens do not know each other.

import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'base/style.dart';
import 'blocks/floating_tab_bar.dart';
import 'data/chapter.dart';
import 'data/manga.dart';
import 'screens/catalog_screen.dart';
import 'screens/create_screen.dart';
import 'screens/library_screen.dart';
import 'screens/manga_form_screen.dart';
import 'screens/manga_list_screen.dart';
import 'screens/manga_screen.dart';
import 'screens/placeholder_screen.dart';
import 'screens/settings_screen.dart';
import 'web/files.dart';
import 'web/storage.dart';
import 'web/storage_memory.dart';

/// Appearance preferences that change live.
class AppSettings extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;
  AccentPreset _accent = AccentPreset.blue;

  ThemeMode get mode => _mode;
  AccentPreset get accent => _accent;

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
      };

  /// Restores stored preferences. Anything unknown or broken keeps the default.
  void load(Map<String, Object?> json) {
    final theme = json['theme'];
    _mode = ThemeMode.values.firstWhere((m) => m.name == theme, orElse: () => ThemeMode.system);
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
        ),
      ),
    );
  }
}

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
  });

  final AppSettings settings;
  final Storage? storage;
  final List<Manga> mangas;
  final List<Chapter> chapters;
  final bool installed;
  final bool persistent;
  final Future<Uint8List?> Function()? pickImage;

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

  Future<void> _saveManga(MangaDraft draft) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final old = _editing;
    final id = old?.id ?? '${now.toRadixString(36)}${Random().nextInt(1 << 30).toRadixString(36)}';
    var manga = old?.copyWith(title: draft.title, updated: now) ??
        Manga(id: id, title: draft.title, created: now, updated: now);

    final previous = old?.cover;
    if (draft.newCover != null) {
      final file = 'cover-$id-${now.toRadixString(36)}';
      await _storage.putFile(file, draft.newCover!, type: 'image/jpeg');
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

    if (!mounted) return;
    setState(() {
      _mangas = _sorted([for (final m in _mangas) if (m.id != id) m, manga]);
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
    _viewNotice = null;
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
      onContinue: () => _soon('The reader'),
      onCreateChapter: () => _soon('Creating chapters'),
      onOpenChapter: (_) => _soon('The reader'),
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
