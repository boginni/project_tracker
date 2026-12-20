import '../../../domain/dto/entities/project_identity_entity.dart';
import '../../../domain/repositories/project_repository.dart';
import '../../agent_chat/controllers/agent_chat_store.dart';
import '../../terminal/controllers/terminal_controller.dart';
import 'broadcast_store.dart';

class BroadcastController {
  final ProjectRepository repository;
  final BroadcastStore store;
  final TerminalController terminalController;

  const BroadcastController(
    this.repository, {
    required this.store,
    required this.terminalController,
  });

  Future<void> open({Set<String> selectedPaths = const {}}) async {
    terminalController.showAgents();
    store
      ..selection = {...selectedPaths}
      ..targets = {}
      ..isOpen = true;
    store.messageController.clear();
    await load();
  }

  void close() {
    store.isOpen = false;
  }

  Future<void> load() async {
    store.state = BroadcastStoreState.loading();

    final result = await repository.getProjectIdentities();

    if (result.isFailure) {
      store.state = BroadcastStoreState.failure(result.failure);
      result.failure.throwError();
    }

    if (result.success.isEmpty) {
      store.state = BroadcastStoreState.empty();
      return;
    }

    store.state = BroadcastStoreState.success(result.success);
  }

  List<AgentChatStore> chatsOf(ProjectIdentityEntity project) => [
    for (final chat in terminalController.store.tabs)
      if (chat.workingDirectory case final directory?
          when !chat.isClosed && project.contains(directory))
        chat,
  ];

  void toggleProject(String path) {
    final selection = {...store.selection};

    if (selection.remove(path) == false) {
      selection.add(path);
    }

    store.selection = selection;
  }

  void selectTarget(String path, String? chatId) {
    final targets = {...store.targets};

    if (chatId == null) {
      targets.remove(path);
    } else {
      targets[path] = chatId;
    }

    store.targets = targets;
  }

  Future<void> send({required String title}) async {
    final message = store.messageController.text.trim();
    final state = store.state;

    if (message.isEmpty ||
        store.selection.isEmpty ||
        state is! BroadcastStoreSuccessState) {
      return;
    }

    store.isOpen = false;
    store.messageController.clear();

    for (final project in state.projects) {
      if (store.selection.contains(project.path) == false) {
        continue;
      }

      final chat = chatsOf(
        project,
      ).where((chat) => chat.id == store.targets[project.path]).firstOrNull;

      if (chat != null) {
        terminalController.sendTo(chat, message);
        continue;
      }

      await terminalController.openChat(
        title: '${project.name} · $title',
        workingDirectory: project.path,
        prompt: message,
        isShown: false,
        isFromBroadcast: true,
        project: project,
      );
    }
  }
}
