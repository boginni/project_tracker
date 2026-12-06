import 'package:error_handler_with_result/error_handler_with_result.dart';

abstract interface class TrackerWatchRepository {
  Stream<Result<void>> watchChanges();
}
