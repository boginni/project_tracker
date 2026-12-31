import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/account_project_entity.dart';
import 'package:project_tracker/src/ui/account_projects/components/account_projects_dialog.dart';
import 'package:project_tracker/src/ui/account_projects/controllers/account_projects_store.dart';

void main() {
  testWidgets(
    'given a new and an already added project picked when shown then only the new one can be added and both can be cloned',
    (tester) async {
      var addCalls = 0;
      final store = AccountProjectsStore()
        ..state = AccountProjectsStoreState.success(const [
          AccountProjectEntity(name: 'music_lib', remoteUrl: 'url-a'),
          AccountProjectEntity(
            name: 'violin_app',
            remoteUrl: 'url-b',
            isTracked: true,
          ),
        ])
        ..selectedNames = {'music_lib', 'violin_app'};
      addTearDown(store.dispose);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AccountProjectsDialog(
            store: store,
            onToggle: (_) {},
            onToggleAll: () {},
            onSave: () {},
            onAdd: () => addCalls++,
            onClone: () {},
            onSignIn: () {},
            onRetry: () {},
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Added, not cloned'), findsOneWidget);
      expect(find.text('Clone 2'), findsOneWidget);

      await tester.tap(find.text('Add 1'));
      expect(addCalls, 1);
    },
  );
}
