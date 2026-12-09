import 'package:path/path.dart' as p;

import '../../domain/dto/entities/agent_brief_entity.dart';
import '../../domain/dto/entities/harness_principle_entity.dart';

class PrincipleAgentPlanner {
  const PrincipleAgentPlanner({
    required this.repositoryDirectory,
    required this.principlesDirectory,
    required this.writingRulesPath,
    required this.mainClaudeMdPath,
  });

  final String repositoryDirectory;
  final String principlesDirectory;
  final String writingRulesPath;
  final String? mainClaudeMdPath;

  AgentBriefEntity improveWriting({
    required HarnessPrincipleEntity principle,
    required String principlePath,
    required String suggestionPath,
  }) {
    final mainClaudeMdPath = this.mainClaudeMdPath;

    return AgentBriefEntity(
      workingDirectory: repositoryDirectory,
      filesLoadedAtStart: [p.join(repositoryDirectory, 'CLAUDE.md')],
      filesToldToRead: [
        writingRulesPath,
        principlePath,
        ?mainClaudeMdPath,
      ],
      prompt: _improveWritingPrompt(principle, principlePath, suggestionPath),
    );
  }

  String _improveWritingPrompt(
    HarnessPrincipleEntity principle,
    String principlePath,
    String suggestionPath,
  ) {
    final mainClaudeMdPath = this.mainClaudeMdPath;
    final check = mainClaudeMdPath == null
        ? ''
        : '3. Check its `implementation` against the main CLAUDE.md '
              '($mainClaudeMdPath): only say CLAUDE.md reflects something if '
              'you found it there.\n';

    return 'A program started you to improve how one principle is written. '
        'Nobody reads your messages, so never stop to ask; when in doubt, '
        'keep the original text.\n'
        'Principle: "${principle.title}" ($principlePath).\n'
        '1. Read the writing rules in $writingRulesPath and follow them '
        'exactly.\n'
        '2. Read the principle, then two or three other principles in '
        '$principlesDirectory to match their tone and length.\n'
        '$check'
        'Write your suggestion to $suggestionPath, as the rules describe '
        '(title, statement, explanation, implementation, exceptions, '
        'summary). Keep the meaning and keep `statement` as the user wrote '
        'it. Do not edit principle.json or any other file.\n'
        'End with one line saying what you changed.';
  }
}
