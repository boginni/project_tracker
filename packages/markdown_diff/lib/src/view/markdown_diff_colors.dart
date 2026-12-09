import 'package:flutter/material.dart';

class MarkdownDiffColors extends ThemeExtension<MarkdownDiffColors> {
  const MarkdownDiffColors({
    required this.added,
    required this.removed,
    required this.modified,
    required this.addedText,
    required this.removedText,
    required this.code,
  });

  final Color added;
  final Color removed;
  final Color modified;
  final Color addedText;
  final Color removedText;
  final Color code;

  static const light = MarkdownDiffColors(
    added: Color(0xFFDDF4E4),
    removed: Color(0xFFFBE1E1),
    modified: Color(0xFFFFF3CF),
    addedText: Color(0xFF1A7F37),
    removedText: Color(0xFFCF222E),
    code: Color(0xFFF6F8FA),
  );

  static const dark = MarkdownDiffColors(
    added: Color(0xFF12301E),
    removed: Color(0xFF3A1719),
    modified: Color(0xFF3A3012),
    addedText: Color(0xFF56D364),
    removedText: Color(0xFFF85149),
    code: Color(0xFF161B22),
  );

  static MarkdownDiffColors of(BuildContext context) {
    final theme = Theme.of(context);

    return theme.extension<MarkdownDiffColors>() ??
        switch (theme.brightness) {
          Brightness.light => light,
          Brightness.dark => dark,
        };
  }

  @override
  MarkdownDiffColors copyWith({
    Color? added,
    Color? removed,
    Color? modified,
    Color? addedText,
    Color? removedText,
    Color? code,
  }) => MarkdownDiffColors(
    added: added ?? this.added,
    removed: removed ?? this.removed,
    modified: modified ?? this.modified,
    addedText: addedText ?? this.addedText,
    removedText: removedText ?? this.removedText,
    code: code ?? this.code,
  );

  @override
  MarkdownDiffColors lerp(MarkdownDiffColors? other, double t) {
    if (other == null) {
      return this;
    }

    return MarkdownDiffColors(
      added: Color.lerp(added, other.added, t)!,
      removed: Color.lerp(removed, other.removed, t)!,
      modified: Color.lerp(modified, other.modified, t)!,
      addedText: Color.lerp(addedText, other.addedText, t)!,
      removedText: Color.lerp(removedText, other.removedText, t)!,
      code: Color.lerp(code, other.code, t)!,
    );
  }
}
