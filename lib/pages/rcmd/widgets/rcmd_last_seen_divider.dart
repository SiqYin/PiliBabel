import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// 首页推荐流下拉刷新后分隔新旧视频流的提示文案（接入 UI 翻译）。
const String kRcmdLastSeenRefreshTip = '上次看到这里，点击刷新';

/// 首页推荐流新旧视频流之间的横向细胶囊气泡分隔条。
///
/// 使用 `SliverToBoxAdapter` 横跨整行宽度，避免占用整张视频卡片网格位，
/// 也消除新视频条数为奇数时旧视频流错位的问题；同时经 [Obx] 订阅
/// [UiTranslateService.to.revision]，确保异步译文到达或切换语言时即时刷新。
class RcmdLastSeenDivider extends StatelessWidget {
  const RcmdLastSeenDivider({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final lineColor = colorScheme.outlineVariant.withValues(
      alpha: isDark ? 0.30 : 0.48,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxBubbleWidth = (constraints.maxWidth - 44).clamp(
            120.0,
            constraints.maxWidth,
          );
          return Obx(() {
            // 先读静态 Rx，确保在未注册 UiTranslateService 的测试中 Obx 仍有订阅源。
            final isExpressive = AppDesignConfig.isExpressive;
            final label = uiTx(kRcmdLastSeenRefreshTip);
            final borderRadius = isExpressive
                ? AppShapes.pillBorderRadius
                : const BorderRadius.all(Radius.circular(14));
            final bgColor = isExpressive
                ? colorScheme.secondaryContainer.withValues(
                    alpha: isDark ? 0.52 : 0.72,
                  )
                : colorScheme.surfaceContainerHighest.withValues(
                    alpha: isDark ? 0.75 : 0.90,
                  );
            final fgColor = isExpressive
                ? colorScheme.onSecondaryContainer
                : colorScheme.onSurfaceVariant;
            final borderColor = colorScheme.outlineVariant.withValues(
              alpha: isDark ? 0.30 : 0.45,
            );

            final bubble = Semantics(
              button: true,
              label: label,
              child: PressableScale(
                enabled: isExpressive,
                pressedScale: 0.96,
                hoverLift: 1.0,
                child: Material(
                  color: bgColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: borderRadius,
                    side: BorderSide(color: borderColor, width: 0.8),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onTap,
                    borderRadius: borderRadius,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.refresh_rounded,
                            size: 13.5,
                            color: fgColor,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.2,
                                fontWeight: FontWeight.w500,
                                color: fgColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );

            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Divider(height: 1, thickness: 0.7, color: lineColor),
                ),
                const SizedBox(width: 10),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxBubbleWidth),
                  child: bubble,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Divider(height: 1, thickness: 0.7, color: lineColor),
                ),
              ],
            );
          });
        },
      ),
    );
  }
}
