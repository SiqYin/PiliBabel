import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/draggable_pop_badge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(() {
    AppDesignConfig.glassIntensity.value = AppGlassIntensity.standard;
    AppDesignConfig.motionLevel.value = AppMotionLevel.full;
  });

  testWidgets('GlassUnreadBadge renders across all glass intensities', (
    tester,
  ) async {
    for (final intensity in AppGlassIntensity.values) {
      AppDesignConfig.glassIntensity.value = intensity;
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(child: GlassUnreadBadge(label: '12')),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('12'), findsOneWidget);
    }
  });

  testWidgets('GlassUnreadBadge is always a perfect circle', (tester) async {
    final labels = <String?>[null, '5', '95', '99+'];
    for (final compact in [false, true]) {
      for (final label in labels) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: GlassUnreadBadge(label: label, compact: compact),
              ),
            ),
          ),
        );
        await tester.pump();
        final size = tester.getSize(find.byType(GlassUnreadBadge));
        expect(
          size.width,
          equals(size.height),
          reason: 'compact=$compact label=$label should be circular, got $size',
        );
      }
    }
  });

  testWidgets('DraggablePopBadge positions badge cleanly at top-right corner', (
    tester,
  ) async {
    const childKey = ValueKey('target_icon');
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: DraggablePopBadge(
              visible: true,
              label: '95',
              alignment: Alignment.topRight,
              offset: Offset(-4, 4),
              child: SizedBox(key: childKey, width: 42, height: 42),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final childRect = tester.getRect(find.byKey(childKey));
    final badgeRect = tester.getRect(find.byType(GlassUnreadBadge));
    final childCenter = childRect.center;
    final badgeCenter = badgeRect.center;

    expect(badgeCenter.dx, greaterThan(childCenter.dx));
    expect(badgeCenter.dy, lessThan(childCenter.dy));
    expect(badgeCenter.dx, greaterThanOrEqualTo(childRect.right - 10));
    expect(badgeCenter.dy, lessThanOrEqualTo(childRect.top + 10));
  });

  testWidgets(
    'DraggablePopBadge places compact badge inside 44x44 circle at inner icon top-right',
    (tester) async {
      const childKey = ValueKey('whisper_circle');
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: DraggablePopBadge(
                visible: true,
                label: '95',
                compact: true,
                alignment: Alignment.topRight,
                offset: Offset(-12, 12),
                child: SizedBox(key: childKey, width: 44, height: 44),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final childRect = tester.getRect(find.byKey(childKey));
      final badgeRect = tester.getRect(find.byType(GlassUnreadBadge));
      expect(badgeRect.center.dx, greaterThan(childRect.center.dx));
      expect(badgeRect.center.dy, lessThan(childRect.center.dy));
      expect(badgeRect.right, lessThanOrEqualTo(childRect.right));
      expect(badgeRect.top, greaterThanOrEqualTo(childRect.top));
    },
  );

  testWidgets('short drag springs back without firing onPopped', (tester) async {
    var popped = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: DraggablePopBadge(
              visible: true,
              label: '5',
              breakDistance: 72,
              onPopped: () => popped++,
            ),
          ),
        ),
      ),
    );

    await tester.drag(find.byType(DraggablePopBadge), const Offset(30, 0));
    await tester.pumpAndSettle();
    expect(popped, 0);
    expect(find.text('5'), findsOneWidget);
  });

  testWidgets('drag past breakDistance bursts and fires onPopped', (tester) async {
    var popped = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: DraggablePopBadge(
              visible: true,
              label: '8',
              breakDistance: 72,
              onPopped: () => popped++,
            ),
          ),
        ),
      ),
    );

    await tester.drag(find.byType(DraggablePopBadge), const Offset(110, 40));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(popped, 1);
    expect(find.text('8'), findsNothing);
  });

  testWidgets('cascade coordinator pops badges strictly from top to bottom', (
    tester,
  ) async {
    final coordinator = WhisperCascadePopCoordinator();
    final order = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              SizedBox(
                height: 60,
                child: DraggablePopBadge(
                  key: const ValueKey('top'),
                  visible: true,
                  label: '1',
                  cascadeCoordinator: coordinator,
                  onPopped: () => order.add('top'),
                ),
              ),
              SizedBox(
                height: 60,
                child: DraggablePopBadge(
                  key: const ValueKey('mid'),
                  visible: true,
                  cascadeCoordinator: coordinator,
                  onPopped: () => order.add('mid'),
                ),
              ),
              SizedBox(
                height: 60,
                child: DraggablePopBadge(
                  key: const ValueKey('bot'),
                  visible: true,
                  label: '3',
                  cascadeCoordinator: coordinator,
                  onPopped: () => order.add('bot'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    expect(coordinator.registeredVisibleCount, 3);

    final fut = coordinator.triggerCascadePop(
      stagger: const Duration(milliseconds: 40),
      invokeCallbacks: true,
    );
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(milliseconds: 40));
    }
    await fut;
    expect(order, ['top', 'mid', 'bot']);
  });
}
