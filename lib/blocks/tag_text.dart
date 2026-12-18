// BLOCK · TagText
// A short bold label in the accent color, for example "Reading".

import 'package:flutter/widgets.dart';

import '../base/style.dart';

class TagText extends StatelessWidget {
  const TagText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    return Text(text, style: s.caption.copyWith(fontSize: 12, fontWeight: FontWeight.w700, color: s.accent));
  }
}
