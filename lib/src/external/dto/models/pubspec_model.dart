import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

class PubspecModel {
  const PubspecModel({
    required this.name,
    required this.version,
    required this.description,
    required this.directory,
    required this.pathDependencies,
  });

  final String name;
  final String version;
  final String description;
  final String directory;
  final List<String> pathDependencies;

  factory PubspecModel.fromYaml(String source, {required String directory}) {
    final yaml = loadYaml(source);
    final map = yaml is YamlMap ? yaml : YamlMap();

    return PubspecModel(
      name: _trimmedText(map['name']),
      version: _trimmedText(map['version']),
      description: _trimmedText(map['description']),
      directory: directory,
      pathDependencies: [
        for (final path in _dependencyPathsIn(map))
          p.normalize(p.join(directory, path)),
      ],
    );
  }

  static Iterable<String> _dependencyPathsIn(YamlMap map) => [
    map['dependencies'],
    map['dev_dependencies'],
  ].whereType<YamlMap>().expand(_pathsOf);

  static Iterable<String> _pathsOf(YamlMap dependencies) => dependencies.values
      .whereType<YamlMap>()
      .map((dependency) => dependency['path'])
      .whereType<String>();

  static String _trimmedText(Object? field) =>
      field is String ? field.trim() : '';
}
