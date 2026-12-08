// BLOCK · FloatingTabBar
// Floating icon-only bottom bar. The active tab
// is filled with the accent color.

import 'package:flutter/widgets.dart';

import '../base/pressable.dart';
import '../base/style.dart';

class TabItem {
  const TabItem(this.icon, this.label);
  final IconData icon;

  /// Not displayed; read by screen readers.
  final String label;
}

class FloatingTabBar extends StatelessWidget {
  const FloatingTabBar({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
  });

  final List<TabItem> items;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: ShapeDecoration(
        color: s.surface,
        shape: StadiumBorder(side: BorderSide(color: s.line)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++)
            Pressable(
              semanticLabel: items[i].label,
              selected: i == index,
              onPressed: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 64,
                height: 48,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: ShapeDecoration(
                  color: i == index ? s.accent : const Color(0x00000000),
                  shape: const StadiumBorder(),
                ),
                child: Icon(items[i].icon, size: 22, color: i == index ? s.onAccent : s.fg),
              ),
            ),
        ],
      ),
    );
  }
}
