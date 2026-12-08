// BLOCK · Segmented
// Segmented control: pick one option among a few (2–4).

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
    this.height = 44,
    this.track = true,
  });

  final List<SegmentOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final double height;

  /// Soft background behind the options. Turn it off inside a panel.
  final bool track;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    return Container(
      padding: track ? const EdgeInsets.all(3) : null,
      decoration: track ? ShapeDecoration(color: s.soft, shape: const StadiumBorder()) : null,
      child: Row(
        children: [
          for (final o in options)
            Expanded(
              child: Pressable(
                selected: o.value == value,
                onPressed: () => onChanged(o.value),
                child: AnimatedContainer(
                  duration: motion(context, 180),
                  height: height,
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
