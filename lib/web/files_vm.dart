// WEB · Files outside the browser (tests on the Dart VM).

import 'dart:typed_data';

import 'files.dart';

Future<List<PickedFile>> pickFiles({required String accept, required bool multiple}) async => const [];

Future<Uint8List> shrinkImage(Uint8List bytes, {required int maxSide, required double quality, required bool onlyIfLarger}) async =>
    bytes;
