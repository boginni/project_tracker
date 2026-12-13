import 'package:flutter_test/flutter_test.dart';
import 'package:project_tracker/src/ui/proposal_detail/formats/markdown_blocks_format.dart';

void main() {
  test(
    'given a document with headings, paragraphs and a fenced block with blank lines when splitting then each block stands alone and the fence stays whole',
    () {
      const markdown =
          '# Title\nIntro line\n\nSecond paragraph\n## Section\n```dart\nfinal a = 1;\n\nfinal b = 2;\n```\n\n- item';

      expect(const MarkdownBlocksFormat().split(markdown), [
        '# Title\nIntro line',
        'Second paragraph',
        '## Section\n```dart\nfinal a = 1;\n\nfinal b = 2;\n```',
        '- item',
      ]);
    },
  );
}
