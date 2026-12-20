class SynchronizedOutputBuffer {
  static const beginUpdate = '\x1b[?2026h';
  static const endUpdate = '\x1b[?2026l';

  final _ready = StringBuffer();
  final _held = StringBuffer();
  var _carry = '';
  var _isHolding = false;

  bool get isHolding => _isHolding;

  bool get hasReady => _ready.isNotEmpty;

  int get length => _ready.length + _held.length + _carry.length;

  void add(String chunk) {
    var output = _carry + chunk;

    _carry = '';

    while (output.isNotEmpty) {
      final marker = _isHolding ? endUpdate : beginUpdate;
      final index = output.indexOf(marker);

      if (index == -1) {
        final partial = _partialMarkerLength(output, marker);

        _target.write(output.substring(0, output.length - partial));
        _carry = output.substring(output.length - partial);
        return;
      }

      _target.write(output.substring(0, index));
      output = output.substring(index + marker.length);

      if (_isHolding) {
        _ready.write(_held);
        _held.clear();
      }

      _isHolding = !_isHolding;
    }
  }

  String takeReady() {
    final text = _ready.toString();

    _ready.clear();

    return text;
  }

  String takeAll() {
    final text = '$_ready$_held$_carry';

    _ready.clear();
    _held.clear();
    _carry = '';
    _isHolding = false;

    return text;
  }

  StringBuffer get _target => _isHolding ? _held : _ready;

  static int _partialMarkerLength(String output, String marker) {
    for (var length = marker.length - 1; length > 0; length--) {
      if (output.endsWith(marker.substring(0, length))) {
        return length;
      }
    }

    return 0;
  }
}
