import 'package:app_l10n/app_l10n.dart';
import 'package:feature_git/feature_git.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CommitsDialog extends StatelessWidget {
  const CommitsDialog({
    super.key,
    required this.title,
    required this.commits,
    required this.commitCount,
  });

  final String title;
  final List<CommitEntity> commits;

  /// Can be more than [commits] holds.
  final int commitCount;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_Hm();
    final hiddenCount = commitCount - commits.length;

    return AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 560,
        height: 420,
        child: commits.isEmpty
            ? Center(child: Text(context.l10n.no_commits))
            : ListView.builder(
                itemCount: commits.length + (hiddenCount > 0 ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == commits.length) {
                    return ListTile(
                      title: Text(context.l10n.x_more_not_shown(hiddenCount)),
                    );
                  }

                  final commit = commits[index];

                  return ListTile(
                    title: Text(commit.subject),
                    subtitle: Text(
                      [
                        commit.hash,
                        if (commit.author.isNotEmpty) commit.author,
                        if (commit.committedAt case final committedAt?)
                          dateFormat.format(committedAt.toLocal()),
                      ].join(' · '),
                    ),
                  );
                },
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.close),
        ),
      ],
    );
  }
}
