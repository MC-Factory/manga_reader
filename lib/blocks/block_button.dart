// BLOQUE · BlockButton
// Botón con texto (e icono opcional).
//   primary   → relleno con el color principal
//   secondary → relleno suave
//   plain     → solo texto en color principal

import 'package:flutter/widgets.dart';

import '../base/pressable.dart';
import '../base/style.dart';

enum BlockButtonKind { primary, secondary, plain }

class BlockButton extends StatelessWidget {
  const BlockButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = BlockButtonKind.primary,
    this.expand = false,
    this.height = 48,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final BlockButtonKind kind;
  final bool expand;
  final double height;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    final (Color bg, Color fg) = switch (kind) {
      BlockButtonKind.primary => (s.accent, s.onAccent),
      BlockButtonKind.secondary => (s.soft, s.fg),
      BlockButtonKind.plain => (const Color(0x00000000), s.accent),
    };
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, size: 20, color: fg), SizedBox(width: s.s2)],
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: s.label.copyWith(fontSize: 16, color: fg))),
      ],
    );
    return Pressable(
      onPressed: onPressed,
      child: Container(
        height: height,
        width: expand ? double.infinity : null,
        padding: EdgeInsets.symmetric(horizontal: s.s5),
        alignment: Alignment.center,
        decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
        child: content,
      ),
    );
  }
}
