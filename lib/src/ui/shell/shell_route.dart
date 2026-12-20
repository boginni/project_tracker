import 'package:feature_auth_settings/feature_auth_settings.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_git_components/feature_git_components.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import '../agents/controllers/agents_controller.dart';
import '../agents/controllers/agents_store.dart';
import '../app/controllers/app_controller.dart';
import '../features/controllers/features_controller.dart';
import '../features/controllers/features_store.dart';
import '../harness/controllers/harness_controller.dart';
import '../harness/controllers/harness_store.dart';
import '../harness/controllers/layer_form_store.dart';
import '../principles/controllers/check_alignment_store.dart';
import '../principles/controllers/new_principle_store.dart';
import '../principles/controllers/principle_group_store.dart';
import '../principles/controllers/principles_controller.dart';
import '../principles/controllers/principles_store.dart';
import '../projects/controllers/add_project_store.dart';
import '../projects/controllers/new_project_store.dart';
import '../projects/controllers/project_creation_controller.dart';
import '../projects/controllers/projects_controller.dart';
import '../projects/controllers/projects_store.dart';
import '../proposals/controllers/add_proposal_store.dart';
import '../proposals/controllers/proposals_controller.dart';
import '../proposals/controllers/proposals_store.dart';
import '../proposals/controllers/write_proposal_store.dart';
import '../settings/controllers/settings_controller.dart';
import '../settings/controllers/settings_store.dart';
import '../syncs/controllers/syncs_controller.dart';
import '../syncs/controllers/syncs_store.dart';
import '../versions/controllers/commit_store.dart';
import '../versions/controllers/versions_controller.dart';
import '../versions/controllers/versions_store.dart';
import '../workspaces/controllers/workspaces_controller.dart';
import '../workspaces/controllers/workspaces_store.dart';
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
  late final newProjectStore = NewProjectStore();
  late final quickCommitStore = QuickCommitStore();
  late final commitReviewStore = CommitReviewStore();
  late final pushReviewStore = PushReviewStore();
  late final workspacesStore = WorkspacesStore();
  late final harnessStore = HarnessStore();
  late final layerFormStore = LayerFormStore();
  late final terminalController =
      AppDependencies.get<AppController>().terminalController;
  late final principlesStore = PrinciplesStore();
  late final newPrincipleStore = NewPrincipleStore();
  late final principleGroupStore = PrincipleGroupStore();
  late final checkAlignmentStore = CheckAlignmentStore();
  late final proposalsStore = ProposalsStore();
  late final addProposalStore = AddProposalStore();
  late final writeProposalStore = WriteProposalStore();
  late final syncsStore = SyncsStore();
  late final featuresStore = FeaturesStore();
  late final versionsStore = VersionsStore();
  late final commitStore = CommitStore();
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
      store: agentsStore,
      terminalController: terminalController,
    ),
    projectsController: ProjectsController(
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
      initialProject: project,
    ),
    workspacesController: WorkspacesController(
      AppDependencies.get(),
      store: workspacesStore,
    ),
    harnessController: HarnessController(
      AppDependencies.get(),
      AppDependencies.get(),
      store: harnessStore,
      formStore: layerFormStore,
      terminalController: terminalController,
    ),
    principlesController: PrinciplesController(
      AppDependencies.get(),
      AppDependencies.get(),
      store: principlesStore,
      checkAlignmentStore: checkAlignmentStore,
      terminalController: terminalController,
      newPrincipleStore: newPrincipleStore,
      groupStore: principleGroupStore,
    ),
    proposalsController: ProposalsController(
      AppDependencies.get(),
      store: proposalsStore,
      addProposalStore: addProposalStore,
      writeProposalStore: writeProposalStore,
    ),
    featuresController: FeaturesController(
      AppDependencies.get(),
      store: featuresStore,
    ),
    syncsController: SyncsController(
      AppDependencies.get(),
      store: syncsStore,
    ),
    versionsController: VersionsController(
      AppDependencies.get(),
      store: versionsStore,
      commitStore: commitStore,
    ),
    settingsController: SettingsController(
      AppDependencies.get(),
      store: settingsStore,
      accountController: AccountSettingsController(
        AppDependencies.get(),
        store: settingsStore.account,
      ),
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
