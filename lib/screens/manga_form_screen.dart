// SCREEN · Manga form
// Composes blocks: CircleIconButton, LargeTitle, SectionLabel, Surface,
// CoverImage, BlockButton, FieldRow.
// Creates a manga or edits one: cover and name. It does not save anything
// itself; it reports through callbacks.

import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../base/style.dart';
import '../blocks/block_button.dart';
import '../blocks/circle_icon_button.dart';
import '../blocks/cover_image.dart';
import '../blocks/field_row.dart';
import '../blocks/large_title.dart';
import '../blocks/section_label.dart';
import '../blocks/surface.dart';
import '../data/manga.dart';

/// What the form hands back when saving.
class MangaDraft {
  const MangaDraft({required this.title, this.newCover, this.removeCover = false});

  final String title;

  /// A new cover image, or null to keep the current one.
  final Uint8List? newCover;

  /// True when the user removed the current cover.
  final bool removeCover;
}

class MangaFormScreen extends StatefulWidget {
  const MangaFormScreen({
    super.key,
    this.manga,
    this.cover,
    required this.onPickCover,
    required this.onSave,
    required this.onBack,
    this.onOpenChapters,
  });

  /// The manga being edited; null to create a new one.
  final Manga? manga;

  /// Current cover of [manga].
  final ImageProvider? cover;

  /// Opens the picker; returns the chosen image or null.
  final Future<Uint8List?> Function() onPickCover;
  final Future<void> Function(MangaDraft draft) onSave;
  final VoidCallback onBack;

  /// Shown only when editing: opens the manga's view.
  final VoidCallback? onOpenChapters;

  @override
  State<MangaFormScreen> createState() => _MangaFormScreenState();
}

class _MangaFormScreenState extends State<MangaFormScreen> {
  late final _name = TextEditingController(text: widget.manga?.title ?? '');
  Uint8List? _newCover;
  bool _removed = false;
  bool _busy = false;

  bool get _editing => widget.manga != null;

  ImageProvider? get _shown => _newCover != null ? MemoryImage(_newCover!) : (_removed ? null : widget.cover);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final bytes = await widget.onPickCover();
    if (bytes == null || !mounted) return;
    setState(() {
      _newCover = bytes;
      _removed = false;
    });
  }

  void _remove() => setState(() {
        _newCover = null;
        _removed = widget.cover != null;
      });

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await widget.onSave(MangaDraft(title: _name.text.trim(), newCover: _newCover, removeCover: _removed));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    final pad = MediaQuery.paddingOf(context);
    final shown = _shown;
    final hasCover = shown != null;
    final note = _newCover != null
        ? 'New cover ready.'
        : (hasCover ? 'Current cover. Upload another to change it.' : 'Upload the cover image.');
    final empty = _name.text.trim().isEmpty;

    return ListView(
      padding: EdgeInsets.fromLTRB(s.s4, pad.top + s.s2, s.s4, pad.bottom + 100),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: CircleIconButton(icon: Icons.chevron_left_rounded, semanticLabel: 'Back', filled: true, onPressed: widget.onBack),
        ),
        SizedBox(height: s.s3),
        LargeTitle(_editing ? 'Edit manga' : 'New manga'),
        const SectionLabel('Cover'),
        Surface(
          padding: EdgeInsets.all(s.s3),
          child: Row(
            children: [
              CoverImage(image: shown, color: widget.manga?.color, label: hasCover ? null : 'No cover'),
              SizedBox(width: s.s4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(note, style: s.caption),
                    SizedBox(height: s.s2),
                    BlockButton(
                      label: hasCover ? 'Change image' : 'Upload image',
                      kind: BlockButtonKind.secondary,
                      expand: true,
                      onPressed: _busy ? null : _pick,
                    ),
                    if (hasCover) ...[
                      SizedBox(height: s.s2),
                      BlockButton(label: 'Remove', kind: BlockButtonKind.plain, expand: true, onPressed: _busy ? null : _remove),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: s.s5),
        const SectionLabel('Details'),
        FieldRow(label: 'Name', controller: _name, placeholder: 'Title of the manga', onChanged: (_) => setState(() {})),
        SizedBox(height: s.s5 + 4),
        BlockButton(
          label: _editing ? 'Save changes' : 'Create manga',
          expand: true,
          height: 52,
          onPressed: empty || _busy ? null : _save,
        ),
        if (empty) ...[
          SizedBox(height: s.s2),
          Center(child: Text('Write a name to continue.', style: s.caption)),
        ],
        if (_editing && widget.onOpenChapters != null) ...[
          SizedBox(height: s.s2),
          BlockButton(
            label: 'See chapters and add one',
            kind: BlockButtonKind.plain,
            expand: true,
            onPressed: _busy ? null : widget.onOpenChapters,
          ),
        ],
      ],
    );
  }
}
