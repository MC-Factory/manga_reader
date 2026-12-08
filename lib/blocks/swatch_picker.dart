// BLOQUE · SwatchPicker
// Círculos de color; el elegido lleva un anillo.

import 'package:flutter/widgets.dart';

import '../base/pressable.dart';
import '../base/style.dart';

class Swatch {
  const Swatch(this.color, this.label);
  final Color color;
  final String label;
}

class SwatchPicker extends StatelessWidget {
  const SwatchPicker({
    super.key,
    required this.swatches,
    required this.selected,
    required this.onChanged,
  });

  final List<Swatch> swatches;
  final Color selected;
  final ValueChanged<Color> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    return Wrap(
      spacing: s.s1,
      runSpacing: s.s1,
      children: [
        for (final w in swatches)
          Pressable(
            semanticLabel: w.label,
            selected: w.color == selected,
            onPressed: () => onChanged(w.color),
            child: SizedBox.square(
              dimension: 44,
              child: Center(
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: w.color,
                    shape: BoxShape.circle,
                    border: w.color == selected ? Border.all(color: s.bg, width: 2) : null,
                    boxShadow: w.color == selected ? [BoxShadow(color: w.color, spreadRadius: 2)] : null,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
