import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Android 14+ (API 34+) 硬件 Ultra HDR 窗口色彩模式与原生 GainMap 视图桥接。
abstract final class HdrDisplayBridge {
  static const MethodChannel _channel = MethodChannel('PiliNara');
  static bool? _supportedCache;

  static Future<bool> isHdrDisplaySupported() async {
    if (!Platform.isAndroid) return false;
    final cached = _supportedCache;
    if (cached != null) return cached;
    try {
      final supported =
          await _channel.invokeMethod<bool>('isHdrDisplaySupported') ?? false;
      _supportedCache = supported;
      return supported;
    } catch (_) {
      return false;
    }
  }

  static Future<void> setWindowHdrMode(bool enabled) async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<bool>(
        'setWindowHdrMode',
        <String, Object>{'enabled': enabled},
      );
    } catch (_) {
      // Non-Android / older SDK / unit tests safely ignore.
    }
  }
}

/// 在 Android 14+ 上直接挂载原生 ImageView（Hardware Bitmap + Gainmap）实现真 HDR 高光渲染。
class HdrNativeImageView extends StatefulWidget {
  const HdrNativeImageView({
    super.key,
    required this.filePath,
    this.hdrEnabled = true,
  });

  final String filePath;
  final bool hdrEnabled;

  @override
  State<HdrNativeImageView> createState() => _HdrNativeImageViewState();
}

class _HdrNativeImageViewState extends State<HdrNativeImageView> {
  MethodChannel? _viewChannel;

  @override
  void didUpdateWidget(covariant HdrNativeImageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final channel = _viewChannel;
    if (channel == null) return;
    if (oldWidget.hdrEnabled != widget.hdrEnabled) {
      channel.invokeMethod<bool>(
        'setHdrEnabled',
        <String, Object>{'enabled': widget.hdrEnabled},
      );
    }
    if (oldWidget.filePath != widget.filePath) {
      channel.invokeMethod<bool>(
        'setFilePath',
        <String, Object>{'filePath': widget.filePath},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb || !Platform.isAndroid) {
      return const SizedBox.shrink();
    }
    return AndroidView(
      viewType: 'pilibabel/hdr_image_view',
      creationParams: <String, Object>{
        'filePath': widget.filePath,
        'hdrEnabled': widget.hdrEnabled,
      },
      creationParamsCodec: const StandardMessageCodec(),
      onPlatformViewCreated: (viewId) {
        _viewChannel = MethodChannel('pilibabel/hdr_image_view_$viewId');
      },
    );
  }
}
