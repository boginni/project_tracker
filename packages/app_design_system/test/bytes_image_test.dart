import 'dart:typed_data';

import 'package:app_design_system/app_design_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'given two byte arrays with the same content when comparing images then they are equal, and different content is not',
    () {
      final a = BytesImage(Uint8List.fromList([1, 2, 3]));
      final b = BytesImage(Uint8List.fromList([1, 2, 3]));
      final c = BytesImage(Uint8List.fromList([1, 2, 4]));

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
    },
  );
}
