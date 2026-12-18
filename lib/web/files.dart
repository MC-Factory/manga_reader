// WEB · Files
// Choose files with the system picker (Photos, Files) and shrink images
// before keeping them. Outside a browser there is nothing to pick and
// images are returned unchanged.

import 'dart:typed_data';

import 'files_vm.dart' if (dart.library.js_interop) 'files_browser.dart' as impl;

class PickedFile {
  const PickedFile(this.name, this.type, this.bytes);

  final String name;
  final String type;
  final Uint8List bytes;
}

/// Opens the system picker. Returns an empty list if the user cancels.
Future<List<PickedFile>> pickFiles({String accept = '*/*', bool multiple = false}) =>
    impl.pickFiles(accept: accept, multiple: multiple);

/// Redraws an image so its long side is at most [maxSide] px and returns
/// it as JPEG. With [onlyIfLarger], an image that already fits is returned
/// as it is. On any error it returns the original bytes.
Future<Uint8List> shrinkImage(Uint8List bytes, {int maxSide = 1200, double quality = 0.85, bool onlyIfLarger = false}) =>
    impl.shrinkImage(bytes, maxSide: maxSide, quality: quality, onlyIfLarger: onlyIfLarger);
