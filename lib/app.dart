// APP · Raíz
// Guarda el tema y el color principal, entrega `Style` a todo el árbol
// y arma la navegación principal. Es el único lugar que conoce todas
// las pantallas; las pantallas no se conocen entre sí.

import 'package:flutter/material.dart';

import 'base/style.dart';
import 'blocks/floating_tab_bar.dart';
import 'screens/catalog_screen.dart';
import 'screens/library_screen.dart';
import 'screens/placeholder_screen.dart';
import 'screens/settings_screen.dart';

/// Preferencias de apariencia que cambian en vivo.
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

  StyleData resolve(Brightness platform) {
    final b = switch (_mode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      ThemeMode.system => platform,
    };
    final a = _accent.resolve(b);
    return b == Brightness.dark ? StyleData.dark(accent: a) : StyleData.light(accent: a);
  }
}

class MangaApp extends StatefulWidget {
  const MangaApp({super.key});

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
        builder: (context, child) {
          final data = _settings.resolve(MediaQuery.platformBrightnessOf(context));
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
        home: AppShell(settings: _settings),
      ),
    );
  }
}

/// Navegación principal: pestañas + barra flotante.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.settings});

  final AppSettings settings;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  bool _catalog = false;

  static const _tabs = [
    TabItem(Icons.auto_stories_outlined, 'Biblioteca'),
    TabItem(Icons.home_outlined, 'Inicio'),
    TabItem(Icons.add_box_outlined, 'Crear'),
    TabItem(Icons.tune_rounded, 'Configuración'),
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
      1 => const PlaceholderScreen(title: 'Inicio', note: 'Continuar leyendo y recientes. Se arma con CoverCard y ProgressLine.'),
      2 => const PlaceholderScreen(title: 'Crear', note: 'Crear manga y editar manga. Se arma con GroupedList, Surface y BlockButton.'),
      _ => SettingsScreen(
          themeMode: settings.mode,
          onThemeMode: (m) => settings.mode = m,
          accent: settings.accent,
          onAccent: (a) => settings.accent = a,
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
