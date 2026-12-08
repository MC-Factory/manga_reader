// BLOQUE · Segmented
// Control segmentado: elige una opción entre pocas (2–4).

import 'package:flutter/widgets.dart';

import '../base/pressable.dart';
import '../base/style.dart';

class SegmentOption<T> {
  const SegmentOption(this.value, this.label);
  final T value;
  final String label;
}

class Segmented<T> extends StatelessWidget {
  const Segmented({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<SegmentOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: ShapeDecoration(color: s.soft, shape: const StadiumBorder()),
      child: Row(
        children: [
          for (final o in options)
            Expanded(
              child: Pressable(
                selected: o.value == value,
                onPressed: () => onChanged(o.value),
                minSize: 40,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 40,
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    color: o.value == value ? s.accent : const Color(0x00000000),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    o.label,
                    overflow: TextOverflow.ellipsis,
                    style: s.label.copyWith(color: o.value == value ? s.onAccent : s.fg),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
