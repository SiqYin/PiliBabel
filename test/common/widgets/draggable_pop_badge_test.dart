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
