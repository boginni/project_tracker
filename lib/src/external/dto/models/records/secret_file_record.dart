class SecretFileRecord {
  const SecretFileRecord({required this.path, required this.bytes});

  final String path;
  final List<int> bytes;
}
