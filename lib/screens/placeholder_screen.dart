// PANTALLA · Pendiente
// Marcador para pantallas que aún no se construyen (Inicio, Crear).

import 'package:flutter/widgets.dart';

import '../base/style.dart';
import '../blocks/large_title.dart';

class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title, required this.note});

  final String title;
  final String note;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    final pad = MediaQuery.paddingOf(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(s.s4, pad.top + s.s4, s.s4, pad.bottom + 100),
      children: [
        LargeTitle(title),
        Text(note, style: s.caption.copyWith(fontSize: 15)),
      ],
    );
  }
}
