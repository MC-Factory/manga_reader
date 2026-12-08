// BLOQUE · GroupedList
// Lista agrupada en un panel (estilo ajustes / capítulos).

import 'package:flutter/material.dart';

import '../base/pressable.dart';
import '../base/style.dart';

class GroupRow {
  const GroupRow({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.dimmed = false,
    this.chevron = true,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;

  /// Texto o widget a la derecha (valor, icono, acción).
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Título en gris (por ejemplo, capítulo ya leído).
  final bool dimmed;
  final bool chevron;
}

class GroupedList extends StatelessWidget {
  const GroupedList({super.key, required this.rows});

  final List<GroupRow> rows;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: s.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(s.rLarge),
          side: BorderSide(color: s.line),
        ),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) _row(context, s, rows[i], first: i == 0),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, StyleData s, GroupRow r, {required bool first}) {
    final body = Container(
      constraints: const BoxConstraints(minHeight: 56),
      margin: EdgeInsets.symmetric(horizontal: s.s4),
      decoration: BoxDecoration(
        border: first ? null : Border(top: BorderSide(color: s.track, width: 0.5)),
      ),
      padding: EdgeInsets.symmetric(vertical: s.s2),
      child: Row(
        children: [
          if (r.leading != null) ...[r.leading!, SizedBox(width: s.s3)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(r.title, style: s.bodyStrong.copyWith(color: r.dimmed ? s.muted : s.fg)),
                if (r.subtitle != null) Text(r.subtitle!, style: s.caption),
              ],
            ),
          ),
          if (r.trailing != null) ...[SizedBox(width: s.s2), r.trailing!],
          if (r.onTap != null && r.chevron) ...[
            SizedBox(width: s.s2),
            Icon(Icons.chevron_right_rounded, size: 20, color: s.muted),
          ],
        ],
      ),
    );
    if (r.onTap == null) return body;
    return Pressable(onPressed: r.onTap, child: body);
  }
}
