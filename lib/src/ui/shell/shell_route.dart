import '../git_remotes/controllers/git_remotes_controller.dart';
import '../secrets/controllers/secrets_store.dart';
import '../secrets/controllers/secrets_controller.dart';
import '../git_remotes/controllers/git_remotes_store.dart';
import '../account_projects/controllers/account_projects_controller.dart';
import '../account_projects/controllers/account_projects_store.dart';
import 'package:feature_auth_settings/feature_auth_settings.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_git_components/feature_git_components.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import '../agents/controllers/agents_controller.dart';
import '../agents/controllers/open_project_git_controller.dart';
import '../agents/controllers/project_setup_controller.dart';
import '../agents/controllers/agents_store.dart';
import '../app/controllers/app_controller.dart';
import '../projects/controllers/add_project_store.dart';
import '../projects/controllers/new_project_store.dart';
import '../projects/controllers/project_creation_controller.dart';
import '../projects/controllers/projects_controller.dart';
import '../projects/controllers/projects_store.dart';
import '../settings/controllers/settings_controller.dart';
import '../settings/controllers/settings_store.dart';
import '../wakatime/controllers/wakatime_controller.dart';
import '../wakatime/controllers/wakatime_store.dart';
import 'controller/shell_controller.dart';
import 'controller/shell_store.dart';
import 'controller/shell_tab_enum.dart';
import 'shell_page.dart';

class ShellRouteConfig extends AppRouteConfig {
  static const basePath = 'shell';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return ShellRoute(
      tab: ShellTabEnum.values.asNameMap()[params['tab'] ?? ''],
      project: params['project'],
    );
  }
}

class ShellRoute extends AppRoute {
  ShellRoute({
    this.tab,
    this.project,
  });

  final ShellTabEnum? tab;
  final String? project;

  late final store = ShellStore(initialTab: tab ?? ShellTabEnum.agents);
  late final agentsStore = AgentsStore();
  late final projectsStore = ProjectsStore();
  late final addProjectStore = AddProjectStore();
  late final accountProjectsStore = AccountProjectsStore();
  late final gitRemotesStore = GitRemotesStore();
  late final newProjectStore = NewProjectStore();
  late final quickCommitStore = QuickCommitStore();
  late final commitReviewStore = CommitReviewStore();
  late final pushReviewStore = PushReviewStore();
  late final agentsQuickCommitStore = QuickCommitStore();
  late final agentsCommitReviewStore = CommitReviewStore();
  late final agentsPushReviewStore = PushReviewStore();
  late final terminalController =
      AppDependencies.get<AppController>().terminalController;
  late final wakaTimeStore = WakaTimeStore();
  late final secretsStore = SecretsStore();
  late final secretsController = SecretsController(
    AppDependencies.get(),
    AppDependencies.get(),
    store: secretsStore,
  );
  late final settingsStore = SettingsStore();

  late final shellController = ShellController(
    AppDependencies.get(),
    AppDependencies.get(),
    store: store,
    agentsController: AgentsController(
      AppDependencies.get(),
      AppDependencies.get(),
      AppDependencies.get(),
      AppDependencies.get(),
      AppDependencies.get(),
      AppDependencies.get(),
      AppDependencies.get(),
      AppDependencies.get(),
      AppDependencies.get(),
      store: agentsStore,
      terminalController: terminalController,
      gitRemotesController: GitRemotesController(
        AppDependencies.get(),
        store: gitRemotesStore,
      ),
      setupController: ProjectSetupController(
        AppDependencies.get(),
        terminalController: terminalController,
      ),
      gitController: OpenProjectGitController(
        AppDependencies.get(),
        terminalController: terminalController,
        quickCommitController: QuickCommitController(
          AppDependencies.get(),
          store: agentsQuickCommitStore,
        ),
        commitReviewController: CommitReviewController(
          AppDependencies.get(),
          store: agentsCommitReviewStore,
        ),
        pushReviewController: PushReviewController(
          AppDependencies.get(),
          store: agentsPushReviewStore,
        ),
      ),
      secretsController: secretsController,
    ),
    projectsController: ProjectsController(
      AppDependencies.get(),
      AppDependencies.get(),
      AppDependencies.get(),
      AppDependencies.get(),
      AppDependencies.get(),
      store: projectsStore,
      creationController: ProjectCreationController(
        AppDependencies.get(),
        AppDependencies.get(),
        AppDependencies.get(),
        addProjectStore: addProjectStore,
        newProjectStore: newProjectStore,
      ),
      quickCommitController: QuickCommitController(
        AppDependencies.get(),
        store: quickCommitStore,
      ),
      commitReviewController: CommitReviewController(
        AppDependencies.get(),
        store: commitReviewStore,
      ),
      pushReviewController: PushReviewController(
        AppDependencies.get(),
        store: pushReviewStore,
      ),
      terminalController: terminalController,
      broadcastController:
          AppDependencies.get<AppController>().broadcastController,
      accountProjectsController: AccountProjectsController(
        AppDependencies.get(),
        store: accountProjectsStore,
      ),
      secretsController: secretsController,
      initialProject: project,
    ),
    wakaTimeController: WakaTimeController(
      AppDependencies.get(),
      store: wakaTimeStore,
    ),
    settingsController: SettingsController(
      AppDependencies.get(),
      AppDependencies.get(),
      AppDependencies.get(),
      AppDependencies.get(),
      store: settingsStore,
      accountController: AccountSettingsController(
        AppDependencies.get(),
        store: settingsStore.account,
      ),
      terminalController: terminalController,
      secretsController: secretsController,
    ),
    terminalController: terminalController,
  );

  @override
  String toPath() => Uri(
    path: '/${ShellRouteConfig.basePath}',
    queryParameters: {
      if (tab case final tab?) 'tab': tab.name,
      'project': ?project,
    },
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return ShellPage(
      controller: shellController,
    );
  }
}
