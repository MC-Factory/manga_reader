// BLOQUE · SectionLabel
// Título pequeño en gris encima de un grupo. `trailing` para acciones.

import 'package:flutter/widgets.dart';

import '../base/style.dart';

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(s.s4, 0, 0, s.s1 + 2),
      child: Row(
        children: [
          Expanded(child: Semantics(header: true, child: Text(text, style: s.section))),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
