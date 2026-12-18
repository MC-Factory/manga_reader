// APP · Root
// Holds the theme and accent color, provides `Style` to the whole tree
// and builds the main navigation. It is the only place that knows all
// the screens; screens do not know each other.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'base/style.dart';
import 'blocks/floating_tab_bar.dart';
import 'screens/catalog_screen.dart';
import 'screens/library_screen.dart';
import 'screens/placeholder_screen.dart';
import 'screens/settings_screen.dart';
import 'web/storage.dart';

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
  const MangaApp({super.key, this.installed = false, this.storage, this.prefs = const {}, this.persistent = true});

  /// True when the app runs from the Home Screen, not in a browser tab.
  final bool installed;

  /// Where preferences are saved; null keeps them in memory only.
  final Storage? storage;

  /// Preferences read from [storage] at start.
  final Map<String, Object?> prefs;

  /// False when the system may clear the data to free space.
  final bool persistent;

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
        home: AppShell(settings: _settings, installed: widget.installed, persistent: widget.persistent),
      ),
    );
  }
}

/// Main navigation: tabs + floating bar.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.settings, this.installed = false, this.persistent = true});

  final AppSettings settings;
  final bool installed;
  final bool persistent;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  bool _catalog = false;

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
  }

  @override
  void dispose() {
    widget.settings.removeListener(_refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    final pad = MediaQuery.paddingOf(context);
    final settings = widget.settings;

    if (_catalog) {
      return Scaffold(backgroundColor: s.bg, body: CatalogScreen(onBack: () => setState(() => _catalog = false)));
    }

    final Widget screen = switch (_tab) {
      0 => LibraryScreen(onAdd: () => setState(() => _tab = 2)),
      1 => const PlaceholderScreen(title: 'Home', note: 'Continue reading and recents. Built with CoverCard and ProgressLine.'),
      2 => const PlaceholderScreen(title: 'Create', note: 'Create manga and edit manga. Built with GroupedList, Surface and BlockButton.'),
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
              child: FloatingTabBar(items: _tabs, index: _tab, onChanged: (i) => setState(() => _tab = i)),
            ),
          ),
        ],
      ),
    );
  }
}
