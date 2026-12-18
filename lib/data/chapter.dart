// DATA · Chapter
// A chapter of a manga: its number, optional title and the ids of its
// page images in storage. Plain data with JSON for storage.

class Chapter {
  const Chapter({
    required this.id,
    required this.mangaId,
    required this.number,
    this.title = '',
    this.pages = const [],
    this.created = 0,
  });

  final String id;
  final String mangaId;
  final int number;
  final String title;

  /// Ids of the page images in storage, in reading order.
  final List<String> pages;

  /// Milliseconds since epoch.
  final int created;

  /// "Chapter 3" or "Chapter 3 · The storm".
  String get label => title.isEmpty ? 'Chapter $number' : 'Chapter $number · $title';

  Map<String, Object?> toJson() => {
        'id': id,
        'mangaId': mangaId,
        'number': number,
        'title': title,
        'pages': pages,
        'created': created,
      };

  /// Null when the record is broken (no id, manga or number).
  static Chapter? fromJson(Map<String, Object?> j) {
    final id = j['id'];
    final mangaId = j['mangaId'];
    final number = j['number'];
    if (id is! String || mangaId is! String || number is! int) return null;
    final title = j['title'];
    final pages = j['pages'];
    final created = j['created'];
    return Chapter(
      id: id,
      mangaId: mangaId,
      number: number,
      title: title is String ? title : '',
      pages: pages is List ? [for (final p in pages) if (p is String) p] : const [],
      created: created is int ? created : 0,
    );
  }
}
