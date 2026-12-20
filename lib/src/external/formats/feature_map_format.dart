import 'package:path/path.dart' as p;

import '../../domain/dto/entities/feature_consumer_entity.dart';
import '../../domain/dto/entities/feature_library_entity.dart';
import '../../domain/dto/entities/feature_map_entity.dart';
import '../../domain/dto/entities/library_feature_entity.dart';
import '../dto/models/pubspec_model.dart';
import '../dto/models/records/feature_map_project_record.dart';

class FeatureMapFormat {
  const FeatureMapFormat({required this.projects});

  final List<FeatureMapProjectRecord> projects;

  FeatureMapEntity toEntity() {
    final usedFeatures = _usedFeatures();
    final libraryNames = {
      for (final input in projects.where(_isLibrary)) input.project.name,

      for (final feature in usedFeatures.values.expand((features) => features))
        feature.split('/').first,
    };

    final libraries = projects.where(
      (input) => libraryNames.contains(input.project.name),
    );
    final consumers = projects.where(
      (input) => libraryNames.contains(input.project.name) == false,
    );

    return FeatureMapEntity(
      libraries: [
        for (final input in libraries)
          FeatureLibraryEntity(
            project: input.project,
            features: _featuresOf(input, usedFeatures),
          ),
      ],
      consumers: [
        for (final input in consumers)
          FeatureConsumerEntity(
            project: input.project,
            features: usedFeatures[input.project.name]!.toList()..sort(),
          ),
      ],
    );
  }

  /// By project, the features of other projects it depends on, as
  /// `library/feature`.
  Map<String, Set<String>> _usedFeatures() {
    final featureByDirectory = {
      for (final input in projects)
        for (final package in input.packages)
          package.directory: '${input.project.name}/${package.name}',
    };

    return {
      for (final input in projects)
        input.project.name: {
          for (final dependency in input.pathDependencies)
            if (featureByDirectory[p.normalize(dependency)] case final feature?
                when feature.split('/').first != input.project.name)
              feature,
        },
    };
  }

  bool _isLibrary(FeatureMapProjectRecord input) =>
      input.packages.isNotEmpty &&
      (!input.hasApp ||
          input.packages.any((package) => package.name.startsWith('feature_')));

  List<LibraryFeatureEntity> _featuresOf(
    FeatureMapProjectRecord input,
    Map<String, Set<String>> usedFeatures,
  ) {
    final sharedPackages = input.packages.where(
      (package) => input.hasApp == false || _isAppPackage(package) == false,
    );

    return [
      for (final package in sharedPackages)
        LibraryFeatureEntity(
          library: input.project.name,
          name: package.name,
          version: package.version,
          description: package.description,
          directory: package.directory,
          usedBy: _usersOf(
            '${input.project.name}/${package.name}',
            usedFeatures,
          ),
        ),
    ];
  }

  bool _isAppPackage(PubspecModel package) => package.name.startsWith('app_');

  List<String> _usersOf(
    String feature,
    Map<String, Set<String>> usedFeatures,
  ) => [
    for (final user in usedFeatures.entries.where(
      (user) => user.value.contains(feature),
    ))
      user.key,
  ];
}
