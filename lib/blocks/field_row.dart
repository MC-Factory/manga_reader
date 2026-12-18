// BLOCK · FieldRow
// A panel with a label on the left and a text field on the right,
// for example "Name   Title of the manga".

import 'package:flutter/material.dart';

import '../base/style.dart';

class FieldRow extends StatelessWidget {
  const FieldRow({
    super.key,
    required this.label,
    required this.controller,
    this.placeholder = '',
    this.onChanged,
    this.numeric = false,
  });

  final String label;
  final TextEditingController controller;
  final String placeholder;
  final ValueChanged<String>? onChanged;

  /// Shows the number keyboard.
  final bool numeric;

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: EdgeInsets.symmetric(horizontal: s.s4),
      decoration: ShapeDecoration(
        color: s.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(s.rLarge),
          side: BorderSide(color: s.line),
        ),
      ),
      child: Row(
        children: [
          Text(label, style: s.body),
          SizedBox(width: s.s3),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textAlign: TextAlign.right,
              textCapitalization: TextCapitalization.sentences,
              keyboardType: numeric ? TextInputType.number : TextInputType.text,
              style: s.body,
              cursorColor: s.accent,
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: placeholder,
                hintStyle: s.body.copyWith(color: s.muted),
                semanticCounterText: label,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
