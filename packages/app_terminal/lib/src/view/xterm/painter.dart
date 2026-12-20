// Copied from xterm 4.0.0 (MIT, see LICENSE in this folder) so the painter
// can be changed; the rest of xterm is used from the package.
// ignore_for_file: implementation_imports, invalid_use_of_internal_member, avoid_setters_without_getters, comment_references, prefer_const_constructors, prefer_final_in_for_each, sort_child_properties_last, avoid_bool_literals_in_conditional_expressions, cast_nullable_to_non_nullable, deprecated_member_use, use_late_for_private_fields_and_variables, directives_ordering

import 'dart:ui';
import 'package:flutter/painting.dart';

import 'package:xterm/src/ui/palette_builder.dart';
import 'package:xterm/src/ui/paragraph_cache.dart';
import 'package:xterm/xterm.dart';

/// Encapsulates the logic for painting various terminal elements.
class TerminalPainter {
  TerminalPainter({
    required TerminalTheme theme,
    required TerminalStyle textStyle,
    required TextScaler textScaler,
  }) : _textStyle = textStyle,
       _theme = theme,
       _textScaler = textScaler;

  /// A lookup table from terminal colors to Flutter colors.
  late var _colorPalette = PaletteBuilder(_theme).build();

  /// Size of each character in the terminal.
  late var _cellSize = _measureCharSize();

  /// The cached for cells in the terminal. Should be cleared when the same
  /// cell no longer produces the same visual output. For example, when
  /// [_textStyle] is changed, or when the system font changes.
  final _paragraphCache = ParagraphCache(10240);

  TerminalStyle get textStyle => _textStyle;
  TerminalStyle _textStyle;
  set textStyle(TerminalStyle value) {
    if (value == _textStyle) return;
    _textStyle = value;
    _cellSize = _measureCharSize();
    _paragraphCache.clear();
    _runCache.clear();
  }

  TextScaler get textScaler => _textScaler;
  TextScaler _textScaler = TextScaler.linear(1.0);
  set textScaler(TextScaler value) {
    if (value == _textScaler) return;
    _textScaler = value;
    _cellSize = _measureCharSize();
    _paragraphCache.clear();
    _runCache.clear();
  }

  TerminalTheme get theme => _theme;
  TerminalTheme _theme;
  set theme(TerminalTheme value) {
    if (value == _theme) return;
    _theme = value;
    _colorPalette = PaletteBuilder(value).build();
    _paragraphCache.clear();
    _runCache.clear();
  }

  Size _measureCharSize() {
    const test = 'mmmmmmmmmm';

    final textStyle = _textStyle.toTextStyle();
    final builder = ParagraphBuilder(textStyle.getParagraphStyle());

    builder.pushStyle(
      textStyle.getTextStyle(textScaler: _textScaler),
    );
    builder.addText(test);

    final paragraph = builder.build();

    paragraph.layout(ParagraphConstraints(width: double.infinity));

    final result = Size(
      paragraph.maxIntrinsicWidth / test.length,
      paragraph.height,
    );

    paragraph.dispose();

    return result;
  }

  /// The size of each character in the terminal.
  Size get cellSize => _cellSize;

  /// When the set of font available to the system changes, call this method to
  /// clear cached state related to font rendering.
  void clearFontCache() {
    _cellSize = _measureCharSize();
    _paragraphCache.clear();
    _runCache.clear();
  }

  /// Paints the cursor based on the current cursor type.
  void paintCursor(
    Canvas canvas,
    Offset offset, {
    required TerminalCursorType cursorType,
    bool hasFocus = true,
  }) {
    final paint = Paint()
      ..color = _theme.cursor
      ..strokeWidth = 1;

    if (hasFocus == false) {
      paint.style = PaintingStyle.stroke;
      canvas.drawRect(offset & _cellSize, paint);
      return;
    }

    switch (cursorType) {
      case TerminalCursorType.block:
        paint.style = PaintingStyle.fill;
        canvas.drawRect(offset & _cellSize, paint);
        return;
      case TerminalCursorType.underline:
        return canvas.drawLine(
          Offset(offset.dx, _cellSize.height - 1),
          Offset(offset.dx + _cellSize.width, _cellSize.height - 1),
          paint,
        );
      case TerminalCursorType.verticalBar:
        return canvas.drawLine(
          Offset(offset.dx, 0),
          Offset(offset.dx, _cellSize.height),
          paint,
        );
    }
  }

  @pragma('vm:prefer-inline')
  void paintHighlight(Canvas canvas, Offset offset, int length, Color color) {
    final endOffset = offset.translate(
      length * _cellSize.width,
      _cellSize.height,
    );

    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;

    canvas.drawRect(
      Rect.fromPoints(offset, endOffset),
      paint,
    );
  }

  /// Paints [line] to [canvas] at [offset]. The x offset of [offset] is usually
  /// 0, and the y offset is the top of the line.
  ///
  /// Changed from xterm 4.0.0: consecutive backgrounds of one color are one
  /// rect, and consecutive printable ASCII cells of one style are one
  /// paragraph. Painting every cell on its own (about 12k draw calls for a full
  /// 200x60 screen) took 50-90 ms of raster time per frame.
  void paintLine(
    Canvas canvas,
    Offset offset,
    BufferLine line,
  ) {
    _paintBackgrounds(canvas, offset, line);
    _paintForegrounds(canvas, offset, line);
  }

  void _paintBackgrounds(Canvas canvas, Offset offset, BufferLine line) {
    final cellData = CellData.empty();
    final cellWidth = _cellSize.width;
    Color? runColor;
    var runStart = 0;

    void flush(int end) {
      if (runColor == null) return;
      canvas.drawRect(
        Rect.fromLTWH(
          offset.dx + runStart * cellWidth,
          offset.dy,
          (end - runStart) * cellWidth + 1,
          _cellSize.height,
        ),
        Paint()..color = runColor,
      );
    }

    for (var i = 0; i < line.length; i++) {
      line.getCellData(i, cellData);
      final color = _backgroundColorOf(cellData);

      if (color != runColor) {
        flush(i);
        runColor = color;
        runStart = i;
      }
    }

    flush(line.length);
  }

  Color? _backgroundColorOf(CellData cellData) {
    if (cellData.flags & CellFlags.inverse != 0) {
      return resolveForegroundColor(cellData.foreground);
    }

    if (cellData.background & CellColor.typeMask == CellColor.normal) {
      return null;
    }

    return resolveBackgroundColor(cellData.background);
  }

  static const _styleFlags =
      CellFlags.bold |
      CellFlags.italic |
      CellFlags.underline |
      CellFlags.faint |
      CellFlags.inverse;

  void _paintForegrounds(Canvas canvas, Offset offset, BufferLine line) {
    final cellData = CellData.empty();
    final cellWidth = _cellSize.width;
    final codes = <int>[];
    var runStart = 0;
    var runKey = 0;
    CellData? runCell;
    var trailingSpaces = 0;

    void flush() {
      final cell = runCell;

      if (cell == null) return;
      codes.length -= trailingSpaces;
      final text = String.fromCharCodes(codes);
      final cacheKey = '$runKey:${_textScaler.hashCode}:$text';
      final paragraph =
          _runCache.get(cacheKey) ??
          _runCache.put(cacheKey, _layout(text, _styleOf(cell)));

      canvas.drawParagraph(
        paragraph,
        offset.translate(runStart * cellWidth, 0),
      );
      codes.clear();
      runCell = null;
      trailingSpaces = 0;
    }

    for (var i = 0; i < line.length; i++) {
      line.getCellData(i, cellData);

      final charCode = cellData.content & CellContent.codepointMask;
      final charWidth = cellData.content >> CellContent.widthShift;
      final flags = cellData.flags & _styleFlags;
      final isUnderlined = flags & CellFlags.underline != 0;

      if ((charCode == 0 || charCode == 0x20) && isUnderlined == false) {
        if (runCell != null) {
          codes.add(0x20);
          trailingSpaces++;
        }

        continue;
      }

      if (charCode >= 0x20 && charCode < 0x7f && charWidth <= 1) {
        final key = Object.hash(
          flags,
          cellData.foreground,
          flags & CellFlags.inverse != 0 ? cellData.background : 0,
        );

        if (runCell == null || key != runKey) {
          flush();
          runCell = CellData.empty()
            ..foreground = cellData.foreground
            ..background = cellData.background
            ..flags = cellData.flags;
          runKey = key;
          runStart = i;
        }

        codes.add(charCode == 0x20 ? 0xA0 : charCode);
        trailingSpaces = 0;
        continue;
      }

      flush();

      if (charCode != 0) {
        paintCellForeground(
          canvas,
          offset.translate(i * cellWidth, 0),
          cellData,
        );
      }

      if (charWidth == 2) {
        i++;
      }
    }

    flush();
  }

  final _runCache = _LruCache<String, Paragraph>(4096);

  TextStyle _styleOf(CellData cellData) {
    final cellFlags = cellData.flags;

    var color = cellFlags & CellFlags.inverse == 0
        ? resolveForegroundColor(cellData.foreground)
        : resolveBackgroundColor(cellData.background);

    if (cellFlags & CellFlags.faint != 0) {
      color = color.withValues(alpha: 0.5);
    }

    return _textStyle.toTextStyle(
      color: color,
      bold: cellFlags & CellFlags.bold != 0,
      italic: cellFlags & CellFlags.italic != 0,
      underline: cellFlags & CellFlags.underline != 0,
    );
  }

  Paragraph _layout(String text, TextStyle style) {
    final builder = ParagraphBuilder(style.getParagraphStyle())
      ..pushStyle(style.getTextStyle(textScaler: _textScaler))
      ..addText(text);

    return builder.build()
      ..layout(const ParagraphConstraints(width: double.infinity));
  }

  @pragma('vm:prefer-inline')
  void paintCell(Canvas canvas, Offset offset, CellData cellData) {
    paintCellBackground(canvas, offset, cellData);
    paintCellForeground(canvas, offset, cellData);
  }

  /// Paints the character in the cell represented by [cellData] to [canvas] at
  /// [offset].
  @pragma('vm:prefer-inline')
  void paintCellForeground(Canvas canvas, Offset offset, CellData cellData) {
    final charCode = cellData.content & CellContent.codepointMask;

    if (charCode == 0) return;

    final cacheKey = cellData.getHash() ^ _textScaler.hashCode;
    var paragraph = _paragraphCache.getLayoutFromCache(cacheKey);

    if (paragraph == null) {
      final cellFlags = cellData.flags;

      var color = cellFlags & CellFlags.inverse == 0
          ? resolveForegroundColor(cellData.foreground)
          : resolveBackgroundColor(cellData.background);

      if (cellData.flags & CellFlags.faint != 0) {
        color = color.withValues(alpha: 0.5);
      }

      final style = _textStyle.toTextStyle(
        color: color,
        bold: cellFlags & CellFlags.bold != 0,
        italic: cellFlags & CellFlags.italic != 0,
        underline: cellFlags & CellFlags.underline != 0,
      );

      // Flutter does not draw an underline below a space which is not between
      // other regular characters. As only single characters are drawn, this
      // will never produce an underline below a space in the terminal. As a
      // workaround the regular space CodePoint 0x20 is replaced with
      // the CodePoint 0xA0. This is a non breaking space and a underline can be
      // drawn below it.
      var char = String.fromCharCode(charCode);

      if (cellFlags & CellFlags.underline != 0 && charCode == 0x20) {
        char = String.fromCharCode(0xA0);
      }

      paragraph = _paragraphCache.performAndCacheLayout(
        char,
        style,
        _textScaler,
        cacheKey,
      );
    }

    canvas.drawParagraph(paragraph, offset);
  }

  /// Paints the background of a cell represented by [cellData] to [canvas] at
  /// [offset].
  @pragma('vm:prefer-inline')
  void paintCellBackground(Canvas canvas, Offset offset, CellData cellData) {
    late Color color;
    final colorType = cellData.background & CellColor.typeMask;

    if (cellData.flags & CellFlags.inverse != 0) {
      color = resolveForegroundColor(cellData.foreground);
    } else if (colorType == CellColor.normal) {
      return;
    } else {
      color = resolveBackgroundColor(cellData.background);
    }

    final paint = Paint()..color = color;
    final doubleWidth = cellData.content >> CellContent.widthShift == 2;
    final widthScale = doubleWidth ? 2 : 1;
    final size = Size(_cellSize.width * widthScale + 1, _cellSize.height);

    canvas.drawRect(offset & size, paint);
  }

  /// Get the effective foreground color for a cell from information encoded in
  /// [cellColor].
  @pragma('vm:prefer-inline')
  Color resolveForegroundColor(int cellColor) {
    final colorType = cellColor & CellColor.typeMask;
    final colorValue = cellColor & CellColor.valueMask;

    switch (colorType) {
      case CellColor.normal:
        return _theme.foreground;
      case CellColor.named:
      case CellColor.palette:
        return _colorPalette[colorValue];
      case CellColor.rgb:
      default:
        return Color(colorValue | 0xFF000000);
    }
  }

  /// Get the effective background color for a cell from information encoded in
  /// [cellColor].
  @pragma('vm:prefer-inline')
  Color resolveBackgroundColor(int cellColor) {
    final colorType = cellColor & CellColor.typeMask;
    final colorValue = cellColor & CellColor.valueMask;

    switch (colorType) {
      case CellColor.normal:
        return _theme.background;
      case CellColor.named:
      case CellColor.palette:
        return _colorPalette[colorValue];
      case CellColor.rgb:
      default:
        return Color(colorValue | 0xFF000000);
    }
  }
}

class _LruCache<K, V> {
  _LruCache(this.maximumSize);

  final int maximumSize;
  final _entries = <K, V>{};

  V? get(K key) {
    final value = _entries.remove(key);

    if (value != null) _entries[key] = value;

    return value;
  }

  V put(K key, V value) {
    _entries[key] = value;

    if (_entries.length > maximumSize) _entries.remove(_entries.keys.first);

    return value;
  }

  void clear() => _entries.clear();
}
