import 'dart:typed_data';

import 'package:PiliPlus/models/common/theme/theme_color_type.dart';
import 'package:PiliPlus/services/theme_color_rotation_service.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  final service = ThemeColorRotationService.instance;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    if (!Hive.isBoxOpen('setting')) {
      GStorage.setting = await Hive.openBox('setting', bytes: Uint8List(0));
    }
  });

  setUp(() async {
    await GStorage.setting.clear();
    service.resetForTest();
  });

  tearDownAll(() async {
    service.detachLifecycleObserver();
    if (Hive.isBoxOpen('setting')) {
      await GStorage.setting.close();
    }
  });

  test('defaults to auto rotation ON, dynamic color OFF, 50 steps, neverRepeat OFF', () {
    expect(Pref.autoColorRotation, isTrue);
    expect(Pref.dynamicColor, isFalse);
    expect(Pref.autoColorRotationSteps, 50);
    expect(Pref.autoColorRotationNeverRepeat, isFalse);
    expect(Pref.autoColorRotationStepIndex, 0);
  });

  test('preserves legacy user who explicitly enabled dynamicColor before upgrade', () async {
    await GStorage.setting.put(SettingBoxKey.dynamicColor, true);
    expect(Pref.autoColorRotation, isFalse);
  });

  test('cold start keeps step 0 on first launch and advances on subsequent launches', () {
    service.initOnColdStart();
    expect(Pref.autoColorRotationInitialized, isTrue);
    expect(Pref.autoColorRotationStepIndex, 0);
    final step0 = service.effectiveSeedColor();

    service.initOnColdStart();
    expect(Pref.autoColorRotationStepIndex, 1);
    final step1 = service.effectiveSeedColor();
    expect(step1.toARGB32(), isNot(step0.toARGB32()));
  });

  test('lifecycle advances on paused->resumed and ignores inactive->resumed', () {
    service.initOnColdStart();
    expect(Pref.autoColorRotationStepIndex, 0);

    service
      ..didChangeAppLifecycleState(AppLifecycleState.inactive)
      ..didChangeAppLifecycleState(AppLifecycleState.resumed);
    expect(Pref.autoColorRotationStepIndex, 0);

    service
      ..didChangeAppLifecycleState(AppLifecycleState.paused)
      ..didChangeAppLifecycleState(AppLifecycleState.resumed);
    expect(Pref.autoColorRotationStepIndex, 1);

    service
      ..isPipActiveChecker = (() => true)
      ..didChangeAppLifecycleState(AppLifecycleState.paused)
      ..didChangeAppLifecycleState(AppLifecycleState.resumed);
    expect(Pref.autoColorRotationStepIndex, 1);
  });

  test('standard loop returns exactly to origin after N steps', () {
    final origin = colorThemeTypes[0].color;
    final baseHue = ThemeColorRotationService.hueFromColor(origin);
    final visited = <int>{};
    for (var i = 0; i < 50; i++) {
      final c = ThemeColorRotationService.colorForStep(
        originColor: origin,
        baseHue: baseHue,
        stepIndex: i,
        steps: 50,
        neverRepeat: false,
      );
      visited.add(c.toARGB32());
    }
    expect(visited.length, 50);

    final afterLoop = ThemeColorRotationService.colorForStep(
      originColor: origin,
      baseHue: baseHue,
      stepIndex: 50,
      steps: 50,
      neverRepeat: false,
    );
    expect(afterLoop.toARGB32(), origin.toARGB32());
  });

  test('neverRepeat returns close to origin after N steps with zero collisions across 500 steps', () {
    final origin = colorThemeTypes[0].color;
    final baseHue = ThemeColorRotationService.hueFromColor(origin);
    final seen = <int>{};
    for (var i = 0; i < 500; i++) {
      final c = ThemeColorRotationService.colorForStep(
        originColor: origin,
        baseHue: baseHue,
        stepIndex: i,
        steps: 50,
        neverRepeat: true,
      );
      expect(seen.add(c.toARGB32()), isTrue, reason: 'collision at step $i');
    }

    final afterOneLoop = ThemeColorRotationService.colorForStep(
      originColor: origin,
      baseHue: baseHue,
      stepIndex: 50,
      steps: 50,
      neverRepeat: true,
    );
    final dist = ThemeColorRotationService.angularHueDistance(
      baseHue,
      ThemeColorRotationService.hueFromColor(afterOneLoop),
    );
    expect(dist, greaterThan(0.5));
    expect(dist, lessThan(10.0));
    expect(afterOneLoop.toARGB32(), isNot(origin.toARGB32()));
  });

  test('steps input clamps strictly to 1..100', () {
    service
      ..initOnColdStart()
      ..setSteps(0);
    expect(Pref.autoColorRotationSteps, 1);
    service.setSteps(-20);
    expect(Pref.autoColorRotationSteps, 1);
    service.setSteps(101);
    expect(Pref.autoColorRotationSteps, 100);
    service.setSteps(42);
    expect(Pref.autoColorRotationSteps, 42);
  });

  test('15-swatch tap state machine matches all user rules', () {
    service.initOnColdStart();
    expect(Pref.autoColorRotation, isTrue);
    expect(Pref.customColor, 0);

    // 1. Tap a different swatch while rotating -> turns OFF rotation & selects swatch 5
    final keptOn1 = service.onSwatchTapped(5, updateTheme: false);
    expect(keptOn1, isFalse);
    expect(Pref.autoColorRotation, isFalse);
    expect(Pref.customColor, 5);
    expect(service.effectiveSeedColor().toARGB32(), colorThemeTypes[5].color.toARGB32());

    // 2. Turn rotation back ON -> anchors to swatch 5 as new origin
    service.setAutoColorRotation(true, updateTheme: false);
    expect(Pref.autoColorRotation, isTrue);
    expect(Pref.autoColorRotationStepIndex, 0);
    expect(service.effectiveSeedColor().toARGB32(), colorThemeTypes[5].color.toARGB32());

    // 3. Tapping selected swatch when NOT rotated away turns OFF rotation
    final keptOnSameOrigin = service.onSwatchTapped(5, updateTheme: false);
    expect(keptOnSameOrigin, isFalse);
    expect(Pref.autoColorRotation, isFalse);

    // 4. Turn back ON, rotate away, then re-tap swatch 5 -> resets to swatch 5 & keeps ON
    service
      ..setAutoColorRotation(true, updateTheme: false)
      ..advanceStepAndApply(updateTheme: false);
    expect(service.hasRotatedAwayFromSwatch(5), isTrue);

    final keptOnReset = service.onSwatchTapped(5, updateTheme: false);
    expect(keptOnReset, isTrue);
    expect(Pref.autoColorRotation, isTrue);
    expect(Pref.customColor, 5);
    expect(Pref.autoColorRotationStepIndex, 0);
    expect(service.effectiveSeedColor().toARGB32(), colorThemeTypes[5].color.toARGB32());
  });
}
