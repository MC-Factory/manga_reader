// BLOCK · SwatchPicker
// Row of color circles; the selected one has a ring. Selects by position.

import 'package:flutter/widgets.dart';

import '../base/pressable.dart';
import '../base/style.dart';

class Swatch {
  const Swatch(this.color, this.label, {this.gradient, this.icon});
  final Color color;
  final String label;

  /// Painted instead of the color while not selected (for a free color).
  final Gradient? gradient;

  /// Shown over the gradient.
  final IconData? icon;
}

class SwatchPicker extends StatelessWidget {
  const SwatchPicker({
    super.key,
    required this.swatches,
    required this.selected,
    required this.onChanged,
  });

  final List<Swatch> swatches;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 52.0 * swatches.length),
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [for (var i = 0; i < swatches.length; i++) _circle(s, i)],
          ),
        ),
      ),
    );
  }

  Widget _circle(StyleData s, int i) {
    final w = swatches[i];
    final on = i == selected;
    return Pressable(
      semanticLabel: w.label,
      selected: on,
      onPressed: () => onChanged(i),
      child: SizedBox.square(
        dimension: 44,
        child: Center(
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: w.color,
              gradient: on ? null : w.gradient,
              shape: BoxShape.circle,
              border: on ? Border.all(color: s.bg, width: 2) : null,
              boxShadow: on ? [BoxShadow(color: w.color, spreadRadius: 2)] : null,
            ),
            child: on || w.icon == null ? null : Icon(w.icon, size: 16, color: const Color(0xFFFFFFFF)),
          ),
        ),
      ),
    );
  }
}
