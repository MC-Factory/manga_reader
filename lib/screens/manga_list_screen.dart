// SCREEN · Manga list
// Composes blocks: CircleIconButton, LargeTitle, GroupedList, CoverImage.
// Picks the manga to edit.

import 'package:flutter/material.dart';

import '../base/style.dart';
import '../blocks/circle_icon_button.dart';
import '../blocks/cover_image.dart';
import '../blocks/grouped_list.dart';
import '../blocks/large_title.dart';
import '../data/manga.dart';

class MangaListScreen extends StatelessWidget {
  const MangaListScreen({
    super.key,
    required this.mangas,
    this.covers = const {},
    required this.onPick,
    required this.onBack,
  });

  final List<Manga> mangas;

  /// Cover images by manga id.
  final Map<String, ImageProvider> covers;
  final ValueChanged<Manga> onPick;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    final pad = MediaQuery.paddingOf(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(s.s4, pad.top + s.s2, s.s4, pad.bottom + 100),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: CircleIconButton(icon: Icons.chevron_left_rounded, semanticLabel: 'Back', filled: true, onPressed: onBack),
        ),
        SizedBox(height: s.s3),
        const LargeTitle('Edit manga'),
        if (mangas.isEmpty)
          Text('No mangas yet. Create one first.', style: s.caption.copyWith(fontSize: 14))
        else
          GroupedList(rows: [
            for (final m in mangas)
              GroupRow(
                title: m.title,
                subtitle: m.chapters == 1 ? '1 chapter' : '${m.chapters} chapters',
                leading: CoverImage(image: covers[m.id], color: m.color, width: 34, height: 48, radius: 7),
                onTap: () => onPick(m),
              ),
          ]),
      ],
    );
  }
}
