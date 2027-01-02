import 'dart:ui' as ui;

import 'package:PiliPlus/common/widgets/translate_progress_ring.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

/// 图片／视频封面左上角的「Live 动态照片 / HDR」微胶囊角标组。
///
/// 视觉口径与左下角 `CardTranslateButtons` / `CoverTranslateButton` 完全一致：
/// - 锚点：`top: 6, left: 7`（RTL 镜像至 `right: 7`），按钮间距 `2px`；
/// - 尺寸：平常 `19px` 高（`13px` 图标 / 字标 + `3px` 内边距），激活/加载态 `23px` 高；
/// - 动效：`AnimatedContainer`（`200ms`, `Curves.easeInOut`），圆角 `4px`，常态底色 `Colors.black54`；
/// - 交互：Live 角标常态为灰色实况图标，点击点亮为橙色（`#FF9500`）并切换为动态播放；
///   HDR 角标常态为灰白 `HDR`，硬件 HDR 启用时点亮琥珀金（`#FFB300`）。
class MediaFeatureBadges extends StatelessWidget {
  const MediaFeatureBadges({
    super.key,
    required this.showLive,
    required this.showHdr,
    this.isLiveActive = false,
    this.isLiveLoading = false,
    this.isHdrActive = false,
    this.onToggleLive,
    this.onToggleHdr,
    this.top = 6,
    this.start = 7,
    this.showText = false,
    this.embedded = false,
  });

  final bool showLive;
  final bool showHdr;
  final bool isLiveActive;
  final bool isLiveLoading;
  final bool isHdrActive;
  final VoidCallback? onToggleLive;
  final VoidCallback? onToggleHdr;
  final double top;
  final double start;
  final bool showText;
  final bool embedded;

  static const double blockSmall = 19;
  static const double blockBig = 23;
  static const double gap = 2;
  static const Color liveOrange = Color(0xFFFF9500);
  static const Color liveGrayIcon = Color(0xFFD2D2D2);
  static const Color hdrAmber = Color(0xFFFFB300);

  @override
  Widget build(BuildContext context) {
    if (!showLive && !showHdr) return const SizedBox.shrink();
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLive)
          _LiveBadgeButton(
            active: isLiveActive,
            loading: isLiveLoading,
            showText: showText,
            onTap: onToggleLive == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    onToggleLive!();
                  },
          ),
        if (showLive && showHdr) const SizedBox(width: gap),
        if (showHdr)
          _HdrBadgeButton(
            active: isHdrActive,
            onTap: onToggleHdr == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    onToggleHdr!();
                  },
          ),
      ],
    );
    if (embedded) return row;
    final rtl = Directionality.of(context) == ui.TextDirection.rtl;
    return Positioned(
      top: top,
      left: rtl ? null : start,
      right: rtl ? start : null,
      child: row,
    );
  }
}

class _LiveBadgeButton extends StatelessWidget {
  const _LiveBadgeButton({
    required this.active,
    required this.loading,
    required this.showText,
    this.onTap,
  });

  final bool active;
  final bool loading;
  final bool showText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isBig = active || loading;
    final height = isBig
        ? MediaFeatureBadges.blockBig
        : MediaFeatureBadges.blockSmall;
    final bgColor = active
        ? MediaFeatureBadges.liveOrange
        : Colors.black54;
    final fgColor = active ? Colors.white : MediaFeatureBadges.liveGrayIcon;

    return Semantics(
      button: onTap != null,
      label: uiTx(active ? '停止动态照片播放' : '播放动态照片'),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          height: height,
          constraints: BoxConstraints(minWidth: height),
          padding: EdgeInsets.symmetric(
            horizontal: showText ? 5 : 3,
            vertical: 3,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: loading ? 13 : 13,
                height: loading ? 13 : 13,
                child: loading
                    ? const TranslateProgressRing(color: Colors.white)
                    : Icon(
                        active
                            ? Icons.motion_photos_auto_rounded
                            : Icons.motion_photos_on_rounded,
                        size: 13,
                        color: fgColor,
                      ),
              ),
              if (showText) ...[
                const SizedBox(width: 3),
                Text(
                  uiTx('实况'),
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    color: fgColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HdrBadgeButton extends StatelessWidget {
  const _HdrBadgeButton({
    required this.active,
    this.onTap,
  });

  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final height = active
        ? MediaFeatureBadges.blockBig
        : MediaFeatureBadges.blockSmall;
    final bgColor = active
        ? MediaFeatureBadges.hdrAmber.withValues(alpha: 0.90)
        : Colors.black54;
    final fgColor = active ? const Color(0xFF1F1600) : const Color(0xFFE0E0E0);

    return Semantics(
      button: onTap != null,
      label: uiTx(active ? '关闭 HDR 增强' : 'HDR 照片'),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(4),
          ),
          alignment: Alignment.center,
          child: Text(
            'HDR',
            style: TextStyle(
              fontSize: 10,
              height: 1.0,
              letterSpacing: 0.2,
              fontWeight: FontWeight.w700,
              color: fgColor,
            ),
          ),
        ),
      ),
    );
  }
}
