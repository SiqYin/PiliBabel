### PiliBabel v3.13.12

**全局毛玻璃邊界稽核與回滾**（僅於原本實色元件保留水晶毛玻璃，所有原本透明的覆層全數還原純透明），並**完整恢復 Android 手機端原版橫置行為**（影片詳情／直播間橫置自動全屏，絕非平板分欄；僅於原本僅支援豎屏的瀏覽頁保留橫置適配）。

#### 主要變更
- **全局毛玻璃邊界稽核與回滾**
  - **播放器上下控制列**（`lib/plugin/pl_player/widgets/app_bar_ani.dart`、`lib/plugin/pl_player/view/view.dart`）：移除 `BackdropFilter`、模糊半徑、邊框與 `BackdropGroup`，還原原本純透明深色漸層（`Colors.transparent → Color(0xBF000000)`），保留淡入滑動動效但不遮擋畫面。
  - **圖集檢視器頁碼指示器**（`lib/common/widgets/image_viewer/gallery_viewer.dart`）：移除 `GlassSurface` 膠囊，還原原本純透明漸層與白字頁碼。
  - **音訊播放頁**（`lib/pages/audio/view.dart`）：移除控制區 `GlassSurface`、全螢幕封面模糊背景（`ImageFiltered`）、`BackdropGroup` 與延伸頂距；原本實色 `AppBar` 保留 `GlassAppBar`。
  - **動態頁頂條／我的頁頭部**（`lib/pages/dynamics/view.dart`、`lib/pages/mine/view.dart`）：移除全寬 `GlassSurface(borderRadius: BorderRadius.zero)` 底板、`BackdropGroup` 與 `GlassOverlayScope`，還原原本透明頂條；動態頁內部的實色 `BubbleTabBar` 保留毛玻璃。
  - **彈窗遮罩**（`lib/common/design/app_modal.dart`）：`showExpressiveDialog` 移除遮罩上的 `BackdropFilter`，還原純透明暗色遮罩（`alpha = 0.45`）。
  - 其餘原本實色不透光元件（`FloatingNavigationBar`、`BubbleTabBar`、`BubbleSegmentedControl`、首頁搜尋膠囊與圓形按鈕、`MainApp` 側欄、`GlassAppBar`、`SearchPage` 輸入膠囊、`showExpressiveBottomSheet`、`CustomToast`、`QualityDowngradeBubble`、`TransliteratorDownloadDialog`）均完整保留水晶毛玻璃。
- **Android 手機端原版橫置行為恢復與作用域隔離**
  - **`Pref.horizontalScreen` 一次性回滾遷移**（`storage_key.dart`、`storage_pref.dart`）：新增 `phoneHorizontalRestored`，將 `v3.13.4–v3.13.11` 強制開啟的手機端 `horizontalScreen` 恢復為原版預設 `DeviceUtils.isTablet`（手機 `false`／平板與桌面 `true`），後續仍尊重用戶手動選擇。
  - **播放頁與瀏覽頁方向作用域解耦**（`fullscreen.dart`、`main.dart`、`video/view.dart`、`live_room/view.dart`、`main/view.dart`、`fullscreen_sc_size.dart`、`style_settings.dart`）：
    - 瀏覽頁（首頁／動態／我的等原本僅支援豎屏的頁面）於 Android 手機繼續支援橫置。
    - 進入 `VideoDetailPageV` 與 `LiveRoomPage` 時透過引用計數作用域自動鎖回 `portraitUpMode()`，橫置手機交由感測器自動進入全屏播放，絕不再套用平板分欄佈局；退出全部播放頁後自動恢復瀏覽頁自由旋轉。
    - 同步還原「橫屏適配」設定項文案為平板與摺疊屏語意。
- **測試與驗證**
  - 更新 `AppBarAni` 與新增 `showExpressiveDialog` 零 `BackdropFilter` 測試、新增 `phone player orientation scope` 引用計數與恢復測試。
  - `dart analyze` 零問題，完整測試 **619/619 全部通過**。

#### 相容性與升級說明
- **翻譯快取完整保留**：`promptRevision` 維持 `11`。
- **相容性**：`flutter: 3.47.2` 嚴格鎖定不變。
