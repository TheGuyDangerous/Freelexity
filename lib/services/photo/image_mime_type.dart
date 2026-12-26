import 'dart:typed_data';

String? mimeTypeForBytes(Uint8List bytes) {
  if (_startsWith(bytes, const [0xFF, 0xD8, 0xFF])) return 'image/jpeg';
  if (_startsWith(bytes, const [
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
  ])) {
    return 'image/png';
  }
  if (_startsWith(bytes, 'GIF8'.codeUnits)) return 'image/gif';
  if (_startsWith(bytes, 'RIFF'.codeUnits) &&
      _startsWith(bytes, 'WEBP'.codeUnits, offset: 8)) {
    return 'image/webp';
  }
  if (_startsWith(bytes, 'ftyp'.codeUnits, offset: 4) && bytes.length >= 12) {
    return _mimeTypeForBrand(String.fromCharCodes(bytes.sublist(8, 12)));
  }
  return null;
}

String mimeTypeForPath(String path) {
  final dot = path.lastIndexOf('.');
  final extension = dot < 0 ? '' : path.substring(dot + 1).toLowerCase();
  return switch (extension) {
    'png' => 'image/png',
    'webp' => 'image/webp',
    'gif' => 'image/gif',
    'heic' => 'image/heic',
    'heif' => 'image/heif',
    _ => 'image/jpeg',
  };
}

String? _mimeTypeForBrand(String brand) {
  return switch (brand) {
    'heic' || 'heix' || 'hevc' || 'hevx' => 'image/heic',
    'mif1' || 'msf1' || 'heif' => 'image/heif',
    _ => null,
  };
}

bool _startsWith(Uint8List bytes, List<int> signature, {int offset = 0}) {
  if (bytes.length < offset + signature.length) return false;
  for (var i = 0; i < signature.length; i++) {
    if (bytes[offset + i] != signature[i]) return false;
  }
  return true;
}
