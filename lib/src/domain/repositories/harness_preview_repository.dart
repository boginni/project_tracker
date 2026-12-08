import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/harness_preview_request_entity.dart';

abstract interface class HarnessPreviewRepository {
  Future<Result<HarnessPreviewRequestEntity>> requestPreview(
    String projectName,
  );

  Future<Result<void>> applyPreview(String projectName);

  Future<Result<void>> discardPreview(String projectName);
}
