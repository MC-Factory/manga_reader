// SCREEN · Settings
// Composes blocks: LargeTitle, SectionLabel, Surface, Segmented,
// SwatchPicker, GroupedList. Changes theme and accent color via callbacks.

import 'package:flutter/material.dart';

import '../base/style.dart';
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
    this.onOpenCatalog,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeMode;
  final AccentPreset accent;
  final ValueChanged<AccentPreset> onAccent;
  final VoidCallback? onOpenCatalog;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    final pad = MediaQuery.paddingOf(context);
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
            value: themeMode,
            onChanged: onThemeMode,
          ),
        ),
        SizedBox(height: s.s5),
        const SectionLabel('Accent color'),
        Surface(
          padding: EdgeInsets.symmetric(horizontal: s.s2, vertical: s.s1),
          child: SwatchPicker(
            swatches: [for (final a in AccentPreset.all) Swatch(a.resolve(s.brightness), a.name)],
            selected: accent.resolve(s.brightness),
            onChanged: (c) => onAccent(AccentPreset.all.firstWhere((a) => a.resolve(s.brightness) == c)),
          ),
        ),
        SizedBox(height: s.s5),
        const SectionLabel('Information'),
        GroupedList(rows: [
          GroupRow(title: 'Storage', trailing: Text('Only on this device', style: s.caption)),
          GroupRow(title: 'Version', trailing: Text('0.1.0', style: s.caption)),
          if (onOpenCatalog != null) GroupRow(title: 'Component catalog', onTap: onOpenCatalog),
        ]),
      ],
    );
  }
}
