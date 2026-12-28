import 'package:PiliPlus/common/design/app_design_config.dart';
import 'package:material_ui/material_ui.dart';

/// 统一动效曲线与时长规范。
///
/// 曲线对齐 Material You (M3 Expressive) 与参考生态的三档缓动定义：
/// - [spring]：带轻微弹性过冲，用于滑块气泡、按压回弹、轻弹出
/// - [emphasized]：快启慢落，用于路由切换、容器展开、遮罩过渡
/// - [soft]：柔和减速，用于颜色、边框、不透明度与精简模式
abstract final class AppMotion {
  static const Curve spring = Cubic(0.34, 1.36, 0.64, 1.0);
  static const Curve emphasized = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve soft = Cubic(0.4, 0.0, 0.2, 1.0);

  static const Duration micro = Duration(milliseconds: 160);
  static const Duration short = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration bubbleSlide = Duration(milliseconds: 400);
  static const Duration route = Duration(milliseconds: 340);

  /// 根据当前生效动效级别缩放时长：
  /// - full：原始时长
  /// - reduced：缩短至 55%
  /// - off / piliplus：0ms
  static Duration duration(Duration base, [BuildContext? context]) {
    return switch (AppDesignConfig.effectiveMotion(context)) {
      AppMotionLevel.full => base,
      AppMotionLevel.reduced => Duration(
        milliseconds: (base.inMilliseconds * 0.55).round(),
      ),
      AppMotionLevel.off => Duration.zero,
    };
  }

  /// 根据当前生效动效级别映射曲线：
  /// - full：保留表达性曲线（含弹性过冲）
  /// - reduced：收敛为柔和无过冲曲线
  /// - off / piliplus：linear
  static Curve curve(Curve expressive, [BuildContext? context]) {
    return switch (AppDesignConfig.effectiveMotion(context)) {
      AppMotionLevel.full => expressive,
      AppMotionLevel.reduced => soft,
      AppMotionLevel.off => Curves.linear,
    };
  }
}
