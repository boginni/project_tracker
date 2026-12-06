import 'package:get_it/get_it.dart';
import 'package:path/path.dart' as p;

import '../../domain/environment.dart';
import '../../domain/repositories/desktop_repository.dart';
import '../../domain/repositories/agent_repository.dart';
import '../../domain/repositories/harness_history_repository.dart';
import '../../domain/repositories/harness_layer_repository.dart';
import '../../domain/repositories/proposal_repository.dart';
import '../../domain/repositories/project_repository.dart';
import '../../domain/repositories/rule_repository.dart';
import '../../domain/repositories/terminal_repository.dart';
import '../../domain/repositories/tracker_watch_repository.dart';
import '../../external/datasources/desktop_datasource.dart';
import '../../external/datasources/claude_datasource.dart';
import '../../external/datasources/harness_datasource.dart';
import '../../external/datasources/harness_history_datasource.dart';
import '../../external/datasources/template_datasource.dart';
import '../../external/datasources/terminal_datasource.dart';
import '../../external/datasources/tracker_datasource.dart';
import '../../external/repositories/desktop_repository_impl.dart';
import '../../external/repositories/agent_repository_impl.dart';
import '../../external/repositories/harness_history_repository_impl.dart';
import '../../external/repositories/harness_layer_repository_impl.dart';
import '../../external/repositories/proposal_repository_impl.dart';
import '../../external/repositories/project_repository_impl.dart';
import '../../external/repositories/rule_repository_impl.dart';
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
      () => const TerminalDatasource(Environment.trackerDirectory),
    );

    i.registerFactory(
      () => TemplateDatasource(
        Environment.projectsDirectory.isNotEmpty
            ? Environment.projectsDirectory
            : p.dirname(p.dirname(p.absolute(Environment.trackerDirectory))),
      ),
    );

    i.registerFactory(
      () => const DesktopDatasource(Environment.androidStudioCommand),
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
      () => ProjectRepositoryImpl(i.get(), i.get(), i.get(), i.get()),
    );

    i.registerFactory<RuleRepository>(
      () => RuleRepositoryImpl(i.get()),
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

    i.registerFactory<AgentRepository>(
      () => AgentRepositoryImpl(i.get()),
    );

    i.registerFactory<DesktopRepository>(
      () => DesktopRepositoryImpl(i.get()),
    );

    i.registerFactory<TerminalRepository>(
      () => TerminalRepositoryImpl(i.get()),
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
