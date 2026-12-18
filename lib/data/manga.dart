// DATA · Manga
// A manga as the app keeps it on the device. Plain data: it knows how to
// turn itself into JSON and back, nothing about screens or storage.

import 'package:flutter/widgets.dart';

class Manga {
  const Manga({
    required this.id,
    required this.title,
    this.cover,
    this.chapters = 0,
    this.current = 0,
    this.page = 0,
    this.lists = const [],
    this.created = 0,
    this.updated = 0,
  });

  final String id;
  final String title;

  /// Id of the cover image in storage, or null without a cover.
  final String? cover;

  /// Number of chapters; the app fills it from the stored chapters.
  final int chapters;

  /// Number of the chapter being read; 0 when none.
  final int current;

  /// Page index (0 = first) reached in the [current] chapter.
  final int page;
  final List<String> lists;

  /// Milliseconds since epoch.
  final int created;
  final int updated;

  /// Flat placeholder color for a manga without a cover; always the same
  /// for the same manga.
  Color get color => _palette[id.codeUnits.fold<int>(0, (h, c) => (h * 31 + c) & 0x7fffffff) % _palette.length];

  static const _palette = [
    Color(0xFFD9CBEF),
    Color(0xFFC6E3E0),
    Color(0xFFF0D9C8),
    Color(0xFFCFD5EE),
    Color(0xFFF2D0DA),
    Color(0xFFD6E8C9),
  ];

  Manga copyWith({String? title, String? cover, bool removeCover = false, int? chapters, int? current, int? page, int? updated}) => Manga(
        id: id,
        title: title ?? this.title,
        cover: removeCover ? null : (cover ?? this.cover),
        chapters: chapters ?? this.chapters,
        current: current ?? this.current,
        page: page ?? this.page,
        lists: lists,
        created: created,
        updated: updated ?? this.updated,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'cover': cover,
        'chapters': chapters,
        'current': current,
        'page': page,
        'lists': lists,
        'created': created,
        'updated': updated,
      };

  /// Null when the record is broken (no id or title).
  static Manga? fromJson(Map<String, Object?> j) {
    final id = j['id'];
    final title = j['title'];
    if (id is! String || title is! String) return null;
    int n(Object? v) => v is int ? v : 0;
    final cover = j['cover'];
    final lists = j['lists'];
    return Manga(
      id: id,
      title: title,
      cover: cover is String ? cover : null,
      chapters: n(j['chapters']),
      current: n(j['current']),
      page: n(j['page']),
      lists: lists is List ? [for (final l in lists) if (l is String) l] : const [],
      created: n(j['created']),
      updated: n(j['updated']),
    );
  }
}

/// Library filters. User-defined lists come with R12.
const mangaLists = <(String, String)>[
  ('all', 'All'),
  ('fav', 'Favorites'),
  ('read', 'Reading'),
  ('later', 'To read'),
];
