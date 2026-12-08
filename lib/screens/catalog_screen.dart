// PANTALLA · Catálogo de componentes
// Muestra cada bloque por separado, como guía viva de estilos.
// Al cambiar un bloque, se revisa aquí sin navegar por la app.

import 'package:flutter/material.dart';

import '../base/style.dart';
import '../blocks/block_button.dart';
import '../blocks/chip_bar.dart';
import '../blocks/circle_icon_button.dart';
import '../blocks/cover_card.dart';
import '../blocks/floating_tab_bar.dart';
import '../blocks/grouped_list.dart';
import '../blocks/large_title.dart';
import '../blocks/notice.dart';
import '../blocks/page_thumb.dart';
import '../blocks/progress_line.dart';
import '../blocks/search_field.dart';
import '../blocks/section_label.dart';
import '../blocks/segmented.dart';
import '../blocks/surface.dart';
import '../blocks/swatch_picker.dart';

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
  Color _swatch = const Color(0xFF007AFF);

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
            child: CircleIconButton(icon: Icons.chevron_left_rounded, semanticLabel: 'Volver', filled: true, onPressed: widget.onBack),
          ),
        SizedBox(height: s.s3),
        const LargeTitle('Componentes', subtitle: 'Cada bloque es independiente y toma su estilo de Style.'),
        block('BlockButton', Wrap(spacing: s.s2, runSpacing: s.s2, children: [
          BlockButton(label: 'Primario', onPressed: () {}),
          BlockButton(label: 'Secundario', kind: BlockButtonKind.secondary, onPressed: () {}),
          BlockButton(label: 'Texto', kind: BlockButtonKind.plain, onPressed: () {}),
          const BlockButton(label: 'Deshabilitado', onPressed: null),
        ])),
        block('CircleIconButton', Row(children: [
          CircleIconButton(icon: Icons.add_rounded, semanticLabel: 'Agregar', onPressed: () {}),
          CircleIconButton(icon: Icons.filter_list_rounded, semanticLabel: 'Filtro', filled: true, onPressed: () {}),
          CircleIconButton(icon: Icons.edit_outlined, semanticLabel: 'Editar', active: true, onPressed: () {}),
        ])),
        block('Segmented', Segmented<int>(
          options: const [SegmentOption(0, 'Manga'), SegmentOption(1, 'Occidental'), SegmentOption(2, 'Scroll')],
          value: _seg,
          onChanged: (v) => setState(() => _seg = v),
        )),
        block('ChipBar', SizedBox(height: 44, child: ChipBar<String>(
          options: const [ChipOption('a', 'Todo'), ChipOption('b', 'Favoritos'), ChipOption('c', 'Leyendo'), ChipOption('d', 'Pendientes')],
          value: _chip,
          onChanged: (v) => setState(() => _chip = v),
        ))),
        block('SearchField', SearchField(onChanged: (_) {})),
        block('Surface', Surface(padding: EdgeInsets.all(s.s4), child: Text('Panel plano', style: s.body))),
        block('GroupedList', GroupedList(rows: [
          GroupRow(title: 'Capítulo 3', subtitle: '24 págs', onTap: () {}),
          GroupRow(title: 'Capítulo 2', subtitle: '20 págs', dimmed: true, trailing: Icon(Icons.check_rounded, size: 18, color: s.muted), onTap: () {}),
          GroupRow(title: 'Versión', trailing: Text('0.1.0', style: s.caption)),
        ])),
        block('CoverCard', Row(children: [
          Expanded(child: CoverCard(title: 'Kuro Neko', subtitle: 'Cap. 5', placeholderColor: const Color(0xFFF0D9C8), onTap: () {})),
          SizedBox(width: s.s3),
          Expanded(child: CoverCard(title: 'Umi to Kaze', subtitle: 'Cap. 48', placeholderColor: const Color(0xFFC6E3E0), onTap: () {})),
        ])),
        block('ProgressLine', Column(children: [
          const ProgressLine(value: 0.35),
          SizedBox(height: s.s3),
          const ProgressLine(value: 0.35, reverse: true),
        ])),
        block('SwatchPicker', SwatchPicker(
          swatches: [for (final a in AccentPreset.all) Swatch(a.light, a.name)],
          selected: _swatch,
          onChanged: (c) => setState(() => _swatch = c),
        )),
        block('PageThumb', Row(children: [
          for (var i = 1; i <= 3; i++) ...[
            Expanded(child: PageThumb(number: i, tag: i == 1 ? 'Primera' : (i == 3 ? 'Última' : null), selected: _page == i, onTap: () => setState(() => _page = i))),
            if (i < 3) SizedBox(width: s.s2),
          ],
        ])),
        block('Notice', const Notice('Capítulo 5 guardado.')),
        block('FloatingTabBar', Center(child: FloatingTabBar(
          items: const [
            TabItem(Icons.auto_stories_outlined, 'Biblioteca'),
            TabItem(Icons.home_outlined, 'Inicio'),
            TabItem(Icons.add_box_outlined, 'Crear'),
            TabItem(Icons.tune_rounded, 'Configuración'),
          ],
          index: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ))),
      ],
    );
  }
}
