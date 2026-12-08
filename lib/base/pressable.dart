// BASE · Pressable
// Comportamiento de toque compartido: encoge un poco al presionar y
// expone semántica de botón. No dibuja nada; el bloque decide cómo se ve.

import 'package:flutter/widgets.dart';

class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onPressed,
    this.semanticLabel,
    this.selected,
    this.minSize = 44,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final bool? selected;
  final double minSize;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onPressed == null || _down == v) return;
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onPressed,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: widget.minSize, minHeight: widget.minSize),
          child: AnimatedScale(
            scale: _down && !reduceMotion ? 0.95 : 1,
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            child: AnimatedOpacity(
              opacity: enabled ? 1 : 0.45,
              duration: const Duration(milliseconds: 160),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
