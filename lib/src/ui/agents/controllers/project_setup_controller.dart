import 'package:app_terminal/app_terminal.dart';

import '../../../domain/repositories/project_setup_repository.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'open_project_store.dart';
import 'setup_steps_editor_controller.dart';

class ProjectSetupController {
  const ProjectSetupController(
    this.repository, {
    required this.terminalController,
  });

  final ProjectSetupRepository repository;
  final TerminalController terminalController;

  SetupStepsEditorController editorOf(OpenProjectStore card) =>
      SetupStepsEditorController(repository, card: card);

  /// Runs the steps in the runs panel, or shows them when already running.
  ///
  /// Returns false when the project has no steps to run.
  Future<bool> setUp(OpenProjectStore card, {required String title}) async {
    if (runningSessionIdOf(card, title: title) case final sessionId?) {
      terminalController.showSession(sessionId);

      return true;
    }

    final result = await repository.getSetupCommand(card.project.name);

    if (result.isFailure) {
      result.failure.throwError();
    }

    final params = result.success;

    if (params == null) {
      return false;
    }

    await terminalController.openSession(
      title: _sessionTitleOf(card, title),
      workingDirectory: params.workingDirectory,
      initialCommand: params.initialCommand,
      isFlutterRun: true,
    );

    return true;
  }

  Future<void> stop(OpenProjectStore card, {required String title}) async {
    if (runningSessionIdOf(card, title: title) case final sessionId?) {
      await terminalController.closeSession(sessionId);
    }
  }

  String? runningSessionIdOf(OpenProjectStore card, {required String title}) {
    final dock = terminalController.store;
    final sessionTitle = _sessionTitleOf(card, title);

    return dock
        .sessionsIn(DockSectionEnum.runs)
        .where((session) => session.title == sessionTitle)
        .where((session) => dock.exitCodeOf(session.id) == null)
        .firstOrNull
        ?.id;
  }

  String _sessionTitleOf(OpenProjectStore card, String title) =>
      '${card.project.name} · $title';
}
