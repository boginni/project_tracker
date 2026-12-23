import 'package:error_handler_with_result/error_handler_with_result.dart';

class SecretsTransferEntity {
  const SecretsTransferEntity({
    required this.projectName,
    this.fileCount = 0,
    this.failure,
  });

  final String projectName;
  final int fileCount;
  final Failure? failure;

  bool get isSuccess => failure == null;
}
