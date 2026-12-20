enum WorkspaceTaskStatusEnum {
  todo,
  running,
  blocked,
  toTest,
  done,
  failed;

  bool get isFinished => this == toTest || this == done;
}
