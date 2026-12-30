import 'dart:async' show unawaited;
import 'dart:io' show Platform;

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/services/live_update_service.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// 「布局风格与动效」设置页。
///
/// 独立于「主题与色彩」配色系统：
/// - 顶层切换 `PiliBabel 风格`（默认）与 `PiliPlus 原风格`（完全回退重构前视觉与动效）；
/// - 细调动效级别（完整 / 精简 / 关闭）、悬浮气泡底栏、跟随系统减弱动画与静态浮层毛玻璃；
/// - 内置实时交互预览区，方便直接感受滑动气泡与弹性按压手感。
class LayoutMotionSettingPage extends StatefulWidget {
  const LayoutMotionSettingPage({super.key, this.showAppBar = true});

  /// 作为「设置」双栏右侧内嵌页面时传 false。
  final bool showAppBar;

  @override
  State<LayoutMotionSettingPage> createState() =>
      _LayoutMotionSettingPageState();
}

class _LayoutMotionSettingPageState extends State<LayoutMotionSettingPage> {
  bool _floatingNavBar = true;
  bool _enableLiveUpdates = true;
  int _previewTab = 0;
  int _previewTapCount = 0;
  @override
  void dispose() {
    AppTransitionScheduler.flushAll();
    super.dispose();
  }

  void _onStyleChanged(AppUiStyle value) {
    unawaited(AppDesignConfig.setStyle(value, notifyTheme: false));
    AppTransitionScheduler.scheduleThemeUpdate(
      delay: const Duration(milliseconds: 300),
    );
  }

  @override
  void initState() {
    super.initState();
    try {
      _floatingNavBar = Pref.floatingNavBar;
    } catch (_) {
      _floatingNavBar = true;
    }
    try {
      _enableLiveUpdates = Pref.enableLiveUpdates;
    } catch (_) {
      _enableLiveUpdates = true;
    }
  }

  Future<void> _setEnableLiveUpdates(bool value) async {
    setState(() => _enableLiveUpdates = value);
    try {
      await GStorage.setting.put(SettingBoxKey.enableLiveUpdates, value);
    } catch (_) {}
    if (!value) {
      unawaited(LiveUpdateService.cancelAll());
    }
  }

  Future<void> _setFloatingNavBar(bool value) async {
    setState(() => _floatingNavBar = value);
    try {
      await GStorage.setting.put(SettingBoxKey.floatingNavBar, value);
    } catch (_) {}
    SmartDialog.showToast(uiTx('重启生效'));
  }

  String _motionDescription(AppMotionLevel level) => switch (level) {
    AppMotionLevel.full => uiTx('完整：弹簧微交互、滑动气泡、错峰入场与静态浮层毛玻璃'),
    AppMotionLevel.reduced => uiTx('精简：缩短时长并关闭毛玻璃与弹性过冲，兼顾流畅与省电'),
    AppMotionLevel.off => uiTx('关闭：停用界面过渡与微交互动画'),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final bottomPad = MediaQuery.viewPaddingOf(context).bottom + 96;
    final isExpressive = AppDesignConfig.isExpressive;
    final topGlassInset = (widget.showAppBar && isExpressive)
        ? kToolbarHeight + MediaQuery.viewPaddingOf(context).top
        : 0.0;

    return BackdropGroup(
      child: SimpleScaffold(
        extendBodyBehindAppBar: widget.showAppBar && isExpressive,
        appBar: widget.showAppBar
            ? GlassAppBar(
                title: Get.isRegistered<UiTranslateService>()
                    ? Obx(() {
                        UiTranslateService.to.revision.value;
                        return Text(uiTx('布局风格与动效'));
                      })
                    : const Text('布局风格与动效'),
              )
            : null,
        body: Obx(() {
          final currentStyle = AppDesignConfig.style.value;
          final isExpressive = currentStyle == AppUiStyle.pilibabel;
          final motionLevel = AppDesignConfig.motionLevel.value;
          final blurEnabled = AppDesignConfig.blurEnabled.value;
          final glassIntensity = AppDesignConfig.glassIntensity.value;
          final followSystem = AppDesignConfig.followSystemReduce.value;

          return ListView(
            padding: EdgeInsets.fromLTRB(16, 12 + topGlassInset, 16, bottomPad),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
            // ── 卡片 1：界面风格 ──
            _SectionCard(
              colorScheme: colorScheme,
              isDark: isDark,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionHeader(
                    icon: Icons.layers_outlined,
                    title: uiTx('界面风格'),
                    colorScheme: colorScheme,
                  ),
                  const SizedBox(height: 14),
                  BubbleSegmentedControl<AppUiStyle>(
                    selectedValue: currentStyle,
                    alwaysAnimate: true,
                    onChanged: _onStyleChanged,
                    options: [
                      BubbleSegmentOption(
                        value: AppUiStyle.pilibabel,
                        label: uiTx('PiliBabel 风格'),
                        icon: Icons.auto_awesome_outlined,
                      ),
                      BubbleSegmentOption(
                        value: AppUiStyle.piliplus,
                        label: uiTx('PiliPlus 原风格'),
                        icon: Icons.history_outlined,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    switchInCurve: AppMotion.emphasized,
                    switchOutCurve: AppMotion.soft,
                    child: Text(
                      isExpressive
                          ? uiTx(
                              'Material You 气泡风格与全场景流畅切换动效（默认），完整保留现有主题与配色系统。',
                            )
                          : uiTx('恢复重构前的经典 PiliPlus 界面与默认切换动效。'),
                      key: ValueKey(currentStyle),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                  ),
                  if (Platform.isAndroid) ...[
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _enableLiveUpdates,
                      onChanged: _setEnableLiveUpdates,
                      title: Text(uiTx('灵动岛与实时活动通知')),
                      subtitle: Text(
                        uiTx(
                          '在支持实时更新的系统胶囊与通知栏显示下载及后台字幕进度（Android 16+ 原生上岛，旧版自动回退）',
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.outline,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ── 卡片 2：动效与气泡细节 ──
            AnimatedOpacity(
              opacity: isExpressive ? 1.0 : 0.55,
              duration: const Duration(milliseconds: 220),
              curve: AppMotion.emphasized,
              child: RepaintBoundary(
                child: IgnorePointer(
                  ignoring: !isExpressive,
                child: _SectionCard(
                  colorScheme: colorScheme,
                  isDark: isDark,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionHeader(
                        icon: Icons.animation_rounded,
                        title: uiTx('界面动效级别'),
                        colorScheme: colorScheme,
                      ),
                      if (!isExpressive) ...[
                        const SizedBox(height: 8),
                        Text(
                          uiTx('当前为 PiliPlus 原风格，切换为 PiliBabel 风格后生效'),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      BubbleSegmentedControl<AppMotionLevel>(
                        selectedValue: motionLevel,
                        onChanged: AppDesignConfig.setMotionLevel,
                        options: [
                          BubbleSegmentOption(
                            value: AppMotionLevel.full,
                            label: uiTx('完整'),
                          ),
                          BubbleSegmentOption(
                            value: AppMotionLevel.reduced,
                            label: uiTx('精简'),
                          ),
                          BubbleSegmentOption(
                            value: AppMotionLevel.off,
                            label: uiTx('关闭'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      AnimatedSwitcher(
                        duration: AppMotion.duration(AppMotion.short, context),
                        child: Text(
                          _motionDescription(motionLevel),
                          key: ValueKey(motionLevel),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Divider(height: 1),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _floatingNavBar,
                        onChanged: _setFloatingNavBar,
                        title: Text(uiTx('悬浮气泡底栏')),
                        subtitle: Text(
                          uiTx('使用底部悬浮胶囊导航栏（默认开启，重启生效）'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: followSystem,
                        onChanged: AppDesignConfig.setFollowSystemReduce,
                        title: Text(uiTx('跟随系统减弱动画')),
                        subtitle: Text(
                          uiTx('当系统开启「减少动态效果」时自动收敛为精简模式'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: blurEnabled,
                        onChanged: AppDesignConfig.setBlurEnabled,
                        title: Text(uiTx('气泡毛玻璃效果')),
                        subtitle: Text(
                          uiTx('仅在悬浮浮层、导航栏与弹窗启用，精简或关闭模式下自动停用'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                      ),
                      RepaintBoundary(
                        child: AnimatedSwitcher(
                          duration: AppMotion.duration(
                            AppMotion.short,
                            context,
                          ),
                          switchInCurve: AppMotion.emphasized,
                          switchOutCurve: AppMotion.soft,
                          child: blurEnabled
                              ? Padding(
                                  key: const ValueKey('glass_intensity_on'),
                                  padding: const EdgeInsets.only(
                                    top: 4,
                                    bottom: 6,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        uiTx('毛玻璃强度'),
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                            ),
                                      ),
                                      const SizedBox(height: 8),
                                      BubbleSegmentedControl<AppGlassIntensity>(
                                        selectedValue: glassIntensity,
                                        onChanged:
                                            AppDesignConfig.setGlassIntensity,
                                        options: [
                                          BubbleSegmentOption(
                                            value: AppGlassIntensity.subtle,
                                            label: uiTx('轻柔'),
                                          ),
                                          BubbleSegmentOption(
                                            value: AppGlassIntensity.standard,
                                            label: uiTx('标准'),
                                          ),
                                          BubbleSegmentOption(
                                            value: AppGlassIntensity.rich,
                                            label: uiTx('浓郁'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                )
                              : const SizedBox.shrink(
                                  key: ValueKey('glass_intensity_off'),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ),
            ),
            const SizedBox(height: 14),

            // ── 卡片 3：交互手感预览 ──
            _SectionCard(
              colorScheme: colorScheme,
              isDark: isDark,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionHeader(
                    icon: Icons.touch_app_outlined,
                    title: uiTx('交互手感预览'),
                    colorScheme: colorScheme,
                  ),
                  const SizedBox(height: 14),
                  BubbleSegmentedControl<int>(
                    selectedValue: _previewTab,
                    onChanged: (v) => setState(() => _previewTab = v),
                    options: [
                      BubbleSegmentOption(value: 0, label: uiTx('推荐')),
                      BubbleSegmentOption(value: 1, label: uiTx('热门')),
                      BubbleSegmentOption(value: 2, label: uiTx('动态')),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: PressableScale(
                      child: FilledButton.tonalIcon(
                        onPressed: () =>
                            setState(() => _previewTapCount++),
                        icon: const Icon(Icons.bolt_rounded, size: 18),
                        label: Text(
                          _previewTapCount == 0
                              ? uiTx('轻点体验弹性按压')
                              : uiTxP('已体验 {0} 次弹性反馈', [_previewTapCount]),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.colorScheme,
    required this.isDark,
    required this.child,
  });

  final ColorScheme colorScheme;
  final bool isDark;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bg = AppDesignConfig.isExpressive
        ? (isDark
              ? colorScheme.surfaceContainerLow
              : colorScheme.surfaceContainerLowest)
        : colorScheme.surfaceContainerLow;
    final side = AppDesignConfig.isExpressive
        ? BorderSide(
            color: colorScheme.outlineVariant.withValues(
              alpha: isDark ? 0.22 : 0.36,
            ),
          )
        : BorderSide.none;
    final radius = AppDesignConfig.isExpressive ? 24.0 : 12.0;

    return RepaintBoundary(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: AppMotion.emphasized,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.all(Radius.circular(radius)),
          border: Border.fromBorderSide(side),
        ),
        child: RepaintBoundary(
          child: Material(
            type: MaterialType.transparency,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.colorScheme,
  });

  final IconData icon;
  final String title;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: colorScheme.secondaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 18,
            color: colorScheme.onSecondaryContainer,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
