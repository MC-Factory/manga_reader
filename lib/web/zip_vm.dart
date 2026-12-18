// WEB · ZIP inflate on the Dart VM (tests).

import 'dart:io';
import 'dart:typed_data';

Future<Uint8List> inflateRaw(Uint8List data) async => Uint8List.fromList(ZLibDecoder(raw: true).convert(data));
