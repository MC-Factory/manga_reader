// BLOCK · CoverImage
// A cover at a fixed size: the image if there is one, otherwise a flat
// placeholder color with an optional short text.

import 'package:flutter/widgets.dart';

import '../base/style.dart';

class CoverImage extends StatelessWidget {
  const CoverImage({
    super.key,
    this.image,
    this.color,
    this.label,
    this.width = 112,
    this.height = 160,
    this.radius,
  });

  final ImageProvider? image;
  final Color? color;
  final String? label;
  final double width;
  final double height;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius ?? s.rMedium - 4),
      child: SizedBox(
        width: width,
        height: height,
        child: image != null
            ? Image(image: image!, fit: BoxFit.cover, gaplessPlayback: true)
            : ColoredBox(
                color: color ?? s.track,
                child: label == null ? null : Center(child: Text(label!, style: s.caption.copyWith(fontSize: 12))),
              ),
      ),
    );
  }
}
