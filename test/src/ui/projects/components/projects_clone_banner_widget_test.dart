import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/clone_progress_entity.dart';
import 'package:project_tracker/src/domain/failures/tracker_failures.dart';
import 'package:project_tracker/src/ui/projects/components/projects_clone_banner_widget.dart';

void main() {
  Future<void> pumpBanner(
    WidgetTester tester, {
    CloneProgressEntity? progress,
    Failure? failure,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ProjectsCloneBannerWidget(
            progress: progress,
            failure: failure,
            onSignIn: () {},
            onDismiss: () {},
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets(
    'given a running clone when shown then it names the project and its place',
    (tester) async {
      await pumpBanner(
        tester,
        progress: const CloneProgressEntity(
          total: 3,
          currentProjectName: 'music_lib',
        ),
      );

      expect(find.text('Cloning music_lib (1 of 3)'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    },
  );

  testWidgets(
    'given a signed-out failure when shown then it offers to sign in',
    (tester) async {
      await pumpBanner(tester, failure: const SignedOutFailure());

      expect(find.text('Sign in'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    },
  );

  testWidgets(
    'given no account set up when shown then it says which keys are missing',
    (tester) async {
      await pumpBanner(tester, failure: const AccountNotConfiguredFailure());

      expect(find.textContaining('FIREBASE_API_KEY'), findsOneWidget);
    },
  );
}
