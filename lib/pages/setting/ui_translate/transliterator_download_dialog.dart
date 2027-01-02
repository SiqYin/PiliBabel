import 'dart:async';

import 'package:PiliPlus/services/ui_translate/transliterator_pack_manager.dart';
import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// 确保目标语言所需的离线转写器数据包已下载并加载到内存。
///
/// - 若目标语言不依赖转写包，或本地已完整安装并加载成功，直接返回 `true`；
/// - 否则立即弹出无二次确认的下载弹窗（平滑滑动进度条 + 实时百分比），
///   下载完成后自动切换并关闭弹窗返回 `true`；
/// - 若用户取消或下载失败且放弃重试，返回 `false`（调用方应保持原语言不变）。
Future<bool> ensureTransliteratorPackReady(
  BuildContext context,
  String langCode,
) async {
  final packId = TransliteratorPackManager.packForLanguage(langCode);
  if (packId == null) return true;

  if (TransliteratorPackManager.isInstalled(packId)) {
    final loaded = await TransliteratorPackManager.ensureLoadedIfInstalled(
      packId,
    );
    if (loaded) {
      if (packId == TransliteratorPackId.cyrlToMong) {
        Get.updateMyAppTheme();
      }
      return true;
    }
  }

  if (!context.mounted) return false;
  final result = await showExpressiveDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => _TransliteratorDownloadDialog(packId: packId),
  );
  return result == true;
}

class _TransliteratorDownloadDialog extends StatefulWidget {
  const _TransliteratorDownloadDialog({required this.packId});

  final TransliteratorPackId packId;

  @override
  State<_TransliteratorDownloadDialog> createState() =>
      _TransliteratorDownloadDialogState();
}

class _TransliteratorDownloadDialogState
    extends State<_TransliteratorDownloadDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progressController;
  CancelToken? _cancelToken;
  double _targetProgress = 0.0;
  double _displayedProgress = 0.0;
  bool _downloading = true;
  bool _completed = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(_onTick);
    _startDownload();
  }

  void _onTick() {
    if (!mounted) return;
    setState(() {
      _displayedProgress = _progressController.value;
    });
  }

  void _animateProgressTo(double next, {Duration? duration}) {
    final clamped = next.clamp(0.0, 1.0);
    if (clamped < _targetProgress) return;
    _targetProgress = clamped;
    _progressController.animateTo(
      clamped,
      duration: duration ?? const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _startDownload() async {
    setState(() {
      _downloading = true;
      _completed = false;
      _errorMessage = null;
      _targetProgress = 0.0;
      _displayedProgress = 0.0;
    });
    _progressController.value = 0.0;
    // 启动后先流畅滑行到 18%，避免极小文件在快网上瞬间 0%→100% 跳变。
    _animateProgressTo(0.18, duration: const Duration(milliseconds: 300));

    final token = CancelToken();
    _cancelToken = token;

    try {
      await TransliteratorPackManager.downloadPack(
        widget.packId,
        cancelToken: token,
        onProgress: (p) {
          if (!mounted) return;
          final smoothed = 0.18 + p.clamp(0.0, 1.0) * 0.77;
          _animateProgressTo(smoothed);
        },
      );
      if (!mounted) return;
      _animateProgressTo(1.0, duration: const Duration(milliseconds: 320));
      await Future<void>.delayed(const Duration(milliseconds: 380));
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _completed = true;
      });
      if (widget.packId == TransliteratorPackId.cyrlToMong) {
        Get.updateMyAppTheme();
      }
      await Future<void>.delayed(const Duration(milliseconds: 140));
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) return;
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _errorMessage = uiTx('下载失败，请检查网络后重试');
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _errorMessage = uiTx('下载失败，请检查网络后重试');
      });
    }
  }

  void _onCancel() {
    _cancelToken?.cancel('user_cancelled');
    Navigator.of(context).pop(false);
  }

  @override
  void dispose() {
    _cancelToken?.cancel('dialog_disposed');
    _progressController
      ..removeListener(_onTick)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final percent = (_displayedProgress * 100).round().clamp(0, 100);

    return PopScope(
      canPop: false,
      child: BackdropGroup(
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: GlassSurface(
              tier: GlassTier.elevated,
              borderRadius: const BorderRadius.all(Radius.circular(24)),
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
              showShadow: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _completed
                              ? Icons.check_rounded
                              : (_errorMessage != null
                                    ? Icons.error_outline_rounded
                                    : Icons.downloading_rounded),
                          size: 20,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _errorMessage != null
                              ? uiTx('转写器下载失败')
                              : uiTx('正在下载转写器'),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    uiTx(widget.packId.title),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: AppShapes.pillBorderRadius,
                    child: LinearProgressIndicator(
                      key: const ValueKey('transliterator_download_progress'),
                      value: _errorMessage != null ? null : _displayedProgress,
                      minHeight: 8,
                      backgroundColor: colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _errorMessage ??
                              uiTxP('包体大小：{0}', [
                                TransliteratorPackManager.formatBytes(
                                  widget.packId.expectedBytes,
                                ),
                              ]),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: _errorMessage != null
                                ? colorScheme.error
                                : colorScheme.outline,
                          ),
                        ),
                      ),
                      if (_errorMessage == null)
                        Text(
                          '$percent%',
                          key: const ValueKey('transliterator_download_percent'),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: _onCancel,
                        child: Text(uiTx('取消')),
                      ),
                      if (_errorMessage != null && !_downloading) ...[
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: _startDownload,
                          child: Text(uiTx('重试')),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
