class MarkdownBlocksFormat {
  const MarkdownBlocksFormat();

  List<String> split(String markdown) {
    final blocks = <String>[];
    final openBlock = <String>[];
    var fence = '';

    void close() {
      if (openBlock.isNotEmpty) {
        blocks.add(openBlock.join('\n'));
        openBlock.clear();
      }
    }

    for (final line in markdown.split('\n')) {
      final trimmed = line.trimLeft();

      if (fence.isEmpty && trimmed.startsWith(RegExp('```|~~~'))) {
        fence = trimmed.substring(0, 3);
      } else if (fence.isNotEmpty && trimmed.startsWith(fence)) {
        fence = '';
        openBlock.add(line);
        continue;
      }

      if (fence.isEmpty && trimmed.isEmpty) {
        close();
        continue;
      }

      if (fence.isEmpty && trimmed.startsWith('#') && openBlock.isNotEmpty) {
        close();
      }

      openBlock.add(line);
    }

    close();

    return blocks;
  }
}
