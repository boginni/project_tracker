import 'secret_file_status_enum.dart';

class SecretFileEntity {
  const SecretFileEntity({required this.path, required this.status});

  final String path;
  final SecretFileStatusEnum status;
}
