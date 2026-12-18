// WEB · ZIP
// Reads the images of a ZIP or CBZ file, on the device and without any
// package: the central directory is parsed here, and deflated entries
// are inflated by the browser (DecompressionStream) or, on the Dart VM,
// by dart:io.

import 'dart:typed_data';

import '../data/page_order.dart';
import 'zip_vm.dart' if (dart.library.js_interop) 'zip_browser.dart' as impl;

class ZipImage {
  const ZipImage(this.name, this.bytes);

  /// Path inside the archive, for example "ch01/p002.jpg".
  final String name;
  final Uint8List bytes;
}

class ZipException implements Exception {
  const ZipException(this.message);
  final String message;
  @override
  String toString() => 'ZipException: $message';
}

/// The images in [zip], sorted by name in natural order. Folders, hidden
/// files, `__MACOSX` and anything that is not an image are skipped.
Future<List<ZipImage>> readZipImages(Uint8List zip) async {
  final data = ByteData.sublistView(zip);
  int u16(int o) => data.getUint16(o, Endian.little);
  int u32(int o) => data.getUint32(o, Endian.little);

  // End of central directory: last 22 bytes plus an optional comment.
  var end = -1;
  for (var i = zip.length - 22; i >= 0 && i >= zip.length - 22 - 0xFFFF; i--) {
    if (u32(i) == 0x06054b50) {
      end = i;
      break;
    }
  }
  if (end < 0) throw const ZipException('Not a ZIP file');
  final count = u16(end + 10);
  var p = u32(end + 16);

  final images = <ZipImage>[];
  for (var n = 0; n < count; n++) {
    if (p + 46 > zip.length || u32(p) != 0x02014b50) throw const ZipException('Broken central directory');
    final flags = u16(p + 8);
    final method = u16(p + 10);
    final size = u32(p + 20);
    final nameLen = u16(p + 28);
    final extraLen = u16(p + 30);
    final commentLen = u16(p + 32);
    final local = u32(p + 42);
    final name = String.fromCharCodes(zip, p + 46, p + 46 + nameLen);
    p += 46 + nameLen + extraLen + commentLen;

    final base = name.split('/').last;
    final skip = name.endsWith('/') ||
        name.startsWith('__MACOSX/') ||
        name.contains('/__MACOSX/') ||
        base.startsWith('.') ||
        !isImageName(base) ||
        flags & 1 == 1; // encrypted
    if (skip) continue;

    if (u32(local) != 0x04034b50) throw const ZipException('Broken entry');
    final start = local + 30 + u16(local + 26) + u16(local + 28);
    final raw = Uint8List.sublistView(zip, start, start + size);
    final bytes = switch (method) {
      0 => Uint8List.fromList(raw),
      8 => await impl.inflateRaw(raw),
      _ => throw ZipException('Unsupported compression ($method) in $name'),
    };
    images.add(ZipImage(name, bytes));
  }
  images.sort((a, b) => naturalCompare(a.name, b.name));
  return images;
}
