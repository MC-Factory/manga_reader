// DATOS · Ejemplo
// Datos de muestra para ver las pantallas. Se reemplazan por los reales
// sin tocar ningún bloque.

import 'package:flutter/widgets.dart';

class Manga {
  const Manga({
    required this.id,
    required this.title,
    required this.chapters,
    required this.current,
    required this.color,
    this.lists = const [],
  });

  final int id;
  final String title;
  final int chapters;
  final int current;
  final Color color;
  final List<String> lists;
}

const sampleMangas = <Manga>[
  Manga(id: 0, title: 'Hoshi no Michi', chapters: 24, current: 12, color: Color(0xFFD9CBEF), lists: ['fav', 'read']),
  Manga(id: 1, title: 'Umi to Kaze', chapters: 52, current: 48, color: Color(0xFFC6E3E0), lists: ['read']),
  Manga(id: 2, title: 'Kuro Neko', chapters: 9, current: 5, color: Color(0xFFF0D9C8), lists: ['fav', 'later']),
  Manga(id: 3, title: 'Tsuki Gari', chapters: 31, current: 1, color: Color(0xFFCFD5EE), lists: ['later']),
];

const sampleLists = <(String, String)>[
  ('all', 'Todo'),
  ('fav', 'Favoritos'),
  ('read', 'Leyendo'),
  ('later', 'Pendientes'),
];
