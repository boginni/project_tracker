import 'dart:convert';

import 'records/encrypted_secret_record.dart';

/// An [EncryptedSecretRecord] as a document in a project's `secrets`.
///
/// QUIRK: [SecretModel.fromFirestore] reads a missing field as empty.
class SecretModel {
  const SecretModel({required this.path, required this.secret});

  factory SecretModel.fromFirestore(Map<String, dynamic> document) {
    final fields = document['fields'] as Map<String, dynamic>? ?? const {};

    String text(String fieldName) {
      final typedValue = fields[fieldName];
      final string = typedValue is Map<String, dynamic>
          ? typedValue['stringValue']
          : null;

      return string is String ? string : '';
    }

    List<int> bytes(String fieldName) {
      final encoded = text(fieldName);
      final isBase64 =
          encoded.length % 4 == 0 &&
          RegExp(r'^[A-Za-z0-9+/]*={0,2}$').hasMatch(encoded);

      return isBase64 ? base64Decode(encoded) : const [];
    }

    return SecretModel(
      path: text('path'),
      secret: EncryptedSecretRecord(
        nonce: bytes('nonce'),
        cipherText: bytes('cipherText'),
        mac: bytes('mac'),
      ),
    );
  }

  final String path;
  final EncryptedSecretRecord secret;

  /// The document id: [path] in URL-safe base64, since ids can't hold `/`.
  String get documentId =>
      base64Url.encode(utf8.encode(path)).replaceAll('=', '');

  Map<String, dynamic> toFirestore() {
    return {
      'path': {'stringValue': path},
      'nonce': {'stringValue': base64Encode(secret.nonce)},
      'cipherText': {'stringValue': base64Encode(secret.cipherText)},
      'mac': {'stringValue': base64Encode(secret.mac)},
      'savedAt': {
        'timestampValue': DateTime.now().toUtc().toIso8601String(),
      },
    };
  }
}
