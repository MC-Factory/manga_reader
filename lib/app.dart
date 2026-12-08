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
  const MangaApp({super.key, this.engineVersion});

  /// Version of the Rust engine, or null if it is not available.
  final String? engineVersion;

  @override
  State<MangaApp> createState() => _MangaAppState();
}

class _MangaAppState extends State<MangaApp> {
  final _settings = AppSettings();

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
        home: AppShell(settings: _settings, engineVersion: widget.engineVersion),
      ),
    );
  }
}

/// Main navigation: tabs + floating bar.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.settings, this.engineVersion});

  final AppSettings settings;
  final String? engineVersion;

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
          engineVersion: widget.engineVersion,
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
