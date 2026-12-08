import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_block_entity.dart';
import 'package:project_tracker/src/domain/dto/entities/chat_permission_request_entity.dart';
import 'package:project_tracker/src/ui/agent_chat/components/agent_chat_component.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/agent_chat_store.dart';
import 'package:project_tracker/src/ui/agent_chat/controllers/chat_entry.dart';

void main() {
  testWidgets(
    'given a chat with a pending permission when tapping Allow then the answer goes out for that request',
    (tester) async {
      const request = ChatPermissionRequestEntity(
        id: 'r1',
        toolUseId: 't1',
        toolName: 'Bash',
        description: 'Run the tests',
        canRemember: true,
      );
      final store = AgentChatStore(id: '1', title: 'Chat')
        ..entries = const [
          UserChatEntry('Run the tests'),
          AssistantChatEntry('Sure, **running** them now.'),
          ToolChatEntry(
            ChatToolUseBlockEntity(
              id: 't1',
              toolName: 'Bash',
              summary: 'flutter test',
              input: {'command': 'flutter test'},
            ),
            permission: request,
          ),
        ];
      final answers = <(String, bool, bool)>[];
      final toggled = <int>[];

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppL10n.localizationsDelegates,
          supportedLocales: AppL10n.supportedLocales,
          home: Scaffold(
            body: AgentChatComponent(
              store: store,
              onSend: () {},
              onAnswer: (request, {required allow, remember = false}) =>
                  answers.add((request.id, allow, remember)),
              onToggleTool: (_) {},
              onToggleGroup: toggled.add,
              onCopy: (_) {},
              onToggleAutoMode: () {},
              onStop: () {},
            ),
          ),
        ),
      );

      expect(find.text('Run the tests'), findsWidgets);
      expect(find.text('Always allow'), findsOneWidget);

      await tester.tap(find.text('Allow'));

      expect(answers, [('r1', true, false)]);

      await tester.tap(find.byTooltip('Collapse').first);

      expect(toggled, [1]);
    },
  );
}
