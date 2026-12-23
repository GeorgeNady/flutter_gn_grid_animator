import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_grid_animator/gn_grid_animator.dart';

// 200x300 viewport, 2 columns, no spacing: every item is 100x100.
Future<void> pumpGrid(
  WidgetTester tester, {
  ScrollController? controller,
  int itemCount = 40,
  double spacing = 0,
  EdgeInsets? padding,
  Axis scrollDirection = Axis.vertical,
  VoidCallback? onScrollReverse,
  VoidCallback? onScrollForward,
}) async {
  final vertical = scrollDirection == Axis.vertical;
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: SizedBox(
          width: vertical ? 200 : 300,
          height: vertical ? 300 : 200,
          child: GnGridAnimator(
            controller: controller,
            mainAxisSpacing: spacing,
            crossAxisSpacing: 0,
            padding: padding,
            scrollDirection: scrollDirection,
            onScrollReverse: onScrollReverse,
            onScrollForward: onScrollForward,
            children: List.generate(itemCount, (i) => Text('Item $i')),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  late GnGridAnimatorController controller;
  setUp(() => controller = GnGridAnimatorController());

  (int?, int?) visible() {
    final range = (controller.firstVisibleIndex, controller.lastVisibleIndex);
    expect((
      controller.firstVisibleIndexListenable.value,
      controller.lastVisibleIndexListenable.value,
    ), range);
    return range;
  }

  testWidgets('works without a controller or with a plain one', (tester) async {
    await pumpGrid(tester);
    expect(find.text('Item 0'), findsOneWidget);

    final plain = ScrollController();
    await pumpGrid(tester, controller: plain);
    plain.jumpTo(500);
    await tester.pumpAndSettle();
    expect(find.text('Item 10'), findsOneWidget);
    plain.dispose();

    await pumpGrid(tester, controller: controller);
    expect(controller.isIndexControllerAttached, isTrue);
  });

  testWidgets('scrolls and jumps to the row of an index', (tester) async {
    await pumpGrid(tester, controller: controller);
    expect(visible(), (0, 5));

    controller.scrollToIndex(11);
    await tester.pumpAndSettle();
    expect(controller.offset, 500);
    expect(visible(), (10, 15));

    controller.jumpToIndex(20, alignment: 0.5);
    await tester.pumpAndSettle();
    expect(controller.offset, 850);
    expect(visible(), (16, 23));

    controller.jumpToIndex(999);
    await tester.pumpAndSettle();
    expect(controller.offset, 1700);
    expect(visible(), (34, 39));
  });

  testWidgets('accounts for padding and spacing', (tester) async {
    await pumpGrid(
      tester,
      controller: controller,
      spacing: 10,
      padding: const EdgeInsets.only(top: 30),
    );
    controller.jumpToIndex(4);
    await tester.pumpAndSettle();
    expect(controller.offset, 30 + 2 * 110);
    expect(visible(), (4, 9));

    // Only the gap above row 2 is showing, so row 1 is not visible.
    controller.jumpTo(controller.offset - 10);
    await tester.pumpAndSettle();
    expect(controller.firstVisibleIndex, 4);
  });

  testWidgets('works in a horizontal grid', (tester) async {
    await pumpGrid(
      tester,
      controller: controller,
      scrollDirection: Axis.horizontal,
    );
    controller.jumpToIndex(10);
    await tester.pumpAndSettle();
    expect(controller.offset, 500);
    expect(visible(), (10, 15));
  });

  testWidgets('follows changes to the number of items', (tester) async {
    await pumpGrid(tester, controller: controller, itemCount: 3);
    expect(visible(), (0, 2));
    await pumpGrid(tester, controller: controller, itemCount: 5);
    expect(visible(), (0, 4));
    await pumpGrid(tester, controller: controller, itemCount: 0);
    expect(visible(), (null, null));
    controller.jumpToIndex(3);
  });

  testWidgets('is safe before attach, after removal and after dispose', (
    tester,
  ) async {
    controller.scrollToIndex(3);
    expect(controller.firstVisibleIndex, isNull);

    await pumpGrid(tester, controller: controller);
    controller.jumpTo(100);
    await tester.pumpWidget(const SizedBox());
    expect(controller.isIndexControllerAttached, isFalse);
    controller.jumpToIndex(3);
    controller.dispose();
    await tester.pump();
  });

  testWidgets('reports the scroll direction', (tester) async {
    final calls = <String>[];
    await pumpGrid(
      tester,
      onScrollReverse: () => calls.add('reverse'),
      onScrollForward: () => calls.add('forward'),
    );
    await tester.drag(find.byType(GnGridAnimator), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(calls, ['reverse']);
    await tester.drag(find.byType(GnGridAnimator), const Offset(0, 50));
    await tester.pumpAndSettle();
    expect(calls, ['reverse', 'forward']);
  });
}
