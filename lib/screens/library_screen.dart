// PANTALLA · Biblioteca
// Compone bloques: SearchField, CircleIconButton, ChipBar, CoverCard, EdgeFade.
// No contiene estilos propios: todo viene de los bloques y de Style.

import 'package:flutter/material.dart';

import '../base/style.dart';
import '../blocks/chip_bar.dart';
import '../blocks/circle_icon_button.dart';
import '../blocks/cover_card.dart';
import '../blocks/edge_fade.dart';
import '../blocks/search_field.dart';
import '../data/sample.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, this.mangas = sampleMangas, this.onOpenManga, this.onAdd});

  final List<Manga> mangas;
  final ValueChanged<Manga>? onOpenManga;
  final VoidCallback? onAdd;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _query = '';
  String _list = 'all';
  bool _filters = false;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    final pad = MediaQuery.paddingOf(context);
    final q = _query.trim().toLowerCase();
    final items = widget.mangas
        .where((m) => _list == 'all' || m.lists.contains(_list))
        .where((m) => q.isEmpty || m.title.toLowerCase().contains(q))
        .toList();
    final headerHeight = 48 + (_filters ? 44 + s.s2 : 0);
    final top = pad.top + s.s2;

    return Stack(
      children: [
        Positioned.fill(
          child: EdgeFade(
            top: top + headerHeight,
            child: items.isEmpty
                ? Center(child: Text('Sin resultados', style: s.caption.copyWith(fontSize: 14)))
                : GridView.builder(
                    padding: EdgeInsets.fromLTRB(s.s4, top + headerHeight + s.s4, s.s4, pad.bottom + 100),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: s.s3 + 2,
                      mainAxisSpacing: s.s3 + 2,
                      mainAxisExtent: 256,
                    ),
                    itemCount: items.length,
                    itemBuilder: (_, i) => CoverCard(
                      title: items[i].title,
                      subtitle: 'Cap. ${items[i].current}',
                      placeholderColor: items[i].color,
                      onTap: widget.onOpenManga == null ? null : () => widget.onOpenManga!(items[i]),
                    ),
                  ),
          ),
        ),
        Positioned(
          left: s.s3,
          right: s.s3,
          top: top,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: SearchField(onChanged: (v) => setState(() => _query = v), semanticLabel: 'Buscar en la biblioteca')),
                  SizedBox(width: s.s2),
                  CircleIconButton(
                    icon: Icons.filter_list_rounded,
                    semanticLabel: 'Filtros',
                    filled: true,
                    active: _filters,
                    size: 48,
                    onPressed: () => setState(() {
                      _filters = !_filters;
                      _list = 'all';
                    }),
                  ),
                  SizedBox(width: s.s1),
                  CircleIconButton(icon: Icons.add_rounded, semanticLabel: 'Agregar manga', filled: true, size: 48, onPressed: widget.onAdd),
                ],
              ),
              if (_filters) ...[
                SizedBox(height: s.s2),
                SizedBox(
                  height: 44,
                  child: ChipBar<String>(
                    options: [for (final l in sampleLists) ChipOption(l.$1, l.$2)],
                    value: _list,
                    onChanged: (v) => setState(() => _list = v),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
