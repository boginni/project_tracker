import 'package:feature_git_components/feature_git_components.dart';
import '../git_remotes/controllers/git_remotes_controller.dart';
import '../git_remotes/controllers/git_remotes_store.dart';
import 'controllers/project_git_controller.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import '../app/controllers/app_controller.dart';
import 'controllers/project_detail_controller.dart';
import 'controllers/project_detail_store.dart';
import 'controllers/project_activity_controller.dart';
import 'controllers/project_activity_store.dart';
import 'pages/project_detail_page.dart';

class ProjectDetailRouteConfig extends AppRouteConfig {
  static const basePath = 'project';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return params['name']?.isNotEmpty ?? false;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return ProjectDetailRoute(name: params['name']);
  }
}

class ProjectDetailRoute extends AppRoute {
  ProjectDetailRoute({
    required this.name,
  });

  final String? name;

  late final store = ProjectDetailStore();

  late final workspaceStore = ProjectActivityStore();

  late final quickCommitStore = QuickCommitStore();

  late final commitReviewStore = CommitReviewStore();

  late final pushReviewStore = PushReviewStore();

  late final gitRemotesStore = GitRemotesStore();

  @override
  String toPath() => Uri(
    path: '/${ProjectDetailRouteConfig.basePath}',
    queryParameters: {
      'name': ?name,
    },
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return ProjectDetailPage(
      controller: ProjectDetailController(
        AppDependencies.get(),
        AppDependencies.get(),
        AppDependencies.get(),
        AppDependencies.get(),
        AppDependencies.get(),
        AppDependencies.get(),
        name: name,
        store: store,
        terminalController:
            AppDependencies.get<AppController>().terminalController,
      ),
      workspaceController: ProjectActivityController(
        AppDependencies.get(),
        name: name,
        store: workspaceStore,
        terminalController:
            AppDependencies.get<AppController>().terminalController,
      ),
      gitController: ProjectGitController(
        AppDependencies.get(),
        terminalController:
            AppDependencies.get<AppController>().terminalController,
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
        gitRemotesController: GitRemotesController(
          AppDependencies.get(),
          store: gitRemotesStore,
        ),
      ),
    );
  }
}
