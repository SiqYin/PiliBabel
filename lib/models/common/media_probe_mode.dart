import 'package:PiliPlus/models/common/enum_with_label.dart';

/// HDR 与动态照片的元数据自动探测策略。
enum MediaProbeMode implements EnumWithLabel {
  viewerOnly('仅大图查看时探测（省流量）'),
  allImages('全部图片与封面自动探测'),
  wifiOnly('仅 Wi-Fi 自动探测全部图片'),
  off('关闭自动探测');

  const MediaProbeMode(this.label);

  @override
  final String label;
}
