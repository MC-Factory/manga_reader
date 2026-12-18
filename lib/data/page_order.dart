// DATA · Page order
// Compares file names the way people expect: numbers inside the names
// are compared as numbers ("page2" before "page10"), case is ignored.

int naturalCompare(String a, String b) {
  final x = a.toLowerCase();
  final y = b.toLowerCase();
  var i = 0;
  var j = 0;
  while (i < x.length && j < y.length) {
    final cx = x.codeUnitAt(i);
    final cy = y.codeUnitAt(j);
    if (_digit(cx) && _digit(cy)) {
      var ei = i;
      var ej = j;
      while (ei < x.length && _digit(x.codeUnitAt(ei))) {
        ei++;
      }
      while (ej < y.length && _digit(y.codeUnitAt(ej))) {
        ej++;
      }
      final nx = BigInt.parse(x.substring(i, ei));
      final ny = BigInt.parse(y.substring(j, ej));
      final c = nx.compareTo(ny);
      if (c != 0) return c;
      i = ei;
      j = ej;
    } else {
      if (cx != cy) return cx.compareTo(cy);
      i++;
      j++;
    }
  }
  final rest = (x.length - i).compareTo(y.length - j);
  return rest != 0 ? rest : a.compareTo(b);
}

bool _digit(int c) => c >= 0x30 && c <= 0x39;

/// True for the image types a chapter can use.
bool isImageName(String name) {
  final n = name.toLowerCase();
  return n.endsWith('.jpg') || n.endsWith('.jpeg') || n.endsWith('.png') || n.endsWith('.webp') || n.endsWith('.gif');
}
