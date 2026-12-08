// BLOQUE · EdgeFade
// Atenúa el contenido que pasa por debajo de las barras de arriba y abajo
// (efecto de borde al hacer scroll). Envuelve cualquier lista.

import 'package:flutter/widgets.dart';

class EdgeFade extends StatelessWidget {
  const EdgeFade({super.key, required this.child, this.top = 100, this.bottom = 110});

  final Widget child;
  final double top;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) {
        final h = rect.height <= 0 ? 1.0 : rect.height;
        final t = (top / h).clamp(0.0, 0.5);
        final b = (bottom / h).clamp(0.0, 0.5);
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [Color(0x40000000), Color(0xFF000000), Color(0xFF000000), Color(0x4D000000)],
          stops: [0, t, 1 - b, 1],
        ).createShader(rect);
      },
      child: child,
    );
  }
}
