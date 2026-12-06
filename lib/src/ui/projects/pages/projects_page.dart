import 'dart:async';

import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/project_overview_entity.dart';
import '../../project_detail/project_detail_route.dart';
import '../components/add_project_dialog.dart';
import '../components/new_project_dialog.dart';
import '../components/projects_empty_component.dart';
import '../components/projects_failure_component.dart';
import '../components/projects_success_component.dart';
import '../controllers/projects_controller.dart';
import '../controllers/projects_store.dart';

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({
    super.key,
    required this.controller,
  });

  final ProjectsController controller;

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  ProjectsController get controller => widget.controller;

  ProjectsStore get store => controller.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        init();
      },
    );
  }

  Future<void> init() async {
    await controller.init();
  }

  Future<void> onAddProject() async {
    controller.startAddingProject();

    await showDialog<void>(
      context: context,
      builder: (context) => AddProjectDialog(
        store: controller.addProjectStore,
        onSubmit: controller.addProject,
      ),
    );
  }

  Future<void> onNewProject() async {
    unawaited(controller.startCreatingProject());

    final name = await showDialog<String>(
      context: context,
      builder: (context) => NewProjectDialog(
        store: controller.newProjectStore,
        onParentChanged: controller.selectParent,
        onSubmit: controller.createProject,
      ),
    );

    if (name != null && mounted) {
      await context.pushRoute(ProjectDetailRoute(name: name));
      await controller.refresh();
    }
  }

  Future<void> onTapProject(ProjectOverviewEntity overview) async {
    await context.pushRoute(
      ProjectDetailRoute(name: overview.project.name),
    );
    await controller.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.projects),
        actions: [
          TextButton.icon(
            onPressed: onAddProject,
            icon: const Icon(Icons.create_new_folder_outlined),
            label: Text(context.l10n.add_existing_project),
          ),
          FilledButton.icon(
            onPressed: onNewProject,
            icon: const Icon(Icons.add),
            label: Text(context.l10n.new_project),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: store,
        builder: (context, state, child) {
          return switch (state) {
            ProjectsStoreInitialState() => const Offstage(),
            ProjectsStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            ProjectsStoreFailureState(:final failure) =>
              ProjectsFailureComponent(
                failure: failure,
                onRetry: controller.retry,
              ),
            ProjectsStoreEmptyState() => ProjectsEmptyComponent(
              onAddProject: onAddProject,
            ),
            ProjectsStoreSuccessState(:final projects) =>
              ProjectsSuccessComponent(
                projects: projects,
                onTap: onTapProject,
              ),
          };
        },
      ),
    );
  }
}
