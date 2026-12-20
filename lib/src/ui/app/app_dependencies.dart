import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth_sandbox/feature_auth_sandbox.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:feature_git/feature_git.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:app_terminal/app_terminal.dart';
import 'package:feature_custom_file_picker/feature_custom_file_picker.dart';
import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:get_it/get_it.dart';
import 'package:path/path.dart' as p;

import '../../domain/environment_settings.dart';
import '../../domain/repositories/desktop_repository.dart';
import '../../domain/repositories/alignment_repository.dart';
import '../../domain/repositories/feature_repository.dart';
import '../../domain/repositories/agent_chat_repository.dart';
import '../../domain/repositories/agent_repository.dart';
import '../../domain/repositories/harness_history_repository.dart';
import '../../domain/repositories/harness_layer_repository.dart';
import '../../domain/repositories/harness_preview_repository.dart';
import '../../domain/repositories/project_run_repository.dart';
import '../../domain/repositories/project_activity_repository.dart';
import '../../domain/repositories/proposal_repository.dart';
import '../../domain/repositories/project_repository.dart';
import '../../domain/repositories/principle_repository.dart';
import '../../domain/repositories/sync_repository.dart';
import '../../domain/repositories/terminal_repository.dart';
import '../../domain/repositories/tracker_watch_repository.dart';
import '../../domain/settings/project_tracker_settings.dart';
import '../../external/datasources/desktop_datasource.dart';
import '../../external/datasources/folder_picker_datasource.dart';
import '../../external/datasources/alignment_datasource.dart';
import '../../external/datasources/pubspec_datasource.dart';
import '../../external/repositories/alignment_repository_impl.dart';
import '../../external/repositories/feature_repository_impl.dart';
import '../../external/datasources/source_stats_datasource.dart';
import '../../external/datasources/agent_session_datasource.dart';
import '../../external/datasources/alignment_detail_datasource.dart';
import '../../external/datasources/isolate_datasource.dart';
import '../../external/datasources/claude_chat_datasource.dart';
import '../../external/datasources/claude_cli_datasource.dart';
import '../../external/datasources/claude_datasource.dart';
import '../../external/datasources/feature_map_datasource.dart';
import '../../external/datasources/harness_datasource.dart';
import '../../external/datasources/flutter_datasource.dart';
import '../../external/datasources/project_icon_datasource.dart';
import '../../external/datasources/harness_comparison_datasource.dart';
import '../../external/datasources/harness_preview_datasource.dart';
import '../../external/datasources/harness_history_datasource.dart';
import '../../external/datasources/harness_snapshot_datasource.dart';
import '../../external/datasources/harness_tree_datasource.dart';
import '../../external/datasources/principle_detail_datasource.dart';
import '../../external/datasources/project_overview_datasource.dart';
import '../../external/datasources/project_activity_datasource.dart';
import '../../external/datasources/proposal_detail_datasource.dart';
import '../../external/datasources/sync_detail_datasource.dart';
import '../../external/datasources/template_datasource.dart';
import '../../external/datasources/terminal_datasource.dart';
import '../../external/datasources/tracker_datasource.dart';
import '../../external/datasources/tracker_fingerprint_datasource.dart';
import '../../external/datasources/tracker_settings_datasource.dart';
import '../../external/datasources/activity_detail_datasource.dart';
import '../../external/datasources/incoming_commits_datasource.dart';
import '../../external/datasources/project_sessions_datasource.dart';
import '../../external/repositories/desktop_repository_impl.dart';
import '../../external/repositories/claude_agent_chat_repository_impl.dart';
import '../../external/repositories/agent_repository_impl.dart';
import '../../external/repositories/harness_history_repository_impl.dart';
import '../../external/repositories/harness_layer_repository_impl.dart';
import '../../external/repositories/harness_preview_repository_impl.dart';
import '../../external/repositories/project_run_repository_impl.dart';
import '../../external/repositories/project_activity_repository_impl.dart';
import '../../external/repositories/proposal_repository_impl.dart';
import '../../external/repositories/project_repository_impl.dart';
import '../../external/repositories/principle_repository_impl.dart';
import '../../external/repositories/sync_repository_impl.dart';
import '../../external/repositories/terminal_repository_impl.dart';
import '../../external/repositories/tracker_watch_repository_impl.dart';
import '../../external/stores/claude_transcripts_store.dart';
import '../../domain/repositories/workspace_repository.dart';
import '../../external/datasources/workspace_board_datasource.dart';
import '../../external/datasources/workspace_datasource.dart';
import '../../external/repositories/workspace_repository_impl.dart';
import 'app_routes.dart';
import 'extensions/picker_texts_extensions.dart';
import 'flutter_project_icon_plugin.dart';

class AppDependencies {
  static final GetIt _app = GetIt.asNewInstance();

  static void init() {
    _registerAll(_app);
  }

  // TODO: replace the sandbox with the remote-access server, through feature_auth_custom.
  static AuthAdapter _createSandboxAuth() {
    final preferences = SharedPreferencesAsync();

    return createSandboxAuthAdapter(
      PreferencesAuthSessionDatasource(
        preferences,
        storageKey: 'sandbox_auth_session',
      ),
      SandboxAuthDatasource(
        SandboxAccountsDatasource(
          PreferencesAuthSessionDatasource(
            preferences,
            storageKey: 'sandbox_auth_accounts',
          ),
        ),
        verifiesEmailOnSignUp: true,
        store: SandboxAuthStore(),
      ),
    );
  }

  static void _registerAll(GetIt i) {
    const environment = EnvironmentSettings();

    i.registerSingleton(environment);

    i.registerLazySingleton<AuthAdapter>(_createSandboxAuth);

    i.registerFactory(
      () => TrackerDatasource(environment.trackerDirectory),
    );

    i.registerFactory(
      () => const HarnessDatasource(),
    );

    i.registerFactory(
      () => ProjectActivityDatasource(environment.trackerDirectory),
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
      () => HarnessPreviewDatasource(environment.trackerDirectory),
    );

    i.registerFactory(
      () => TerminalDatasource(
        const PtyDatasource(),
        environment.trackerDirectory,
      ),
    );

    i.registerFactory(() => const ClaudeCliDatasource());

    final projectsDirectory = environment.projectsDirectory.isNotEmpty
        ? environment.projectsDirectory
        : p.dirname(p.dirname(p.absolute(environment.trackerDirectory)));

    i.registerFactory(() => TemplateDatasource(projectsDirectory));

    i.registerLazySingleton(AppRoutes.new);

    i.registerLazySingleton<FilePicker>(
      () => CustomFilePicker(
        navigatorKey: i.get<AppRoutes>().navigatorKey,
        texts: (context) {
          return context.filePickerTexts;
        },
        plugins: [
          FlutterProjectIconPlugin(
            isFlutterProject: i.get<FlutterDatasource>().isFlutterProject,
            readIcon: i.get<ProjectIconDatasource>().readFirstIcon,
          ),
        ],
      ),
    );

    i.registerFactory(() => FolderPickerDatasource(i.get(), projectsDirectory));

    i.registerFactory(
      () => DesktopDatasource(environment.androidStudioCommand),
    );

    i.registerFactory(() => const IsolateDatasource());

    i.registerFactory(() => const PubspecDatasource());

    i.registerFactory(
      () => AlignmentDatasource(environment.trackerDirectory),
    );

    i.registerFactory(
      () => ClaudeChatDatasource(
        environment.trackerDirectory,
        environment.claudeDirectory,
      ),
    );

    i.registerLazySingleton(ClaudeTranscriptsStore.new);
    i.registerFactory(
      () => ClaudeDatasource(environment.claudeDirectory, store: i.get()),
    );
    i.registerFactory(
      () => AgentSessionDatasource(environment.claudeDirectory),
    );

    i.registerFactory(
      () => HarnessHistoryDatasource(
        environment.harnessHistoryDirectory.isNotEmpty
            ? environment.harnessHistoryDirectory
            : p.join(
                p.dirname(p.absolute(environment.trackerDirectory)),
                'harness_history',
              ),
      ),
    );

    i.registerFactory(
      () => HarnessTreeDatasource(i.get(), i.get(), i.get()),
    );
    i.registerFactory(
      () => ProjectOverviewDatasource(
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
    i.registerFactory(
      () => SyncDetailDatasource(i.get(), i.get(), i.get(), i.get()),
    );
    i.registerFactory(
      () => AlignmentDetailDatasource(i.get(), i.get(), i.get(), i.get()),
    );
    i.registerFactory(
      () => PrincipleDetailDatasource(i.get(), i.get(), i.get()),
    );
    i.registerFactory(
      () => HarnessSnapshotDatasource(i.get(), i.get(), i.get(), i.get()),
    );
    i.registerFactory(
      () => ActivityDetailDatasource(
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        i.get(),
      ),
    );
    i.registerFactory(
      () => const IncomingCommitsDatasource(),
    );
    i.registerFactory(
      () => ProposalDetailDatasource(i.get(), i.get()),
    );
    i.registerFactory(
      () => WorkspaceDatasource(environment.trackerDirectory),
    );
    i.registerFactory(
      () => WorkspaceBoardDatasource(i.get(), i.get(), i.get()),
    );
    i.registerFactory(
      () => RepositoriesDatasource(i.get()),
    );
    i.registerFactory(
      () => FeatureMapDatasource(i.get(), i.get(), i.get()),
    );
    i.registerFactory(
      () => TrackerFingerprintDatasource(i.get(), i.get(), i.get(), i.get()),
    );
    i.registerFactory(() => HarnessComparisonDatasource(i.get()));
    i.registerFactory<ProjectRepository>(
      () => ProjectRepositoryImpl(
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        i.get(),
      ),
    );

    i.registerFactory<GitOperationsRepository>(
      () => GitOperationsRepositoryImpl(
        i.get(),
        i.get(),
      ),
    );

    i.registerFactory<ProjectRunRepository>(
      () => ProjectRunRepositoryImpl(i.get(), i.get()),
    );

    i.registerFactory<HarnessPreviewRepository>(
      () => HarnessPreviewRepositoryImpl(i.get(), i.get(), i.get()),
    );

    i.registerFactory<PrincipleRepository>(
      () => PrincipleRepositoryImpl(
        i.get(),
        i.get(),
      ),
    );

    i.registerFactory<TrackerWatchRepository>(
      () => TrackerWatchRepositoryImpl(
        i.get(),
      ),
    );

    i.registerFactory<HarnessLayerRepository>(
      () => HarnessLayerRepositoryImpl(
        i.get(),
        i.get(),
        i.get(),
      ),
    );

    i.registerFactory<HarnessHistoryRepository>(
      () => HarnessHistoryRepositoryImpl(
        i.get(),
        i.get(),
      ),
    );

    i.registerFactory<WorkspaceRepository>(
      () => WorkspaceRepositoryImpl(i.get(), i.get(), i.get()),
    );

    i.registerFactory<ProposalRepository>(
      () => ProposalRepositoryImpl(
        i.get(),
        i.get(),
      ),
    );

    i.registerFactory<SyncRepository>(
      () => SyncRepositoryImpl(
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        i.get(),
      ),
    );

    i.registerFactory<ProjectActivityRepository>(
      () => ProjectActivityRepositoryImpl(
        i.get(),
        i.get(),
        i.get(),
        i.get(),
      ),
    );
    i.registerFactory(() => ProjectSessionsDatasource(i.get(), i.get()));

    i.registerFactory<AgentRepository>(
      () => AgentRepositoryImpl(i.get()),
    );

    i.registerFactory<AlignmentRepository>(
      () => AlignmentRepositoryImpl(
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        i.get(),
      ),
    );

    i.registerFactory<SettingsDatasource>(
      () => TrackerSettingsDatasource(i.get()),
    );

    i.registerLazySingleton(
      () => Settings(
        i.get(),
        plugins: const [AppearanceSettings(), ProjectTrackerSettings()],
      ),
    );

    i.registerFactory<FeatureRepository>(
      () => FeatureRepositoryImpl(
        i.get(),
      ),
    );

    i.registerFactory<DesktopRepository>(
      () => DesktopRepositoryImpl(i.get(), i.get()),
    );

    i.registerFactory<AgentChatRepository>(
      () => ClaudeAgentChatRepositoryImpl(i.get(), i.get()),
    );

    i.registerFactory<TerminalRepository>(
      () => TerminalRepositoryImpl(i.get(), i.get(), i.get(), i.get()),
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
