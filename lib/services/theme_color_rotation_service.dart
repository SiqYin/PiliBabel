import 'package:PiliPlus/models/common/theme/theme_color_type.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_color_utilities/hct/hct.dart';
import 'package:material_ui/material_ui.dart';

/// 色彩自動輪換服務。
///
/// 在 HCT 色相環上按步數推進主題種子色：
/// - 冷啟動（徹底關閉後重新進入）時，在 `runApp` 之前同步推進一步，避免首幀閃色。
/// - 熱返回（退到後台 `paused` / 桌面端 `hidden` 後再回到前台 `resumed`）時推進一步；
///   忽略僅經過 `inactive` 的場景（下拉通知欄、權限彈窗、截圖等）。
/// - 關閉「永不重複」時，經過 `steps` 步準確回到起點色。
/// - 開啟「永不重複」時，以黃金分割共軛無界步長 + 微幅無無理頻率彩度/明度調製推進，
///   每一輪都回到與起點接近但絕不重複的顏色。
class ThemeColorRotationService with WidgetsBindingObserver {
  ThemeColorRotationService._();

  static final ThemeColorRotationService instance =
      ThemeColorRotationService._();

  static const double _phiConj = 0.6180339887498949;
  static const double _r2Chroma = 0.7548776662466927;
  static const double _r2Tone = 0.5698402909980532;
  static const int minSteps = 1;
  static const int maxSteps = 100;
  static const int defaultSteps = 50;

  /// 每次輪換色或設置變更時遞增，供設置頁預覽等 UI 響應式刷新。
  final RxInt revision = 0.obs;

  bool _observerAttached = false;
  bool _wentBackground = false;

  /// 外部可注入的畫中畫狀態判斷；返回 true 時跳過本次 resume 輪換。
  bool Function()? isPipActiveChecker;

  /// 從任意 [Color] 讀取 HCT 色相 `[0, 360)`。
  static double hueFromColor(Color color) {
    return Hct.fromInt(color.toARGB32()).hue;
  }

  /// 計算兩個色相角之間的最短角距離 `[0, 180]`。
  static double angularHueDistance(double a, double b) {
    final diff = (a - b).abs() % 360.0;
    return diff > 180.0 ? 360.0 - diff : diff;
  }

  /// 純函數：根據起點色、基準色相、步數索引、循環週期與「永不重複」標誌計算種子色。
  static Color colorForStep({
    required Color originColor,
    double? baseHue,
    required int stepIndex,
    required int steps,
    required bool neverRepeat,
  }) {
    final clampedSteps = steps.clamp(minSteps, maxSteps);
    final safeStep = stepIndex < 0 ? 0 : stepIndex;
    final originHct = Hct.fromInt(originColor.toARGB32());
    final effectiveBaseHue = (baseHue ?? originHct.hue) % 360.0;
    final normalizedBaseHue =
        effectiveBaseHue < 0 ? effectiveBaseHue + 360.0 : effectiveBaseHue;
    final baseChroma = originHct.chroma.clamp(38.0, 56.0);

    Color anchorColor() {
      if (baseHue == null ||
          angularHueDistance(normalizedBaseHue, originHct.hue) < 0.5) {
        return originColor;
      }
      return Color(Hct.from(normalizedBaseHue, baseChroma, 50.0).toInt());
    }

    if (safeStep == 0) {
      return anchorColor();
    }

    if (!neverRepeat) {
      final k = safeStep % clampedSteps;
      if (k == 0) {
        return anchorColor();
      }
      final hue = (normalizedBaseHue + k * (360.0 / clampedSteps)) % 360.0;
      return Color(Hct.from(hue, baseChroma, 50.0).toInt());
    }

    // 「永不重複」：採用無理分母 delta = 360 / (steps + φ⁻¹)，
    // 經過 steps 步後會落在起點色附近（例如 steps=50 時約偏離 -4.4°），
    // 並結合塑料常數 R2 低差異序列在 sRGB 安全色域內調製彩度與明度，確保長期不重複。
    final delta = 360.0 / (clampedSteps + _phiConj);
    final hue = (normalizedBaseHue + safeStep * delta) % 360.0;
    final u = (safeStep * _r2Chroma) % 1.0;
    final v = (safeStep * _r2Tone) % 1.0;
    final chroma = 32.0 + u * 22.0; // [32, 54] vibrant inside sRGB gamut
    final tone = 42.0 + v * 16.0; // [42, 58] balanced Material 3 seed tone
    return Color(Hct.from(hue, chroma, tone).toInt());
  }

  /// 當前實際生效的主題種子色（未開自動輪換時返回所選 15 色塊原色）。
  Color effectiveSeedColor() {
    final origin = colorThemeTypes[Pref.customColor].color;
    if (!Pref.autoColorRotation) {
      return origin;
    }
    return colorForStep(
      originColor: origin,
      baseHue: Pref.autoColorRotationBaseHue,
      stepIndex: Pref.autoColorRotationStepIndex,
      steps: Pref.autoColorRotationSteps,
      neverRepeat: Pref.autoColorRotationNeverRepeat,
    );
  }

  /// 當前生效色是否已從指定色塊 [swatchIndex] 輪換開。
  bool hasRotatedAwayFromSwatch(int swatchIndex) {
    if (!Pref.autoColorRotation) return false;
    if (swatchIndex < 0 || swatchIndex >= colorThemeTypes.length) return false;
    final targetColor = colorThemeTypes[swatchIndex].color;
    final activeColor = effectiveSeedColor();
    if (activeColor.toARGB32() == targetColor.toARGB32()) {
      return false;
    }
    return true;
  }

  /// 在 `main()` 中 `GStorage.init()` 與 `migrateColorPalette()` 之後、`runApp` 之前調用。
  void initOnColdStart() {
    final setting = GStorage.setting;
    final originColor = colorThemeTypes[Pref.customColor].color;

    if (Pref.autoColorRotationBaseHue == null) {
      setting.put(
        SettingBoxKey.autoColorRotationBaseHue,
        hueFromColor(originColor),
      );
    }

    if (!Pref.autoColorRotationInitialized) {
      setting
        ..put(SettingBoxKey.autoColorRotationInitialized, true)
        ..put(SettingBoxKey.autoColorRotationStepIndex, 0);
      revision.value++;
      return;
    }

    if (Pref.autoColorRotation && !Pref.dynamicColor) {
      final nextStep = Pref.autoColorRotationStepIndex + 1;
      setting.put(SettingBoxKey.autoColorRotationStepIndex, nextStep);
      revision.value++;
    }
  }

  /// 註冊全域生命週期監聽（不隨路由 push 移除）。
  void attachLifecycleObserver() {
    if (_observerAttached) return;
    WidgetsBinding.instance.addObserver(this);
    _observerAttached = true;
  }

  /// 移除全域生命週期監聽（主要用於測試清理）。
  void detachLifecycleObserver() {
    if (!_observerAttached) return;
    WidgetsBinding.instance.removeObserver(this);
    _observerAttached = false;
    _wentBackground = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        (PlatformUtils.isDesktop && state == AppLifecycleState.hidden)) {
      _wentBackground = true;
      return;
    }
    if (state == AppLifecycleState.resumed && _wentBackground) {
      _wentBackground = false;
      if (isPipActiveChecker?.call() == true) {
        return;
      }
      if (Pref.autoColorRotation && !Pref.dynamicColor) {
        advanceStepAndApply();
      }
    }
  }

  /// 推進一步並立即刷新全域主題。
  void advanceStepAndApply({bool updateTheme = true}) {
    final nextStep = Pref.autoColorRotationStepIndex + 1;
    GStorage.setting.put(SettingBoxKey.autoColorRotationStepIndex, nextStep);
    revision.value++;
    if (updateTheme) {
      _safeUpdateAppTheme();
    }
  }

  /// 15 色塊點擊狀態機：
  /// - 若自動輪換開啟、且點擊的是當前已選色塊、且該色已被輪換掉：
  ///   保持自動輪換開啟，切回該色作為新起點（stepIndex = 0）繼續輪換，返回 `true`。
  /// - 其他情況（點擊其他色塊，或點擊未輪換開的當前色塊）：
  ///   自動關閉輪換，選中該色並以該色為起點（stepIndex = 0），返回 `false`。
  bool onSwatchTapped(int index, {bool updateTheme = true}) {
    final safeIndex = index.clamp(0, colorThemeTypes.length - 1);
    final swatchColor = colorThemeTypes[safeIndex].color;
    final setting = GStorage.setting;

    if (Pref.autoColorRotation &&
        safeIndex == Pref.customColor &&
        hasRotatedAwayFromSwatch(safeIndex)) {
      setting
        ..put(SettingBoxKey.autoColorRotation, true)
        ..put(SettingBoxKey.dynamicColor, false)
        ..put(
          SettingBoxKey.autoColorRotationBaseHue,
          hueFromColor(swatchColor),
        )
        ..put(SettingBoxKey.autoColorRotationStepIndex, 0)
        ..put(SettingBoxKey.autoColorRotationInitialized, true);
      revision.value++;
      if (updateTheme) {
        _safeUpdateAppTheme();
      }
      return true;
    }

    setting
      ..put(SettingBoxKey.autoColorRotation, false)
      ..put(SettingBoxKey.dynamicColor, false)
      ..put(SettingBoxKey.customColor, safeIndex)
      ..put(SettingBoxKey.autoColorRotationBaseHue, hueFromColor(swatchColor))
      ..put(SettingBoxKey.autoColorRotationStepIndex, 0)
      ..put(SettingBoxKey.autoColorRotationInitialized, true);
    revision.value++;
    if (updateTheme) {
      _safeUpdateAppTheme();
    }
    return false;
  }

  /// 切換「色彩自動輪換」開關（與「動態取色」互斥）。
  void setAutoColorRotation(bool enabled, {bool updateTheme = true}) {
    final setting = GStorage.setting
      ..put(SettingBoxKey.autoColorRotation, enabled)
      ..put(SettingBoxKey.autoColorRotationInitialized, true);
    if (enabled) {
      final originColor = colorThemeTypes[Pref.customColor].color;
      setting
        ..put(SettingBoxKey.dynamicColor, false)
        ..put(
          SettingBoxKey.autoColorRotationBaseHue,
          hueFromColor(originColor),
        )
        ..put(SettingBoxKey.autoColorRotationStepIndex, 0);
    }
    revision.value++;
    if (updateTheme) {
      _safeUpdateAppTheme();
    }
  }

  /// 切換「動態取色」開關（與「色彩自動輪換」互斥）。
  void setDynamicColor(bool enabled, {bool updateTheme = true}) {
    final setting = GStorage.setting
      ..put(SettingBoxKey.dynamicColor, enabled);
    if (enabled) {
      setting.put(SettingBoxKey.autoColorRotation, false);
    }
    revision.value++;
    if (updateTheme) {
      _safeUpdateAppTheme();
    }
  }

  /// 設置每輪循環步數（鉗制於 `1..100`），重錨至當前色相避免跳色。
  void setSteps(int steps) {
    final clamped = steps.clamp(minSteps, maxSteps);
    final currentColor = effectiveSeedColor();
    GStorage.setting
      ..put(SettingBoxKey.autoColorRotationSteps, clamped)
      ..put(SettingBoxKey.autoColorRotationBaseHue, hueFromColor(currentColor))
      ..put(SettingBoxKey.autoColorRotationStepIndex, 0);
    revision.value++;
  }

  /// 切換「永不重複」開關，重錨至當前色相避免跳色。
  void setNeverRepeat(bool neverRepeat) {
    final currentColor = effectiveSeedColor();
    GStorage.setting
      ..put(SettingBoxKey.autoColorRotationNeverRepeat, neverRepeat)
      ..put(SettingBoxKey.autoColorRotationBaseHue, hueFromColor(currentColor))
      ..put(SettingBoxKey.autoColorRotationStepIndex, 0);
    revision.value++;
  }

  void _safeUpdateAppTheme() {
    try {
      Get.updateMyAppTheme();
    } catch (_) {
      // 在無完整 GetMaterialApp 根樹的單元測試環境中靜默跳過。
    }
  }

  @visibleForTesting
  void resetForTest() {
    _wentBackground = false;
    isPipActiveChecker = null;
    revision.value = 0;
  }
}
