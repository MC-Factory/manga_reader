// BLOCK · Hideable
// Shows or hides floating controls with a smooth slide
// (like a video player). While hidden they receive no touches.

import 'package:flutter/widgets.dart';

import '../base/style.dart';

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
        duration: motion(context, 280),
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: motion(context, 200),
          child: child,
        ),
      ),
    );
  }
}
