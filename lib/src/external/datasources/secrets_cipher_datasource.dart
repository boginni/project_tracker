import 'package:cryptography/cryptography.dart';

import '../../domain/failures/tracker_failures.dart';
import '../dto/models/records/encrypted_secret_record.dart';

class SecretsCipherDatasource {
  const SecretsCipherDatasource(this.algorithm);

  final AesGcm algorithm;

  Future<List<int>> newKey() async {
    final secretKey = await algorithm.newSecretKey();

    return secretKey.extractBytes();
  }

  Future<EncryptedSecretRecord> encrypt(
    List<int> clearText,
    List<int> keyBytes,
  ) async {
    final box = await algorithm.encrypt(
      clearText,
      secretKey: SecretKey(keyBytes),
    );

    return EncryptedSecretRecord(
      nonce: box.nonce,
      cipherText: box.cipherText,
      mac: box.mac.bytes,
    );
  }

  /// Throws [SecretsWrongKeyFailure] when [keyBytes] did not encrypt [secret].
  Future<List<int>> decrypt(
    EncryptedSecretRecord secret,
    List<int> keyBytes,
  ) async {
    try {
      return await algorithm.decrypt(
        SecretBox(secret.cipherText, nonce: secret.nonce, mac: Mac(secret.mac)),
        secretKey: SecretKey(keyBytes),
      );
    } on SecretBoxAuthenticationError catch (error, stackTrace) {
      throw SecretsWrongKeyFailure(stackTrace, error);
    }
  }
}
