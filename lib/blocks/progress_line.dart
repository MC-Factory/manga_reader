// BLOQUE · ProgressLine
// Barra de progreso fina. `reverse` la llena de derecha a izquierda
// (lectura estilo manga).

import 'package:flutter/widgets.dart';

import '../base/style.dart';

class ProgressLine extends StatelessWidget {
  const ProgressLine({super.key, required this.value, this.reverse = false, this.height = 4});

  /// 0.0 a 1.0
  final double value;
  final bool reverse;
  final double height;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    final v = value.clamp(0.0, 1.0);
    return Semantics(
      value: '${(v * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: s.track),
              FractionallySizedBox(
                alignment: reverse ? Alignment.centerRight : Alignment.centerLeft,
                widthFactor: v,
                child: ColoredBox(color: s.accent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
