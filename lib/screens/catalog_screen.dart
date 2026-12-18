// SCREEN · Component catalog
// Shows each block separately, as a living style guide.
// After changing a block, review it here without navigating the app.

import 'package:flutter/material.dart';

import '../base/style.dart';
import '../blocks/action_card.dart';
import '../blocks/block_button.dart';
import '../blocks/chip_bar.dart';
import '../blocks/circle_icon_button.dart';
import '../blocks/color_picker.dart';
import '../blocks/cover_card.dart';
import '../blocks/cover_image.dart';
import '../blocks/edge_fade.dart';
import '../blocks/field_row.dart';
import '../blocks/floating_tab_bar.dart';
import '../blocks/grouped_list.dart';
import '../blocks/hideable.dart';
import '../blocks/large_title.dart';
import '../blocks/notice.dart';
import '../blocks/page_thumb.dart';
import '../blocks/progress_line.dart';
import '../blocks/search_field.dart';
import '../blocks/section_label.dart';
import '../blocks/segmented.dart';
import '../blocks/surface.dart';
import '../blocks/swatch_picker.dart';
import '../blocks/tag_text.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  int _seg = 0;
  String _chip = 'a';
  int _tab = 0;
  int _page = 1;
  int _swatch = 0;
  Color _color = const Color(0xFF007AFF);
  bool _visible = true;
  final _field = TextEditingController();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    final pad = MediaQuery.paddingOf(context);
    Widget block(String name, Widget child) => Padding(
          padding: EdgeInsets.only(bottom: s.s5),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [SectionLabel(name), child]),
        );

    return ListView(
      padding: EdgeInsets.fromLTRB(s.s4, pad.top + s.s2, s.s4, pad.bottom + s.s6),
      children: [
        if (widget.onBack != null)
          Align(
            alignment: Alignment.centerLeft,
            child: CircleIconButton(icon: Icons.chevron_left_rounded, semanticLabel: 'Back', filled: true, onPressed: widget.onBack),
          ),
        SizedBox(height: s.s3),
        const LargeTitle('Components', subtitle: 'Each block is independent and takes its style from Style.'),
        block('BlockButton', Wrap(spacing: s.s2, runSpacing: s.s2, children: [
          BlockButton(label: 'Primary', onPressed: () {}),
          BlockButton(label: 'Secondary', kind: BlockButtonKind.secondary, onPressed: () {}),
          BlockButton(label: 'Text', kind: BlockButtonKind.plain, onPressed: () {}),
          const BlockButton(label: 'Disabled', onPressed: null),
        ])),
        block('CircleIconButton', Row(children: [
          CircleIconButton(icon: Icons.add_rounded, semanticLabel: 'Add', onPressed: () {}),
          CircleIconButton(icon: Icons.filter_list_rounded, semanticLabel: 'Filter', filled: true, onPressed: () {}),
          CircleIconButton(icon: Icons.edit_outlined, semanticLabel: 'Edit', active: true, onPressed: () {}),
        ])),
        block('Segmented', Segmented<int>(
          options: const [SegmentOption(0, 'Manga'), SegmentOption(1, 'Western'), SegmentOption(2, 'Scroll')],
          value: _seg,
          onChanged: (v) => setState(() => _seg = v),
        )),
        block('ChipBar', SizedBox(height: 44, child: ChipBar<String>(
          options: const [ChipOption('a', 'All'), ChipOption('b', 'Favorites'), ChipOption('c', 'Reading'), ChipOption('d', 'To read')],
          value: _chip,
          onChanged: (v) => setState(() => _chip = v),
        ))),
        block('SearchField', SearchField(onChanged: (_) {})),
        block('Surface', Surface(padding: EdgeInsets.all(s.s4), child: Text('Flat panel', style: s.body))),
        block('GroupedList', GroupedList(rows: [
          GroupRow(title: 'Chapter 3', subtitle: '24 pages', onTap: () {}),
          GroupRow(title: 'Chapter 2', subtitle: '20 pages', dimmed: true, trailing: Icon(Icons.check_rounded, size: 18, color: s.muted), onTap: () {}),
          GroupRow(title: 'Version', trailing: Text('0.1.0', style: s.caption)),
        ])),
        block('CoverCard', Row(children: [
          Expanded(child: CoverCard(title: 'Kuro Neko', subtitle: 'Ch. 5', placeholderColor: const Color(0xFFF0D9C8), onTap: () {})),
          SizedBox(width: s.s3),
          Expanded(child: CoverCard(title: 'Umi to Kaze', subtitle: 'Ch. 48', placeholderColor: const Color(0xFFC6E3E0), onTap: () {})),
        ])),
        block('ProgressLine', Column(children: [
          const ProgressLine(value: 0.35),
          SizedBox(height: s.s3),
          const ProgressLine(value: 0.35, reverse: true),
        ])),
        block('SwatchPicker', SwatchPicker(
          swatches: [for (final a in AccentPreset.all) Swatch(a.light, a.name)],
          selected: _swatch,
          onChanged: (i) => setState(() => _swatch = i),
        )),
        block('ColorPicker', ColorPicker(color: _color, onChanged: (c) => setState(() => _color = c))),
        block('PageThumb', Row(children: [
          for (var i = 1; i <= 3; i++) ...[
            Expanded(child: PageThumb(number: i, tag: i == 1 ? 'First' : (i == 3 ? 'Last' : null), selected: _page == i, onTap: () => setState(() => _page = i))),
            if (i < 3) SizedBox(width: s.s2),
          ],
        ])),
        block('Notice', const Notice('Chapter 5 saved.')),
        block('TagText', const Align(alignment: Alignment.centerLeft, child: TagText('Reading'))),
        block('ActionCard', ActionCard(icon: Icons.library_add_outlined, title: 'Create manga', subtitle: 'Name and cover', onTap: () {})),
        block('FieldRow', FieldRow(label: 'Name', controller: _field, placeholder: 'Title of the manga')),
        block('CoverImage', Row(children: [
          const CoverImage(color: Color(0xFFD9CBEF), label: 'No cover'),
          SizedBox(width: s.s3),
          const CoverImage(color: Color(0xFFC6E3E0), width: 34, height: 48, radius: 7),
        ])),
        block('EdgeFade', SizedBox(
          height: 120,
          child: EdgeFade(top: 40, bottom: 40, child: ColoredBox(color: s.accent)),
        )),
        block('Hideable', Column(children: [
          BlockButton(label: _visible ? 'Hide' : 'Show', kind: BlockButtonKind.secondary, onPressed: () => setState(() => _visible = !_visible)),
          SizedBox(height: s.s2),
          Hideable(visible: _visible, child: Surface(padding: EdgeInsets.all(s.s4), child: Text('Floating controls', style: s.body))),
        ])),
        block('FloatingTabBar', Center(child: FloatingTabBar(
          items: const [
            TabItem(Icons.auto_stories_outlined, 'Library'),
            TabItem(Icons.home_outlined, 'Home'),
            TabItem(Icons.add_box_outlined, 'Create'),
            TabItem(Icons.tune_rounded, 'Settings'),
          ],
          index: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ))),
      ],
    );
  }
}
