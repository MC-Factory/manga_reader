// BLOCK · CircleIconButton
// Round icon-only button. `semanticLabel` is required
// so screen readers know what it does.

import 'package:flutter/widgets.dart';

import '../base/pressable.dart';
import '../base/style.dart';

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.active = false,
    this.filled = false,
    this.size = 44,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;

  /// Shows the active state with the accent color.
  final bool active;

  /// Surface background with a thin line (floating button).
  final bool filled;
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    final Color bg = active ? s.accent : (filled ? s.surface : const Color(0x00000000));
    final Color fg = active ? s.onAccent : s.fg;
    return Pressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      selected: active,
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: bg,
            shape: CircleBorder(side: filled && !active ? BorderSide(color: s.line) : BorderSide.none),
          ),
          child: Icon(icon, size: size * 0.45, color: fg),
        ),
      ),
    );
  }
}
