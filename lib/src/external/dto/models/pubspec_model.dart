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
        for (final section in ['dependencies', 'dev_dependencies'])
          if (map[section] case final YamlMap dependencies)
            for (final dependency in dependencies.values)
              if (dependency case YamlMap(
                :final value,
              ) when value['path'] is String)
                p.normalize(p.join(directory, value['path'] as String)),
      ],
    );
  }

  static String _trimmedText(Object? value) =>
      value is String ? value.trim() : '';
}
