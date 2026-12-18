// SCREEN · Settings
// Composes blocks: LargeTitle, SectionLabel, Surface, Segmented,
// SwatchPicker, ColorPicker, GroupedList. Changes theme and accent color via callbacks.

import 'package:flutter/material.dart';

import '../base/style.dart';
import '../blocks/color_picker.dart';
import '../blocks/grouped_list.dart';
import '../blocks/large_title.dart';
import '../blocks/section_label.dart';
import '../blocks/segmented.dart';
import '../blocks/surface.dart';
import '../blocks/swatch_picker.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeMode,
    required this.accent,
    required this.onAccent,
    this.installed = false,
    this.persistent = true,
    this.onOpenCatalog,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeMode;
  final AccentPreset accent;
  final ValueChanged<AccentPreset> onAccent;

  /// True when the app runs from the Home Screen, not in a browser tab.
  final bool installed;

  /// False when the system may clear the stored data to free space.
  final bool persistent;
  final VoidCallback? onOpenCatalog;

  static const _rainbow = SweepGradient(colors: [
    Color(0xFFFF3B30),
    Color(0xFFFF9500),
    Color(0xFFFFCC00),
    Color(0xFF34C759),
    Color(0xFF00C7BE),
    Color(0xFF007AFF),
    Color(0xFFAF52DE),
    Color(0xFFFF2D55),
    Color(0xFFFF3B30),
  ]);

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    final pad = MediaQuery.paddingOf(context);
    final current = accent.resolve(s.brightness);
    final preset = AccentPreset.all.indexWhere((a) => a.id == accent.id);
    final custom = preset < 0;
    return ListView(
      padding: EdgeInsets.fromLTRB(s.s4, pad.top + s.s4, s.s4, pad.bottom + 100),
      children: [
        const LargeTitle('Settings'),
        const SectionLabel('Appearance'),
        Surface(
          padding: const EdgeInsets.all(6),
          child: Segmented<ThemeMode>(
            options: const [
              SegmentOption(ThemeMode.system, 'System'),
              SegmentOption(ThemeMode.light, 'Light'),
              SegmentOption(ThemeMode.dark, 'Dark'),
            ],
            track: false,
            value: themeMode,
            onChanged: onThemeMode,
          ),
        ),
        SizedBox(height: s.s5),
        const SectionLabel('Accent color'),
        Surface(
          padding: EdgeInsets.symmetric(horizontal: s.s2, vertical: s.s1),
          child: Column(
            children: [
              SwatchPicker(
                swatches: [
                  for (final a in AccentPreset.all) Swatch(a.resolve(s.brightness), a.name),
                  Swatch(current, 'Custom color', gradient: _rainbow, icon: Icons.add_rounded),
                ],
                selected: custom ? AccentPreset.all.length : preset,
                // The free color starts from the current one.
                onChanged: (i) {
                  if (i < AccentPreset.all.length) {
                    onAccent(AccentPreset.all[i]);
                  } else if (!custom) {
                    onAccent(AccentPreset.custom(current));
                  }
                },
              ),
              if (custom)
                Padding(
                  padding: EdgeInsets.all(s.s2),
                  child: ColorPicker(color: accent.picked ?? current, onChanged: (c) => onAccent(AccentPreset.custom(c))),
                ),
            ],
          ),
        ),
        SizedBox(height: s.s5),
        const SectionLabel('Information'),
        GroupedList(rows: [
          GroupRow(title: 'Storage', trailing: Text(persistent ? 'Only on this device' : 'May be cleared', style: s.caption)),
          GroupRow(title: 'Version', trailing: Text('0.1.0', style: s.caption)),
          GroupRow(title: 'App', trailing: Text(installed ? 'Installed' : 'In the browser', style: s.caption)),
          if (onOpenCatalog != null) GroupRow(title: 'Component catalog', onTap: onOpenCatalog),
        ]),
      ],
    );
  }
}
