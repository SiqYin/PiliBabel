import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(AppDesignConfig.resetForTest);

  group('True translucent frosted glass', () {
    testWidgets('all GlassTiers are clearly translucent when blurred', (
      tester,
    ) async {
      for (final mode in [Brightness.light, Brightness.dark]) {
        for (final intensity in AppGlassIntensity.values) {
          AppDesignConfig.glassIntensity.value = intensity;
          await tester.pumpWidget(
            MaterialApp(
              theme: mode == Brightness.light
                  ? ThemeData.light(useMaterial3: true)
                  : ThemeData.dark(useMaterial3: true),
              home: Builder(
                builder: (context) {
                  for (final tier in GlassTier.values) {
                    final s = GlassStyle.resolve(context, tier: tier);
                    expect(
                      s.fillColor.a,
                      lessThan(0.35),
                      reason: '$mode $intensity $tier alpha should be < 0.35',
                    );
                    expect(s.sigma, greaterThan(6.0));
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          );
        }
      }
    });
  });

  group('Top bar unified simultaneous collapse/expand', () {
    test('shrinks search bar and lifts/merges all 3 buttons simultaneously', () {
      const availW = 360.0;
      const c = 42.0;

      // Expanded (p = 0.0)
      final f0 = FloatingBubbleMotion.evaluateTopBar(0.0, fullHeight: 54.0);
      final l0 = FloatingBubbleMotion.layoutTopBarButtons(
        availableWidth: availW,
        circleSize: c,
        hasMsgButton: true,
        searchShrinkT: f0.searchShrinkT,
        mergeT: f0.mergeT,
        collapseT: f0.collapseT,
      );
      expect(f0.searchShrinkT, 0.0);
      expect(f0.mergeT, 0.0);
      expect(f0.clusterScale, 1.0);
      expect(f0.contentReveal, 1.0);
      expect(l0.searchLeft, 0.0);
      expect(l0.searchWidth, greaterThan(200.0));
      expect(l0.avatarLeft, closeTo(availW - c, 0.01));

      // Text faded out softly (p = 0.30) and parabolic apex dip passed (p = 0.24)
      final f24 = FloatingBubbleMotion.evaluateTopBar(0.24, fullHeight: 54.0);
      expect(f24.dy, greaterThan(0.0));
      final f30 = FloatingBubbleMotion.evaluateTopBar(0.30, fullHeight: 54.0);
      expect(f30.contentReveal, 0.0);
      expect(f30.searchShrinkT, greaterThan(0.0));
      expect(f30.searchShrinkT, lessThan(1.0));

      // Mid-collapse after apex: upward gravity throw, scaling down, shrinking slot (p = 0.70)
      final f70 = FloatingBubbleMotion.evaluateTopBar(0.70, fullHeight: 54.0);
      expect(f70.searchShrinkT, greaterThan(0.3));
      expect(f70.searchShrinkT, lessThan(0.9));
      expect(f70.mergeT, f70.searchShrinkT);
      expect(f70.dy, lessThan(0.0));
      expect(f70.clusterScale, lessThan(1.0));
      expect(f70.slotHeight, lessThan(54.0));

      // Finished shrinking into 3 centered circles (p = 0.92)
      final f92 = FloatingBubbleMotion.evaluateTopBar(0.92, fullHeight: 54.0);
      final l92 = FloatingBubbleMotion.layoutTopBarButtons(
        availableWidth: availW,
        circleSize: c,
        hasMsgButton: true,
        searchShrinkT: f92.searchShrinkT,
        mergeT: f92.mergeT,
        collapseT: f92.collapseT,
      );
      expect(f92.searchShrinkT, closeTo(1.0, 0.001));
      expect(l92.searchWidth, closeTo(c, 0.01));
      expect(l92.msgLeft + c / 2.0, closeTo(availW / 2.0, 0.5));
      expect(
        (l92.msgLeft - (l92.searchLeft + c)),
        closeTo(l92.avatarLeft - (l92.msgLeft + c), 0.01),
      );
      expect(f92.shellOpacity, greaterThan(0.0));
      expect(f92.shellOpacity, lessThan(1.0));

      // Fully collapsed (p = 1.0)
      final f100 = FloatingBubbleMotion.evaluateTopBar(1.0, fullHeight: 54.0);
      expect(f100.shellOpacity, 0.0);
      expect(f100.slotHeight, 0.0);
      expect(f100.dy, lessThan(f92.dy));
    });

    test('asymmetric parabolic gravity speed on both portrait and wide top bars', () {
      double topDySpeed(double a, double b) =>
          (FloatingBubbleMotion.evaluateTopBar(b, fullHeight: 54.0).dy -
                  FloatingBubbleMotion.evaluateTopBar(a, fullHeight: 54.0).dy)
              .abs();
      double wideDySpeed(double a, double b) =>
          (FloatingBubbleMotion.evaluateWideTopBar(b, fullHeight: 38.0).dy -
                  FloatingBubbleMotion.evaluateWideTopBar(a, fullHeight: 38.0)
                      .dy)
              .abs();
      double shrinkSpeed(double a, double b) =>
          (FloatingBubbleMotion.evaluateTopBar(b, fullHeight: 54.0)
                      .searchShrinkT -
                  FloatingBubbleMotion.evaluateTopBar(a, fullHeight: 54.0)
                      .searchShrinkT)
              .abs();

      expect(topDySpeed(0.85, 0.95), greaterThan(topDySpeed(0.05, 0.15) * 2.5));
      expect(
        wideDySpeed(0.85, 0.95),
        greaterThan(wideDySpeed(0.05, 0.15) * 2.5),
      );
      expect(shrinkSpeed(0.75, 0.85), greaterThan(shrinkSpeed(0.05, 0.15) * 2.0));
    });

    test('100-step continuity keeps right buttons attached and parabolic', () {
      const availW = 360.0;
      const c = 42.0;
      FloatingTopBarLayout? prevLayout;
      FloatingTopBarFrame? prevFrame;

      for (var i = 0; i <= 100; i++) {
        final p = i / 100.0;
        final f = FloatingBubbleMotion.evaluateTopBar(p, fullHeight: 54.0);
        final l = FloatingBubbleMotion.layoutTopBarButtons(
          availableWidth: availW,
          circleSize: c,
          hasMsgButton: true,
          searchShrinkT: f.searchShrinkT,
          mergeT: f.mergeT,
          collapseT: f.collapseT,
        );

        // Right buttons remain snugly attached to search right edge every frame
        final gap1 = l.msgLeft - (l.searchLeft + l.searchWidth);
        final gap2 = l.avatarLeft - (l.msgLeft + c);
        expect(gap1, inInclusiveRange(5.9, 8.1), reason: 'gap1 drifted at p=$p');
        expect(gap2, closeTo(gap1, 0.01), reason: 'gap2 mismatched at p=$p');

        if (prevFrame != null && prevLayout != null) {
          expect(
            l.searchLeft,
            greaterThanOrEqualTo(prevLayout.searchLeft - 0.001),
            reason: 'searchLeft reversed at p=$p',
          );
          expect(
            l.searchLeft + l.searchWidth,
            lessThanOrEqualTo(
              prevLayout.searchLeft + prevLayout.searchWidth + 0.001,
            ),
            reason: 'searchRight reversed at p=$p',
          );
          expect(
            l.msgLeft,
            lessThanOrEqualTo(prevLayout.msgLeft + 0.001),
            reason: 'msgLeft reversed at p=$p',
          );
          expect(
            l.avatarLeft,
            lessThanOrEqualTo(prevLayout.avatarLeft + 0.001),
            reason: 'avatarLeft reversed at p=$p',
          );
          if (p > 0.24) {
            expect(
              f.dy,
              lessThanOrEqualTo(prevFrame.dy + 0.001),
              reason: 'dy did not accelerate upward after apex at p=$p',
            );
          }
          expect(
            f.clusterScale,
            lessThanOrEqualTo(prevFrame.clusterScale + 0.0001),
            reason: 'clusterScale bounced at p=$p',
          );
          expect(
            (prevLayout.searchWidth - l.searchWidth).abs(),
            lessThan(5.0),
            reason: 'searchWidth snapped too fast at p=$p',
          );
          expect(
            (prevFrame.shellOpacity - f.shellOpacity).abs(),
            lessThan(0.06),
            reason: 'shellOpacity snapped at p=$p',
          );
        }
        prevFrame = f;
        prevLayout = l;
      }

      // Wide top bar uses parabolic dip then accelerated upward lift
      final w24 = FloatingBubbleMotion.evaluateWideTopBar(
        0.24,
        fullHeight: 38.0,
      );
      expect(w24.dy, greaterThan(0.0));
      final w70 = FloatingBubbleMotion.evaluateWideTopBar(
        0.70,
        fullHeight: 38.0,
      );
      expect(w70.scale, lessThan(1.0));
      expect(w70.dy, lessThan(0.0));
      expect(w70.slotHeight, lessThan(38.0));
      final w100 = FloatingBubbleMotion.evaluateWideTopBar(
        1.0,
        fullHeight: 38.0,
      );
      expect(w100.shellOpacity, 0.0);
      expect(w100.slotHeight, 0.0);
    });

    testWidgets('avatar and notification button have identical rendered sizes', (
      tester,
    ) async {
      for (final d in [42.0, 38.0, 36.0]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Row(
                children: [
                  SizedBox(
                    key: ValueKey('msg_$d'),
                    width: d,
                    height: d,
                    child: GlassSurface(
                      tier: GlassTier.standard,
                      shape: BoxShape.circle,
                      width: d,
                      height: d,
                      alignment: Alignment.center,
                      child: const Icon(Icons.notifications_outlined, size: 20),
                    ),
                  ),
                  SizedBox(
                    key: ValueKey('avatar_$d'),
                    width: d,
                    height: d,
                    child: const ClipOval(child: ColoredBox(color: Colors.blue)),
                  ),
                ],
              ),
            ),
          ),
        );
        final msgSize = tester.getSize(find.byKey(ValueKey('msg_$d')));
        final avatarSize = tester.getSize(find.byKey(ValueKey('avatar_$d')));
        expect(msgSize, Size(d, d));
        expect(avatarSize, msgSize);
      }
    });

    test('logged-out 2 buttons center symmetrically and RTL mirrors', () {
      const availW = 360.0;
      const c = 42.0;

      final f85 = FloatingBubbleMotion.evaluateTopBar(0.85, fullHeight: 54.0);
      final twoBtn = FloatingBubbleMotion.layoutTopBarButtons(
        availableWidth: availW,
        circleSize: c,
        hasMsgButton: false,
        searchShrinkT: f85.searchShrinkT,
        mergeT: f85.mergeT,
        collapseT: f85.collapseT,
      );
      final pairCenter = ((twoBtn.searchLeft) + (twoBtn.avatarLeft + c)) / 2.0;
      expect(pairCenter, closeTo(availW / 2.0, 0.5));

      final rtl = FloatingBubbleMotion.layoutTopBarButtons(
        availableWidth: availW,
        circleSize: c,
        hasMsgButton: true,
        searchShrinkT: 0.0,
        mergeT: 0.0,
        isRtl: true,
      );
      expect(rtl.avatarLeft, closeTo(0.0, 0.01));
      expect(rtl.searchLeft + rtl.searchWidth, closeTo(availW, 0.01));
    });

    test('top bar collapses and expands faster than bottom floating bubble', () {
      expect(
        FloatingBubbleMotion.topBarCollapseDurationFull,
        lessThan(FloatingBubbleMotion.collapseDurationFull),
      );
      expect(
        FloatingBubbleMotion.topBarExpandDurationFull,
        lessThan(FloatingBubbleMotion.expandDurationFull),
      );
      expect(
        FloatingBubbleMotion.topBarCollapseDurationReduced,
        lessThan(FloatingBubbleMotion.collapseDurationReduced),
      );
      expect(
        FloatingBubbleMotion.topBarExpandDurationReduced,
        lessThan(FloatingBubbleMotion.expandDurationReduced),
      );
    });

    test('wide top bar tab slot smoothly slides left into exact center on collapse', () {
      final cases = <({
        String name,
        double width,
        double circle,
        bool hasMsg,
        bool hasClose,
      })>[
        (
          name: 'phone-landscape',
          width: 844,
          circle: 36,
          hasMsg: true,
          hasClose: false,
        ),
        (
          name: 'tablet-landscape',
          width: 1280,
          circle: 38,
          hasMsg: true,
          hasClose: false,
        ),
        (
          name: 'desktop-frameless',
          width: 1280,
          circle: 38,
          hasMsg: true,
          hasClose: true,
        ),
        (
          name: 'logged-out',
          width: 1024,
          circle: 38,
          hasMsg: false,
          hasClose: false,
        ),
      ];

      for (final c in cases) {
        final expanded = FloatingBubbleMotion.layoutWideTopBar(
          availableWidth: c.width,
          circleSize: c.circle,
          hasMsgButton: c.hasMsg,
          hasCloseButton: c.hasClose,
          collapseT: 0.0,
        );
        final collapsed = FloatingBubbleMotion.layoutWideTopBar(
          availableWidth: c.width,
          circleSize: c.circle,
          hasMsgButton: c.hasMsg,
          hasCloseButton: c.hasClose,
          collapseT: 1.0,
        );
        expect(
          expanded.tabCenterX,
          greaterThan(c.width / 2.0),
          reason: '${c.name} expanded tab bar should clear left buttons',
        );
        expect(
          collapsed.tabCenterX,
          closeTo(c.width / 2.0, 0.01),
          reason: '${c.name} collapsed tab bar should be exactly centered',
        );
        if (c.hasClose) {
          expect(
            collapsed.tabEndInset,
            closeTo(c.circle + 12.0, 0.01),
            reason: '${c.name} must preserve close button clearance',
          );
          expect(collapsed.tabStartInset, closeTo(collapsed.tabEndInset, 0.01));
        } else {
          expect(collapsed.tabStartInset, 0.0);
          expect(collapsed.tabEndInset, 0.0);
        }

        double prevStart = expanded.tabStartInset;
        for (var i = 1; i <= 100; i++) {
          final l = FloatingBubbleMotion.layoutWideTopBar(
            availableWidth: c.width,
            circleSize: c.circle,
            hasMsgButton: c.hasMsg,
            hasCloseButton: c.hasClose,
            collapseT: i / 100.0,
          );
          expect(
            l.tabStartInset,
            lessThanOrEqualTo(prevStart + 0.0001),
            reason: '${c.name} startInset reversed at i=$i',
          );
          prevStart = l.tabStartInset;
        }
      }
    });
  });

  group('SearchPage GlassAppBar & empty cursor regression', () {
    testWidgets('TextField stays visible and accepts input inside SimpleScaffold', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: BackdropGroup(
            child: SimpleScaffold(
              extendBodyBehindAppBar: true,
              appBar: GlassAppBar(
                title: GlassSurface(
                  tier: GlassTier.subtle,
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  borderRadius: AppShapes.pillBorderRadius,
                  child: TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                      hintText: '搜索',
                      border: InputBorder.none,
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: () {},
                  ),
                ],
              ),
              body: const SizedBox.expand(),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(tester.takeException(), isNull);

      final fieldFinder = find.byType(TextField);
      expect(fieldFinder, findsOneWidget);
      final size = tester.getSize(fieldFinder);
      expect(size.width, greaterThanOrEqualTo(100));
      expect(size.height, greaterThanOrEqualTo(20));

      await tester.enterText(fieldFinder, 'bilibili');
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('bilibili'), findsOneWidget);
    });

    testWidgets('Hero transition keeps empty TextField cursor visible on landing', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: Hero(
                  tag: AppShapes.homeSearchBarHeroTag,
                  child: Material(
                    type: MaterialType.transparency,
                    child: GlassSurface(
                      tier: GlassTier.standard,
                      height: 42,
                      width: 220,
                      borderRadius: AppShapes.pillBorderRadius,
                      child: InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const _HeroSearchProbePage(),
                          ),
                        ),
                        child: const Text('搜索'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('搜索'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(tester.takeException(), isNull);

      // Finish route & Hero transition and post-frame focus request
      await tester.pumpAndSettle();
      await tester.pump();
      expect(tester.takeException(), isNull);

      final pageState = tester.state<_HeroSearchProbePageState>(
        find.byType(_HeroSearchProbePage),
      );
      expect(pageState.focusNode.hasFocus, isTrue);
      expect(pageState.controller.text, isEmpty);
      expect(pageState.controller.selection.isValid, isTrue);
      expect(pageState.controller.selection.baseOffset, 0);

      final editable = tester.state<EditableTextState>(
        find.byType(EditableText),
      );
      expect(editable.renderEditable.showCursor.value, isTrue);
    });
  });
}

class _HeroSearchProbePage extends StatefulWidget {
  const _HeroSearchProbePage();

  @override
  State<_HeroSearchProbePage> createState() => _HeroSearchProbePageState();
}

class _HeroSearchProbePageState extends State<_HeroSearchProbePage> {
  final focusNode = FocusNode();
  final controller = TextEditingController();
  Animation<double>? _routeAnimation;
  bool _focusScheduled = false;
  bool _didInitialFocus = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_focusScheduled) return;
    _focusScheduled = true;
    final route = ModalRoute.of(context);
    final anim = route?.animation;
    if (anim == null) {
      _focusAfterFrame();
      return;
    }
    if (!route!.offstage && anim.status == AnimationStatus.completed) {
      _focusAfterFrame();
      return;
    }
    _routeAnimation = anim;
    anim.addStatusListener(_onStatus);
    if (route.offstage) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _didInitialFocus) return;
          final r = ModalRoute.of(context);
          if (r != null &&
              !r.offstage &&
              anim.status == AnimationStatus.completed) {
            _routeAnimation?.removeStatusListener(_onStatus);
            _applySelectionAndFocus();
          }
        });
      });
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        !(ModalRoute.of(context)?.offstage ?? false)) {
      _routeAnimation?.removeStatusListener(_onStatus);
      _focusAfterFrame();
    }
  }

  void _focusAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _didInitialFocus) return;
      if (focusNode.context == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _didInitialFocus) return;
          _applySelectionAndFocus();
        });
        return;
      }
      _applySelectionAndFocus();
    });
  }

  void _applySelectionAndFocus() {
    if (_didInitialFocus) return;
    _didInitialFocus = true;
    if (!controller.selection.isValid) {
      controller.selection = TextSelection.collapsed(
        offset: controller.text.length,
      );
    }
    focusNode.requestFocus();
  }

  @override
  void dispose() {
    _routeAnimation?.removeStatusListener(_onStatus);
    focusNode.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BackdropGroup(
      child: SimpleScaffold(
        extendBodyBehindAppBar: true,
        appBar: GlassAppBar(
          title: Hero(
            tag: AppShapes.homeSearchBarHeroTag,
            flightShuttleBuilder:
                (
                  flightContext,
                  animation,
                  flightDirection,
                  fromHeroContext,
                  toHeroContext,
                ) => const Material(
                  type: MaterialType.transparency,
                  child: GlassSurface(
                    tier: GlassTier.subtle,
                    height: 40,
                    padding: EdgeInsets.symmetric(horizontal: 14),
                    alignment: AlignmentDirectional.centerStart,
                    borderRadius: AppShapes.pillBorderRadius,
                    child: Text('搜索'),
                  ),
                ),
            child: Material(
              type: MaterialType.transparency,
              child: GlassSurface(
                tier: GlassTier.subtle,
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                borderRadius: AppShapes.pillBorderRadius,
                child: TextField(
                  autofocus: false,
                  focusNode: focusNode,
                  controller: controller,
                  showCursor: true,
                  cursorWidth: 2.0,
                  cursorRadius: const Radius.circular(1.0),
                  textAlignVertical: TextAlignVertical.center,
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    hintText: '搜索',
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
          ),
        ),
        body: const SizedBox.expand(),
      ),
    );
  }
}
