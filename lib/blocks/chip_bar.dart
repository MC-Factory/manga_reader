// BLOCK · ChipBar
// Horizontal row of filters. One selected at a time.

import 'package:flutter/widgets.dart';

import '../base/pressable.dart';
import '../base/style.dart';

class ChipOption<T> {
  const ChipOption(this.value, this.label);
  final T value;
  final String label;
}

class ChipBar<T> extends StatelessWidget {
  const ChipBar({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.padding = EdgeInsets.zero,
  });

  final List<ChipOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (final o in options)
            Pressable(
              selected: o.value == value,
              onPressed: () => onChanged(o.value),
              // Center keeps the chip at 36 px inside the 44 px touch target.
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Container(
                  height: 36,
                  margin: EdgeInsets.only(right: s.s1),
                  padding: EdgeInsets.symmetric(horizontal: s.s4 - 2),
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    color: o.value == value ? s.accent : const Color(0x00000000),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(o.label, style: s.label.copyWith(color: o.value == value ? s.onAccent : s.fg)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
