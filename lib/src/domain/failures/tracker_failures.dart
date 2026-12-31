import 'package:error_handler_with_result/error_handler_with_result.dart';

class ProjectFolderNotFoundFailure extends Failure {
  const ProjectFolderNotFoundFailure(this.path, super.stackTrace);

  final String path;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'ProjectFolderNotFoundFailure: $path';
}

class ProjectAlreadyTrackedFailure extends Failure {
  const ProjectAlreadyTrackedFailure(this.name, super.stackTrace);

  final String name;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'ProjectAlreadyTrackedFailure: $name';
}

class ProjectNotFoundFailure extends Failure {
  const ProjectNotFoundFailure(this.name, super.stackTrace);

  final String name;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'ProjectNotFoundFailure: $name';
}

class PrincipleNotFoundFailure extends Failure {
  const PrincipleNotFoundFailure(this.id, super.stackTrace);

  final String id;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'PrincipleNotFoundFailure: $id';
}

class InvalidProjectNameFailure extends Failure {
  const InvalidProjectNameFailure(this.name, super.stackTrace);

  final String name;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'InvalidProjectNameFailure: $name';
}

class ProjectFolderAlreadyExistsFailure extends Failure {
  const ProjectFolderAlreadyExistsFailure(this.path, super.stackTrace);

  final String path;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'ProjectFolderAlreadyExistsFailure: $path';
}

class SetupNotFoundFailure extends Failure {
  const SetupNotFoundFailure(this.id, super.stackTrace);

  final String id;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'SetupNotFoundFailure: $id';
}

class GroupNotFoundFailure extends Failure {
  const GroupNotFoundFailure(this.id, super.stackTrace);

  final String id;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'GroupNotFoundFailure: $id';
}

class LayerAlreadyExistsFailure extends Failure {
  const LayerAlreadyExistsFailure(this.id, super.stackTrace);

  final String id;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'LayerAlreadyExistsFailure: $id';
}

class TemplateNotFoundFailure extends Failure {
  const TemplateNotFoundFailure(this.path, super.stackTrace);

  final String path;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'TemplateNotFoundFailure: $path';
}

class VersionNotFoundFailure extends Failure {
  const VersionNotFoundFailure(this.hash, super.stackTrace);

  final String hash;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'VersionNotFoundFailure: $hash';
}

class ProposalNotFoundFailure extends Failure {
  const ProposalNotFoundFailure(this.id, super.stackTrace);

  final String id;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'ProposalNotFoundFailure: $id';
}

class ProposalDocumentNotFoundFailure extends Failure {
  const ProposalDocumentNotFoundFailure(this.path, super.stackTrace);

  final String path;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'ProposalDocumentNotFoundFailure: $path';
}

class TaskNotFoundFailure extends Failure {
  const TaskNotFoundFailure(this.id, super.stackTrace);

  final String id;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'TaskNotFoundFailure: $id';
}

class ProjectHasNoBaseFailure extends Failure {
  const ProjectHasNoBaseFailure(this.name, super.stackTrace);

  final String name;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'ProjectHasNoBaseFailure: $name';
}

class PreviewNotReadyFailure extends Failure {
  const PreviewNotReadyFailure(this.name, super.stackTrace);

  final String name;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'PreviewNotReadyFailure: $name';
}

class SyncNotFoundFailure extends Failure {
  const SyncNotFoundFailure(this.id, super.stackTrace);

  final String id;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'SyncNotFoundFailure: $id';
}

class EmptySyncFailure extends Failure {
  const EmptySyncFailure(super.stackTrace);

  @override
  bool get isFatal => false;

  @override
  String toString() => 'EmptySyncFailure';
}

class ClaudeMdSuggestionNotFoundFailure extends Failure {
  const ClaudeMdSuggestionNotFoundFailure(this.project, super.stackTrace);

  final String project;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'ClaudeMdSuggestionNotFoundFailure: $project';
}

class AlignmentNotFoundFailure extends Failure {
  const AlignmentNotFoundFailure(this.id, super.stackTrace);

  final String id;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'Alignment check not found: $id';
}

class NoSetupToAlignFailure extends Failure {
  const NoSetupToAlignFailure(super.stackTrace);

  @override
  bool get isFatal => false;

  @override
  String toString() => 'There is no setup whose CLAUDE.md could be checked';
}

class NoActivePrinciplesFailure extends Failure {
  const NoActivePrinciplesFailure(super.stackTrace);

  @override
  bool get isFatal => false;

  @override
  String toString() => 'There are no active principles to check against';
}

class WorkspaceNotFoundFailure extends Failure {
  const WorkspaceNotFoundFailure(this.id, super.stackTrace);

  final String id;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'WorkspaceNotFoundFailure: $id';
}

class StoryNotFoundFailure extends Failure {
  const StoryNotFoundFailure(this.id, super.stackTrace);

  final String id;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'StoryNotFoundFailure: $id';
}

/// The story or task isn't at the step the action needs (it moved on meanwhile).
class StoryStepFailure extends Failure {
  const StoryStepFailure(this.id, super.stackTrace);

  final String id;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'StoryStepFailure: $id';
}

/// The app wasn't started from its repository, so there is no `install.sh` to run.
class InstallScriptNotFoundFailure extends Failure {
  const InstallScriptNotFoundFailure(this.folder, super.stackTrace);

  final String folder;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'InstallScriptNotFoundFailure: $folder';
}

/// `wakatime-cli` isn't where WakaTime's editor plugins install it.
class WakaTimeNotInstalledFailure extends Failure {
  const WakaTimeNotInstalledFailure(this.path, super.stackTrace);

  final String path;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'WakaTimeNotInstalledFailure: $path';
}

/// WakaTime has no API key on this computer, or refused the one it has.
class WakaTimeKeyMissingFailure extends Failure {
  const WakaTimeKeyMissingFailure(super.stackTrace);

  @override
  bool get isFatal => false;

  @override
  String toString() => 'WakaTimeKeyMissingFailure';
}

class WakaTimeCommandFailure extends Failure {
  const WakaTimeCommandFailure(this.exitCode, this.output, super.stackTrace);

  final int exitCode;
  final String output;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'WakaTimeCommandFailure: $exitCode $output';
}

/// The account projects need a signed-in user.
class SignedOutFailure extends Failure {
  const SignedOutFailure([super.stackTrace = StackTrace.empty]);

  @override
  bool get isFatal => false;

  @override
  String toString() => 'SignedOutFailure';
}

/// `FIREBASE_API_KEY` or `FIREBASE_PROJECT_ID` is missing, so there is no
/// account to keep projects in.
class AccountNotConfiguredFailure extends Failure {
  const AccountNotConfiguredFailure([super.stackTrace = StackTrace.empty]);

  @override
  bool get isFatal => false;

  @override
  String toString() => 'AccountNotConfiguredFailure';
}

/// The account's database refused the request: its security rules don't allow it.
class AccountPermissionDeniedFailure extends Failure {
  const AccountPermissionDeniedFailure([
    super.stackTrace = StackTrace.empty,
    this.cause,
  ]);

  final Object? cause;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'AccountPermissionDeniedFailure: $cause';
}

/// A git command refused to run; [output] is git's own message.
class GitCommandFailure extends Failure {
  const GitCommandFailure(this.output, super.stackTrace);

  final String output;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'GitCommandFailure: $output';
}

/// No secrets key is chosen in the settings.
class SecretsKeyNotChosenFailure extends Failure {
  const SecretsKeyNotChosenFailure([super.stackTrace = StackTrace.empty]);

  @override
  bool get isFatal => false;

  @override
  String toString() => 'SecretsKeyNotChosenFailure';
}

/// The chosen secrets key file is missing or not a key.
class SecretsKeyUnreadableFailure extends Failure {
  const SecretsKeyUnreadableFailure([
    super.stackTrace = StackTrace.empty,
    this.cause,
  ]);

  final Object? cause;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'SecretsKeyUnreadableFailure';
}

/// The project has no files in its `secrets/` folder to push.
class NoSecretsFolderFailure extends Failure {
  const NoSecretsFolderFailure([super.stackTrace = StackTrace.empty]);

  @override
  bool get isFatal => false;

  @override
  String toString() => 'NoSecretsFolderFailure';
}

/// The account holds no secrets for the project to pull.
class NoSavedSecretsFailure extends Failure {
  const NoSavedSecretsFailure([super.stackTrace = StackTrace.empty]);

  @override
  bool get isFatal => false;

  @override
  String toString() => 'NoSavedSecretsFailure';
}

/// The saved secrets were encrypted with another key.
class SecretsWrongKeyFailure extends Failure {
  const SecretsWrongKeyFailure([
    super.stackTrace = StackTrace.empty,
    this.cause,
  ]);

  final Object? cause;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'SecretsWrongKeyFailure';
}
