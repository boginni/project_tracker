import '../../domain/dto/entities/run_option_entity.dart';
import '../../domain/dto/enums/run_option_kind_enum.dart';

/// The single place that turns a run option into the command a terminal runs.
class RunOptionCommandFormat {
  const RunOptionCommandFormat();

  /// [device] is the project's `flutter run -d`; [envValues] are the env file's,
  /// set as environment variables for Dart, which servers read through
  /// `Platform.environment` (`-D` defines only reach `String.fromEnvironment`).
  String commandOf(
    RunOptionEntity option, {
    required String device,
    required Map<String, String> envValues,
  }) {
    final entryPoint = option.entryPoint.trim();
    final envFile = option.envFile.trim();
    final arguments = option.arguments.trim();
    final parts = switch (option.kind) {
      RunOptionKindEnum.flutter => [
        'flutter run -d ${quoted(device)}',
        if (entryPoint.isNotEmpty) '-t ${quoted(entryPoint)}',
        if (envFile.isNotEmpty) '--dart-define-from-file=${quoted(envFile)}',
      ],
      RunOptionKindEnum.dart => [
        if (envValues.isNotEmpty) 'env',

        for (final variable in envValues.entries)
          quoted('${variable.key}=${variable.value}'),

        'dart run',
        if (entryPoint.isNotEmpty) quoted(entryPoint),
      ],
      RunOptionKindEnum.python => [
        if (envFile.isNotEmpty) 'set -a && . ${quoted(envFile)} && set +a &&',
        'python3',
        quoted(entryPoint.isEmpty ? 'main.py' : entryPoint),
      ],
      RunOptionKindEnum.shell => [option.command.trim()],
      RunOptionKindEnum.group => const <String>[],
    };

    return [...parts, if (arguments.isNotEmpty) arguments].join(' ');
  }

  /// `KEY=value` lines; blank lines, comments and `export ` prefixes are skipped, quotes around a value dropped.
  Map<String, String> envValuesOf(String envText) {
    final values = <String, String>{};

    for (final line in envText.split('\n')) {
      final text = line.trim().replaceFirst(RegExp(r'^export\s+'), '');
      final equalsIndex = text.indexOf('=');
      final isValue = text.startsWith('#') == false && equalsIndex > 0;

      if (isValue) {
        final rawValue = text.substring(equalsIndex + 1).trim();

        values[text.substring(0, equalsIndex).trim()] = rawValue.replaceAll(
          RegExp(r'''^["']|["']$'''),
          '',
        );
      }
    }

    return values;
  }

  String quoted(String text) => "'${text.replaceAll("'", r"'\''")}'";
}
