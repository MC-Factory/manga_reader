// BLOQUE · Notice
// Aviso breve en el color principal (por ejemplo, "Capítulo guardado").

import 'package:flutter/widgets.dart';

import '../base/style.dart';

class Notice extends StatelessWidget {
  const Notice(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: s.s4, vertical: s.s3),
        decoration: BoxDecoration(color: s.accent, borderRadius: BorderRadius.circular(s.rMedium - 2)),
        child: Text(text, style: s.label.copyWith(color: s.onAccent)),
      ),
    );
  }
}
