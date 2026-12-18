// BLOCK · ActionCard
// A panel that leads somewhere: accent icon tile, title, subtitle and a
// chevron. For example, "Create manga" on the Create tab.

import 'package:flutter/material.dart';

import '../base/pressable.dart';
import '../base/style.dart';

class ActionCard extends StatelessWidget {
  const ActionCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    return Pressable(
      onPressed: onTap,
      semanticLabel: subtitle == null ? title : '$title. $subtitle',
      child: Container(
        padding: EdgeInsets.all(s.s4),
        decoration: ShapeDecoration(
          color: s.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(s.rLarge),
            side: BorderSide(color: s.line),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: s.accent, borderRadius: BorderRadius.circular(s.rSmall + 4)),
              child: Icon(icon, size: 22, color: s.onAccent),
            ),
            SizedBox(width: s.s3 + 2),
            Expanded(
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: s.bodyStrong.copyWith(fontSize: 17)),
                    if (subtitle != null) Text(subtitle!, style: s.caption),
                  ],
                ),
              ),
            ),
            SizedBox(width: s.s2),
            Icon(Icons.chevron_right_rounded, size: 20, color: s.muted),
          ],
        ),
      ),
    );
  }
}
