import 'package:app_terminal/app_terminal.dart';
import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:get_it/get_it.dart';
import 'package:path/path.dart' as p;

import '../../domain/environment.dart';
import '../../domain/repositories/desktop_repository.dart';
import '../../domain/repositories/alignment_repository.dart';
import '../../domain/repositories/chat_settings_repository.dart';
import '../../domain/repositories/feature_repository.dart';
import '../../domain/repositories/agent_chat_repository.dart';
import '../../domain/repositories/agent_repository.dart';
import '../../domain/repositories/harness_history_repository.dart';
import '../../domain/repositories/harness_layer_repository.dart';
import '../../domain/repositories/harness_preview_repository.dart';
import '../../domain/repositories/project_git_repository.dart';
import '../../domain/repositories/project_run_repository.dart';
import '../../domain/repositories/project_workspace_repository.dart';
import '../../domain/repositories/proposal_repository.dart';
import '../../domain/repositories/project_repository.dart';
import '../../domain/repositories/principle_repository.dart';
import '../../domain/repositories/sync_repository.dart';
import '../../domain/repositories/terminal_repository.dart';
import '../../domain/repositories/tracker_watch_repository.dart';
import '../../external/datasources/desktop_datasource.dart';
import '../../external/datasources/folder_picker_datasource.dart';
import '../../external/datasources/alignment_datasource.dart';
import '../../external/datasources/pubspec_datasource.dart';
import '../../external/repositories/alignment_repository_impl.dart';
import '../../external/repositories/chat_settings_repository_impl.dart';
import '../../external/repositories/feature_repository_impl.dart';
import '../../external/datasources/source_stats_datasource.dart';
import '../../external/datasources/background_runner.dart';
import '../../external/datasources/claude_chat_datasource.dart';
import '../../external/datasources/claude_cli_datasource.dart';
import '../../external/datasources/claude_datasource.dart';
import '../../external/datasources/harness_datasource.dart';
import '../../external/datasources/flutter_datasource.dart';
import '../../external/datasources/project_icon_datasource.dart';
import '../../external/datasources/git_datasource.dart';
import '../../external/datasources/harness_preview_datasource.dart';
import '../../external/datasources/harness_history_datasource.dart';
import '../../external/datasources/project_workspace_datasource.dart';
import '../../external/datasources/template_datasource.dart';
import '../../external/datasources/terminal_datasource.dart';
import '../../external/datasources/tracker_datasource.dart';
import '../../external/repositories/desktop_repository_impl.dart';
import '../../external/repositories/claude_agent_chat_repository_impl.dart';
import '../../external/repositories/agent_repository_impl.dart';
import '../../external/repositories/harness_history_repository_impl.dart';
import '../../external/repositories/harness_layer_repository_impl.dart';
import '../../external/repositories/harness_preview_repository_impl.dart';
import '../../external/repositories/project_git_repository_impl.dart';
import '../../external/repositories/project_run_repository_impl.dart';
import '../../external/repositories/project_workspace_repository_impl.dart';
import '../../external/repositories/proposal_repository_impl.dart';
import '../../external/repositories/project_repository_impl.dart';
import '../../external/repositories/principle_repository_impl.dart';
import '../../external/repositories/sync_repository_impl.dart';
import '../../external/repositories/terminal_repository_impl.dart';
import '../../external/repositories/tracker_watch_repository_impl.dart';
import 'controllers/app_store.dart';

class AppDependencies {
  static final GetIt _app = GetIt.asNewInstance();

  static void init() {
    _init(_app);
  }

  static void _init(GetIt i) {
    i.registerSingleton(AppStore());

    // --

    i.registerFactory(
      () => const TrackerDatasource(Environment.trackerDirectory),
    );

    i.registerFactory(
      () => const HarnessDatasource(),
    );

    i.registerFactory(
      () => const ProjectWorkspaceDatasource(Environment.trackerDirectory),
    );

    i.registerFactory(
      () => const GitDatasource(),
    );

    i.registerFactory(
      () => const FlutterDatasource(),
    );

    i.registerFactory(
      () => const ProjectIconDatasource(),
    );

    i.registerFactory(
      () => const SourceStatsDatasource(),
    );

    i.registerFactory(
      () => const HarnessPreviewDatasource(Environment.trackerDirectory),
    );

    i.registerFactory(
      () =>
          const TerminalDatasource(PtyLauncher(), Environment.trackerDirectory),
    );

    i.registerFactory(() => const ClaudeCliDatasource());

    final projectsDirectory = Environment.projectsDirectory.isNotEmpty
        ? Environment.projectsDirectory
        : p.dirname(p.dirname(p.absolute(Environment.trackerDirectory)));

    i.registerFactory(() => TemplateDatasource(projectsDirectory));

    i.registerFactory<FilePicker>(() => const FileSelectorFilePicker());

    i.registerFactory(() => FolderPickerDatasource(i.get(), projectsDirectory));

    i.registerFactory(
      () => const DesktopDatasource(Environment.androidStudioCommand),
    );

    i.registerFactory(() => const BackgroundRunner());

    i.registerFactory(() => const PubspecDatasource());

    i.registerFactory(
      () => const AlignmentDatasource(Environment.trackerDirectory),
    );

    i.registerFactory(
      () => const ClaudeChatDatasource(
        Environment.trackerDirectory,
        Environment.claudeDirectory,
      ),
    );

    // A singleton keeps the transcript read offsets between polls.
    i.registerLazySingleton(
      () => ClaudeDatasource(Environment.claudeDirectory),
    );

    i.registerFactory(
      () => HarnessHistoryDatasource(
        Environment.harnessHistoryDirectory.isNotEmpty
            ? Environment.harnessHistoryDirectory
            : p.join(
                p.dirname(p.absolute(Environment.trackerDirectory)),
                'harness_history',
              ),
      ),
    );

    // --

    i.registerFactory<ProjectRepository>(
      () => ProjectRepositoryImpl(
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        i.get(),
      ),
    );

    i.registerFactory<ProjectGitRepository>(
      () => ProjectGitRepositoryImpl(i.get(), i.get()),
    );

    i.registerFactory<ProjectRunRepository>(
      () => ProjectRunRepositoryImpl(i.get(), i.get()),
    );

    i.registerFactory<HarnessPreviewRepository>(
      () => HarnessPreviewRepositoryImpl(i.get(), i.get(), i.get()),
    );

    i.registerFactory<PrincipleRepository>(
      () => PrincipleRepositoryImpl(i.get(), i.get(), i.get()),
    );

    i.registerFactory<TrackerWatchRepository>(
      () => TrackerWatchRepositoryImpl(i.get(), i.get()),
    );

    i.registerFactory<HarnessLayerRepository>(
      () => HarnessLayerRepositoryImpl(i.get(), i.get(), i.get()),
    );

    i.registerFactory<HarnessHistoryRepository>(
      () => HarnessHistoryRepositoryImpl(i.get(), i.get(), i.get()),
    );

    i.registerFactory<ProposalRepository>(
      () => ProposalRepositoryImpl(i.get()),
    );

    i.registerFactory<SyncRepository>(
      () => SyncRepositoryImpl(i.get(), i.get(), i.get(), i.get(), i.get()),
    );

    i.registerFactory<ProjectWorkspaceRepository>(
      () => ProjectWorkspaceRepositoryImpl(
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        i.get(),
      ),
    );

    i.registerFactory<AgentRepository>(
      () => AgentRepositoryImpl(i.get()),
    );

    i.registerFactory<AlignmentRepository>(
      () => AlignmentRepositoryImpl(i.get(), i.get(), i.get(), i.get()),
    );

    i.registerFactory<ChatSettingsRepository>(
      () => ChatSettingsRepositoryImpl(i.get()),
    );

    i.registerFactory<FeatureRepository>(
      () => FeatureRepositoryImpl(i.get(), i.get(), i.get()),
    );

    i.registerFactory<DesktopRepository>(
      () => DesktopRepositoryImpl(i.get(), i.get()),
    );

    i.registerFactory<AgentChatRepository>(
      () => ClaudeAgentChatRepositoryImpl(i.get(), i.get()),
    );

    i.registerFactory<TerminalRepository>(
      () => TerminalRepositoryImpl(i.get(), i.get()),
    );
  }

  static void restart() {
    _app.reset();
  }

  static T get<T extends Object>({
    dynamic param1,
    dynamic param2,
    String? instanceName,
    Type? type,
  }) => _app.get();

  static void registerSingleton<T extends Object>(T instance) {
    _app.registerSingleton(instance);
  }
}
