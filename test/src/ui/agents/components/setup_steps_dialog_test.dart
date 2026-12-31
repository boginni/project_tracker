import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:project_tracker/src/domain/dto/entities/project_identity_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/setup_step_entity.dart';
import 'package:project_tracker/src/domain/repositories/project_setup_repository.dart';
import 'package:project_tracker/src/ui/agents/components/setup_steps_dialog.dart';
import 'package:project_tracker/src/ui/agents/controllers/open_project_store.dart';
import 'package:project_tracker/src/ui/agents/controllers/setup_steps_editor_controller.dart';

class _MockSetupRepository extends Mock implements ProjectSetupRepository {}

void main() {
  setUpAll(() => registerFallbackValue(<SetupStepEntity>[]));

  testWidgets(
    'given loaded steps when one is removed, added, moved and saved then the new list is saved in order',
    (tester) async {
      final repository = _MockSetupRepository();
      final card = OpenProjectStore(
        project: const ProjectIdentityEntity(name: 'app', path: '/code/app'),
      );
      final editor = SetupStepsEditorController(repository, card: card);
      addTearDown(card.dispose);
      when(() => repository.getSteps('app')).thenAnswer(
        (_) async => const Result.success([
          SetupStepEntity(command: 'flutter pub get'),
          SetupStepEntity(command: 'old'),
        ]),
      );
      when(
        () => repository.setSteps('app', any()),
      ).thenAnswer((_) async => const Result.success(null));

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SetupStepsDialog(
            card: card,
            onAdd: editor.add,
            onRemove: editor.remove,
            onReorder: editor.reorder,
            onUseDefaults: editor.useDefaults,
            onSave: editor.save,
          ),
        ),
      );
      await editor.open();
      await tester.pumpAndSettle();
      expect(card.setupStepsEditor.hasChanges, isFalse);

      await tester.tap(find.byTooltip('Delete').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add step'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(2), 'make');
      await tester.enterText(find.byType(TextField).at(3), 'native');
      editor.reorder(1, 0);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final saved =
          verify(
                () => repository.setSteps('app', captureAny()),
              ).captured.single
              as List<SetupStepEntity>;
      expect(
        [for (final step in saved) '${step.workingDirectory}: ${step.command}'],
        ['native: make', ': flutter pub get'],
      );
      expect(card.setupStepsEditor.hasChanges, isFalse);
    },
  );
}
