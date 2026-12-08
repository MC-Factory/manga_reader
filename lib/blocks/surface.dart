// BLOQUE · Surface
// Panel plano con color de superficie y una línea fina.
// Uso: barras, paneles, tarjetas.

import 'package:flutter/widgets.dart';

import '../base/style.dart';

class Surface extends StatelessWidget {
  const Surface({
    super.key,
    required this.child,
    this.padding,
    this.radius,
    this.color,
    this.outlined = true,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? radius;
  final Color? color;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: color ?? s.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius ?? s.rLarge),
          side: outlined ? BorderSide(color: s.line) : BorderSide.none,
        ),
      ),
      child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
    );
  }
}
