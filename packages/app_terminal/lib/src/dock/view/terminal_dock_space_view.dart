import 'package:flutter/material.dart';

import '../dock_tab.dart';
import '../terminal_dock_store.dart';

/// Keeps the pages out of the space the dock takes. The dock isn't in here: the
/// pages are laid out once when it opens, closes or is done being resized, and
/// never rebuilt.
class TerminalDockSpaceView<T extends DockTab> extends StatelessWidget {
  const TerminalDockSpaceView({
    super.key,
    required this.store,
    required this.child,
  });

  final TerminalDockStore<T> store;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: store.reservedWidthListenable,
      builder: (context, width, page) {
        return ColoredBox(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: Padding(
            padding: EdgeInsets.only(
              right: store.fittedWidth(
                width,
                windowWidth: MediaQuery.sizeOf(context).width,
              ),
            ),
            child: page,
          ),
        );
      },
      child: child,
    );
  }
}
