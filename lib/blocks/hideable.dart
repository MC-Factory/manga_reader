// BLOQUE · Hideable
// Muestra u oculta controles flotantes con un deslizamiento suave
// (como un reproductor de video). Al ocultarse no reciben toques.

import 'package:flutter/widgets.dart';

enum HideFrom { top, bottom }

class Hideable extends StatelessWidget {
  const Hideable({super.key, required this.visible, required this.child, this.from = HideFrom.bottom});

  final bool visible;
  final Widget child;
  final HideFrom from;

  @override
  Widget build(BuildContext context) {
    final offset = from == HideFrom.top ? const Offset(0, -0.4) : const Offset(0, 0.4);
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : offset,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: child,
        ),
      ),
    );
  }
}
