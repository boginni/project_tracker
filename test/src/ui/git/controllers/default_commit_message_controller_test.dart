import 'package:feature_git/feature_git.dart';
import 'package:feature_git_components/feature_git_components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/ui/git/controllers/default_commit_message_controller.dart';

void main() {
  const controller = DefaultCommitMessageController();
  const app = GitRepositoryEntity(name: 'app', path: '/tmp/app');
  const lib = GitRepositoryEntity(name: 'lib', path: '/tmp/lib');

  test('given an empty quick commit message when filled then it becomes '
      'bulk commit', () {
    final store = QuickCommitStore()..messageController.text = '  ';

    controller.fillQuickCommit(store);

    expect(store.messageController.text, 'bulk commit');
  });

  test('given a typed quick commit message when filled then it stays', () {
    final store = QuickCommitStore()..messageController.text = 'Fix the dock';

    controller.fillQuickCommit(store);

    expect(store.messageController.text, 'Fix the dock');
  });

  test('given a review with one empty message when filled then only the empty '
      'one becomes bulk commit', () {
    final store = CommitReviewStore()..repositories = const [app, lib];
    store.messageControllerOf(app).text = 'Add remotes';

    controller.fillCommitReview(store);

    expect(store.messageControllerOf(app).text, 'Add remotes');
    expect(store.messageControllerOf(lib).text, 'bulk commit');
  });
}
