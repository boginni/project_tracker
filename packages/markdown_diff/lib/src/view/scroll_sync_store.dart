import 'package:flutter/widgets.dart';

class ScrollSyncStore {
  final _controllers = <ScrollController>{};
  double _fraction = 0;
  bool _syncing = false;
  bool enabled = true;

  ScrollController create() {
    late ScrollController controller;

    controller = ScrollController(onAttach: (_) => _catchUp(controller))
      ..addListener(() => _followSource(controller));
    _controllers.add(controller);

    return controller;
  }

  void remove(ScrollController controller) {
    _controllers.remove(controller);
    controller.dispose();
  }

  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }

    _controllers.clear();
  }

  void _followSource(ScrollController source) {
    if (_syncing || enabled == false || source.hasClients == false) return;
    final position = source.position;

    if (position.hasContentDimensions == false ||
        position.maxScrollExtent <= 0) {
      return;
    }

    _fraction = (position.pixels / position.maxScrollExtent).clamp(0.0, 1.0);

    for (final controller in _controllers) {
      if (controller != source) _jumpToFraction(controller);
    }
  }

  void _catchUp(ScrollController controller) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (enabled && _controllers.contains(controller))
        _jumpToFraction(controller);
    });
  }

  void _jumpToFraction(ScrollController controller) {
    if (controller.hasClients == false) return;
    final position = controller.position;

    if (position.hasContentDimensions == false) return;
    _syncing = true;

    try {
      controller.jumpTo(_fraction * position.maxScrollExtent);
    } finally {
      _syncing = false;
    }
  }
}
