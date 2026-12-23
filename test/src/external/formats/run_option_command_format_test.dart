import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/run_option_entity.dart';
import 'package:project_tracker/src/domain/dto/enums/run_option_kind_enum.dart';
import 'package:project_tracker/src/external/formats/run_option_command_format.dart';

void main() {
  const format = RunOptionCommandFormat();

  test(
    'given a Flutter option with an entry point, an env file and arguments '
    'when its command is written '
    'then it runs on the project device with each of them',
    () {
      const option = RunOptionEntity(
        name: 'Dev',
        kind: RunOptionKindEnum.flutter,
        entryPoint: 'lib/main_dev.dart',
        envFile: '.env',
        arguments: '--release',
      );

      expect(
        format.commandOf(option, device: 'linux', envValues: const {}),
        "flutter run -d 'linux' -t 'lib/main_dev.dart' "
        "--dart-define-from-file='.env' --release",
      );
    },
  );

  test(
    'given a Dart option with an env file '
    'when its command is written '
    'then each env value is set in its environment',
    () {
      const option = RunOptionEntity(
        name: 'Server',
        kind: RunOptionKindEnum.dart,
        entryPoint: 'bin/server.dart',
        envFile: '.env',
      );

      expect(
        format.commandOf(
          option,
          device: 'linux',
          envValues: format.envValuesOf(
            '# keys\nPORT=8080\nexport NAME="api"\n',
          ),
        ),
        "env 'PORT=8080' 'NAME=api' dart run 'bin/server.dart'",
      );
    },
  );

  test(
    'given a Python option with an env file '
    'when its command is written '
    'then the file is loaded into the environment first',
    () {
      const option = RunOptionEntity(
        name: 'App',
        kind: RunOptionKindEnum.python,
        entryPoint: 'app.py',
        envFile: '.env',
        arguments: '--debug',
      );

      expect(
        format.commandOf(option, device: 'linux', envValues: const {}),
        "set -a && . '.env' && set +a && python3 'app.py' --debug",
      );
    },
  );
}
