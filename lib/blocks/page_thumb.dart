// BLOQUE · PageThumb
// Miniatura de página numerada, con etiqueta opcional (Primera, Última)
// y anillo cuando está seleccionada.

import 'package:flutter/widgets.dart';

import '../base/pressable.dart';
import '../base/style.dart';

class PageThumb extends StatelessWidget {
  const PageThumb({
    super.key,
    required this.number,
    this.image,
    this.tag,
    this.selected = false,
    this.onTap,
    this.height = 150,
  });

  final int number;
  final ImageProvider? image;
  final String? tag;
  final bool selected;
  final VoidCallback? onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    Widget badge(String text) => Container(
          height: 24,
          padding: EdgeInsets.symmetric(horizontal: s.s2),
          alignment: Alignment.center,
          decoration: ShapeDecoration(color: s.surface, shape: const StadiumBorder()),
          child: Text(text, style: s.caption.copyWith(fontSize: 12, fontWeight: FontWeight.w700, color: s.fg)),
        );
    return Pressable(
      onPressed: onTap,
      selected: selected,
      semanticLabel: 'Página $number${tag != null ? ', $tag' : ''}',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFFF6F3EE),
          borderRadius: BorderRadius.circular(s.rSmall),
          border: Border.all(color: selected ? s.accent : s.line, width: selected ? 3 : 1),
          image: image != null ? DecorationImage(image: image!, fit: BoxFit.cover) : null,
        ),
        child: Stack(
          children: [
            Positioned(left: 6, top: 6, child: badge('$number')),
            if (tag != null) Positioned(right: 6, top: 6, child: badge(tag!)),
          ],
        ),
      ),
    );
  }
}
