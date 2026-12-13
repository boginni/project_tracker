import 'dart:io';

import 'package:app_terminal/app_terminal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:project_tracker/src/domain/dto/params/start_terminal_params_entity.dart';
import 'package:project_tracker/src/external/datasources/terminal_datasource.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'given a real pty when running a command then its output streams back',
    (tester) async {
      final folder = Directory.systemTemp.createTempSync('pty_test');
      final process = await const TerminalDatasource(PtyDatasource(), 'tracker')
          .start(
            StartTerminalParamsEntity(
              workingDirectory: folder.path,
              initialCommand: r'echo "pty-$((20+22))" && pwd && exit 7',
            ),
          );

      final output = StringBuffer();
      final subscription = process.output.listen(output.write);

      final exitCode = await tester.runAsync(
        () => process.exitCode.timeout(const Duration(seconds: 20)),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await subscription.cancel();
      folder.deleteSync(recursive: true);

      expect(output.toString(), contains('pty-42'));
      expect(output.toString(), contains(folder.path));
      expect(exitCode, 7);
    },
  );
}
