import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/data/page_order.dart';
import 'package:manga_reader/web/zip.dart';

/// Builds a ZIP: each entry is stored, or deflated when [deflate] says so.
Uint8List buildZip(List<(String, List<int>, bool)> entries) {
  final out = BytesBuilder();
  final central = BytesBuilder();
  void u16(BytesBuilder b, int v) => b.add([v & 0xFF, v >> 8 & 0xFF]);
  void u32(BytesBuilder b, int v) => b.add([v & 0xFF, v >> 8 & 0xFF, v >> 16 & 0xFF, v >> 24 & 0xFF]);
  for (final (name, data, deflate) in entries) {
    final body = deflate ? ZLibEncoder(raw: true).convert(data) : data;
    final offset = out.length;
    final n = name.codeUnits;
    u32(out, 0x04034b50);
    u16(out, 20);
    u16(out, 0);
    u16(out, deflate ? 8 : 0);
    u32(out, 0);
    u32(out, 0); // crc (not checked)
    u32(out, body.length);
    u32(out, data.length);
    u16(out, n.length);
    u16(out, 0);
    out.add(n);
    out.add(body);

    u32(central, 0x02014b50);
    u16(central, 20);
    u16(central, 20);
    u16(central, 0);
    u16(central, deflate ? 8 : 0);
    u32(central, 0);
    u32(central, 0);
    u32(central, body.length);
    u32(central, data.length);
    u16(central, n.length);
    u16(central, 0);
    u16(central, 0);
    u16(central, 0);
    u16(central, 0);
    u32(central, 0);
    u32(central, offset);
    central.add(n);
  }
  final dirOffset = out.length;
  final dir = central.toBytes();
  out.add(dir);
  u32(out, 0x06054b50);
  u16(out, 0);
  u16(out, 0);
  u16(out, entries.length);
  u16(out, entries.length);
  u32(out, dir.length);
  u32(out, dirOffset);
  u16(out, 0);
  return out.toBytes();
}

void main() {
  test('Natural order compares numbers as numbers and ignores case', () {
    final names = ['p10.jpg', 'P2.jpg', 'p1.jpg', 'cover.png', 'p02b.jpg'];
    names.sort(naturalCompare);
    expect(names, ['cover.png', 'p1.jpg', 'P2.jpg', 'p02b.jpg', 'p10.jpg']);
  });

  test('ZIP: images only, stored and deflated, in natural order', () async {
    final big = List<int>.generate(5000, (i) => i % 7);
    final zip = buildZip([
      ('ch1/p10.png', big, true),
      ('ch1/p2.jpg', [1, 2, 3], false),
      ('ch1/', [], false),
      ('__MACOSX/ch1/._p2.jpg', [9], false),
      ('ch1/.hidden.png', [9], false),
      ('notes.txt', [9], false),
    ]);
    final images = await readZipImages(zip);
    expect([for (final i in images) i.name], ['ch1/p2.jpg', 'ch1/p10.png']);
    expect(images[0].bytes, [1, 2, 3]);
    expect(images[1].bytes, big);
  });

  test('ZIP: something that is not a ZIP fails clearly', () {
    expect(readZipImages(Uint8List.fromList(List.filled(40, 1))), throwsA(isA<ZipException>()));
  });
}
