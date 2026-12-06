import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/failures/tracker_failures.dart';

String layerFailureText(BuildContext context, Failure failure) {
  return switch (failure) {
    TemplateNotFoundFailure() => context.l10n.template_folder_not_found,
    LayerAlreadyExistsFailure(:final id) => context.l10n.x_already_exists(id),
    InvalidProjectNameFailure() => context.l10n.name_cannot_be_empty,
    _ => context.l10n.unknown_error,
  };
}
