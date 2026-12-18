// SCREEN · Chapter form
// Composes blocks: CircleIconButton, LargeTitle, Notice, ActionCard,
// Surface, BlockButton, SectionLabel, FieldRow, PageThumb.
// New chapter: source, number and title, page order. It keeps the draft
// order in memory and reports through callbacks; it stores nothing.

import 'package:flutter/material.dart';

import '../base/style.dart';
import '../blocks/action_card.dart';
import '../blocks/block_button.dart';
import '../blocks/circle_icon_button.dart';
import '../blocks/field_row.dart';
import '../blocks/large_title.dart';
import '../blocks/notice.dart';
import '../blocks/page_thumb.dart';
import '../blocks/section_label.dart';
import '../blocks/surface.dart';
import '../data/page_order.dart';

/// A page chosen for the chapter, not stored yet.
class DraftPage {
  const DraftPage({required this.id, required this.name, required this.thumb});

  final String id;

  /// File name, used by "By name".
  final String name;

  /// A small image for the grid.
  final ImageProvider thumb;
}

/// What a picker brought: a label for the summary and the pages.
class PagesSource {
  const PagesSource(this.label, this.pages);

  final String label;
  final List<DraftPage> pages;
}

/// What the form hands back when saving.
class ChapterDraft {
  const ChapterDraft({required this.number, required this.title, required this.pageIds});

  final int number;
  final String title;
  final List<String> pageIds;
}

class ChapterFormScreen extends StatefulWidget {
  const ChapterFormScreen({
    super.key,
    required this.mangaTitle,
    this.existingNumbers = const {},
    this.suggestedNumber = 1,
    required this.onPickImages,
    required this.onPickZip,
    required this.onUseAsCover,
    required this.onSave,
    required this.onBack,
  });

  final String mangaTitle;

  /// Chapter numbers the manga already has.
  final Set<int> existingNumbers;
  final int suggestedNumber;

  /// Open the picker; null when the user cancels. They may throw when the
  /// file cannot be read.
  final Future<PagesSource?> Function() onPickImages;
  final Future<PagesSource?> Function() onPickZip;
  final Future<void> Function(String pageId) onUseAsCover;
  final Future<void> Function(ChapterDraft draft) onSave;
  final VoidCallback onBack;

  @override
  State<ChapterFormScreen> createState() => _ChapterFormScreenState();
}

class _ChapterFormScreenState extends State<ChapterFormScreen> {
  late final _number = TextEditingController(text: '${widget.suggestedNumber}');
  final _title = TextEditingController();
  String? _label;
  List<DraftPage> _pages = [];
  int? _sel;
  bool _busy = false;
  String? _notice;

  @override
  void dispose() {
    _number.dispose();
    _title.dispose();
    super.dispose();
  }

  int? get _num {
    final n = int.tryParse(_number.text.trim());
    return n != null && n > 0 ? n : null;
  }

  Future<void> _pick(Future<PagesSource?> Function() picker) async {
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      final source = await picker();
      if (!mounted || source == null) return;
      setState(() {
        if (source.pages.isEmpty) {
          _notice = 'No images found in «${source.label}».';
          return;
        }
        _label = source.label;
        _pages = [...source.pages];
        _sel = null;
      });
    } catch (_) {
      if (mounted) setState(() => _notice = 'That file could not be read. Choose images or a CBZ/ZIP file.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _move(int to) => setState(() {
        final i = _sel!;
        final p = _pages.removeAt(i);
        final j = to.clamp(0, _pages.length);
        _pages.insert(j, p);
        _sel = j;
      });

  void _remove() => setState(() {
        _pages.removeAt(_sel!);
        _sel = null;
      });

  Future<void> _cover() async {
    final i = _sel!;
    setState(() => _busy = true);
    try {
      await widget.onUseAsCover(_pages[i].id);
      if (mounted) setState(() => _notice = 'Page ${i + 1} is now the manga cover.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await widget.onSave(ChapterDraft(number: _num!, title: _title.text.trim(), pageIds: [for (final p in _pages) p.id]));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    final pad = MediaQuery.paddingOf(context);
    final number = _num;
    final reason = _pages.isEmpty ? 'Add at least one page.' : (number == null ? 'Write a chapter number.' : null);

    final list = ListView(
      padding: EdgeInsets.fromLTRB(s.s4, pad.top + s.s2, s.s4, pad.bottom + 170),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: CircleIconButton(icon: Icons.chevron_left_rounded, semanticLabel: 'Back', filled: true, onPressed: widget.onBack),
        ),
        SizedBox(height: s.s3),
        LargeTitle('New chapter', subtitle: widget.mangaTitle),
        if (_notice != null) ...[Notice(_notice!), SizedBox(height: s.s4)],
        if (_label == null) ...[
          ActionCard(
            icon: Icons.photo_library_outlined,
            title: 'Images',
            subtitle: 'Choose the pages; they are sorted by name',
            onTap: _busy ? null : () => _pick(widget.onPickImages),
          ),
          SizedBox(height: s.s3),
          ActionCard(
            icon: Icons.folder_zip_outlined,
            title: 'CBZ or ZIP file',
            subtitle: 'A chapter packed in one file',
            onTap: _busy ? null : () => _pick(widget.onPickZip),
          ),
          if (_busy) ...[
            SizedBox(height: s.s4),
            Center(child: Text('Reading pages…', style: s.caption)),
          ],
        ] else ...[
          Surface(
            padding: EdgeInsets.fromLTRB(s.s4, s.s2, s.s2, s.s2),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_label!, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.bodyStrong),
                      Text(_pages.length == 1 ? '1 page' : '${_pages.length} pages', style: s.caption),
                    ],
                  ),
                ),
                BlockButton(
                  label: 'Change',
                  kind: BlockButtonKind.secondary,
                  height: 40,
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                            _label = null;
                            _pages = [];
                            _sel = null;
                          }),
                ),
              ],
            ),
          ),
          SizedBox(height: s.s5),
          const SectionLabel('Chapter'),
          FieldRow(label: 'Number', controller: _number, numeric: true, onChanged: (_) => setState(() {})),
          SizedBox(height: s.s2),
          FieldRow(label: 'Title', controller: _title, placeholder: 'Optional'),
          if (number != null && widget.existingNumbers.contains(number)) ...[
            SizedBox(height: s.s2),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: s.s4),
              child: Text('Chapter $number already exists; saving replaces it.', style: s.caption.copyWith(color: s.accent)),
            ),
          ],
          SizedBox(height: s.s5),
          Row(
            children: [
              Expanded(child: SectionLabel('Pages · ${_pages.length}')),
              BlockButton(
                label: 'Reverse',
                kind: BlockButtonKind.plain,
                height: 44,
                onPressed: () => setState(() {
                  _pages = _pages.reversed.toList();
                  _sel = null;
                }),
              ),
              BlockButton(
                label: 'By name',
                kind: BlockButtonKind.plain,
                height: 44,
                onPressed: () => setState(() {
                  _pages.sort((a, b) => naturalCompare(a.name, b.name));
                  _sel = null;
                }),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(s.s4, 0, s.s4, s.s3),
            child: Text('Tap a page to move it, remove it or use it as the cover.', style: s.caption),
          ),
          LayoutBuilder(builder: (context, box) {
            final w = (box.maxWidth - 2 * s.s2) / 3;
            return Wrap(
              spacing: s.s2,
              runSpacing: s.s2,
              children: [
                for (var i = 0; i < _pages.length; i++)
                  SizedBox(
                    width: w,
                    child: PageThumb(
                      number: i + 1,
                      image: _pages[i].thumb,
                      tag: i == 0 ? 'First' : (i == _pages.length - 1 ? 'Last' : null),
                      selected: _sel == i,
                      height: w * 1.42,
                      onTap: () => setState(() => _sel = _sel == i ? null : i),
                    ),
                  ),
              ],
            );
          }),
          SizedBox(height: s.s5),
          BlockButton(label: 'Save chapter', expand: true, height: 52, onPressed: reason != null || _busy ? null : _save),
          if (reason != null) ...[
            SizedBox(height: s.s2),
            Center(child: Text(reason, style: s.caption)),
          ],
        ],
      ],
    );

    final sel = _sel;
    return Stack(
      children: [
        Positioned.fill(child: list),
        if (sel != null)
          Positioned(
            left: s.s4,
            right: s.s4,
            bottom: pad.bottom + 76,
            child: Semantics(
              container: true,
              label: 'Page actions',
              child: Surface(
                radius: 28,
                padding: EdgeInsets.symmetric(horizontal: s.s1 + 2, vertical: s.s1 + 2),
                child: Row(
                  children: [
                    SizedBox(width: s.s2),
                    Expanded(child: Text('Page ${sel + 1}', maxLines: 1, overflow: TextOverflow.ellipsis, style: s.label)),
                    CircleIconButton(icon: Icons.first_page_rounded, semanticLabel: 'Move to start', onPressed: sel > 0 ? () => _move(0) : null),
                    CircleIconButton(icon: Icons.chevron_left_rounded, semanticLabel: 'Move left', onPressed: sel > 0 ? () => _move(sel - 1) : null),
                    CircleIconButton(icon: Icons.chevron_right_rounded, semanticLabel: 'Move right', onPressed: sel < _pages.length - 1 ? () => _move(sel + 1) : null),
                    CircleIconButton(icon: Icons.last_page_rounded, semanticLabel: 'Move to end', onPressed: sel < _pages.length - 1 ? () => _move(_pages.length) : null),
                    CircleIconButton(icon: Icons.image_outlined, semanticLabel: 'Use as manga cover', onPressed: _busy ? null : _cover),
                    CircleIconButton(icon: Icons.delete_outline_rounded, semanticLabel: 'Remove page', onPressed: _remove),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
