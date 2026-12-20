import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final wrap in [false, true])
    for (final overlay in [true, false])
      for (final mode in ['page', 'dock', 'both', 'none']) {
        testWidgets('wrap=$wrap overlay=$overlay $mode', (tester) async {
          tester.view
            ..physicalSize = const Size(1200, 700)
            ..devicePixelRatio = 1;
          final page = ValueNotifier(0), dock = ValueNotifier(0);
          final errors = <String>[];
          final old = FlutterError.onError!;
          FlutterError.onError = (d) {
            if (errors.isEmpty)
              debugPrint('FIRST $d'.split('\n').take(22).join('\n'));
            errors.add('${d.exception}'.split('\n').first);
          };
          Widget box(Widget c) =>
              wrap ? Semantics(container: true, child: c) : c;
          await tester.pumpWidget(
            MaterialApp(
              builder: (context, child) => Row(
                children: [
                  Expanded(child: box(child!)),
                  SizedBox(
                    width: 400,
                    child: box(
                      (overlay
                          ? (Widget w) => Overlay.wrap(child: w)
                          : (Widget w) => w)(
                        Material(
                          child: ValueListenableBuilder(
                            valueListenable: dock,
                            builder: (c, v, _) => Column(
                              children: [
                                if (overlay)
                                  IconButton(
                                    tooltip: 'New chat',
                                    onPressed: () {},
                                    icon: const Icon(Icons.add),
                                  )
                                else
                                  const Icon(Icons.add),
                                if (v.isEven)
                                  const Text('No terminals open')
                                else ...[
                                  Text('Working $v'),
                                  Expanded(
                                    child: ListView(children: [Text('msg $v')]),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              home: Scaffold(
                body: ValueListenableBuilder(
                  valueListenable: page,
                  builder: (c, v, _) => Column(
                    children: [
                      Text('Page $v'),
                      IconButton(
                        tooltip: 'b $v',
                        onPressed: () {},
                        icon: const Icon(Icons.abc),
                      ),
                      if (v % 3 == 0) const Text('extra'),
                    ],
                  ),
                ),
              ),
            ),
          );
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(location: Offset.zero);
          for (var round = 0; round < 6; round++) {
            if (overlay)
              await mouse.moveTo(tester.getCenter(find.byTooltip('New chat')));
            for (var phase = 0; phase < 2; phase++) {
              for (var i = 0; i < 30; i++) {
                if (mode == 'page' || mode == 'both') page.value++;
                if ((mode == 'dock' || mode == 'both') && i % 3 == round % 3)
                  dock.value++;
                await tester.pump(const Duration(milliseconds: 16));
              }
              if (phase == 0) await mouse.moveTo(const Offset(2, 690));
            }
          }
          FlutterError.onError = old;
          debugPrint(
            'RESULT wrap=$wrap overlay=$overlay $mode errors=${errors.length} ${errors.toSet().take(3)}',
          );
          await tester.pumpWidget(const SizedBox());
        });
      }
}
