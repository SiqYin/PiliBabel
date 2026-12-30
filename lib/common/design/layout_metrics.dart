import 'dart:ui' show Size;

/// 跨頁面共用的響應式版面斷點與尺寸常量。
///
/// 用於區分 Android 手機橫置（寬螢幕但高度緊湊，典型 `360–480dp` 高）
/// 與平板／桌面寬螢幕，讓手機橫置沿用平板統一氣泡介面並自動收緊垂直高度。
abstract final class AppLayoutMetrics {
  /// 手機橫置判定：寬度達寬螢幕門檻（`>= 600`），但高度 `< 500` 且短邊 `< 600`。
  static bool isPhoneLandscape(Size size) =>
      size.width >= 600 && size.height < 500 && size.shortestSide < 600;

  /// 寬螢幕統一氣泡介面門檻。
  static bool isWideUnified(Size size) => size.width >= 600;

  /// 懸浮底欄高度：手機橫置收緊為 `52`，其餘維持 `64`。
  static double navBarHeight(Size size) =>
      isPhoneLandscape(size) ? 52.0 : 64.0;

  /// 資訊流底部預留間距（避開懸浮氣泡底欄）：手機橫置 `76`，其餘 `100`。
  static double bottomFeedPadding(Size size) =>
      isPhoneLandscape(size) ? 76.0 : 100.0;
}
