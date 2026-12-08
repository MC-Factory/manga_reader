// BLOQUE · SearchField
// Campo de búsqueda en pastilla. `trailing` admite acciones (filtro, +).

import 'package:flutter/material.dart';

import '../base/style.dart';

class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.onChanged,
    this.controller,
    this.placeholder = 'Buscar',
    this.semanticLabel = 'Buscar',
  });

  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  final String placeholder;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    return Container(
      height: 48,
      padding: EdgeInsets.symmetric(horizontal: s.s4),
      decoration: ShapeDecoration(
        color: s.surface,
        shape: StadiumBorder(side: BorderSide(color: s.line)),
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded, size: 20, color: s.muted),
          SizedBox(width: s.s2),
          Expanded(
            child: Semantics(
              label: semanticLabel,
              textField: true,
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                cursorColor: s.accent,
                style: s.body.copyWith(fontSize: 17),
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  hintText: placeholder,
                  hintStyle: s.body.copyWith(fontSize: 17, color: s.muted),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
