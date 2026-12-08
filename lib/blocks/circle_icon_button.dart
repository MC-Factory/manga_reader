// BLOQUE · CircleIconButton
// Botón redondo solo con icono. `semanticLabel` es obligatorio
// para que los lectores de pantalla sepan qué hace.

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

  /// Muestra el estado activo con el color principal.
  final bool active;

  /// Fondo de superficie con línea fina (botón flotante).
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
