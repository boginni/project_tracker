import 'package:app_l10n/app_l10n.dart';
import 'package:feature_git_components/feature_git_components.dart';
import 'package:flutter/widgets.dart';

GitTextsEntity getAppGitTexts(BuildContext context) {
  final l10n = context.l10n;

  return GitTextsEntity(
    fetch: l10n.fetch,
    commit: l10n.commit,
    push: l10n.push,
    refresh: l10n.refresh,
    tryAgain: l10n.try_again,
    cancel: l10n.cancel,
    close: l10n.close,
    clearSelection: l10n.clear_selection,
    selectAll: l10n.select_all,
    noRepositories: l10n.no_tracked_projects,
    notAGitRepository: l10n.not_a_git_repository,
    reviewAndCommit: l10n.review_and_commit,
    seeEachDiffAndWriteMessages: l10n.see_each_diff_and_write_messages,
    oneMessageForAll: l10n.one_message_for_all,
    commitsEverythingInEachRepository: l10n.commits_everything_in_each_project,
    commitMessage: l10n.commit_message,
    messageCannotBeEmpty: l10n.message_cannot_be_empty,
    leaveEmptyToSkipThisRepository: l10n.leave_empty_to_skip_this_project,
    commitRepositoriesWithAMessage: l10n.commit_projects_with_a_message,
    nothingToCommit: l10n.nothing_to_commit,
    reviewAndPush: l10n.review_and_push,
    nothingToPush: l10n.nothing_to_push,
    noRemoteToPushTo: l10n.no_remote_to_push_to,
    notOnABranch: l10n.not_on_a_branch,
    xSelected: l10n.x_selected,
    xChanged: l10n.x_changed,
    xCommitsToPush: l10n.x_commits_to_push,
    xCommitsBehind: l10n.x_commits_behind,
    xMoreCommits: l10n.x_more_commits,
    xOfYSucceeded: l10n.x_of_y_succeeded,
    commitsAllChangesInX: l10n.commits_all_changes_in_x,
    publishesThisBranchToX: l10n.publishes_this_branch_to_x,
    pushXRepositories: l10n.push_x_projects,
  );
}
