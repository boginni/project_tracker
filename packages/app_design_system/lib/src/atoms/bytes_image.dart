import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

class BytesImage extends MemoryImage {
  const BytesImage(super.bytes, {super.scale});

  @override
  Future<BytesImage> obtainKey(ImageConfiguration configuration) {
    return SynchronousFuture<BytesImage>(this);
  }

  @override
  bool operator ==(Object other) {
    return other is BytesImage &&
        other.scale == scale &&
        (identical(other.bytes, bytes) || _sameBytes(other.bytes, bytes));
  }

  @override
  int get hashCode => Object.hash(bytes.length, _sampleHash(bytes), scale);

  static bool _sameBytes(Uint8List firstBytes, Uint8List secondBytes) {
    if (firstBytes.length != secondBytes.length) {
      return false;
    }

    for (var i = 0; i < firstBytes.length; i++) {
      if (firstBytes[i] != secondBytes[i]) {
        return false;
      }
    }

    return true;
  }

  static int _sampleHash(Uint8List bytes) {
    final step = bytes.length ~/ 64 + 1;
    var hash = 0;

    for (var i = 0; i < bytes.length; i += step) {
      hash = 0x1fffffff & (hash * 31 + bytes[i]);
    }

    return hash;
  }
}
