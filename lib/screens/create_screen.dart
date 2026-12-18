// SCREEN · Create
// Composes blocks: LargeTitle, Notice, ActionCard.
// The starting point to create a manga or pick one to edit.

import 'package:flutter/material.dart';

import '../base/style.dart';
import '../blocks/action_card.dart';
import '../blocks/large_title.dart';
import '../blocks/notice.dart';

class CreateScreen extends StatelessWidget {
  const CreateScreen({super.key, this.notice, required this.onCreate, required this.onEdit});

  /// Short message after saving, for example "«Name» created".
  final String? notice;
  final VoidCallback onCreate;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    final pad = MediaQuery.paddingOf(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(s.s4, pad.top + s.s4, s.s4, pad.bottom + 100),
      children: [
        const LargeTitle('Create', subtitle: 'First create the manga; chapters are added from inside each manga.'),
        if (notice != null) ...[Notice(notice!), SizedBox(height: s.s4)],
        ActionCard(
          icon: Icons.library_add_outlined,
          title: 'Create manga',
          subtitle: 'Name and cover; add chapters afterwards',
          onTap: onCreate,
        ),
        SizedBox(height: s.s3),
        ActionCard(
          icon: Icons.edit_outlined,
          title: 'Edit manga',
          subtitle: 'Change name or cover',
          onTap: onEdit,
        ),
      ],
    );
  }
}
