import 'package:path/path.dart' as p;

import '../../domain/dto/entities/feature_consumer_entity.dart';
import '../../domain/dto/entities/feature_library_entity.dart';
import '../../domain/dto/entities/feature_map_entity.dart';
import '../../domain/dto/entities/library_feature_entity.dart';
import '../../domain/dto/entities/tracked_project_entity.dart';
import '../dto/models/pubspec_model.dart';

class FeatureMapBuilder {
  const FeatureMapBuilder({required this.projects});

  final List<FeatureMapProjectInput> projects;

  FeatureMapEntity build() {
    final owners = <String, (TrackedProjectEntity, PubspecModel)>{
      for (final input in projects)
        for (final package in input.packages)
          package.directory: (input.project, package),
    };

    final usedFeatures = <String, Set<String>>{
      for (final input in projects)
        input.project.name: {
          for (final dependency in input.pathDependencies)
            if (owners[p.normalize(dependency)] case (
              final owner,
              final package,
            ) when owner.name != input.project.name)
              '${owner.name}/${package.name}',
        },
    };

    final libraryNames = {
      for (final input in projects)
        if (!input.hasApp && input.packages.isNotEmpty) input.project.name,
      for (final features in usedFeatures.values)
        for (final feature in features) feature.split('/').first,
    };

    List<String> usersOf(String key) => [
      for (final input in projects)
        if (usedFeatures[input.project.name]!.contains(key)) input.project.name,
    ];

    return FeatureMapEntity(
      libraries: [
        for (final input in projects)
          if (libraryNames.contains(input.project.name))
            FeatureLibraryEntity(
              project: input.project,
              features: [
                for (final package in input.packages)
                  LibraryFeatureEntity(
                    library: input.project.name,
                    name: package.name,
                    version: package.version,
                    description: package.description,
                    directory: package.directory,
                    usedBy: usersOf('${input.project.name}/${package.name}'),
                  ),
              ],
            ),
      ],
      consumers: [
        for (final input in projects)
          if (!libraryNames.contains(input.project.name))
            FeatureConsumerEntity(
              project: input.project,
              features: usedFeatures[input.project.name]!.toList()..sort(),
            ),
      ],
    );
  }
}

class FeatureMapProjectInput {
  const FeatureMapProjectInput({
    required this.project,
    required this.hasApp,
    required this.packages,
    required this.pathDependencies,
  });

  final TrackedProjectEntity project;
  final bool hasApp;
  final List<PubspecModel> packages;
  final List<String> pathDependencies;
}
