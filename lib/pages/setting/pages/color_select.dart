import 'dart:io' show Platform;

import 'package:PiliPlus/common/widgets/color_palette.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/main.dart' show MyApp;
import 'package:PiliPlus/models/common/theme/theme_color_type.dart';
import 'package:PiliPlus/models/common/theme/theme_type.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/pages/setting/pages/widgets/theme_mode_card.dart';
import 'package:PiliPlus/pages/setting/widgets/popup_item.dart';
import 'package:PiliPlus/pages/setting/widgets/switch_item.dart';
import 'package:PiliPlus/services/theme_color_rotation_service.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
// mapIndexed 出自 collection：调色板那一段要用
import 'package:collection/collection.dart';
import 'package:flex_seed_scheme/flex_seed_scheme.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// 「主题与色彩」设置页。
///
/// 参照 animeko 的「主题 / 色彩」两段式布局：上半段决定明暗与取色方式，
/// 下半段决定具体配色。区别在于本项目额外保留了 FlexSchemeVariant 调色板风格，
/// 以及「色彩自动轮换」（光谱循环 / 永不重复 / 自定义步数）。
class ColorSelectPage extends StatefulWidget {
  const ColorSelectPage({super.key, this.showAppBar = true});

  /// 作为「设置」首页的一个分页内嵌时为 false（与 AI 翻译等同一层）
  final bool showAppBar;

  @override
  State<ColorSelectPage> createState() => _ColorSelectPageState();
}

class _ColorSelectPageState extends State<ColorSelectPage> {
  final ctr = Get.put(_ColorSelectController());
  FlexSchemeVariant _dynamicSchemeVariant = Pref.schemeVariant;
  Worker? _rotationWorker;

  ThemeColorRotationService get _rotationService =>
      ThemeColorRotationService.instance;

  @override
  void initState() {
    super.initState();
    _rotationWorker = ever<int>(_rotationService.revision, (_) {
      ctr.syncFromPrefs();
    });
  }

  @override
  void dispose() {
    _rotationWorker?.dispose();
    super.dispose();
  }

  Future<void> _onDynamicColorChanged([bool? val]) async {
    val ??= !ctr.dynamicColor.value;
    if (val && !await MyApp.initPlatformState()) {
      SmartDialog.showToast(uiTx('设备可能不支持动态取色'));
      if (kReleaseMode) {
        return;
      }
    }
    _rotationService.setDynamicColor(val);
    ctr.syncFromPrefs();
  }

  void _onAutoRotationChanged([bool? val]) {
    val ??= !ctr.autoColorRotation.value;
    _rotationService.setAutoColorRotation(val);
    ctr.syncFromPrefs();
  }

  void _onNeverRepeatChanged([bool? val]) {
    val ??= !ctr.neverRepeat.value;
    _rotationService.setNeverRepeat(val);
    ctr.syncFromPrefs();
  }

  void _commitStepsText([String? raw]) {
    final text = (raw ?? ctr.stepsController.text).trim();
    final parsed = int.tryParse(text);
    final next = (parsed ?? ctr.rotationSteps.value).clamp(
      ThemeColorRotationService.minSteps,
      ThemeColorRotationService.maxSteps,
    );
    _rotationService.setSteps(next);
    ctr
      ..rotationSteps.value = next
      ..stepsController.text = next.toString()
      ..stepsController.selection = TextSelection.collapsed(
        offset: next.toString().length,
      );
  }

  void _setThemeType(ThemeType type) {
    // 我的页也缓存了主题类型，两处都要同步，否则返回后显示不一致
    try {
      Get.find<MineController>().themeType.value = type;
    } catch (_) {}
    ctr.themeType.value = type;
    GStorage.setting.put(SettingBoxKey.themeMode, type.index);
    Get.changeThemeMode(ThemeUtils.themeMode = type.toThemeMode);
  }

  /// 预览用的配色必须与实际生效的配色同源，否则开启自动轮换或动态取色后
  /// 预览会和真实界面对不上。
  ColorScheme _seedScheme(Brightness brightness) => _rotationService
      .effectiveSeedColor()
      .asColorSchemeSeed(_dynamicSchemeVariant, brightness);

  ColorScheme? get _dynamicLight =>
      ctr.dynamicColor.value && !ctr.autoColorRotation.value
      ? MyApp.dynamicColorSchemes.$1
      : null;

  ColorScheme? get _dynamicDark =>
      ctr.dynamicColor.value && !ctr.autoColorRotation.value
      ? MyApp.dynamicColorSchemes.$2
      : null;

  Widget _buildAutoRotationOptions(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Material(
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Obx(
                () => SwitchListTile(
                  key: const ValueKey('auto_color_rotation_never_repeat_switch'),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                  secondary: const Icon(Icons.all_inclusive_rounded),
                  title: Text(uiTx('永不重复')),
                  subtitle: Text(
                    uiTx('关闭时按循环步数回到原起点；开启后每轮回到相近色，无限循环且不重复'),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                  value: ctr.neverRepeat.value,
                  onChanged: _onNeverRepeatChanged,
                ),
              ),
              Divider(
                height: 1,
                indent: 14,
                endIndent: 14,
                color: colorScheme.outlineVariant.withValues(alpha: 0.3),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.loop_rounded),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(() => Text(uiTx('每轮循环步数'))),
                          Obx(
                            () => Text(
                              uiTx('可输入 1 至 100 的整数，默认 50 次一圈'),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colorScheme.outline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 72,
                      child: Focus(
                        onFocusChange: (hasFocus) {
                          if (!hasFocus) {
                            _commitStepsText();
                          }
                        },
                        child: TextField(
                          key: const ValueKey('auto_color_rotation_steps_input'),
                          controller: ctr.stepsController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onSubmitted: _commitStepsText,
                          onEditingComplete: () {
                            _commitStepsText();
                            FocusScope.of(context).unfocus();
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Obx(() {
                _rotationService.revision.value;
                final activeColor = _rotationService.effectiveSeedColor();
                final originIndex = ctr.currentColor.value;
                final rotatedAway = _rotationService.hasRotatedAwayFromSwatch(
                  originIndex,
                );
                return Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                  child: Row(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: activeColor,
                          border: Border.all(
                            color: colorScheme.outlineVariant,
                            width: 1,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          rotatedAway
                              ? uiTx('当前已轮换离开起点色，再次点击该色块可切回并继续轮换')
                              : uiTx('当前处于轮换起点色'),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final padding = MediaQuery.viewPaddingOf(
      context,
    ).copyWith(top: 0, bottom: 0);
    return SimpleScaffold(
      appBar: widget.showAppBar
          ? AppBar(title: Obx(() => Text(uiTx('主题与色彩'))))
          : null,
      body: ListView(
        padding: .only(
          bottom: MediaQuery.viewPaddingOf(context).bottom + 100,
        ),
        children: [
          // ─────────────── 主题 ───────────────
          Obx(() {
            _rotationService.revision.value;
            final type = ctr.themeType.value;
            final light = _dynamicLight ?? _seedScheme(.light);
            final dark = _dynamicDark ?? _seedScheme(.dark);
            return Row(
              children: [
                Expanded(
                  child: ThemeModeCard(
                    label: uiTx('浅色'),
                    selected: type == .light,
                    light: light,
                    onTap: () => _setThemeType(.light),
                  ),
                ),
                Expanded(
                  child: ThemeModeCard(
                    label: uiTx('深色'),
                    selected: type == .dark,
                    dark: dark,
                    onTap: () => _setThemeType(.dark),
                  ),
                ),
                Expanded(
                  child: ThemeModeCard(
                    label: uiTx('跟随系统'),
                    selected: type == .system,
                    light: light,
                    dark: dark,
                    onTap: () => _setThemeType(.system),
                  ),
                ),
              ],
            );
          }),
          // 动态取色不用 SetSwitchItem：开关自己会先落盘，
          // 而这里需要在写盘之前先探测设备是否支持，不支持时要整项放弃。
          if (!Platform.isIOS)
            Obx(
              () => ListTile(
                title: Text(uiTx('动态取色')),
                subtitle: Text(
                  uiTx('跟随系统壁纸自动取色，仅部分设备支持'),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
                leading: const Icon(Icons.palette_outlined),
                trailing: Switch(
                  value: ctr.dynamicColor.value,
                  onChanged: _onDynamicColorChanged,
                ),
                onTap: _onDynamicColorChanged,
              ),
            ),
          Obx(
            () => ListTile(
              key: const ValueKey('auto_color_rotation_tile'),
              title: Text(uiTx('色彩自动轮换')),
              subtitle: Text(
                uiTx('每次重新进入应用或冷启动时，按光谱自动切换主题色'),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
              leading: const Icon(Icons.color_lens_outlined),
              trailing: Switch(
                key: const ValueKey('auto_color_rotation_switch'),
                value: ctr.autoColorRotation.value,
                onChanged: _onAutoRotationChanged,
              ),
              onTap: _onAutoRotationChanged,
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: Obx(
              () => ctr.autoColorRotation.value
                  ? _buildAutoRotationOptions(theme)
                  : const SizedBox.shrink(),
            ),
          ),
          // 译文是异步回来的，标题与开关文案都要裹在 Obx 里才会跟着刷新。
          Obx(
            () => SetSwitchItem(
              title: uiTx('高对比度深色'),
              subtitle: uiTx('深色模式下背景纯黑，对比度更高，夜间更护眼'),
              leading: const Icon(Icons.contrast),
              setKey: SettingBoxKey.isPureBlackTheme,
              onChanged: (_) => Get.updateMyAppTheme(),
            ),
          ),
          Obx(
            () => SetSwitchItem(
              title: uiTx('视频播放页使用深色主题'),
              subtitle: uiTx('进入播放页时强制使用深色，不受上方主题模式影响'),
              leading: const Icon(Icons.dark_mode_outlined),
              setKey: SettingBoxKey.darkVideoPage,
              onChanged: (_) => Get.updateMyAppTheme(),
            ),
          ),
          // ─────────────── 色彩 ───────────────
          Obx(
            () => PopupListTile<FlexSchemeVariant>(
              enabled: !ctr.dynamicColor.value,
              leading: const Icon(Icons.auto_awesome_outlined),
              title: Text(uiTx('调色板风格')),
              value: () =>
                  (_dynamicSchemeVariant, _dynamicSchemeVariant.variantName),
              itemBuilder: (_) => FlexSchemeVariant.values
                  .map(
                    (e) => PopupMenuItem(value: e, child: Text(e.variantName)),
                  )
                  .toList(),
              onSelected: (value, setState) {
                _dynamicSchemeVariant = value;
                GStorage.setting
                    .put(SettingBoxKey.schemeVariant, value.index)
                    .whenComplete(Get.updateMyAppTheme);
              },
            ),
          ),
          Padding(
            padding: padding + const .all(12),
            child: Obx(
              () {
                _rotationService.revision.value;
                return Column(
                  children: [
                    // 动态取色开启时，选颜色不会生效（配色由系统壁纸决定）。
                    AnimatedOpacity(
                      opacity: ctr.dynamicColor.value ? 0.35 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: Wrap(
                        alignment: .center,
                        spacing: 22,
                        runSpacing: 18,
                        children: colorThemeTypes.mapIndexed(
                          (i, e) {
                            return GestureDetector(
                              behavior: .opaque,
                              onTap: () {
                                _rotationService.onSwatchTapped(i);
                                ctr.syncFromPrefs();
                              },
                              child: Column(
                                spacing: 3,
                                children: [
                                  ColorPalette(
                                    colorScheme: e.color.asColorSchemeSeed(
                                      _dynamicSchemeVariant,
                                      theme.brightness,
                                    ),
                                    selected: ctr.currentColor.value == i,
                                  ),
                                  Text(
                                    uiTx(e.label),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: ctr.currentColor.value != i
                                          ? theme.colorScheme.outline
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      uiTx(
                        ctr.autoColorRotation.value
                            ? '手动选择其他色块将关闭轮换；点击已被轮换掉的当前色块可重新以此为起点继续轮换'
                            : '打开动态取色后，选择颜色方案无效',
                      ),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorSelectController extends GetxController {
  final RxBool dynamicColor = Pref.dynamicColor.obs;
  final RxBool autoColorRotation = Pref.autoColorRotation.obs;
  final RxBool neverRepeat = Pref.autoColorRotationNeverRepeat.obs;
  final RxInt rotationSteps = Pref.autoColorRotationSteps.obs;
  final RxInt currentColor = Pref.customColor.obs;
  final Rx<ThemeType> themeType = Pref.themeType.obs;
  late final TextEditingController stepsController = TextEditingController(
    text: Pref.autoColorRotationSteps.toString(),
  );

  void syncFromPrefs() {
    dynamicColor.value = Pref.dynamicColor;
    autoColorRotation.value = Pref.autoColorRotation;
    neverRepeat.value = Pref.autoColorRotationNeverRepeat;
    final steps = Pref.autoColorRotationSteps;
    rotationSteps.value = steps;
    final stepsText = steps.toString();
    if (stepsController.text != stepsText) {
      stepsController.text = stepsText;
    }
    currentColor.value = Pref.customColor;
  }

  @override
  void onClose() {
    stepsController.dispose();
    super.onClose();
  }
}
