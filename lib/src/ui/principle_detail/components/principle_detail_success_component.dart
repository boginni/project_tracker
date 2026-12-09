import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../../../domain/dto/entities/principle_detail_entity.dart';
import 'package:markdown_diff/markdown_diff.dart';

import 'principle_importance_component.dart';
import 'principle_suggestion_component.dart';
import 'principle_header_component.dart';

class PrincipleDetailSuccessComponent extends StatelessWidget {
  const PrincipleDetailSuccessComponent({
    super.key,
    required this.detail,
    required this.importance,
    required this.isSaving,
    required this.onImportanceChanged,
    required this.onImportanceChangeEnd,
    required this.onEdit,
    required this.onToggleStatus,
    required this.onDelete,
    required this.onImproveWriting,
    required this.suggestionDiffController,
    required this.onApplySuggestion,
    required this.onDiscardSuggestion,
  });

  final PrincipleDetailEntity detail;
  final double importance;
  final bool isSaving;
  final ValueSetter<double> onImportanceChanged;
  final ValueSetter<double> onImportanceChangeEnd;
  final VoidCallback onEdit;
  final VoidCallback onToggleStatus;
  final VoidCallback onDelete;
  final VoidCallback onImproveWriting;
  final MarkdownDiffController suggestionDiffController;
  final VoidCallback onApplySuggestion;
  final VoidCallback onDiscardSuggestion;

  @override
  Widget build(BuildContext context) {
    final principle = detail.principle;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final styleSheet = MarkdownStyleSheet.fromTheme(theme).copyWith(
      code: const TextStyle(fontFamily: 'monospace', fontSize: 12.5),
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        PrincipleHeaderComponent(
          principle: principle,
          groupTitle: detail.group?.title,
          isSaving: isSaving,
          onEdit: onEdit,
          onToggleStatus: onToggleStatus,
          onDelete: onDelete,
          onImproveWriting: onImproveWriting,
        ),
        if (detail.suggestion case final suggestion?) ...[
          const SizedBox(height: 16),
          PrincipleSuggestionComponent(
            principle: principle,
            suggestion: suggestion,
            diffController: suggestionDiffController,
            onApply: onApplySuggestion,
            onDiscard: onDiscardSuggestion,
          ),
        ],
        const SizedBox(height: 16),
        PrincipleImportanceComponent(
          importance: importance,
          isSaving: isSaving,
          onChanged: onImportanceChanged,
          onChangeEnd: onImportanceChangeEnd,
        ),
        const SizedBox(height: 24),
        if (principle.statement.isNotEmpty) ...[
          Text(context.l10n.you_said, style: textTheme.titleSmall),
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: theme.colorScheme.primary, width: 3),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: SelectableText(
                principle.statement,
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
        Text(context.l10n.why_it_exists, style: textTheme.titleSmall),
        const SizedBox(height: 8),
        MarkdownBody(
          data: principle.explanation.isEmpty ? '—' : principle.explanation,
          selectable: true,
          styleSheet: styleSheet,
        ),
        const SizedBox(height: 24),
        Text(
          context.l10n.where_claude_md_reflects_it,
          style: textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        MarkdownBody(
          data: principle.implementation.isEmpty
              ? '—'
              : principle.implementation,
          selectable: true,
          styleSheet: styleSheet,
        ),
        if (principle.exceptions.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(context.l10n.exceptions, style: textTheme.titleSmall),
          const SizedBox(height: 8),
          MarkdownBody(
            data: principle.exceptions,
            selectable: true,
            styleSheet: styleSheet,
          ),
        ],
      ],
    );
  }
}
