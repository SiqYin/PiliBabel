import 'dart:ui' show ImageFilter;

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// 播放时带宽不足询问是否降低画质的悬浮气泡卡片。
///
/// - PiliBabel 新风格：大圆角（24）悬浮气泡 + 可选毛玻璃 + 弹性入场/退场动画 +
///   底部平滑倒计时进度条 + 胶囊按钮与弹性按压反馈；
/// - PiliPlus 原风格：退回简洁圆角深色提示条，仍保留响应式译文与防截断换行。
class QualityDowngradeBubble extends StatefulWidget {
  const QualityDowngradeBubble({
    super.key,
    required this.nextDesc,
    required this.onAccept,
    required this.onDismiss,
    this.displayDuration = const Duration(seconds: 10),
  });

  final String nextDesc;
  final VoidCallback onAccept;
  final VoidCallback onDismiss;
  final Duration displayDuration;

  @override
  State<QualityDowngradeBubble> createState() => _QualityDowngradeBubbleState();
}

class _QualityDowngradeBubbleState extends State<QualityDowngradeBubble>
    with TickerProviderStateMixin {
  late final AnimationController _enterCtrl;
  late final AnimationController _countdownCtrl;
  bool _initialized = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(
      vsync: this,
      duration: AppMotion.medium,
      reverseDuration: const Duration(milliseconds: 180),
    );
    _countdownCtrl = AnimationController(
      vsync: this,
      duration: widget.displayDuration,
      value: 1.0,
    );
    _countdownCtrl.addStatusListener((status) {
      if (status == AnimationStatus.dismissed) {
        _close(accepted: false);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final enterDuration = AppMotion.duration(AppMotion.medium, context);
    _enterCtrl.duration = enterDuration;
    _enterCtrl.reverseDuration = AppMotion.duration(
      const Duration(milliseconds: 180),
      context,
    );
    if (enterDuration == Duration.zero) {
      _enterCtrl.value = 1.0;
    } else {
      _enterCtrl.forward();
    }
    _countdownCtrl.reverse(from: 1.0);
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    _countdownCtrl.dispose();
    super.dispose();
  }

  Future<void> _close({required bool accepted}) async {
    if (_closing) return;
    _closing = true;
    _countdownCtrl.stop();
    if (accepted) {
      // 用户已确认降画质：立即触发回调，动画退场并行完成。
      widget.onAccept();
      return;
    }
    if (_enterCtrl.reverseDuration != Duration.zero && mounted) {
      try {
        await _enterCtrl.reverse().orCancel;
      } catch (_) {}
    }
    if (mounted) {
      widget.onDismiss();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;

    Widget buildReactive() {
      if (Get.isRegistered<UiTranslateService>()) {
        UiTranslateService.to.revision.value;
      }
      final isExpressive = AppDesignConfig.isExpressive;
      final useBlur = AppDesignConfig.useBlur(context);
      final motionCurve = CurvedAnimation(
        parent: _enterCtrl,
        curve: AppMotion.curve(AppMotion.spring, context),
        reverseCurve: AppMotion.emphasized,
      );
      final fadeCurve = CurvedAnimation(
        parent: _enterCtrl,
        curve: AppMotion.soft,
        reverseCurve: AppMotion.emphasized,
      );

      final Widget card = isExpressive
          ? _buildExpressiveCard(theme, colorScheme, isDark, useBlur)
          : _buildClassicCard(theme, colorScheme);

      final animated = FadeTransition(
        opacity: fadeCurve,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.28),
            end: Offset.zero,
          ).animate(motionCurve),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.84, end: 1.0).animate(motionCurve),
            child: card,
          ),
        ),
      );

      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: animated,
          ),
        ),
      );
    }

    return Get.isRegistered<UiTranslateService>()
        ? Obx(buildReactive)
        : buildReactive();
  }

  Widget _buildExpressiveCard(
    ThemeData theme,
    ColorScheme colorScheme,
    bool isDark,
    bool useBlur,
  ) {
    final radius = BorderRadius.circular(24);
    final bgColor = useBlur
        ? colorScheme.surfaceContainerHigh.withValues(
            alpha: isDark ? 0.84 : 0.90,
          )
        : colorScheme.surfaceContainerHigh;

    final inner = DecoratedBox(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: radius,
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(
            alpha: isDark ? 0.28 : 0.42,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.network_check_rounded,
                        size: 20,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        uiTxP('当前网速带不动该画质，是否降到 {0}？', [widget.nextDesc]),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.end,
                  children: [
                    PressableScale(
                      child: TextButton(
                        style: TextButton.styleFrom(
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: () => _close(accepted: false),
                        child: Text(uiTx('暂不')),
                      ),
                    ),
                    PressableScale(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: () => _close(accepted: true),
                        child: Text(uiTxP('降到 {0}', [widget.nextDesc])),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // 底部极细倒计时条
          SizedBox(
            height: 2.5,
            child: AnimatedBuilder(
              animation: _countdownCtrl,
              builder: (context, _) {
                return Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: _countdownCtrl.value.clamp(0.0, 1.0),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.65),
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.36 : 0.14),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: useBlur
            ? BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: inner,
              )
            : inner,
      ),
    );
  }

  Widget _buildClassicCard(ThemeData theme, ColorScheme colorScheme) {
    final onSurface = colorScheme.onInverseSurface;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      decoration: BoxDecoration(
        color: colorScheme.inverseSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.speed_outlined, size: 20, color: onSurface),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  uiTxP('当前网速带不动该画质，是否降到 {0}？', [widget.nextDesc]),
                  style: theme.textTheme.bodyMedium?.copyWith(color: onSurface),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            alignment: WrapAlignment.end,
            children: [
              TextButton(
                onPressed: () => _close(accepted: false),
                child: Text(uiTx('暂不')),
              ),
              TextButton(
                onPressed: () => _close(accepted: true),
                child: Text(uiTxP('降到 {0}', [widget.nextDesc])),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
