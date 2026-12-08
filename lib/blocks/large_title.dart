// BLOQUE · LargeTitle
// Título grande de pantalla (estilo iOS) con subtítulo opcional.

import 'package:flutter/widgets.dart';

import '../base/style.dart';

class LargeTitle extends StatelessWidget {
  const LargeTitle(this.text, {super.key, this.subtitle});

  final String text;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: s.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(text, style: s.largeTitle)),
          if (subtitle != null) ...[
            SizedBox(height: s.s1),
            Text(subtitle!, style: s.caption.copyWith(fontSize: 15)),
          ],
        ],
      ),
    );
  }
}
