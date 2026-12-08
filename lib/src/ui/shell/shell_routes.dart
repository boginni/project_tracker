import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import '../agents/controllers/agents_controller.dart';
import '../agents/controllers/agents_store.dart';
import '../app/controllers/app_controller.dart';
import '../harness/controllers/harness_controller.dart';
import '../harness/controllers/harness_store.dart';
import '../harness/controllers/layer_form_store.dart';
import '../projects/controllers/add_project_store.dart';
import '../projects/controllers/commit_review_store.dart';
import '../projects/controllers/new_project_store.dart';
import '../projects/controllers/projects_controller.dart';
import '../projects/controllers/projects_store.dart';
import '../projects/controllers/quick_commit_store.dart';
import '../proposals/controllers/add_proposal_store.dart';
import '../proposals/controllers/proposals_controller.dart';
import '../proposals/controllers/proposals_store.dart';
import '../rules/controllers/rules_controller.dart';
import '../rules/controllers/rules_store.dart';
import '../versions/controllers/commit_store.dart';
import '../versions/controllers/versions_controller.dart';
import '../versions/controllers/versions_store.dart';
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

  late final store = ShellStore(initialTab: tab ?? ShellTabEnum.projects);
  late final agentsStore = AgentsStore();
  late final projectsStore = ProjectsStore();
  late final addProjectStore = AddProjectStore();
  late final newProjectStore = NewProjectStore();
  late final quickCommitStore = QuickCommitStore();
  late final commitReviewStore = CommitReviewStore();
  late final harnessStore = HarnessStore();
  late final layerFormStore = LayerFormStore();
  late final terminalController =
      AppDependencies.get<AppController>().terminalController;
  late final rulesStore = RulesStore();
  late final proposalsStore = ProposalsStore();
  late final addProposalStore = AddProposalStore();
  late final versionsStore = VersionsStore();
  late final commitStore = CommitStore();

  late final shellController = ShellController(
    AppDependencies.get(),
    store: store,
    agentsController: AgentsController(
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
      addProjectStore: addProjectStore,
      newProjectStore: newProjectStore,
      quickCommitStore: quickCommitStore,
      commitReviewStore: commitReviewStore,
      terminalController: terminalController,
      initialProject: project,
    ),
    harnessController: HarnessController(
      AppDependencies.get(),
      AppDependencies.get(),
      store: harnessStore,
      formStore: layerFormStore,
      terminalController: terminalController,
    ),
    rulesController: RulesController(
      AppDependencies.get(),
      store: rulesStore,
    ),
    proposalsController: ProposalsController(
      AppDependencies.get(),
      store: proposalsStore,
      addProposalStore: addProposalStore,
    ),
    versionsController: VersionsController(
      AppDependencies.get(),
      store: versionsStore,
      commitStore: commitStore,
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
