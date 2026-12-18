// SCREEN · Library
// Composes blocks: SearchField, CircleIconButton, ChipBar, CoverCard,
// EdgeFade, Surface.
// Has no styles of its own: everything comes from the blocks and Style.

import 'package:flutter/material.dart';

import '../base/style.dart';
import '../blocks/chip_bar.dart';
import '../blocks/circle_icon_button.dart';
import '../blocks/cover_card.dart';
import '../blocks/edge_fade.dart';
import '../blocks/search_field.dart';
import '../blocks/surface.dart';
import '../data/manga.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, this.mangas = const [], this.covers = const {}, this.onOpenManga, this.onAdd});

  final List<Manga> mangas;

  /// Cover images by manga id; a manga without one shows its color.
  final Map<String, ImageProvider> covers;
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
                ? Center(
                    child: Text(
                      widget.mangas.isEmpty ? 'No mangas yet. Tap + to add one.' : 'No results',
                      style: s.caption.copyWith(fontSize: 14),
                    ),
                  )
                : GridView.builder(
                    padding: EdgeInsets.fromLTRB(s.s4, top + headerHeight + s.s4, s.s4, pad.bottom + 100),
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      // Two columns on phones, more on wide windows.
                      maxCrossAxisExtent: 220,
                      crossAxisSpacing: s.s3 + 2,
                      mainAxisSpacing: s.s3 + 2,
                      mainAxisExtent: 256,
                    ),
                    itemCount: items.length,
                    itemBuilder: (_, i) => CoverCard(
                      title: items[i].title,
                      subtitle: items[i].chapters == 0 ? 'No chapters' : 'Ch. ${items[i].current}',
                      image: widget.covers[items[i].id],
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
                  Expanded(child: SearchField(onChanged: (v) => setState(() => _query = v), semanticLabel: 'Search the library')),
                  SizedBox(width: s.s2),
                  Surface(
                    radius: s.rPill,
                    padding: const EdgeInsets.all(2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleIconButton(
                          icon: Icons.filter_list_rounded,
                          semanticLabel: 'Filters',
                          active: _filters,
                          onPressed: () => setState(() {
                            _filters = !_filters;
                            _list = 'all';
                          }),
                        ),
                        CircleIconButton(icon: Icons.add_rounded, semanticLabel: 'Add manga', onPressed: widget.onAdd),
                      ],
                    ),
                  ),
                ],
              ),
              if (_filters) ...[
                SizedBox(height: s.s2),
                SizedBox(
                  height: 44,
                  width: double.infinity,
                  child: Surface(
                    radius: s.rPill,
                    padding: EdgeInsets.symmetric(horizontal: s.s1),
                    child: ChipBar<String>(
                      options: [for (final l in mangaLists) ChipOption(l.$1, l.$2)],
                      value: _list,
                      onChanged: (v) => setState(() => _list = v),
                    ),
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
