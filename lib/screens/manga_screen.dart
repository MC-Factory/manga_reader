// SCREEN · Manga
// Composes blocks: CircleIconButton, CoverImage, BlockButton, Notice,
// SectionLabel, GroupedList, TagText, Surface.
// One manga: header, Continue, Create chapter and the chapter list.

import 'package:flutter/material.dart';

import '../base/style.dart';
import '../blocks/block_button.dart';
import '../blocks/circle_icon_button.dart';
import '../blocks/cover_image.dart';
import '../blocks/grouped_list.dart';
import '../blocks/notice.dart';
import '../blocks/section_label.dart';
import '../blocks/surface.dart';
import '../blocks/tag_text.dart';
import '../data/chapter.dart';
import '../data/manga.dart';

class MangaScreen extends StatelessWidget {
  const MangaScreen({
    super.key,
    required this.manga,
    this.cover,
    this.chapters = const [],
    this.notice,
    required this.onBack,
    required this.onEdit,
    this.onContinue,
    this.onCreateChapter,
    this.onOpenChapter,
    this.onEditChapter,
  });

  final Manga manga;
  final ImageProvider? cover;

  /// Chapters of [manga], in any order.
  final List<Chapter> chapters;

  /// Short message, for example "Changes saved".
  final String? notice;
  final VoidCallback onBack;
  final VoidCallback onEdit;
  final VoidCallback? onContinue;
  final VoidCallback? onCreateChapter;
  final ValueChanged<Chapter>? onOpenChapter;
  final ValueChanged<Chapter>? onEditChapter;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    final pad = MediaQuery.paddingOf(context);
    final list = [...chapters]..sort((a, b) => b.number.compareTo(a.number));
    final current = manga.current;
    final count = list.length;
    final summary = count == 0
        ? 'No chapters yet'
        : '${count == 1 ? '1 chapter' : '$count chapters'}${current > 0 ? ' · reading Ch. $current' : ''}';
    final continueTo = current > 0 ? current : (count == 0 ? 0 : list.last.number);

    return ListView(
      padding: EdgeInsets.fromLTRB(s.s4, pad.top + s.s2, s.s4, pad.bottom + 100),
      children: [
        Row(
          children: [
            CircleIconButton(icon: Icons.chevron_left_rounded, semanticLabel: 'Back', filled: true, onPressed: onBack),
            const Spacer(),
            CircleIconButton(icon: Icons.edit_outlined, semanticLabel: 'Edit manga', filled: true, onPressed: onEdit),
          ],
        ),
        SizedBox(height: s.s3),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            CoverImage(image: cover, color: manga.color),
            SizedBox(width: s.s4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(header: true, child: Text(manga.title, style: s.title)),
                  SizedBox(height: s.s1),
                  Text(summary, style: s.caption.copyWith(fontSize: 14)),
                  if (count > 0) ...[
                    SizedBox(height: s.s3),
                    BlockButton(label: 'Continue Ch. $continueTo', expand: true, height: 44, onPressed: onContinue),
                  ],
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: s.s6 - 4),
        if (notice != null) ...[Notice(notice!), SizedBox(height: s.s4)],
        BlockButton(
          label: 'Create chapter',
          icon: Icons.add_rounded,
          kind: BlockButtonKind.secondary,
          expand: true,
          height: 56,
          onPressed: onCreateChapter,
        ),
        SizedBox(height: s.s5),
        const SectionLabel('Chapters'),
        if (count == 0)
          Surface(
            padding: EdgeInsets.symmetric(horizontal: s.s4, vertical: s.s5 - 4),
            child: Text(
              'No chapters yet. Tap «Create chapter» to add the first one.',
              textAlign: TextAlign.center,
              style: s.caption.copyWith(fontSize: 14),
            ),
          )
        else
          GroupedList(rows: [
            for (final c in list)
              GroupRow(
                title: c.label,
                subtitle: c.pages.length == 1 ? '1 page' : '${c.pages.length} pages',
                dimmed: c.number < current,
                onTap: onOpenChapter == null ? null : () => onOpenChapter!(c),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (c.number == current) const TagText('Reading'),
                    if (c.number < current) Icon(Icons.check_rounded, size: 18, color: s.muted, semanticLabel: 'Read'),
                    CircleIconButton(
                      icon: Icons.edit_outlined,
                      semanticLabel: 'Edit chapter ${c.number}',
                      onPressed: onEditChapter == null ? null : () => onEditChapter!(c),
                    ),
                  ],
                ),
              ),
          ]),
      ],
    );
  }
}
