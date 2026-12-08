// BLOCK · CoverCard
// Cover with title and subtitle below. The image is optional:
// without one, `placeholderColor` is used.

import 'package:flutter/widgets.dart';

import '../base/pressable.dart';
import '../base/style.dart';

class CoverCard extends StatelessWidget {
  const CoverCard({
    super.key,
    required this.title,
    this.subtitle,
    this.image,
    this.placeholderColor,
    this.onTap,
    this.coverHeight = 190,
  });

  final String title;
  final String? subtitle;
  final ImageProvider? image;
  final Color? placeholderColor;
  final VoidCallback? onTap;
  final double coverHeight;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    final card = DecoratedBox(
      decoration: ShapeDecoration(
        color: s.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(s.rLarge - 2),
          side: BorderSide(color: s.line),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(s.s2, s.s2, s.s2, s.s3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(s.rMedium - 4),
              child: SizedBox(
                height: coverHeight,
                width: double.infinity,
                child: image != null
                    ? Image(image: image!, fit: BoxFit.cover)
                    : ColoredBox(color: placeholderColor ?? s.track),
              ),
            ),
            SizedBox(height: s.s2),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: s.s1 + 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.label),
                  if (subtitle != null) Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.caption.copyWith(fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    // Without an action it is plain content, not a disabled button.
    if (onTap == null) return card;
    return Pressable(
      onPressed: onTap,
      semanticLabel: subtitle == null ? title : '$title, $subtitle',
      child: card,
    );
  }
}
