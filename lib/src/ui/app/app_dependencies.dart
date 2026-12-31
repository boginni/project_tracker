import 'package:feature_auth/feature_auth.dart';
import 'package:dio/dio.dart';
import 'package:feature_auth_firebase/feature_auth_firebase.dart';
import 'package:feature_auth_sandbox/feature_auth_sandbox.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:feature_git/feature_git.dart';
import 'package:feature_mcp/feature_mcp.dart';
import 'package:platform_io/platform_io.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:app_terminal/app_terminal.dart';
import 'package:feature_custom_file_picker/feature_custom_file_picker.dart';
import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:get_it/get_it.dart';
import 'package:path/path.dart' as p;
import 'package:feature_agent/feature_agent.dart';
import 'package:feature_agent_claude/feature_agent_claude.dart';

import 'package:cryptography/cryptography.dart';
import '../../domain/repositories/secrets_repository.dart';
import '../../external/datasources/account_layers_datasource.dart';
import '../../external/datasources/app_folders_datasource.dart';
import '../../external/datasources/app_settings_datasource.dart';
import '../../external/repositories/app_folders_repository_impl.dart';
import '../../external/datasources/home_path_datasource.dart';
import '../../external/datasources/secret_files_datasource.dart';
import '../../external/datasources/secret_candidates_datasource.dart';
import '../../external/datasources/secrets_check_datasource.dart';
import '../../external/datasources/secrets_cipher_datasource.dart';
import '../../external/datasources/secrets_key_datasource.dart';
import '../../external/repositories/secrets_repository_impl.dart';
import '../../domain/dto/entities/app_folders_entity.dart';
import '../../domain/environment_settings.dart';
import '../../domain/repositories/app_folders_repository.dart';
import '../../domain/repositories/desktop_repository.dart';
import '../../domain/repositories/feature_repository.dart';
import '../../domain/repositories/agent_repository.dart';
import '../../domain/repositories/harness_layer_repository.dart';
import '../../domain/repositories/harness_preview_repository.dart';
import '../../domain/repositories/project_run_repository.dart';
import '../../domain/repositories/project_activity_repository.dart';
import '../../domain/repositories/project_repository.dart';
import '../../domain/repositories/terminal_repository.dart';
import '../../domain/repositories/tracker_watch_repository.dart';
import '../../domain/settings/project_tracker_settings.dart';
import '../../external/formats/agent_run_format.dart';
import '../../external/datasources/desktop_datasource.dart';
import '../../external/datasources/folder_picker_datasource.dart';
import '../../external/datasources/pubspec_datasource.dart';
import '../../external/repositories/feature_repository_impl.dart';
import '../../external/datasources/isolate_datasource.dart';
import '../../external/datasources/feature_map_datasource.dart';
import '../../external/datasources/harness_datasource.dart';
import '../../external/datasources/flutter_datasource.dart';
import '../../external/datasources/project_icon_datasource.dart';
import '../../external/datasources/harness_comparison_datasource.dart';
import '../../external/datasources/harness_preview_datasource.dart';
import '../../external/datasources/harness_history_datasource.dart';
import '../../external/datasources/harness_snapshot_datasource.dart';
import '../../external/datasources/harness_tree_datasource.dart';
import '../../external/datasources/project_overview_datasource.dart';
import '../../external/datasources/project_activity_datasource.dart';
import '../../external/datasources/template_datasource.dart';
import '../../external/datasources/terminal_datasource.dart';
import '../../external/datasources/tracker_datasource.dart';
import '../../external/datasources/tracker_fingerprint_datasource.dart';
import '../../external/datasources/tracker_settings_datasource.dart';
import '../../external/datasources/activity_detail_datasource.dart';
import '../../external/datasources/incoming_commits_datasource.dart';
import '../../external/datasources/project_sessions_datasource.dart';
import '../../external/repositories/desktop_repository_impl.dart';
import '../../external/repositories/agent_repository_impl.dart';
import '../../external/repositories/harness_layer_repository_impl.dart';
import '../../external/repositories/harness_preview_repository_impl.dart';
import '../../external/repositories/project_run_repository_impl.dart';
import '../../external/repositories/project_activity_repository_impl.dart';
import '../../external/repositories/project_repository_impl.dart';
import '../../external/repositories/terminal_repository_impl.dart';
import '../../external/repositories/tracker_watch_repository_impl.dart';
import '../../domain/repositories/account_project_repository.dart';
import '../../domain/repositories/git_remote_repository.dart';
import '../../domain/repositories/project_install_repository.dart';
import '../../external/repositories/git_remote_repository_impl.dart';
import '../../external/datasources/project_install_datasource.dart';
import '../../external/repositories/project_install_repository_impl.dart';
import '../../external/datasources/firestore_datasource.dart';
import '../../external/datasources/git_remote_datasource.dart';
import '../../external/datasources/local_project_remotes_datasource.dart';
import '../../external/repositories/account_project_repository_impl.dart';
import 'app_routes.dart';
import 'extensions/picker_texts_extensions.dart';
import 'flutter_project_icon_plugin.dart';
import '../../mcp/project_tracker_mcp_settings_factory.dart';
import '../../domain/repositories/app_install_repository.dart';
import '../../external/datasources/app_install_datasource.dart';
import '../../external/repositories/app_install_repository_impl.dart';
import '../../external/repositories/wakatime_repository_impl.dart';
import '../../external/datasources/wakatime_datasource.dart';
import '../../external/datasources/project_file_picker_datasource.dart';
import '../../domain/repositories/wakatime_repository.dart';
import '../../external/datasources/run_option_files_datasource.dart';
import '../../domain/repositories/project_setup_repository.dart';
import '../../external/datasources/setup_defaults_datasource.dart';
import '../../external/repositories/project_setup_repository_impl.dart';

class AppDependencies {
  static final GetIt _app = GetIt.asNewInstance();

  static void init() {
    _registerAll(_app);
  }

  /// Registers the [AppFoldersEntity] that everything over `tracker/` needs.
  ///
  /// Runs once, before [Settings] loads: most settings are in `tracker/`.
  static Future<void> loadFolders() async {
    final machineSettings = Settings(
      get<JsonTextSettingsDatasource>(),
      plugins: const [ProjectTrackerSettings()],
    );

    await machineSettings.load();

    final folders = await get<AppFoldersDatasource>().resolve(
      chosenTrackerDirectory: machineSettings.get(
        ProjectTrackerSettings.trackerFolder,
      ),
      chosenProjectsDirectory: machineSettings.get(
        ProjectTrackerSettings.projectsFolder,
      ),
    );

    registerSingleton(folders);
  }

  /// Creates an [AuthAdapter] over Firebase's REST API.
  ///
  /// QUIRK: `firebase_auth` doesn't run on Linux.
  static AuthAdapter _createFirebaseAuth(EnvironmentSettings environment) {
    return createFirebaseAuthAdapter(
      Dio(),
      PreferencesAuthSessionDatasource(
        SharedPreferencesAsync(),
        storageKey: 'firebase_auth_session',
      ),
      settings: FirebaseAuthSettingsEntity(
        apiKey: environment.firebaseApiKey,
        emulatorHost: environment.authEmulatorHost,
      ),
    );
  }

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
    final environment = const HomePathDatasource().expandFoldersOf(
      const EnvironmentSettings(),
    );

    i.registerSingleton(environment);

    i.registerFactory(
      () => AppFoldersDatasource(
        startFolders: const HomePathDatasource().runningFolders,
        fallbackTrackerDirectory: const HomePathDatasource().expand(
          '~/StudioProjects/project_tracker/tracker',
        ),
      ),
    );

    i.registerFactory(() {
      final preferences = SharedPreferencesAsync();

      return JsonTextSettingsDatasource(
        readText: () => preferences.getString('machine_settings'),
        writeText: (text) => preferences.setString('machine_settings', text),
      );
    });

    i.registerLazySingleton<AuthAdapter>(
      () => environment.usesFirebase
          ? _createFirebaseAuth(environment)
          : _createSandboxAuth(),
    );

    i.registerFactory(
      () => FirestoreDatasource(
        Dio(),
        i.get<AuthAdapter>().session,
        projectId: environment.usesFirebase
            ? environment.firebaseProjectId
            : '',
        emulatorHost: environment.firestoreEmulatorHost,
      ),
    );

    i.registerFactory(
      () => const ProjectTrackerMcpSettingsFactory().build(
        trackerDirectory: p.normalize(
          p.absolute(i.get<AppFoldersEntity>().trackerDirectory),
        ),
      ),
    );

    i.registerFactory(
      () => McpProgramDatasource(
        FileSystemDatasource.forThisPlatform(),
        ProcessDatasource.forThisPlatform(),
        HostPlatformDatasource.forThisPlatform(),
      ),
    );

    i.registerFactory(
      () => McpAgentTextsDatasource(
        FileSystemDatasource.forThisPlatform(),
        settings: i.get(),
      ),
    );

    i.registerFactory(
      () => McpActivityDatasource(
        i.get<McpServerSettingsEntity>().activityFilePath,
      ),
    );

    i.registerFactory<McpConnectionRepository>(
      () => McpConnectionRepositoryImpl(
        i.get(),
        i.get(),
        i.get(),
        settings: i.get(),
      ),
    );

    i.registerFactory(
      () => TrackerDatasource(i.get<AppFoldersEntity>().trackerDirectory),
    );

    i.registerFactory(
      () => const HarnessDatasource(),
    );

    i.registerFactory(
      () =>
          ProjectActivityDatasource(i.get<AppFoldersEntity>().trackerDirectory),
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
      () =>
          HarnessPreviewDatasource(i.get<AppFoldersEntity>().trackerDirectory),
    );

    i.registerFactory(
      () => TerminalDatasource(
        const PtyDatasource(),
        i.get<AppFoldersEntity>().trackerDirectory,
      ),
    );

    i.registerFactory(
      () => TemplateDatasource(i.get<AppFoldersEntity>().projectsDirectory),
    );

    i.registerLazySingleton(AppRoutes.new);

    i.registerLazySingleton<FilePicker>(
      () => CustomFilePicker(
        navigatorKey: i.get<AppRoutes>().navigatorKey,
        showsHiddenFiles: true,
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

    i.registerFactory(
      () => FolderPickerDatasource(
        i.get(),
        i.get<AppFoldersEntity>().projectsDirectory,
      ),
    );

    i.registerFactory(() => ProjectFilePickerDatasource(i.get()));

    i.registerFactory(
      () => DesktopDatasource(environment.androidStudioCommand),
    );

    i.registerFactory(() => const IsolateDatasource());

    i.registerFactory(() => const PubspecDatasource());

    i.registerLazySingleton(
      () => ClaudeAgentAdapterFactory(
        ClaudeAgentSettingsEntity(
          claudeDirectory: environment.claudeDirectory,
          defaultWorkingDirectory: p.dirname(
            p.absolute(i.get<AppFoldersEntity>().trackerDirectory),
          ),
          promptVariable: 'PROJECT_TRACKER_AGENT_PROMPT',
          runNamePrefix: AgentRunFormat.namePrefix,
        ),
      ).build(),
    );

    i.registerFactory(() => i.get<AgentAdapter>().provider);

    i.registerFactory(() => i.get<AgentAdapter>().chat);

    i.registerFactory(() => i.get<AgentAdapter>().command);

    i.registerFactory(() => i.get<AgentAdapter>().runs);

    i.registerFactory<AgentChatHistoryRepository>(
      () => AgentChatHistoryRepositoryImpl(
        AgentChatHistoryDatasource(
          p.join(i.get<AppFoldersEntity>().trackerDirectory, 'chats'),
        ),
      ),
    );

    i.registerFactory(
      () => HarnessHistoryDatasource(
        environment.harnessHistoryDirectory.isNotEmpty
            ? environment.harnessHistoryDirectory
            : p.join(
                p.dirname(
                  p.absolute(i.get<AppFoldersEntity>().trackerDirectory),
                ),
                'harness_history',
              ),
      ),
    );

    i.registerFactory(
      () => HarnessTreeDatasource(i.get(), i.get(), i.get()),
    );

    i.registerFactory(() => const GitRemoteDatasource());

    i.registerFactory<GitRemoteRepository>(
      () => GitRemoteRepositoryImpl(i.get()),
    );

    i.registerFactory(
      () => LocalProjectRemotesDatasource(i.get(), i.get(), i.get()),
    );

    i.registerFactory(() => const SecretFilesDatasource());

    i.registerFactory(() => SecretsCipherDatasource(AesGcm.with256bits()));
    i.registerFactory(() => const SecretCandidatesDatasource());
    i.registerFactory(
      () => SecretsCheckDatasource(i.get(), i.get(), i.get()),
    );

    i.registerFactory(() => SecretsKeyDatasource(i.get()));

    i.registerFactory<SecretsRepository>(
      () => SecretsRepositoryImpl(i.get(), i.get(), i.get(), i.get(), i.get()),
    );

    i.registerFactory(
      () => AccountLayersDatasource(
        i.get(),
        i.get(),
        projectsDirectory: i.get<AppFoldersEntity>().projectsDirectory,
      ),
    );

    i.registerFactory<AccountProjectRepository>(
      () => AccountProjectRepositoryImpl(
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        i.get(),
        projectsDirectory: i.get<AppFoldersEntity>().projectsDirectory,
      ),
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
        i.get(),
      ),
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
        i.get(),
      ),
    );

    i.registerFactory(
      () => const IncomingCommitsDatasource(),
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

    i.registerFactory(
      () => AppInstallDatasource(i.get<AppFoldersEntity>().trackerDirectory),
    );

    i.registerFactory<AppInstallRepository>(
      () => AppInstallRepositoryImpl(i.get()),
    );

    i.registerFactory(
      () => ProjectInstallDatasource(
        p.join(
          p.dirname(p.absolute(i.get<AppFoldersEntity>().trackerDirectory)),
          'tool',
        ),
      ),
    );

    i.registerFactory<ProjectInstallRepository>(
      () => ProjectInstallRepositoryImpl(i.get()),
    );

    i.registerFactory<WakaTimeDatasource>(WakaTimeDatasource.new);

    i.registerFactory<WakaTimeRepository>(
      () => WakaTimeRepositoryImpl(i.get()),
    );

    i.registerFactory(() => const RunOptionFilesDatasource());

    i.registerFactory(() => SetupDefaultsDatasource(i.get()));

    i.registerFactory<ProjectSetupRepository>(
      () => ProjectSetupRepositoryImpl(i.get(), i.get()),
    );

    i.registerFactory<ProjectRunRepository>(
      () => ProjectRunRepositoryImpl(i.get(), i.get(), i.get(), i.get()),
    );

    i.registerFactory<HarnessPreviewRepository>(
      () => HarnessPreviewRepositoryImpl(i.get(), i.get(), i.get()),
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

    i.registerFactory<ProjectActivityRepository>(
      () => ProjectActivityRepositoryImpl(
        i.get(),
        i.get(),
        i.get(),
        i.get(),
      ),
    );

    i.registerFactory(
      () => ProjectSessionsDatasource(i.get(), i.get(), i.get()),
    );

    i.registerFactory<AgentRepository>(
      () => AgentRepositoryImpl(i.get()),
    );

    i.registerFactory<SettingsDatasource>(
      () => AppSettingsDatasource(
        sharedDatasource: TrackerSettingsDatasource(i.get()),
        machineDatasource: i.get<JsonTextSettingsDatasource>(),
        machineKeys: {
          for (final setting in ProjectTrackerSettings.machineSettings)
            setting.storageKey,
        },
      ),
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

    i.registerFactory<AppFoldersRepository>(
      () => AppFoldersRepositoryImpl(i.get(), i.get()),
    );

    i.registerFactory<DesktopRepository>(
      () => DesktopRepositoryImpl(i.get(), i.get()),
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
