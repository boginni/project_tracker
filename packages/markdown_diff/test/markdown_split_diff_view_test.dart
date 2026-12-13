import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:markdown_diff/markdown_diff.dart';

void main() {
  testWidgets(
    'given two documents when switching to source then the raw markdown shows, and expanding a fold reveals hidden lines',
    (tester) async {
      final controller = MarkdownDiffStore();
      final oldText = [
        '# Title',
        for (var index = 0; index < 12; index++) 'Line $index',
        '- **old** item',
      ].join('\n');
      final newText = [
        '# Title',
        for (var index = 0; index < 12; index++) 'Line $index',
        '- **new** item',
      ].join('\n');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: MarkdownSplitDiffView(
                oldText: oldText,
                newText: newText,
                controller: controller,
                oldTitle: 'Current',
                newTitle: 'Suggested',
              ),
            ),
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();

      expect(find.text('+0  −0  ~1'), findsOneWidget);
      expect(find.text('Line 5'), findsNothing);
      expect(find.text('⋯ 10 unchanged lines'), findsOneWidget);

      await tester.tap(find.text('⋯ 10 unchanged lines'));
      await tester.pump();
      expect(find.text('Line 5'), findsNWidgets(2));

      await tester.tap(find.text('Source'));
      await tester.pump();
      expect(controller.isRendered, isFalse);
      expect(
        find.textContaining('**new**', findRichText: true),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
