## 3.14.1（2027-01-03）

**四項體驗與穩定性修復合集：① 搜尋載入提速並完整保留「原文＋簡體中文譯文＋簡繁變體」雙路搜尋效果；② 修復搜尋結果頁載入等待時分類／排序列崩潰與遮擋問題，排序氣泡與篩選標籤全數接入 AI 翻譯；③ 修復「我的」頁右上角明／暗／跟隨系統切換時跳回首頁並卡住的 BUG；④ 將離線歸檔封面左上角「雲朵斜線」圖示替換為更直觀的「原作者已刪除」圖示。**

- **搜尋加速且保留雙路檢索效果（`ui_translate_service.dart`、`search/controller.dart`、`search_panel/controller.dart`、`keyword_variant_fetch.dart`）**：
  - `_translateChunkToSource` 改走快車道（內建模式直連 `2B`、強制關閉思考、單條搜尋詞改用精簡純文本提示詞、`interactive` 池與 `6s/10s` 超時，並附手動選用高檔模型瞬時故障時的 `2B` 救援）。
  - `SSearchController.submit` 於路由轉場期間預熱 `translateQuery`，進入結果頁自動複用在途請求。
  - `SearchPanelController.customGetData` 並行啟動「原文直搜」與「譯文回譯」（原文有非空結果先漸進渲染，絕不浪費等待時間），隨後複用 `originalFuture` 並以 `Future.wait` 並行發送簡體譯文與簡繁變體請求，按原優先級交替合併（主路失敗時回退有結果的補搜路）；次級搜尋框 `fetchWithKeywordVariants` 同步改為 `Future.wait` 並行變體檢索。
- **搜尋結果頁分類／排序列防遮擋、氣泡化與 AI 翻譯（`search_result/view.dart`、`sliver_floating_header.dart`、`search_panel/video/view.dart`、`search_panel/*/controller.dart`、`prewarm_strings.dart`）**：
  - `SearchResultPage` 外包 `BackdropGroup`，`BubbleTabBar` 改 `height: 40` 並明確指定 `Tab(height: 34)`，翻譯提示條包入 `ClipRect`＋`AnimatedSize`，`tabBarView` 外包 `ClipRect`＋`RepaintBoundary`，防止骨架屏 `ShaderMask` 與浮動頂欄向上繪製遮擋氣泡。
  - `RenderSliverFloatingHeader` 修正 `hasVisualOverflow` 並移除向上偏移 `-2px` 的底色繪製。
  - `SearchVideoPanel` 將「默認排序／播放多／新發布／彈幕多／收藏多／評論多」改為 Material You 圓角膠囊氣泡並啟用 `translate: true`（同步修復 `VerticalDivider` 高度約束）；補齊影片／用戶／專欄篩選彈窗各枚舉標籤 `translate: true` 與 `PrewarmStrings.search` 預熱詞條。
- **修復「我的」頁明暗切換跳回首頁並卡住（`main_frame_background.dart`、`main/controller.dart`）**：
  - 根因：原 `MainFrameBackground` 將整個 `child`（含 `PageView`）包在帶 `(backgroundColor, generation)` key 的 `RepaintBoundary` 內，切換明／暗色會銷毀重建子樹並把 `PageView` 重置回 index `0`（首頁），但 `selectedIndex` 仍停留在「我的」。
  - 修復：改為 `Stack(fit: StackFit.expand)`，僅將背景 `ColoredBox` 置於帶 key 的 `RepaintBoundary` 中，`child` 保持穩定掛載；並於 `MainController.setIndex` 加入 `PageController` 不同步自癒回跳。
- **更換「原作者已刪除」封面圖示（`download/detail/widgets/item.dart`、`audio_cache_item.dart`、`prewarm_strings.dart`）**：
  - 將容易誤解為「離線」的 `Icons.cloud_off_rounded` 替換為簡潔明瞭的 `Icons.delete_forever_rounded`（柔暖粉紅 `#FFDAD6` 配半透深底），Tooltip 更新為 `uiTx('原作者已删除 · 离线保存')`。
- **相容性與驗證**：`promptRevision` 維持 `11`、`flutter: 3.47.2` 鎖定不變。新增 `test/v3141_regressions_test.dart` 並擴充 `main_frame_background_test.dart`，更新 `v3140_regressions_test.dart`。

## 3.14.0（2027-01-02）

**七項體驗與穩定性精修合集（官方離線快取影片／音訊與 Shizuku 相容性收官里程碑）：① 修復三點選單「訪問 UP 主」多餘冒號；② 加速彈窗與三點選單展開／收合動效；③ 將「已下架·離線」長標籤改為封面左上角精巧圖示；④ 重構遷移彈窗為順序三階段獨立彈窗，徹底消除嵌套與鎖屏後堆疊；⑤ 於 Shizuku 選項旁新增 3 步快速啟用指引圖示；⑥ 離線快取影片播放頁右上角新增「聽影片」按鈕直讀本地音軌；⑦ 解除「離線影片」等標籤寬度鎖定。同時精簡合併 45 語 README 舊版歷程，並將 Release Notes 聚焦於近期官方離線快取更新。**

- **修復三點選單「訪問」前多餘冒號（`download/detail/widgets/item.dart`、`video_popup_menu.dart`、`history/widgets/item.dart`、`prewarm_strings.dart`）**：
  - 將快取影片、通用影片彈窗與歷史記錄三點選單中的 `访问：{owner}`／`： {owner}` 統一修正為 `uiTxP('访问 {0}', [name])`（無名稱時退回 `uiTx('访问用户主页')`）。
- **加快毛玻璃彈窗與三點選單動效（`app_modal.dart`、`popup_menu.dart`、`update.dart`、`cache_export.dart`、`download/detail/widgets/item.dart`）**：
  - `showExpressiveDialog`：`300/220ms → 160/120ms`；`showStaticPositionMenu`：`240/180ms → 140/100ms`；更新與匯出 `SmartDialog.show` 統一設為 `140ms`。
- **精巧化「已下架·離線」封面角標（`download/detail/widgets/item.dart`、`audio_cache_item.dart`）**：
  - 移除與右上角 `1080P+` 重疊的長文字標籤，改為封面左上角精巧 `Icons.cloud_off_rounded` 圖示（影片 `20×20`／音訊 `18×18`，附 `Tooltip`），並移除音訊副標文字前綴；順帶修復 `AudioCacheItem` 內無響應式讀取的 `Obx` 例外。
- **重構遷移流程為順序三階段獨立彈窗（`official_cache_migration_dialog.dart`、`app_modal.dart`）**：
  - 將 `showOfficialCachePreviewDialog` 拆分為預覽 → 固定尺寸 `ValueNotifier` 進度彈窗（於 `initState` post-frame 內啟動遷移，確保路由掛載後再自我 `pop`）→ 完成總結三個獨立 `showExpressiveDialog`，並為 `_RenderGlassDialogBox` 加上 `isRepaintBoundary => true` 與圖層複用，徹底杜絕嵌套與鎖屏解鎖後彈窗堆疊。
- **新增 Shizuku 快速啟用指引（`official_cache_migration_dialog.dart`、`prewarm_strings.dart`）**：
  - 於手動通道選單 Shizuku 列右側加入恆可點擊的 `?` 指引按鈕（`ValueKey('shizuku_guide_button')`），開啟三步驟階梯動效說明彈窗（下載並安裝 Shizuku／啟動服務／勾選授權 PiliBabel，全數接入 AI 翻譯與預熱詞條）。
- **離線快取影片播放頁新增「聽影片」按鈕（`video/widgets/header_control.dart`、`video/controller.dart`、`audio/controller.dart`、`audio/view.dart`）**：
  - 當 `isFileSource && !plPlayerController.isDesktopPip` 時於右上角彈幕／翻譯按鈕左側顯示耳機按鈕，優先載入本地 `audio.m4s`（回退合併版 `video.mp4` 並帶 `vid=no`）、本地 `cover.jpg` 與離線中繼資料，靜音離線狀態下的播放清單網路錯誤提示。
- **解除翻譯後標籤寬度鎖定（`video/view.dart`、`mine/view.dart`）**：
  - 移除 `lib/pages/video/view.dart` 對分頁標籤列的 `maxWidth: 96.0 * tabs.length` 限制，並放寬 `mine/view.dart` 標籤寬度與行數上限（`minWidth: 72, maxWidth: 104, maxLines: 2`）。
- **文件與發版**：45 語 `README*.md` 將 `3.14.0` 以前的歷史更新簡化合併為 5 個里程碑段落，並簡述 `3.14.0` 接入官方離線快取與 Shizuku 相容性；`.github/release-notes.md` 清空舊內容，以純英文聚焦描述近期官方離線快取遷移相關更新；`promptRevision` 維持 `11`、`flutter: 3.47.2` 鎖定不變。

## 3.13.31（2027-01-02）

**五項關鍵修復合集：① 修復 Android 端 Shizuku 無法偵測（根因：缺少 `ShizukuProvider`）；② 移除進入快取頁自動偵測與三按鈕「不再提示」彈窗；③ 修復快取影片刪除後清單不刷新並為快取影片／音訊真刪新增流暢消失動畫；④ 補齊彈窗與選單的 AI 翻譯即時刷新與漏譯文案；⑤ 重構三點選單為不遮擋按鈕的高可讀真毛玻璃動效選單，並提升彈窗毛玻璃清晰度。**

- **Android Shizuku 偵測與讀取通道根因修復（`AndroidManifest.xml`、`ShizukuFileService.kt`、`OfficialCacheBridge.kt`、`MainActivity.kt`、`official_cache_bridge.dart`、`official_cache_migration_service.dart`、`official_cache_migration_dialog.dart`）**：
  - 於 `AndroidManifest.xml` 註冊官方要求的 `<provider android:name="rikka.shizuku.ShizukuProvider" android:authorities="${applicationId}.shizuku" android:enabled="true" android:exported="true" android:multiprocess="false" android:permission="android.permission.INTERACT_ACROSS_USERS_FULL" />`（`dev.rikka.shizuku:provider:13.1.5` AAR 本體並未宣告此 provider，導致 Shizuku 永遠無法傳遞 binder，`Shizuku.pingBinder()` 恆為 `false`）。
  - `ShizukuFileService` 加上 `@Keep`、root 模式 `/data/media/0/` 路徑回退，並在目錄 `listFiles()` 回傳 `null` 時顯式拋出 `SecurityException`；`OfficialCacheBridge` 新增 `onResume()` 重檢、動態讀取 `appVersionCode`、將 UserService 綁定逾時放寬至 `12000ms` 並附帶精確失敗原因與 `shizukuUid`。
  - 移除 Dart 端 `listTree` 吞掉 Shizuku／SAF `PlatformException` 的 `catch` 區塊；`scanViaShizuku` 同時掃描 `/download` 與 `/files/download`；手動失敗選單中 Shizuku 已安裝即保持可點並即時重檢執行狀態。
- **取消進入快取頁自動偵測與「不再提示」三按鈕彈窗（`download/view.dart`、`official_cache_migration_dialog.dart`）**：
  - 移除 `DownloadPage.initState` 的自動觸發邏輯，改為**僅在使用者點擊右上角「匯入官方快取」按鈕後才執行偵測**。
  - 徹底移除邏輯不通的 `showOfficialCacheAutoPromptDialog`（「不再提示／取消／確定」三按鈕彈窗），保留標準雙按鈕（「取消／確定」）清單確認流程。
- **快取影片／音訊真刪修復與流暢消失動畫（`download_collection_service.dart`、`download_service.dart`、`audio_cache_service.dart`、`dialog.dart`、`download/controller.dart`、`download/view.dart`）**：
  - 根因修復：`DownloadCollectionService._handleDownloadRefresh()` 原在 `_syncWithDownloads(notify: false)` 回傳 `true`（即影片屬於任何資料夾或自訂排序）時跳過 `flagNotifier.refresh()`，導致清單凍結不刷新；現一律呼叫 `_syncWithDownloads(notify: true)`。
  - `DownloadService.deleteDownload` 改以 `cid` 精確移除；`showConfirmDialog` 改用 `Navigator.of(dialogContext).pop(...)` 避免 GetX 路由錯配；`AudioCacheService.delete` 同步清理遷移封面檔。
  - 為快取影片與快取音訊真刪新增 `_AnimatedCacheDismissTile`（`260ms` `Curves.easeInOutCubic` 淡出＋輕微右移＋縮放＋單欄高度摺疊收合），刪除後直接從快取清單流暢消失，且完全不影響隔壁「下載影片／下載音訊」本地紀錄保留機制。
- **彈窗與選單 AI 翻譯即時刷新與漏譯補齊（`app_modal.dart`、`official_cache_migration_dialog.dart`、`download/view.dart`、`audio_cache_item.dart`、`prewarm_strings.dart`）**：
  - `showExpressiveDialog`（含傳統回退分支）、`_OfficialCachePreviewDialogState` 與 `_ExpressiveGlassMenuRoute` 統一訂閱 `UiTranslateService.to.revision.value`（附 `Get.isRegistered` 安全保護）。
  - 修復 `download/view.dart` 硬編碼 `'更新成功' : '更新失敗'`、將 `audio_cache_item.dart` 副標包入 `Obx`，並於 `PrewarmStrings.download` 補齊快取分頁、三點選單與 Shizuku 相關提示詞。
- **三點選單真毛玻璃重構與彈窗毛玻璃清晰度升級（`popup_menu.dart`、`app_modal.dart`）**：
  - 重寫 `showStaticPositionMenu` 在 PiliBabel 風格下改走 `_ExpressiveGlassMenuRoute`：依據按鈕座標動態選擇展開在下方或上方並保留 `6px` 間距，**不再遮擋三點按鈕**；移除原先無模糊的 18% 透明底色，改為真實 `BackdropFilter` 毛玻璃（`sigma 18–32`，高可讀霧面 alpha `0.52–0.74`，關閉模糊時回退純不透明底色），並將動畫由過衝彈簧改為流暢的 `240ms` 展開／`180ms` 收合。
  - 同步提升 `GlassDialogBackdrop` 霧面 alpha 至 `0.52–0.74`（`sigma 18–32`），外層遮罩維持純透明暗色不模糊。
- **相容性與驗證**：`promptRevision` 維持 `11`、`flutter: 3.47.2` 鎖定不變。新增 `test/v31331_regressions_test.dart`（5 項關鍵回歸斷言）；`dart.exe analyze` 全部改動與測試檔案 0 errors / 0 warnings；定向測試 `18/18` 通過；全量 `flutter test` **774/774 全部通過**（769 → 774）；45 語 `README*.md` 同步更新並通過一致性驗證。

## 3.13.30（2027-01-02）

**兩項更新合集：① 快取頁右上角官方快取匯入按鈕改為「正在讀取」自動偵測比對流程（分區比對、精確提示文案、預設全選清單、僅讀取失敗時才顯示三種手動讀取方式）；② 全站所有彈窗統一加入流暢展開動效、點擊取消／確定時的收合動效與彈窗本體毛玻璃效果。**

- **官方快取自動偵測與逐項比對流程（`official_cache_models.dart`、`official_cache_bridge.dart`、`official_cache_migration_service.dart`、`official_cache_migration_dialog.dart`、`download/view.dart`）**：
  - 點擊快取頁右上角匯入按鈕後，立即彈出「正在讀取」毛玻璃進度彈窗並自動偵測官方客戶端快取，僅以官方快取為基準逐項比對 PiliBabel 是否已保存（忽略 PiliBabel 獨有條目）。
  - **分頁隔離比對**：於「快取影片」介面僅偵測並列出影片快取；於「快取音訊」介面僅偵測並列出音訊快取，並在清單頂部提醒使用者前往對應介面遷移另一類型。
  - **三種結果精確處理**：
    1. 未安裝官方客戶端 → 顯示「未检测到本机安装哔哩哔哩官方APP。」；
    2. 官方快取已全部在 PiliBabel 保存 → 顯示「官方APP的所有缓存视频、音频均在Pilibabel应用内保存了。」；
    3. 存在未保存條目 → 彈出清單，**預設全選**、**左上角設全選勾選框**（支援三態切換）、**左下角「取消」**、**右下角「确定」**。
  - **失敗回退**：僅當自動讀取失敗（例如 Android 13–16 未授權 Shizuku／SAF 或 I/O 失敗）時，才彈出三種手動讀取方式選擇（Shizuku／SAF／公共目錄匯入），選取後重新進入相同比對結果流程。
- **全站彈窗展開、收合動效與本體毛玻璃質感（`lib/common/design/app_modal.dart`、75 檔 162 處 `showDialog` 遷移、`update.dart`、`cache_export.dart`、`item.dart`）**：
  - 重構 `showExpressiveDialog` 改用自訂 `_ExpressiveDialogRoute`：展開 `300ms`（`0.84 → 1.0` 彈性縮放＋微上浮＋模糊漸入），收合 `220ms`（`1.0 → 0.84` 向內收攏＋柔化淡出＋模糊消散）。
  - 新增 `GlassDialogBackdrop`（`RenderProxyBox`＋`ClipRRectLayer`＋`BackdropFilterLayer`），將彈窗卡片本體底色改為透光毛玻璃並隨 `AppDesignConfig.glassIntensity` 即時聯動，外層遮罩嚴格維持純透明暗色不模糊。
  - 遷移全庫 `75` 個檔案共 `162` 處 `showDialog` 至 `showExpressiveDialog`，並同步為更新彈窗與匯出進度彈窗套用中心縮放展開／收合與毛玻璃卡片。
- **相容性與驗證**：`promptRevision` 維持 `11`、`flutter: 3.47.2` 鎖定不變。新增 `test/common/design/expressive_dialog_test.dart`（展開／毛玻璃／收合動畫斷言）、擴充 `official_cache_migration_dialog_test.dart`（全選框、左下取消／右下確定、分頁提醒、精確狀態文案）與 `official_cache_parsers_test.dart`（比對分區與 `allAlreadySaved`）；`dart.exe analyze` 關鍵檔案 0 errors / 0 warnings；全量 `flutter test` **769/769 全部通過**（766 → 769）；45 語 `README*.md` **45/45 一致**（13 節 / 46 段）；`com.example.pilibabel.metainfo.xml` `XML_OK`；`.github/release-notes.md` 純英文（`CJK_IN_RELEASE_NOTES: 0`）。

## 3.13.29（2027-01-02）

**兩項更新合集：① 新增 Android／Windows／Linux 三端嗶哩嗶哩官方快取遷移功能（Android 啟動自動申請 Shizuku 權限＋SAF 雙通道＋可勾選掃描預覽清單＋線上重建關聯與已下架離線歸檔）；② 精修圓形未讀氣泡落點至通知與訊息分類白圈內部、內嵌圖示右上角。**

- **三端官方快取偵測與讀取通道**：
  - **Android 原生橋接（`IShizukuFileService.aidl`、`ShizukuFileService.kt`、`OfficialCacheBridge.kt`、`MainActivity.kt`、`AndroidManifest.xml`、`build.gradle.kts`、`proguard-rules.pro`）**：整合 `dev.rikka.shizuku:api/provider:13.1.5` 與 `androidx.documentfile:documentfile:1.0.1`；`<queries>` 零權限偵測官方客戶端（`tv.danmaku.bili`、`com.bilibili.app.in`、`com.bilibili.app.blue`、`moe.shizuku.privileged.api`）。進入 PiliBabel 時若 Shizuku 運行中且未授權，**自動發起一次 Shizuku 權限申請**（未安裝／未啟動時靜默跳過）。提供 Shizuku `UserService`（`ParcelFileDescriptor` 流式傳輸）、SAF 官方目錄授權與公共目錄匯入三級讀取通道（不申請高危 `MANAGE_EXTERNAL_STORAGE`）。
  - **Windows／Linux 桌面端（`official_cache_bridge.dart`）**：免權限自動掃描官方 Electron 預設／自訂目錄（`Videos/bilibili`、`config.json`/`Preferences`）、Windows 舊版 UWP 快取與 Linux Wine／Deepin-Wine 前綴，並支援手動選取資料夾匯入。
- **遷移解析、轉換與重建歸檔引擎（`lib/services/download/official_cache_migration/`）**：
  - 容錯解析 Android `entry.json`（自動由 `avid` 推導缺失 `bvid`）、桌面端 `.videoInfo`（流式驗證並跳過 Electron `.m4s` 前 9 位元組 `'0'` 檔頭，並支援純音訊辨識）與 UWP `.dvi`；自動偵測並跳過 DRM（`encv`/`enca`/`sinf`/`pssh`）及重複 `cid`。
  - 支援 `danmaku.xml → danmaku.pb` 轉換（含 XML 實體解碼）、多分段 `.blv`/`.flv` 透過內建 `FFmpegKit` 無損拼接，以及「本地封面 → 遠端 CDN 封面 → FFmpeg 首幀截圖」三重封面兜底。
  - **線上重建關聯 vs 已下架離線歸檔**：低並發（4 路）探測 `VideoHttp.videoIntro`／`SearchHttp.pgcInfo`，在線條目複用本地媒體免重下並更新標題／UP／封面；失效下架條目完整保留本地標題、封面、彈幕並標記 `migratedFromOfficial: true` / `isOfflineArchived: true`（`BiliDownloadEntryInfo` 與 `AudioCacheEntry` 皆向後相容；離線音訊優先顯示本地 `cover.jpg`）。
- **可勾選掃描預覽彈窗與快取頁入口（`official_cache_migration_dialog.dart`、`download/view.dart`、`prewarm_strings.dart`）**：
  - 首次進入快取頁自動彈出遷移提示（「不再提示」／「稍後再說」／「選擇並遷移」），右上角常駐「匯入官方快取」入口。
  - 預覽彈窗支援全選／全不選／單項勾選、即時在線／已下架標籤、容量與可用磁碟空間預警、重複與 DRM 跳過摘要、更換目錄、遷移進度條與取消，以及完成統計。
- **圓形未讀氣泡圈內微調（`draggable_pop_badge.dart`、`home/view.dart`、`whisper/view.dart`）**：
  - 收斂緊湊態純圓氣泡直徑（紅點 `8px`、1 位 `14.5px`、2 位 `16px`、`99+` `17.5px`），將首頁通知按鈕（`_msgBubbleSlot`／`msgBadge`）與訊息頁頂部 4 個圓形按鈕（回覆我的／@我的／收到的讚／系統通知）的未讀氣泡收至**圓形按鈕白圈內部、內嵌圖示右上角**，維持不遮擋圖示與外層防裁剪拖曳爆破。
- **相容性與驗證**：`promptRevision` 維持 `11`、`flutter: 3.47.2` 鎖定不變。`dart.exe analyze` 全部新改動檔 0 error / 0 warning；新增 `official_cache_parsers_test.dart`（6/6）、`official_cache_migration_dialog_test.dart`（1/1）與 `draggable_pop_badge_test.dart`（7/7）；全量 `flutter test` **766/766 全部通過**（758 → 766）；45 語 `README*.md` **45/45 一致**（13 節 / 45 段）；`com.example.pilibabel.metainfo.xml` `XML_OK`；`.github/release-notes.md` 純英文（`CJK_IN_RELEASE_NOTES: 0`）。

## 3.13.28（2027-01-02）

**可拖曳 Material You 毛玻璃未讀提醒氣泡精修：改為純圓極簡毛玻璃外觀、修復右上角定位不再遮擋通知圖示且避免被圓形氣泡殼裁剪，並升級仿 QQ 1:1 跟手拖曳、彈簧回彈與靈動破泡爆破動效。**

- **純圓極簡毛玻璃外觀（`lib/common/widgets/draggable_pop_badge.dart`）**：
  - `GlassUnreadBadge` 由橫向膠囊改為**幾何純圓（`BoxShape.circle`，寬高相等）**：純紅點 `9px`、1 位數 `16/18px`、2 位數 `18/20px`、`99+` 等 3+ 字元 `20/22px`，內部以 `FittedBox(fit: BoxFit.scaleDown)` 置中顯示等寬數字。
  - 精簡邊框與色階（`0.5px` 柔白微高光邊、徑向高光漸層、柔和外陰影），持續即時訂閱 `AppDesignConfig.glassIntensity`（微弱 `0.90`／標準 `0.80`／濃郁 `0.66`）與深淺色主題。
- **修復右上角定位與圓殼裁剪（`draggable_pop_badge.dart`、`home/view.dart`、`main/view.dart`、`whisper/view.dart`）**：
  - 根因：原 `Align(widthFactor: 1, heightFactor: 1)` 將對齊容器收縮至氣泡自身大小，導致 `alignment` 失效並被 `Stack(alignment: Alignment.center)` 擺在圖示正中央。
  - 改以 `_BadgeAnchorLayoutDelegate`（`CustomSingleChildLayout`）精確將氣泡中心錨定於目標圖示右上角並將觸控熱區收斂至 `4px`。
  - 在 `home/view.dart` 新增 `_msgBubbleSlot` 並調整 `msgBadge`，將 `DraggablePopBadge` **外包於 `_circleBubbleShell`／`IconButton` 之外**，徹底消除 `ClipOval` 裁剪與圖示中心遮擋；同步微調底欄動態分頁與訊息分類圖示偏移量。
- **仿 QQ 1:1 跟手拖曳與靈動破泡爆破（`draggable_pop_badge.dart`）**：
  - 消除觸控閾值（touch slop）滯後：`_onPanStart` 與 `_onPanUpdate` 直接依 `details.globalPosition - _anchorGlobalCenter` 計算偏移，實現零延遲 1:1 跟手拖曳；支援速度感知的甩出斷線爆破（預設 `breakDistance = 68px`）。
  - 未達斷線門檻放開時改用真實 `SpringSimulation(mass: 1.0, stiffness: 520.0, damping: 18.0)` 彈性回彈；重繪 `_BubbleBurstPainter`（`260ms`、`easeOutQuart`）為「短閃＋細紋漣漪＋5 團非對稱珍珠粉霜雲霧＋3 顆飛沫微粒」，並沿拖曳／甩出方向偏移消散。
- **相容性與快取**：`promptRevision` 維持 `11`、`flutter: 3.47.2` 鎖定不變。
- **測試與驗證**：於 `test/common/widgets/draggable_pop_badge_test.dart` 新增純圓幾何斷言（紅點／`5`／`95`／`99+`，`compact` 雙態）與右上角象限回歸斷言；`dart.exe analyze` 復核 **`No issues found!`**；全量 `flutter test` **758/758 全部通過**（756 → 758）；45 語 `README*.md` **45/45 一致**（13 節 / 44 段）；`com.example.pilibabel.metainfo.xml` `XML_OK`；`.github/release-notes.md` 純英文（`CJK_IN_RELEASE_NOTES: 0`）。

## 3.13.27（2027-01-02）

**兩大新功能合集：① 全站圖片／影片封面 HDR 與動態照片相容適配（統一左上角微膠囊角標、灰→橙點擊播放、Android 14+ 真硬體 HDR 渲染、上傳保留原圖元數據、外觀設定完整探測選項預設僅大圖省流量）；② Material You 毛玻璃未讀氣泡＋仿 QQ 360° 彈性拖曳爆破與訊息頁自上而下級聯破泡已讀。**

- **HDR 與動態照片相容適配（第一階段全量落地）**：
  - **二進位探測／提取／封裝服務（`lib/services/media/hdr_live_photo_service.dart`）**：純 Dart 解析 JPEG `APP1 XMP` / `APP11`（Ultra HDR / ISO 21496-1、Apple GainMap、Android Motion Photo / MicroVideo）、PNG `cICP`（PQ/HLG）與 HEIF/AVIF `tmap`，支援以 `Range: bytes=0-65535` 低流量探測（並發上限 2、記憶體快取 500 條）、內嵌 MP4 提取與標準 Motion Photo JPEG 封裝；新增單實例 `InlineLivePhotoController` 保證同屏最多只播 1 張。
  - **Android 14+ 真 HDR 硬體渲染橋接（`HdrImagePlatformView.kt`、`MainActivity.kt`、`hdr_display_bridge.dart`）**：API 34+ 開啟 `ActivityInfo.COLOR_MODE_HDR` 並透過原生 `ImageView`（`ALLOCATOR_HARDWARE` 保留 GainMap；切換關閉時顯式 `copy.gainmap = null` 還原 SDR 基圖）實現真高光增強渲染；其餘裝置安全降級 SDR 並保留角標與無損原圖儲存。
  - **統一左上角微膠囊角標（`lib/common/widgets/media_feature_badges.dart`）**：與左下角 `CardTranslateButtons`／`CoverTranslateButton` 完全對齊（`top: 6, left: 7`、RTL 鏡像、平常 `19px`／啟動 `23px`、`Colors.black54`、圓角 `4px`、`200ms easeInOut`）。動態照片預設靜態灰色圖示，點擊點亮橙色（`#FF9500`）原地切換動態播放；HDR 角標啟動時點亮琥珀金（`#FFB300`）。
  - **全站接入、上傳原圖保留與相簿儲存**：接入 `NetworkImgLayer`（含影片封面等全站圖片）、`ImageGridView`（移除舊版右下角靜態 `Live` 角標，動態照片亦保留左下角圖片翻譯按鈕）、`opus_content.dart` 透傳 `liveUrl`、`GalleryViewer`（重構根層 `Stack` 防止點擊角標誤觸關閉看圖頁，預設靜態＋灰角標、支援硬體 HDR 切換）；`common_rich_text_pub_page.dart`、`whisper_detail/view.dart`、`dynamics_create_vote/view.dart` 在保留原圖開關下改傳 `imageQuality: null, requestFullMetadata: true`（編輯頁附本地 `HDR`/`Live` 預覽角標與裁剪警告）；Android 儲存實況圖優先封裝標準 `MVIMG_*.jpg`（非 JPEG 回退 MP4）。
  - **外觀設定入口與選項（`lib/pages/setting/view.dart`、`style_settings.dart`、`media_probe_mode.dart`、`storage_key.dart`、`storage_pref.dart`）**：於設定主頁「外觀設定」副標題補入「HDR與動態照片識別」關鍵字；子頁新增「HDR與動態照片自動探測」（預設「僅大圖查看時探測（省流量）」，另有全部自動／僅 Wi-Fi／關閉）、「啟用動態照片」、「大圖自動播放動態照片」（預設關閉）、「啟用HDR硬體增強顯示」（預設開啟）、「上傳保留HDR與動態照片原圖」（預設開啟），所有新增文案同步納入 `prewarm_strings.dart`。
- **Material You 毛玻璃未讀氣泡與仿 QQ 拖曳爆破（`lib/common/widgets/draggable_pop_badge.dart`）**：
  - `GlassUnreadBadge` 動態訂閱 `AppDesignConfig.glassIntensity` 與當前 `ColorScheme`（高光漸層、亮邊、柔光陰影與等寬數字），完整連動內建毛玻璃強度設定與降級模式。
  - `DraggablePopBadge` 支援 360° 彈性貝茲曲線黏連拖曳（擴大 `6px` 抓握熱區）、`72px` 斷線震動回彈／鬆手觸發衝擊波與 8 顆徑向微粒爆破消散動畫；遵循動效等級（完整／精簡／關閉）。
  - 全面接入首頁通知鈴鐺（`home/view.dart`）、底欄動態分頁（`main/view.dart`）、訊息頁 AppBar 匯總氣泡與頂部 4 分類氣泡（`whisper/view.dart`）、聯絡人列未讀氣泡／紅點（`whisper/widgets/item.dart`）與二級訊息頁（`whisper_secondary/view.dart`）；拖爆訊息頁標題氣泡時透過 `WhisperCascadePopCoordinator` 按螢幕座標**由上而下依次級聯爆破**並呼叫 `ImGrpc.clearUnread`／`_updateAck`。
- **相容性與快取**：`promptRevision` 維持 `11`、`flutter: 3.47.2` 鎖定不變。
- **測試與驗證**：新增 `test/services/media/hdr_live_photo_service_test.dart`、`test/common/widgets/media_feature_badges_test.dart`、`test/common/widgets/draggable_pop_badge_test.dart`（14 項測試覆蓋 Ultra HDR／Apple GainMap／PNG `cICP`／AVIF-HEIF `tmap`／Motion Photo build-inspect-extract 閉環、左上角 `19/23px` 角標與 RTL 鏡像、灰→橙點亮、毛玻璃強度聯動、彈性回彈、爆破消散與自上而下級聯順序）；`dart.exe analyze` 復核 **`No issues found!`**；全量 `flutter test` **756/756 全部通過**（742 → 756）；45 語 `README*.md` **45/45 一致**（13 節 / 43 段）；`com.example.pilibabel.metainfo.xml` `XML_OK`；`.github/release-notes.md` 純英文（`CJK_IN_RELEASE_NOTES: 0`）。

## 3.13.26（2027-01-02）

**修復字幕翻譯偶發塌縮為程式碼幻覺或無限重複循環（如單條短字幕被譯成 `UserManager.getUserById(...)` 並以 `NavControllerNavController...` 無限復讀鋪滿整個畫面）：建立「串流攔截＋退化檢測＋升級重試＋快取自動複驗」五層防護，同時保留既有有效翻譯快取（`promptRevision = 11` 不變）。**

- **根因確認**：
  1. 快車道字幕翻譯預設使用 `Index-Translate-2B`，串流過程未設長度與復讀提前中止機制，一旦小模型自回歸塌縮陷入程式碼語料幻覺或無限循環，會一路輸出至伺服器 token 上限。
  2. `UiTranslateService.looksSelfLooped()` 原先僅依 `[，,、;；]` 分句判重，對無逗號粘連循環（`NavControllerNavController...`）與主導長詞復讀完全無效。
  3. `_builtinTranslateOne()` 與 `SubtitleTranslationOutput._validateLine()` 缺乏退化、程式碼幻覺與異常長度爆炸校驗；舊快取產物缺少 `verifierVersion` 升級與逐句退化複驗，導致損毀 VTT 會被長期保留並鋪滿螢幕顯示。
- **核心修復**：
  - **統一退化檢測與版本升級（`lib/services/ui_translate/subtitle_text_quality.dart`）**：將 `verifierVersion` 由 `2` 升至 `3`；新增 `hasRepetitionLoop()`（涵蓋粘連/週期重複與長字串主導 token 復讀，避開笑聲、省略號與正常歌詞）、`codeHallucinationScore()` / `looksLikeCodeHallucination()`（僅在原文無程式語法時攔截，保留程式教學字幕）、`hasRunawayLengthExplosion()`（區分 CJK 與非 CJK 語言，給德/越/泰米爾/蕭伯納/拉丁維文/傳統蒙文充足餘量）、`looksDegenerateTranslation()` 與無原文保守判定 `looksDegenerateText()`。
  - **串流提前中止與去上下文升級重試（`lib/services/ui_translate/ui_translate_service.dart`）**：新增 `collectGuardedStream()` 與 `_streamChatGuarded()`，串流長度超標或尾端進入復讀循環即刻 `cancel()` 並中止；`_builtinTranslateOne()` 在檢測到退化後執行一次「去 `CONTEXT_ONLY_JSON` 干擾」重試（`auto` 檔下由 `2B` 升級至 `9B`），仍退化則拋出 `FormatException` 絕不寫入垃圾譯文；`_translateBuiltinSubtitleBatch()` 亦支援 `2B → 9B` 退化升級，並在 `parseBuiltinBatchJson()` 中僅將退化槽位標為 `null` 局部重翻。同步強化 `looksSelfLooped()` 與 `isStaleTranslation()`，啟動載入時自動清除舊退化 UI／彈幕快取。
  - **分塊校驗、產物複驗與播放頁防線（`subtitle_translation_job.dart`、`subtitle_translation_background_service.dart`、`pages/video/controller.dart`、`prewarm_strings.dart`）**：`_validateLine()` 與 `_storedArtifactIsIntact()` 接入退化攔截，播放頁 `onUpdate` 同步攔截異常譯文並提示「譯文出現異常重複，正在重試出錯分塊」（已納入預熱詞表）。
- **測試與驗證**：擴充 `subtitle_text_quality_test.dart` 與 `builtin_batch_parse_test.dart`，覆蓋截圖原始 payload、無尾巴短程式碼幻覺、粘連日文循環、程式教學零誤殺、歌詞/長句譯文零誤殺、`verifierVersion: 2 → 3` 僅重開退化分塊，以及 `collectGuardedStream` 提前中止與 `onAbort`；`subtitle_pr_audit_regression_test.dart` 對齊 `SubtitleTextQuality.verifierVersion`。`dart.exe analyze` 0 errors / 0 warnings（2 個既有未改動行 `avoid_slow_async_io` info）；全量 `flutter test` **742/742 全部通過**（732 → 742）；45 語 `README*.md` **45/45 一致**（13 節 / 42 段）；`com.example.pilibabel.metainfo.xml` 通過 XML 校驗；`promptRevision = 11` 與 `flutter: 3.47.2` 鎖定保持不變。

## 3.13.25（2027-01-02）

**修復色彩輪換期間偶發的「主框架底色變成某種具體主題色（例如深綠色）並一直保持到下次換色才恢復」問題：底層背景不再依賴預設 `Material` 的 `PhysicalModel` 繪製／緩存路徑，改為純色圖層＋按背景色與輪換代次更換鍵值的獨立重繪邊界（`RepaintBoundary`），強制每次切色／輪換都建立並光柵化全新圖層。**

- **排查與根因定位方向**：複現特徵為淺色模式下首頁／動態／我的等主框架底層背景（不含白色視頻卡與毛玻璃氣泡）在切到某一個顏色後整塊變深綠並持續到下一次換色。用項目實際依賴（`flex_seed_scheme 5.0.1` + `material_ui 1.2.0`）對全部調色板風格 `FlexSchemeVariant` × 15 色塊 × 常規／永不重複公式共 109,620 組種子做真實生成測試，`colorScheme.surface` 與 `ThemeData.canvasColor` 最低明度 tone 均為 **97.83**（近白），純白卡片 `surfaceContainerLowest` 恆為 **100**——證明 Dart 配色生成出的底層色不可能是深綠，問題出在背景層的渲染／圖層緩存未刷新。
- **補丁實現（`lib/common/widgets/main_frame_background.dart`、`lib/pages/main/view.dart`）**：
  - 新增 `MainFrameBackground`：最底層改用普通不透明 `ColoredBox`（取原本一致的 `Theme.of(context).canvasColor`），不經過 `Material` 的 `PhysicalModel` 背景圖層；內層保留 `MaterialType.transparency` 透明 `Material` 作為 Ink 祖先，子組件的水波紋／Ink 效果照常工作。
  - 外層 `RepaintBoundary` 的 `ValueKey` 同時包含背景色 ARGB 與 `ThemeColorRotationService.revision`，每次切色或輪換推進都換掉舊圖層、建立並光柵化全新圖層，杜絕錯誤背景緩存一直保留到下次換色。
  - 視覺與交互不變：底色仍與原本 `canvasColor` 一致；「首頁背景漸變」（`enableGradientBg`）開關開啟時仍按原樣疊加在同一層透明 `Material` 之內。
- **測試與校驗**：新增 `test/common/widgets/main_frame_background_test.dart`（2 項：底層結構與透明 Ink 宿主驗證、背景色／代次變化必換新 `RepaintBoundary` key）；改動文件 `dart analyze` **`No issues found!`**；全量 `flutter test` **732/732**（730 → 732）；45 語 README **45/45** 同步；`promptRevision = 11` 與 `flutter: 3.47.2` 鎖定保持不變。

## 3.13.24（2027-01-02）

**蕭伯納字母（`en-Shaw`）轉寫引擎由 v0.2.0 全面升級對齊轉換站 v1.0.0：修正 r 化元音合字與 LOT 元音（通用美式）及 `and` 縮寫，並同時內建「ReadLex（預設）」與「通用美式」兩套拼寫標準；AI 翻譯設定頁選中蕭伯納字母時以流暢展開／收合動效顯示標準滑塊（保留既有翻譯快取，`promptRevision = 11`）。**

- **檢查結論（升級前）**：PiliBabel 內嵌的是 `shavian-transliteratar` v0.2.0（來源提交 `fa18953`）的純 Dart 正向引擎：預設 `us` 模式直接按音素一對一映射（`car` → 𐑒𐑭𐑮、`hot` → 𐑣𐑭𐑑，沒有 r 化合字、LOT 仍是 𐑭），另有一套舊的規則式 `uk` 近似模式；轉寫包 `en_shaw_pack.zip` 內的 `and` 縮寫是錯的 𐑟，且完全沒有 ReadLex 資料。既不是 ReadLex 標準，也不是轉換站 1.0.0 的通用美式標準。
- **引擎移植對齊 1.0.0（`lib/services/ui_translate/shavian_converter/`）**：
  - `shavian_phonetics.dart`：以 `spellTokens`（r 化元音合字 Are／Or／Air／Err／Array／Ear／Ian／Yew、LOT 元音 On 𐑪、非重讀 AH→Ado／IY→If、詞尾 happy 元音降重音、UH+R → Wool+Array）與 `sameSounds`（合字展開比對；ALWAYS／UNSTRESSED 元音對）取代 v0.2.0 的 UK 規則層。
  - `shavian_converter.dart`：新增 ReadLex 詞庫路徑（`readlexEntry`：字母碼解碼、ReadLex IPA 中大寫詞符與重插 r 還原）、`normaliseStandard`（`readlex` 預設；`ga`／`us` 走通用美式；舊 `uk` 一律歸 ReadLex）、`spellings`／`americanOption`／`chooseSpelling`（ReadLex 未收詞以 CMUdict + 通用美式拼寫兜底；通用美式下若 ReadLex 拼法僅屬慣例差異則沿用；`an`／`mr`／`mrs` 固定用 ReadLex）、字母名 Z 在 ReadLex 讀 zed、通用美式讀 zee；`and` 縮寫改為標準 𐑯，五個經典詞符（the／of／and／to／for）改為預設開啟（`abbrev` 預設 `true`）；`convertUiText` 依 `ShavianConverter.standard` 或顯式 `standard:` 參數轉寫。
  - 改動檔 `dart analyze`：**`No issues found!`**；以轉換站 Node 引擎為對照跑 5,959 行語料（6,000 常用詞＋短語，兩套標準）：**0 不一致**。
- **按需轉寫包重建（`packs/transliterators/v1/en_shaw_pack.zip`、`tool/build_transliterator_packs.py`）**：payload `version: 2`、`sourceCommit: 1fc5008`，`tables.js` 更新（`and` → 𐑯、Up 字母 IPA 校正）、新增 `data.readlex`（ReadLex 71,500 詞條，MIT）、新增 `ReadLex-LICENSE.txt`；包體 `879,402 → 1,705,239 bytes`，SHA-256 `2bfe0bbc…5ed86a` 已寫入 `transliterator_pack_manager.dart`；舊版包（version < 2 或缺 ReadLex 資料）會被辨識為過期並拒絕載入，啟動或選語言時走原無二次確認的平滑下載彈窗自動更新（`pages/main/view.dart`）。
- **兩套標準與設定（`storage_key.dart`、`storage_pref.dart`、`ai_setting/controller.dart`、`ui_translate_service.dart`）**：
  - 新增 `Pref.uiTranslateShavianStandard`（`'readlex'` 預設／`'ga'`）與 `Pref.uiTranslateShavianCacheVersion`；`AiSettingController.shavianStandard` 響應式狀態＋`saveShavianStandard()`。
  - `UiTranslateService.onShavianStandardChanged()`：切換標準只清 `en-Shaw` 語言桶（譯文快取、反向索引、反向快取、佇列與在途請求）並重新預熱，其它語言快取完整保留；`onInit` 一次性作廢舊引擎留下的 `en-Shaw` 快取（`shavianCacheVersion = 1`），其餘語言不動。
- **設定頁滑塊（`pages/setting/ui_translate/view.dart`）**：於「選擇應用語言」下方新增 `_ShavianStandardExpander`＋`BubbleSegmentedControl<String>`（左 `ReadLex`／右 `通用美式`），僅在選中蕭伯納字母時顯示；展開時以 `heightFactor`＋透明度曲線（320ms，`easeOutCubic`）自高度 0 撐開，下方既有內容（說明文字、跟隨系統語言開關等）順勢下移；切到其它語言時反向收合（260ms，`easeInCubic`）後才移出子樹，下方內容上移補位；遵循動效級別（精簡縮短為 180／150ms，關閉則即時切換）。文案已加入預熱清單。
- **其他**：關於頁蕭伯納字型署名補上 `ReadLex MIT`；語言選擇器 `en-Shaw` 藍字說明改為 `ReadLex / General American`；`prewarm_strings.dart` 新增「肖伯納字母拼寫標準」「通用美式」。
- **測試與驗證**：改寫 `test/services/ui_translate/shavian_converter_test.dart`（46 例：ReadLex／通用美式標準向量、兩套標準差異詞、r 化合字與 LOT 修正、`and` 𐑯、縮寫關閉、zed／zee、ReadLex 未收詞兜底、LTS OOV、`convertUiText` 標準切換、舊包拒絕）；新增 `test/pages/setting/ui_translate/shavian_standard_slider_test.dart`（4 例：偏好預設／正規化、切換只清 `en-Shaw` 桶、升級清舊快取、元件展開／收合／切換／記住選擇）；全量 `flutter test`：**730/730 全部通過**。
- **相容性**：`promptRevision` 維持 `11`；`flutter: 3.47.2` 鎖定不變。

## 3.13.23（2027-01-01）

**修復 UP 主個人主頁翻譯後頭部被遮擋：界面譯文異步到達使頭部變高後，pinned 頂欄未重新測量展開高度，導致最下方「充電／大航海」兩行被分頁氣泡條遮住一部分（保留既有翻譯快取，`promptRevision = 11`）。**

- **根因確認（`lib/common/widgets/dynamic_sliver_app_bar/rendering/sliver_persistent_header.dart`）**：
  1. UP 主主頁頭部由 `DynamicSliverAppBar.medium`（`SliverPinnedHeader`）承載，展開高度 `maxExtent` 在首次佈局時測量一次後快取於 `_maxExtent`，其後僅在寬度（crossAxisExtent）變化時才重測。
  2. 界面翻譯是異步到達的（`UserInfoCard` 內 `Obx` 訂閱 `UiTranslateService.revision`）：譯文（如「添加備注」→日文多一行）使頭部自然高度增加，但 sliver 高度快取不會失效，超出部分被 `CustomHeightWidget` 裁掉，最下方「充電／大航海」行被下方分頁條遮擋。
- **修復內容**：
  - `RenderSliverPinnedHeader.triggerRebuild()` 重寫為先清空 `_maxExtent` 快取再 `markNeedsLayout()`：delegate 重建（含翻譯版本變化觸發的重建）時強制重新測量展開高度。
  - `performLayout()` 於滾動狀態下重測後，補一次折疊高度 child 佈局，避免滾動中途重測時子元素仍以展開高度繪製。
  - `lib/pages/member/view.dart` 以 `Obx` 訂閱 `UiTranslateService.to.revision` 包裹 `DynamicSliverAppBar.medium`，譯文到達即重建 delegate 觸發重測；`dynamics_topic` 頂欄同組件一併受益。
- **測試與驗證**：
  - `dart analyze`（改動 2 檔）：**`No issues found!`**；全庫 165 個既有 info/warning 基線不變、無新增。
  - 定向 `flutter test test/services/ui_translate/`：**277/277 通過**；全量 `flutter test`：**693/693 全部通過**。
  - 45 語 `README*.md` **45/45 一致**；`flutter: 3.47.2` 鎖定不變。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留。
## 3.13.22（2027-01-01）

**修復偶發更新彈窗異常：移除說明下方多餘的 commit 連結文字行，並修復 302 兜底（`assets` 為空）時右下角 `Github` 按鈕點擊失效的問題（保留既有翻譯快取，`promptRevision = 11`）。**

- **根因確認**：
  1. `Update.onDownload()` 原先僅在 `data['assets'].isNotEmpty` 時才尋找下載連結並拋出例外；當 GitHub REST API 限流（403／429）或超時觸發 `_fetchLatestReleaseViaWebRedirect()` 302 兜底時，`data['assets']` 為空陣列 `[]`，導致 `onDownload()` 靜默返回、不執行任何跳轉，右下角 `Github` 按鈕形同失效。
  2. 更新彈窗正文下方額外硬編碼了一行 `TextButton("点此查看完整更新(即commit)内容")` 連向 `/commits/main`，在 302 兜底（正文為空）搭配按鈕失效時，用戶會誤看到只剩該連結可用。
- **修復內容（`lib/utils/update.dart`）**：
  - 徹底移除正文下方多餘的 `TextButton("点此查看完整更新(即commit)内容")`，所有版本跳轉統一由右下角按鈕執行。
  - 新增 `resolveReleasePageUrl(data)` 與 `resolveDownloadUrl(...)`：一旦 `assets` 缺失、為空或無匹配產物，一律保證回退至 Release 詳情頁 URL，絕不靜默失效；`onDownload()` 捕獲所有異常並保證呼叫 `PageUtils.launchURL(...)`。
  - 抽離 `buildUpdateDialog(...)` 以便元件回歸測試，並強化 `_fetchLatestReleaseViaWebRedirect()`：從 302 `Location` 解析出 `tag` 後，併發免 REST 配額拉取對應 tag 的 `.github/release-notes.md`（Dio／直連競速、`4s` 超時），盡可能顯示真實更新說明。
- **測試與驗證**：
  - 擴充 `test/utils/update_check_test.dart`，覆蓋 `resolveReleasePageUrl`、`resolveDownloadUrl`（含空 `assets` 跨平台回退）與 `buildUpdateDialog` 元件測試（確認無「點此查看」／`commit` 連結且 `Github` 按鈕精準觸發 Release URL）。
  - `dart.exe analyze`（2 檔）：**`No issues found!`**（0 errors / 0 warnings / 0 infos）。
  - 全量 `flutter test`：**693/693 全部通過**；45 語 `README*.md` **45/45 一致**（13 節 / 38 段）；`com.example.pilibabel.metainfo.xml` 通過 XML 校驗。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.21（2027-01-01）

**全量檢查並全面大修全部 159 種語言的標點符號顯示：徹底修復拉丁維文（`ug-Latn`）右上角隔音符與句中逗號顯示為全角、新增跨 159 語原生標點歸一化管線、原地自動修復舊快取，並清理 UI 硬編碼中文標點拼接（保留既有翻譯快取，`promptRevision = 11`）。**

- **修復拉丁維文（`ug-Latn`）隔音符與全角逗號問題（`lib/services/ui_translate/uyghur_converter/uyghur_uey_to_uly_converter.dart`、`tool/build_transliterator_packs.py`、`packs/transliterators/v1/uey_to_uly_pack.json.gz`、`lib/services/ui_translate/transliterator_pack_manager.dart`）**：
  - 將 4 處硬編碼 `'\u2019'`（中文右單引號，在 `Locale("zh", "CN")` 系統字體如微軟雅黑下實測寬度達 `2048/2048 = 1.00em`）全面改為標準 ASCII 半角直撇號 `'`（`U+0027`），同時將離線詞表中的 `Me’shuqlar`／`Sür’et` 修正為 `Me'shuqlar`／`Sür'et`。
  - 新增 Dart 側 `normalizeUlyPunctuation()`（即使未重新下載離線包亦立即生效），統一將阿拉伯與中文全角標點及 `’`/`‘`/`ʼ` 規範為 ASCII 半角並於需要時補齊自然空格（涵蓋緊鄰 URL／佔位符的 `nextAfter` 邊界），同步重建並鎖定 `uey_to_uly_pack.json.gz`（`1,630 bytes`，SHA-256 `b0f5786a5429d46220fb8d0c52ca4fd9a413e1aa67223401b5911e2a4ff25ac2`）。
- **新增覆蓋全部 159 種語言的標點歸一化引擎（`lib/services/ui_translate/punctuation_normalizer.dart`）**：
  - 為 `appLanguages` 全數 **159** 種語言逐一歸類 15 套 `PunctuationProfile`：`cjkChinese`（6）、`cjkJapanese`（1）、`uyghurLatin`（1）、`shavian`（1）、`mongolianTraditional`（1）、`tibetan`（1）、`myanmar`（1）、`khmer`（1）、`ethiopic`（2）、`armenian`（2）、`indicDanda`（8）、`arabicStandard`（12）、`urduFullStop`（1）、`thaana`（1）、`halfwidthWestern`（120）。
  - 嚴格保護 URL、郵箱、`{0}`/`%s`/`%d` 佔位符、行內程式碼及 `1,000`／`3.14`／`12:30` 等數字格式；針對非中文語言清除混入的中文全角標點（`，`、`、`、`。`、`：`、`；`、`？`、`！`、`（`、`）`、`【`、`】`、`《`、`》`、`～`、`　` 等）與 1.00em 彎引號（`‘’“”`），轉為各語言原生標準標點（如阿／波／維／塔納 `، ؛ ؟`、烏爾都 `۔`、天城／孟加拉等 `।`、傳統蒙文 `᠂ ᠃ ᠄ ᠅ ᠁`、藏文 `།`、緬文 `၊ ။`、高棉文 `។`、埃塞俄比亞文 `፣ ። ፤ ፥`、亞美尼亞文 `։ «»`、日文僅修 `，`→`、` 與 `《》`→`『』`，保留夏威夷／烏茲別克 `ʻ` `U+02BB` 與肖伯納 `·`）。
- **全管線接入與舊快取原地自癒（`lib/services/ui_translate/ui_translate_service.dart`、`lib/services/ui_translate/unified_terms.dart`、`lib/services/ui_translate/mongolian_converter/mongolian_converter.dart`、`lib/services/ui_translate/mongolian_ui_translations.dart`）**：
  - `_finalizeTransliteratedOutputs()` 對全部 159 種語言收口執行 `normalizePunctuation()`（修正 `ug-Latn`／`mn-Mong`／`en-Shaw` 早返回漏洗問題）。
  - `_loadCache()` 啟動時原地修復既有快取標點並回寫（不遞增 `promptRevision`，維持 `11`，完整保留所有語言快取）。
  - `_glossaryTranslate()` 對遊戲術語表命中結果執行標點歸一化（修正英文／韓文詞條內的 `’`/`“”`/`：`）；同步修復 `mongolian_ui_translations.dart` `'影视'` 中的 `,` → `᠂`、`MongolianConverter.localizeSymbols()` 中文全角標點映射、全部 3 處 UI 翻譯 prompt 建構器的標點規範提示與 `_pinnedTranslations` 補齊 `'zh-TW'` 鍵。
  - 新增頂層工具 `uiListJoin()` 與 `uiColonSep()`，並讓 `unified_terms.dart` 的 `formatIpLocation()` 統一委託 `localizedColonSeparator()`。
- **清理 UI 頁面硬編碼中文標點拼接（9 檔）**：
  - 更新 `user_info_card.dart`、`vote.dart`、`style_settings.dart`、`video_settings.dart`、`ui_translate/view.dart`、`cdn_select_dialog.dart`、`reply_new/view.dart`、`ai_chat/controller.dart`、`audio/view.dart`、`login/controller.dart`，統一改用 `uiListJoin()`／`uiColonSep()`／`uiTxP()`；複掃 `lib/pages/` 確認零殘留 UI 可見硬編碼中文標點拼接。
- **測試與驗證**：
  - 新增 `test/services/ui_translate/punctuation_normalization_all_languages_test.dart`（窮舉全數 159 種語言＋受保護片段＋快取自癒＋術語表＋`uiListJoin`／`uiColonSep`）並擴充 `test/services/ui_translate/uyghur_uey_to_uly_test.dart`。
  - 靜態分析：`dart.exe analyze`（19 檔）→ **0 errors / 0 warnings**（僅既有 `info`）。
  - 全量 `flutter test`：**688/688 全部通過**；45 語 `README*.md` **45/45 一致**（13 節 / 37 段）；`com.example.pilibabel.metainfo.xml` 通過 XML 校驗。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取原地自癒保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.20（2027-01-01）

**修復影片黑屏氣泡與發送彈幕轉圈動畫對比度、新增「特定術語統一翻譯」設定，並將 IP 屬地國家／地區統一簡化為簡稱（保留既有翻譯快取，`promptRevision = 11`）。**

- **修復影片黑屏提示氣泡／降畫質氣泡對比度（`lib/common/widgets/custom_toast.dart`、`lib/plugin/pl_player/widgets/quality_downgrade_bubble.dart`）**：
  - 新增 `hudGlassFill()`（以 `#14161A` 為基底並輕微融入主題色，模糊開啟時透明度 `0.86`、關閉時 `0.94`）、`_kHudGlassBorder`（`0x38FFFFFF`）與純白高對比文字（`0xF5FFFFFF`），解決亮色與暗色主題下黑字／低對比氣泡融入影片黑屏或深色遮罩而無法閱讀的問題。
  - `CustomToast` 與 `QualityDowngradeBubble` 均已升級為深色半透明 HUD 毛玻璃樣式（含亮色按鈕、清晰倒數條與 `primary`/`primaryContainer` 強調按鈕），在純黑與純白背景上皆達 WCAG AAA（≥ 7:1）對比度。
- **修復發送彈幕載入轉圈氣泡與警告氣泡對比度（`lib/common/widgets/custom_toast.dart`、`lib/common/widgets/loading_widget.dart`）**：
  - 新增 `hudSpinnerColor()`（高亮度主題色混白）並顯式標註 `AlwaysStoppedAnimation<Color>`，修復 `LoadingWidget`（含發送彈幕「發送中...」）與 `NotifyWarning` 的轉圈圖示、軌道與警示圖示在深色遮罩下看不清的問題；同時強化經典模式 fallback 的背景色與前景色對比。
- **新增「特定術語統一翻譯」設定（`lib/services/ui_translate/unified_terms.dart`、`lib/services/ui_translate/ui_translate_service.dart`、`lib/pages/setting/ui_translate/view.dart`、`lib/utils/storage_key.dart`、`lib/utils/storage_pref.dart`、`lib/services/ui_translate/prewarm_strings.dart`）**：
  - 新增開關 `Pref.uiTranslateUnifiedTerms`（預設開啟），位於「介面翻譯」設定頁的「自動翻譯彈幕」下方，切換後即時遞增 `revision` 重繪介面且不清空既有翻譯快取。
  - 統一高頻介面術語（如 `IP属地`、`弹幕`、`投币`、`一键三连`、`稍后再看`、`合集`、`充电`、`番剧`、`国创` 等），並將 `IP属地：XXX` 拆解為共享前綴鍵 `'IP属地'` + 歸一化地區簡稱，徹底杜絕同一留言區內混用「所在地／屬地」的問題；亦將統一規則注入全部 3 處 UI 翻譯 prompt 建構器。
  - **語言碼校準修復**：於回歸測試中捕獲並修正 `unified_terms.dart` 內 5 組與 `app_language.dart` 不一致的語言碼（`zh-Hant` → `zh-TW` 85 處、`yue` → `yue-Hant` 77 處、`wuu` → `wuu-Hans` 5 處、`nan` → `nan-TW` 5 處、`uk` → `ukr-cyrl` 11 處），確保繁體中文、粵語、吳語、閩南語與烏克蘭語 100% 精準命中。
- **IP 屬地國家與地區統一簡稱化（`lib/services/ui_translate/unified_terms.dart`）**：
  - 內建 `normalizeIpRegion()` 與多語簡稱表 `kIpShortRegions`，約 40 個常見冗長正式國名統一收斂為簡短通用簡稱（如美國／US、英國／UK、阿聯酋／UAE、俄羅斯、法國、德國、印尼等），並強制將「中國香港／中國香港特別行政區／香港特別行政區」簡化為「香港」、「中國澳門／…」簡化為「澳門」、「中國台灣／中國台灣省／台灣省」簡化為「台灣」（無多餘前綴）。關閉「特定術語統一翻譯」時，地區簡稱歸一化仍然維持生效。
- **測試與驗證**：
  - 新增 `test/common/widgets/toast_loading_contrast_test.dart`（驗證亮暗模式與模糊開關下對純黑／純白／遮罩背景的高對比度）與 `test/services/ui_translate/unified_terms_and_ip_location_test.dart`（覆蓋解析、簡稱歸一化、prompt 規則、多語統一與設定頁開關持久化）。
  - 定向回歸測試：**33/33 全部通過**；全量 `flutter test`：**676/676 全部通過**；45 語 `README*.md` **45/45 一致**（13 節 / 36 段）；`com.example.pilibabel.metainfo.xml` 通過 XML 校驗。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.19（2026-12-31）

**修復 GitHub Issue #19（Windows 桌面端搜尋頁無法點擊／無邊框視窗拖曳區遮蔽／搜尋體驗補強，保留既有翻譯快取，`promptRevision = 11`）。**

- **徹底修復 `SimpleScaffold` 無上限 `appBar` 高度約束（`lib/common/widgets/scaffold/simple_scaffold.dart`）**：
  - `v3.13.5` 於搜尋頁引入毛玻璃 `AppBar(flexibleSpace: GlassSurface(child: SizedBox.expand()))` 時，`_RenderScaffoldLayout.performLayout()` 以無上限 `maxHeight` 佈局 `appBar`，導致頂欄鋪滿整個視窗並攔截所有點擊（搜尋框與熱搜／歷史關鍵字全數失效）。
  - `v3.13.8` 已在 `GlassAppBar` 加上局部 `ConstrainedBox`；本次於 `SimpleScaffold` 底層依 `PreferredSizeWidget.preferredSize.height + MediaQuery.paddingOf(context).top` 約束 `appBar` 最大高度（非 `PreferredSizeWidget` 則受限於 `constraints.maxHeight`），徹底根除全站同類風險，並順手整理初始化列表使靜態分析零提示。
- **修復無邊框桌面視窗頂部 `DragToMoveArea` 遮蔽問題（`lib/main.dart`）**：
  - 隱藏系統標題欄時，頂部 `24px` 透明拖曳區先前直接疊加於整個 `Navigator` 上而未同步補足 `MediaQuery` 頂部安全距離，導致搜尋頁／子頁頂欄上半部與側邊欄頂端被吞點擊。
  - 新增 `kDesktopFramelessDragBarHeight = 24.0` 與 `applyDesktopFramelessTopInset()`，僅在非全屏無邊框桌面模式下將 `padding.top`／`viewPadding.top` 至少抬升至 `24.0`（保留更大原值、不與 `MainApp` 疊加雙倍邊距）。
- **整枚搜尋膠囊可點擊聚焦與桌面端 `Ctrl+K`／`Cmd+K` 快捷搜尋（`lib/pages/search/view.dart`、`lib/main.dart`）**：
  - 抽出 `_focusSearchFieldOnTap()` 並為 `40px` `GlassSurface` 搜尋膠囊包覆 `MouseRegion(cursor: SystemMouseCursors.text)` + `GestureDetector(behavior: HitTestBehavior.opaque)`，點擊膠囊外緣內距亦可聚焦輸入並顯示游標。
  - 桌面端於 `onAppKeyEvent()` 新增全局 `Ctrl+K`（macOS 為 `Cmd+K`）快捷鍵，非全屏／無彈窗且不在 `/search` 時可從任意分頁一鍵呼出搜尋頁。
- **加固 `SliverHotKeyword` 的 `Obx` 響應式訂閱（`lib/pages/search/widgets/hot_keyword.dart`）**：
  - 在 `Obx` 內明確讀取已註冊的 `UiTranslateService.to.revision.value`，避免熱搜清單在翻譯尚未抵達前觸發 GetX `improper use of a GetX` 例外。
- **測試與驗證**：
  - 新增 `test/pages/search/search_page_desktop_and_scaffold_test.dart`（5/5 通過，覆蓋 `v3.13.5` 無限高 `AppBar` 復現、`maxHeight` 約束、無邊框 `24px` 拖曳區不遮蔽、`SliverCrossAxisGroup` 熱搜與歷史點擊及搜尋膠囊外緣點擊聚焦）。
  - `dart analyze`（5 檔）：**exit 0，`No issues found!`**（0 errors / 0 warnings / 0 infos）。
  - 全量 `flutter test`：**654/654 全部通過**；45 語 `README*.md` **45/45 一致**（13 節 / 35 段）；`com.example.pilibabel.metainfo.xml` 通過 XML 校驗。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.18（2026-12-31）

**徹底根因修復「聽視頻」雙音頻重疊、播放／暫停按鈕完全無效，以及進入即強制切換備用線路的 6 項連鎖根因（保留既有翻譯快取，`promptRevision = 11`）。**

- **根因 1：視頻頁退出至 `/audio` 後 `PlPlayerController` 並未真正掛起（造成雙音頻 + 「當前線路過慢，已切換到備用線路」提示）**：
  - 該提示文字實際僅存在於 `PlPlayerController`（`lib/plugin/pl_player/controller.dart:2237`），並非 `AudioController`。
  - 新增 `suspendedForAudio`／`_audioSuspendGen`、`suspendForAudioPage({bool stopMedia})` 與 `resumeFromAudioPage()`（含 `_hasDataSource` 守衛，修復 `late dataSource` 未初始化時的 `LateInitializationError`），於進入 `/audio` 期間停止 `_stallTimer`、靜音 `stream.error`（含延遲 3 秒回調與 `_isStreamTruncated` 節流回調）、取消 `MediaProxy` `'video'` 連線，並阻斷 `setDataSource()`（前後檢查代次）、`_initializePlayer()`、`play()`／`_rawPlay()`／`playIfExists()`、`_checkPlaybackStall()`、`_recoverInitialLoadHang()`、`_recoverPlaybackStall()`、`_switchToNextLine()` 與 `refreshPlayer()`。
  - `VideoDetailController.abandonForAudioPage()` 的 `ready` 判定補上 `!isQuerying && !p.processing && p.isCurrentVideoSource(...)`，避免載入中誤走早返回而漏置 `_abandonedForAudio = true`；並於 `playerInit()` 開頭與全部 5 處字幕 `PlPlayerController.playIfExists()` 加上 `!_abandonedForAudio && !plPlayerController.suspendedForAudio` 守衛。
  - `_AudioPageState.initState()` 追加兜底掛起，確保非視頻頁入口進入 `/audio` 同樣隔離。
- **根因 2：`MediaProxy._active` 僅以路徑為鍵，導致 `AudioPage` 與 `VideoPage` 互相強殺連線**：
  - `MediaProxy.wrap()` 新增 `scope`（`&s=video` / `&s=audio`）與 `noReferer`（`&nr=1`）參數，`_active` 改用 `'$scope:${upstreamUri.path}'` 隔離，並新增 `MediaProxy.cancelScope(scope)` 精準取消單一播放器連線，避免強殺視頻頁連線觸發 `Stream ends prematurely` → 自動切備線與 `play: true` 重播。
- **根因 3：`Media.extras` 內的 `stream-lavf-o` 含未轉義逗號 + `AudioController.stream.error` 未過濾 + `_openedAt` 計時過早（造成 `AudioPage` 必切備用線路）**：
  - `media_kit` 會以逗號拼接 `Media.extras`，導致 libmpv 誤拆選項並拋出 `Error parsing option reconnect_streamed (option not found)`；現將 `stream-lavf-o` 與 `http-persistent` 移出 `extras`，改於 `open()` 前經 `setProperty` 下發（並為 `AudioController` 補齊 Akamai `request_size=4194304` 有界分段）。
  - 新增 `AudioController.isFatalOpenError()` 過濾選項解析與解碼器提示等噪音，僅針對真實網路／403／連線錯誤觸發換線。
  - `_openedAt` 與 `_armStartWatchdog()` 移至 `Player.create()`／`MediaProxy.ensureStarted()` 完成後的 `open()` 前執行，避免初始化耗光 800ms 寬限期。
- **根因 4：`MediaProxy._applyHeaders` 誤檢 `'Bilibili'` 而漏掉 `'BiliDroid'`**：
  - 官方 APP UA 為 `BiliDroid/...`（不含 `'Bilibili'`），導致預設 `mediaProxyConns == 2` 時 `MediaProxy` 對 APP 簽名直鏈誤注入 `Referer: https://www.bilibili.com`，觸發 CDN HTTP 403 與 302 跳轉；現改以 `noReferer` 參數與 `ua.contains('BiliDroid') || ua.contains('Bilibili')` 雙重守衛，絕不對 APP 同源直鏈洩漏 `Referer`。
- **根因 5：`AudioController.playOrPause()` 使用 `cycle pause` 造成超時反轉競態**：
  - 改用顯式 `p.play()`／`p.pause()` 取代模糊的 `cycle pause`，並立即同步 `_wantPlaying`、`animController` 與 `audioSessionHandler?.setActive(...)`；超時時直接經 FFI 設 `pause` 屬性且遲到請求不會反轉播放狀態。
- **根因 6：`AudioSessionHandler` 未接管 `/audio` 頁面**：
  - 當 `suspendedForAudio == true || Get.currentRoute == '/audio'` 時，音頻焦點中斷／恢復與拔出耳機事件全數委託給 `videoPlayerServiceHandler`（`AudioController`），絕不再誤喚起 `PlPlayerController.playIfExists()`。
- **測試與驗證**：
  - 擴充 `test/audio_progress_sync_test.dart`（8/8 通過）並新增 `test/utils/media_proxy_headers_and_scope_test.dart`（3/3 通過）。
  - `dart analyze`（8 檔）：**exit 0，0 errors / 0 warnings**（僅 1 條測試檔 `info`）。
  - 全量 `flutter test`：**649/649 全部通過**；45 語 `README*.md` **45/45 一致**（13 節 / 34 段）；`com.example.pilibabel.metainfo.xml` 通過 XML 校驗。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.17（2026-12-31）

**完整合併上游 PiliPlus B1、B2、C1、C2 四批改進（24 項落地改動 + 1 項經核實不適用：`23d45c122`；另跳過 10 項不適用／衝突提交），涵蓋播放器與介面修復、gRPC IM 已讀／未讀、`toVideoPage` `dimension` 必填、19 檔 `CommonReloadMixin` 重載回頂、`dlna_dart: ^0.1.4`、Linux AppStream metainfo、非首頁 `TabBar` 高度清理、`PlayerBar` 重構（含舊 `skip` 遷移並保留 `aiTranslate` 與透明條）以及 42 檔全域 `ThemeExt.bold` 字重對齊（保留既有翻譯快取，`promptRevision = 11`）。**

- **批次 B1（15 項落地 + 1 項不適用）**：
  - `34bb65cee`（`search_panel/video/controller.dart`）：解鎖搜尋結束日期 `firstDate` 至 `2009-06-26`，未自訂起始日或早於起始日時自動重置（#3860）。
  - `23d45c122`（`blacklist/view.dart`）：**確認不適用** — PiliBabel 黑名單頁僅支援檢視與移除伺服器名單，無 `_onAddMid` 多行新增彈窗。
  - `ec16fc06f`（`common_intro_controller.dart`、`pgc/controller.dart`、`ugc/controller.dart`）：抽離 `buildCopyLinkTile`（保留 `uiTx('复制链接')`／`uiTx('精确分享')`），番劇複製連結預設不再攜帶播放進度（#3862）。
  - `007f285d2`（`additional_panel.dart`、`module_panel.dart`）：強化動態 `cover` 非空判斷並跳過 `app_logo.png` 的 `safeThumbnailUrl`，完整保留 `CoverTranslateButton`。
  - `4191044e0`（`network_img_layer.dart`、`emoticon.dart`、`live_emote/view.dart`）：支援可選 `color`/`colorBlendMode`（保留 `reduceLuxColor`），解析直播表情 `perm`／`unlockShowText`／`unlockShowColor`，無權限表情壓灰顯示 `uiTx` 解鎖角標並停用點擊。
  - `0295ef0aa` + `bf51b9e63`（`global_data.dart`、`storage_key.dart`、`storage_pref.dart`、`style_settings.dart`、`gallery_viewer.dart`、`image_utils.dart`、`test/utils/image_thumbnail_test.dart`）：`GlobalData` 欄位改為 `late`；新增「查看大圖時顯示載入進度條」設定（預設開啟）；`thumbnailUrl` 安全處理 `null` 並先計算 `maxQuality` 再判斷 `!= 100`（#3868）。
  - `4c6d9e59e`（`live_room/controller.dart`、`live_room/view.dart`、`webview/view.dart`）：恢復直播間選單「粉絲團」按鈕（`uiTx('粉丝团')`），修正 `webview` 在 `widget.url != null` 時的 `routeObserver` 訂閱並補上 `SafeArea(top: false)`。
  - `4c1647462`（`lib/utils/theme_utils.dart`）：iOS 預設使用 `PingFang SC` 並將系統 CJK fallback **追加於 `baseFallback` 之後**（保護按需字體優先順序，#3886）。
  - `548a28421`（`lib/pages/video/pay_coins/view.dart`）：投幣閃電覆層修正至 `Positioned(top: -140, width: 425)`；剔除 `triple_mixin.dart` 僅供除錯用的 `kReleaseMode` 繞過。
  - `97b540936`（`lib/common/widgets/flutter/vertical_tabs.dart`）：補回 `Semantics(role: SemanticsRole.tab)` 與 `tabLabel` 無障礙標籤。
  - `2a7c04457`（`loading_indicator.dart`、`reply_threaded_indent_box.dart`）：補上 `..textDirection = .ltr` 語義方向（保留 `uiTxP`）。
  - `1a302c67f`（`pl_player/view/view.dart`）：非全屏手勢門檻調整為 `14.0` 且僅於全屏檢查垂直邊界。
  - `0e05082f7`（`pl_player/view/view.dart`）：控制列初始同步補上 `&& !plPlayerController.controlsLock.value` 守衛（#3917）。
  - `db2229880`（`danmaku/view.dart`、`live_room/view.dart`、`video/view.dart`）：`isPipMode` 改為 `required` 並於所有呼叫點顯式傳入。
  - `87bdad952`（`pl_player/controller.dart`、`video/controller.dart`）：`_initializePlayer(bool autoplay)` 顯式傳入自動播放旗標，新增 `setPlayOwnerTag`，底部彈窗關閉時在 `!isClosed && !_abandonedForAudio` 條件下搶回 `playOwnerTag` 並恢復播放器（#3836）。
- **批次 B2（4/4 落地）**：
  - `86649e8a9`（`grpc/url.dart`、`grpc/im.dart`、`main/controller.dart`、`extra_settings.dart`、`whisper_detail/*`、`whisper/widgets/item.dart`）：新增 gRPC `UpdateAck`，私訊已讀修正為 ack 最新訊息 `msgs.first`；`MainController.queryUnreadMsg` 切換至 `ImGrpc.getTotalUnread()` 並支援即時切換 `disableLikeMsg`。
  - `7ffac2fb0`（`page_utils.dart` + 13 處呼叫點）：`toVideoPage` 新增必填 `dimension` 參數，番劇／課程入口傳入 `episode.dimension`，其餘 13 處呼叫點補上 `dimension: null`。
  - `e494ec5f4`（`common_controller.dart` + 18 個控制器／視圖）：新增 `CommonReloadMixin` 統一於重新載入時捲動回頂部，全數遷移 19 檔（#3867）。
  - `02bb3a727`（`pubspec.yaml`、`pubspec.lock`）：升級 `dlna_dart: ^0.1.0 -> ^0.1.4`（僅更新單一依賴，`flutter: 3.47.2` 與 `media_kit` 維持不動）。
- **批次 C1（3/3 落地）**：
  - `45d65997b`（`assets/linux/com.example.pilibabel.desktop`、`com.example.pilibabel.metainfo.xml`、`.github/workflows/linux_x64.yml`）：新增 PiliBabel 專屬 Linux AppStream metainfo（含英／簡中／繁中描述與 `3.13.17` 版本資訊），並同步整合至 deb／rpm／AppImage 建置流程（#3834）。
  - `b83788557`（`dynamics_detail/view.dart`、`live_room/contribution_rank/view.dart`、`member/controller.dart`、`member/view.dart`、`test/common/widgets/tabbar_test.dart`）：清理非首頁 `TabBar` 固定高度與樣式（跳過 `home/view.dart` 與 `video/view.dart`，保護首頁頂欄動效）。
  - `69b784969`（`player_bar.dart`、`bottom_control_type.dart`、`pl_player/view/view.dart`、`test/pages/player/player_bar_test.dart`）：以 `SlottedMultiChildRenderObjectWidget` 重構 `PlayerBar`；拆分 `skip -> skip2Prev / skip2Next` 並補上舊設定 `'skip'` 自動遷移；保持 `aiTranslate` 與 `viewPoints` 不受 `35–42px` 寬度夾緊，且維持播放條純透明背景。
- **批次 C2（2/2 落地）**：
  - `68fbba7c9`（`theme_utils.dart`、`theme_ext.dart` + 42 處 UI 檔）：新增 `ThemeExt.bold` 讓粗體文字跟隨全域字重設定（#3805），完整保留 `badge.dart` 單行省略、`uiTx`、`CoverTranslateButton` 與 `v3.13.14` 聽視頻修復。
  - `4ed799131`（`test/utils/font_weight_test.dart`）：保留 `appFontWeightV1 -> appFontWeightV2` 遷移邏輯並補上字重回歸測試。
- **跳過的上游提交（10 項）**：`20f6f0228`（與 `v3.13.13` 手機橫置架構衝突）、`5ce265e9d`／`948adfe5b`／`4e4db7ce0`（`pubspec.lock` 分叉）、`67581fc0c`／`ba910bb47`／`55ddd6e86`／`5a23b0995`／`114d57e78`／`e2b82e374`（無對應檔案或分支）。
- **測試與驗證**：
  - `dart analyze`：**exit 0，0 errors / 0 warnings**（僅 1 條既有 `info`）。
  - 全量 `flutter test`：**643/643 全部通過**（新增 `image_thumbnail_test.dart`、`tabbar_test.dart`、`player_bar_test.dart`、`font_weight_test.dart`）。
  - 45 語 `README*.md`：`verify_readmes.py` **45/45 一致**（13 節 / 33 段）；`com.example.pilibabel.metainfo.xml` 通過 XML 校驗。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.16（2026-12-31）

**完整合併上游 PiliNara 與 PiliPlus 全部 A 類穩定性、相容性與崩潰修復（24 項；其中 2 項本地已具備，22 項落地改動），涵蓋 Akamai 有界分段拉流、UPOS 顯式連接埠、WBI 快取、`csrf` 刷新、`onCloseAll`/`exitDesktopPip` 安全清理、Linux `xdg-open` 分離啟動與 Wayland 隱顯白屏修復，以及分頁／評論／動態／歷史／登入修復（保留既有翻譯快取，`promptRevision = 11`）。**

- **播放器、PiP、桌面與 Linux 穩定性（Group A1）**：
  - `PiliNara 9e41fa551`（`pl_player/controller.dart`、`pl_player/view/view.dart`、`video/view.dart`、`live_room/view.dart`）：強化 `onCloseAll()` 先退桌面 PiP 與全屏、停止視頻／直播應用內 PiP 再出棧與銷毀，補齊 `isCloseAll` 與 `videoController == null` 防護；保留 `v3.13.13` 手機方向作用域。
  - `PiliNara 4392d64a3`／`PiliPlus c92f5d640`（`pl_player/controller.dart`）：`exitDesktopPip()` 先 `await windowManager.setAspectRatio(0)` 再還原 `minimumSize` 與 `bounds`，避免 GTK3/Wayland 鎖死還原尺寸。
  - `PiliNara d93e3e9d7`／`PiliPlus c92f5d640`（`path_utils.dart`、`download/detail/widgets/item.dart`、`bili_download_entry_info.dart`）：新增 `PathUtils.openDir()` 並於 Linux 使用 `ProcessStartMode.detached` 啟動 `xdg-open` 防卡死，兩處重複開啟資料夾入口全數複用（保留 `uiTx`）。
  - `PiliPlus c92f5d640` Wayland 增量（`linux/runner/my_application.cc`）：加入 `GDK_WINDOWING_WAYLAND` `map-event` `queue_resize_leaves` workaround，修復 Flutter 3.47.x/3.50.x 隱顯視窗後渲染表面遺失（`flutter/flutter#197519`）。
  - `PiliPlus eb323b1a3`（`pl_player/controller.dart`、`video/view.dart`）：`isCompleted`、`onDoubleTapCenter()`、`preInitPlayer` 補齊 `videoPlayerController` 空安全與 `disposed` 檢查（#3875）。
  - `PiliPlus 2fa4ccbba`（`pl_player/controller.dart`、`video/view.dart`、`video/controller.dart`）：`setPlayCallBack` 新增可選 `playOwnerTag`，`_initPlayerIfNeeded` 忽略已關閉或被覆蓋視頻頁的遲到播放地址（#3830）。
  - `PiliPlus cb8030021`（`audio_handler.dart`）：最後一個視頻頁銷毀或 `clear()` 時即便已關閉後台播放開關也清除系統媒體會話（#3918）。
- **CDN、權杖刷新、WBI 與離線下載（Group A2）**：
  - `PiliPlus d5e0340b9`（`video_utils.dart`）：`_mirrorRegex` 支援顯式連接埠 `(?::\d{1,5})?`，備用與海外直選分支將顯式連接埠規範為 `443`（#3914）。
  - `PiliPlus b8636b985`（`video_utils.dart`、`pl_player/controller.dart`、`cdn_select_dialog.dart`）：雙軌皆為 Akamai 時為 `stream-lavf-o` 附加 `request_size=4194304` 有界分段避免 403，CDN 測速同步加入 `range: bytes=0-${maxSize - 1}`（#3733）。
  - `PiliPlus 55acfd456` + `8783e7b90`（`wbi_sign.dart`）：WBI 取 key 移入 `try`、成功後才寫入 `timeStamp`、比對完整年月日並以 `.whenComplete(() => _future = null)` 避免失敗或跨日沿用舊 key（#3826、#3889）。
  - `PiliPlus efea12f90`（`account.dart`）：刷新權杖更新 `bili_jct` 時同步更新 `_csrf`（改為可變欄位 + getter）。
  - `PiliPlus 6b4f60a77`（`http/refresh.dart`）：`confirmRefresh` 回傳 `LoadingState<Map>` 並傳入 `Options(extra: {'account': account})`，移除在非 JSON 響應上會拋錯的調試 `jsonEncoder.convert`。
  - `PiliPlus abca2a130`（`download_manager.dart`）：伺服器無視 `Range` 回傳 HTTP 200 且 `received > 0` 時關閉 sink 並從頭覆寫重下，避免檔案毀損（#3827；外層已處理 HTTP 416 刪檔換線）。
- **分頁、評論、動態、直播與登入（Group A3）**：
  - `PiliPlus 23e104b11`（`http/dynamics.dart`、`http/member.dart`）：`offset` 為空或未推進時終止遞歸分頁（#3828）。
  - `PiliPlus 3cbf937a7`（`common_data_controller.dart`、`common_list_controller.dart`）：`queryData` 加 `try ... finally { isLoading = false; }` 防止異常後永久卡載入（#3888）。
  - `PiliPlus 40e53baf0`（`like_me/controller.dart`）：「收到的讚」刷新後直接重算 `isEnd`（#3924）。
  - `PiliPlus b73039838`（`rcmd/controller.dart`）：首頁推薦首次失敗且無舊資料時顯示重試狀態（#3923）。
  - `PiliPlus 214d29025`（`live_dm_block/controller.dart`、`view.dart`）：刪除直播屏蔽規則改傳 `item` 而非可能過期的 `index`（#3920）。
  - `PiliPlus 0d2ff51df`（`reply_utils.dart`、`request_utils.dart`、`http/video.dart`、`reply_item_grpc.dart`）：將 `replyCast` 遷至 `ReplyUtils` 並完整填充 `memberV2`，子評論與刪除彈窗改讀 `memberV2.basic`（#3842）。
  - `PiliPlus d36f9c27b`（`action_panel.dart`）：動態點讚文字顏色改用已安全計算的 `color`，避免 `like.status!` 空值崩潰（#3891）。
  - `PiliPlus 5b6c72cd1`（`models_new/history/list.dart`）：歷史紀錄 `playbackProgress` 讀取一次後標記 stale（#3847）。
  - `PiliPlus 3360d4051`（`login/view.dart`）：僅於 `notification.depth == 0` 橫滑切頁時收起虛擬鍵盤（#3869）。
  - *(核實本地已具備：`PiliPlus 1d695fe1a` `reply_item_grpc.dart:491` 已支援 `showTranslation`；`PiliPlus 9556ceb7e` `like_button.dart:112-113` 已先讀 `count` 再清零。)*
- **測試與驗證**：
  - 新增 7 份上游單元測試檔（`akamai_range_test.dart`、`wbi_key_cache_test.dart`、`refresh_token_test.dart`、`common_controller_refresh_test.dart`、`reply_cast_test.dart`、`history_item_test.dart`、`player_initialization_test.dart`）並擴充 `video_utils_test.dart`、`pip_lifecycle_cleanup_test.dart`。
  - `dart analyze`（39 檔）：**0 error / 0 warning**（僅 2 條既有 `info`）；全量測試：**639/639 全部通過**。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.15（2026-12-31）

**將圖片網格縮略圖（`ImageGridView`）中的「長圖」角標從右下角移至右上角，並加上基於縮略圖寬度的單行省略限制，徹底解決翻譯後的長標籤（如日文 `長い画像`）與左下角 `CoverTranslateButton` 重疊的問題（保留既有翻譯快取，`promptRevision = 11`）。**

- **縮略圖「長圖」角標移至右上角並增加窄寬溢出保護**（`lib/common/widgets/badge.dart`、`lib/common/widgets/image_grid/image_grid_view.dart`）：
  - `PBadge` 新增可選向後相容參數 `maxLines` 與 `overflow`（單行時自動關閉 `softWrap`）。
  - 將 `ImageGridView` 縮略圖中的「長圖」角標從 `right: 8, bottom: 8` 移至 `top: 6, right: 6`，並以 `ConstrainedBox(maxWidth: max(0, width - 12))` + `maxLines: 1, overflow: TextOverflow.ellipsis` 限制最大寬度，確保在三欄窄縮略圖下即使超長譯文也不會超出縮略圖邊界或與左下角翻譯按鈕（`文A`）重疊。
  - 文章頂部輪播大圖（`article/view.dart:601`）無 `CoverTranslateButton` 且右上角已放置 `1/N` 頁碼角標，保持不動；`Live` 實況角標原先已跳過 `CoverTranslateButton`，無衝突風險。
- **測試與驗證**（`test/image_grid_long_pic_badge_test.dart`）：
  - 新增 3 欄窄縮略圖長圖回歸測試，驗證日文 `長い画像` 與超長英文譯文下角標均位於上方、與 `CoverTranslateButton` 零重疊且完全收斂於縮略圖邊界內。
  - `dart analyze`（3 檔）**`No issues found!`**；全量測試 **625/625 全部通過**，`flutter: 3.47.2` 鎖定不變。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.14（2026-12-31）

**全平台橫屏／寬螢幕首頁（Android 手機橫版／平板橫版／Windows／Linux）頂欄分頁條隨左上三顆圓形按鈕收合同步平滑向左居中、展開平滑向右回位，並修復聽視頻兩項嚴重 Bug：換線備用線路後進度條停滯與暫停／播放失效，以及右下角總時長穩定永久消失（保留既有翻譯快取，`promptRevision = 11`）。**

- **全平台寬螢幕／橫屏首頁頂欄分頁條同步居中動效**（`floating_bubble_motion.dart`、`home/view.dart`）：
  - 新增純幾何定位函式 `FloatingBubbleMotion.layoutWideTopBar(...)` 與 `FloatingWideTopBarLayout`。
  - 將 `_wideUnifiedTopRow()` 重構為 `LayoutBuilder` + `Stack` + 單一 `FloatingBubbleHideAnimator` 驅動（並於外層以 `RepaintBoundary` 快取按鈕組、分頁條與關閉按鈕）：
    - 左側圓鈕收合時，頂部分頁條（直播／推薦／熱門／分類等）同步平滑向左滑移至畫面正中（無邊框桌面視窗自動保留右側關閉按鈕對稱間距；未登入 2 鈕狀態同樣精準居中）；
    - 左側圓鈕展開時，同步平滑向右滑回原位避讓左側按鈕。
  - 統一套用至 Android 手機橫版、Android 平板橫版、Windows 與 Linux（支援有邊框／無邊框視窗與 RTL）。
- **修復聽視頻（`AudioPage`）換線備線後進度條不動、時間停滯與暫停／播放失效**（`audio/controller.dart`、`video/controller.dart`）：
  - **換線與重取重建 `Player`**：於備用線路切換與重取地址時呼叫 `_recreatePlayer()`，先經 FFI 同步靜音／暫停並切斷訂閱再非同步銷毀舊實例，徹底捨棄可能卡死於 `media_kit` `lock.synchronized` 或 `lavf` 重連迴圈的底層播放器。
  - **並發與世代保護**：新增 `_initPlayerFuture` 防重複建播放器與 `_openGen` 防過期 `open` 覆寫新線路；移除已廢棄的 `_hasInit` 欄位。
  - **修正合成 `playing=true` 誤消看門狗**：移除 `stream.playing.listen` 內的 `_markStarted()`，改於真實 `position > 0`、`duration > 0` 或 `buffer > 0` 到達時才標記起播並清提示；並為所有流監聽補齊 `player == boundPlayer` 守衛。
  - **`open` 超時與 `playOrPause` FFI 兜底**：`player.open(...)` 加入 `6s` 超時自動換線；`playOrPause()` 加入 `2s` 超時後直接透過 `setProperty('pause', ...)` 切換並同步按鈕動畫。
  - **交接無條件暫停影片**：`VideoDetailController.abandonForAudioPage()` 在影片就緒態無條件執行 `suppressAutoplayOnce = true` 與 `pause()`，避免背景影片音軌滲漏干擾聽視頻。
- **修復聽視頻右下角總時長穩定永久消失**（`audio/view.dart`、`audio/controller.dart`）：
  - 新增響應式 `RxBool playerReady`，修復 `_buildDuration` 在 `Obx` 內讀取非響應式 `_controller.player != null` 且 `playDash.duration` 與 `stream.duration` 同值去重導致總時長永遠不顯示的競態問題；現在只要 `duration > 0 || playerReady.value` 即立即並穩定顯示總時長。
  - `_AudioPageState` 進入時若發現同 `tag` 尚有舊 `AudioController` 註冊，先行強制清理重建，避免退出再重入時沿用損壞狀態。
  - `_onPlay()` 開頭清空 `_apiDurationSeconds = 0`，避免上一集時長殘留。
- **測試與驗證**（`topbar_morph_and_glass_test.dart`、`audio_progress_sync_test.dart`）：
  - 新增 `layoutWideTopBar` 4 種形態（手機橫版／平板橫版／無邊框桌面／未登入）100 步單調向左居中測試。
  - 新增 `duration readout` 先於 `playerReady` 顯示與同值不消失測試、合成 `playing=true` 不誤消看門狗與 `playOrPause` 超時 FFI 兜底測試；為 `_FakePlayer` 補齊 `pause()` 樁方法。
  - `dart analyze`（7 檔）**`No issues found!`**；全量跑出 **622/623**（僅 `_FakePlayer` 缺 `pause()` 樁），補齊後 `audio_progress_sync_test.dart` **5/5 通過**（合計 **623/623**）。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.13（2026-12-31）

**修復 Android 手機端瀏覽頁（首頁／動態／我的）在 `v3.13.12` 無法橫置的 5 處方向鎖定連鎖問題（完整保留影片詳情與直播間原版橫置自動全屏）、補回過度回滾的動態頁與我的頁實色頂欄水晶毛玻璃（原本透明覆層嚴格維持純透明），並將 `.github/release-notes.md` 恢復為英文撰寫（保留既有翻譯快取，`promptRevision = 11`）。**

- **修復 Android 手機瀏覽頁（首頁／動態／我的）橫置鎖死**（`fullscreen.dart`、`pl_player/controller.dart`、`video/view.dart`、`live_room/view.dart`、`main/view.dart`）：
  1. `_setPreferredOrientations`／`portraitUpMode`／`fullMode`／`defaultBrowseOrientationMode` 支援 `force: true`，且 `defaultBrowseOrientationMode` 在 Android 不再依賴啟動前尚未穩定的 `DeviceUtils.isTablet` 閘門，確保啟動與返回瀏覽頁時確實解鎖自由旋轉。
  2. 新增 `shouldPlPlayerHandleOrientation(...)` 並接入 `PlPlayerController._onOrientationChanged`：當 Android 非平板橫屏模式（`horizontalScreen == false`）下無前景播放頁作用域且非全屏時（例如首頁上懸浮著應用內小窗），播放器感測器絕不再搶佔方向或將首頁鎖回豎屏。
  3. 修正 `PlPlayerController.resetScreenRotation()`：離開播放頁（`!hasActivePhonePlayerOrientationScope`）後關閉小窗或銷毀播放器時改回呼叫 `defaultBrowseOrientationMode(force: true)`，避免把瀏覽頁永久鎖回豎屏；在播放頁內退出全屏仍完全維持原版 `portraitUpMode()`。
  4. 為 `VideoDetailPageV` 與 `LiveRoomPage` 補齊冪等的 `didPop()`（返回首頁 T=0ms 立即釋放，不等 300ms `dispose()`）、`didPushNext()`（推入個人頁／搜尋／設定等瀏覽頁時釋放）與 `didPopNext()`（回到播放頁時重新獲取作用域）。
  5. `MainApp` 於首幀 `postFrameCallback`、`didPopNext()` 與 `resumed` 在無活躍播放頁作用域時執行 `defaultBrowseOrientationMode(force: true)` 雙重保險。
- **修正毛玻璃過度回滾**（`dynamics/view.dart`、`mine/view.dart`）：
  - 補回 `DynamicsPage` 頂條與 `MinePage` 頭部（原本為實色不透光遮擋捲動內容的頂欄區域）的水晶毛玻璃 `GlassSurface(tier: GlassTier.standard)` 與 `BackdropGroup`。
  - 嚴格保持所有原本透明覆層為純透明（`AppBarAni` 播放控制列、`GalleryViewer` 頁碼指示器、`AudioPage` 無框控制區與背景、`showExpressiveDialog` 暗色遮罩）。
- **修正 Release Note 語言規範**（`.github/release-notes.md`）：
  - 改回嚴格使用英文撰寫，且僅包含當版 `v3.13.13` 內容。
- **測試與驗證**（`phone_landscape_and_translation_test.dart`）：
  - 新增 `shouldPlPlayerHandleOrientation` 守衛測試與冪等雙重釋放測試；`dart analyze`（8 檔）**`No issues found!`**、全量測試 **620/620 全部通過**。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.12（2026-12-31）

**全局毛玻璃邊界稽核與回滾（所有原本透明／漸層／無框覆層全數恢復純透明，僅於原本實色不透光元件保留水晶毛玻璃），並完整恢復 Android 手機端原版橫置行為（影片詳情／直播間橫置自動全屏而非平板分欄；保留既有翻譯快取，`promptRevision = 11`）。**

- **全局毛玻璃邊界稽核與回滾**：
  - **`AppBarAni` 與播放器控制層**（`lib/plugin/pl_player/widgets/app_bar_ani.dart`、`lib/plugin/pl_player/view/view.dart`）：徹底移除上下播放控制條的 `BackdropFilter`、模糊半徑、髮絲邊框與 `BackdropGroup` 包裹，恢復原本純透明深色漸層覆層（`Colors.transparent → Color(0xBF000000)`），保留表現力淡入滑動動效但不遮擋影片畫面。
  - **圖集檢視器頁碼指示器**（`lib/common/widgets/image_viewer/gallery_viewer.dart`）：移除全屏相簿底部的 `GlassSurface` 膠囊，恢復原本純透明漸層與白字頁碼。
  - **音訊播放頁**（`lib/pages/audio/view.dart`）：移除控制按鈕外圍的 `GlassSurface` 膠囊、全螢幕封面模糊背景（`ImageFiltered`）、`BackdropGroup` 與透明延伸頂距，恢復原本簡潔無框控制列；原本實色的 `AppBar` 繼續保留 `GlassAppBar`。
  - **動態頁頂條底板**（`lib/pages/dynamics/view.dart`）：移除全寬 `GlassSurface(borderRadius: BorderRadius.zero)` 頂條底板、`BackdropGroup`、`Stack` 與 `GlassOverlayScope`，恢復原本透明 `appBar` 容器；內部原本實色的 `BubbleTabBar` 保留毛玻璃。
  - **我的頁頭部底板**（`lib/pages/mine/view.dart`）：移除全寬 `GlassSurface(borderRadius: BorderRadius.zero)` 頂部底板、`BackdropGroup` 與延伸 `edgeOffset`，恢復原本透明 `Column` 頂部操作列。
  - **彈窗遮罩**（`lib/common/design/app_modal.dart`）：`showExpressiveDialog` 移除原本透明遮罩上的全螢幕 `BackdropFilter` 模糊，恢復純透明暗色遮罩（`alpha = 0.45`），保留彈性縮放與淡入動畫。
  - 保留毛玻璃的元件嚴格限定於原本實色不透光的介面：`FloatingNavigationBar`、`BubbleTabBar`、`BubbleSegmentedControl`、首頁搜尋膠囊與圓形按鈕、`MainApp` 側欄、`GlassAppBar`、`SearchPage` 輸入膠囊、`showExpressiveBottomSheet`、`CustomToast`／`LoadingWidget`／`NotifyWarning`、`QualityDowngradeBubble`、`TransliteratorDownloadDialog`。
- **Android 手機端原版橫置行為完整恢復與作用域隔離**：
  - **`Pref.horizontalScreen` 回滾遷移**（`lib/utils/storage_key.dart`、`lib/utils/storage_pref.dart`）：新增 `phoneHorizontalRestored` 一次性回滾標記，將 `v3.13.4–v3.13.11` 期間在 Android 手機上強制開啟的 `horizontalScreen` 恢復為原版預設 `DeviceUtils.isTablet`（手機 `false`／平板與桌面 `true`）；後續仍嚴格尊重用戶手動設定。
  - **播放頁與瀏覽頁方向作用域解耦**（`lib/plugin/pl_player/utils/fullscreen.dart`、`lib/main.dart`、`lib/pages/video/view.dart`、`lib/pages/live_room/view.dart`、`lib/pages/main/view.dart`、`lib/pages/setting/pages/fullscreen_sc_size.dart`、`lib/pages/setting/models/style_settings.dart`）：
    - 新增 `allowBrowsePhoneLandscape`、`defaultBrowseOrientationMode()` 與引用計數式的 `enterPhonePlayerOrientationScope`／`restorePhonePlayerOrientationIfNeeded`／`exitPhonePlayerOrientationScope`。
    - 瀏覽頁（首頁／動態／我的等原本僅支援豎屏的頁面）於 Android 手機繼續允許自由橫置旋轉。
    - 進入 `VideoDetailPageV` 或 `LiveRoomPage`（原本已有手機專屬橫置行為的頁面）時自動鎖回 `portraitUpMode()`，橫置手機交由 `PlPlayerController` 感測器**自動進入全屏播放**，絕不再套用平板分欄佈局；退出全部播放頁後自動恢復瀏覽頁自由旋轉。
    - 同步更新設定頁「橫屏適配」說明文案與回調行為，回到平板／摺疊屏分欄語意。
- **測試與驗證**（`test/common/design/glass_batch345_test.dart`、`test/common/design/phone_landscape_and_translation_test.dart`）：
  - 更新 `AppBarAni` 測試斷言隱藏與顯示狀態下皆絕不掛載 `BackdropFilter` 或 `GlassSurface`。
  - 新增 `showExpressiveDialog` 零 `BackdropFilter` 測試及 `phone player orientation scope` 巢狀引用計數與恢復測試。
  - 全套 `dart analyze` 零問題，完整測試 **619/619 全部通過**。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.11（2026-12-30）

**全平台／全形態（Windows／Linux／Android 平板／手機豎屏與橫屏）首頁頂欄全面引入與底部氣泡一致的非對稱拋物線引力收展曲線、推出第三代水晶清透毛玻璃質感，並完成已登入頭像與通知按鈕等面積實測確認（保留既有翻譯快取，`promptRevision = 11`）。**

- **全平台／全形態頂欄拋物線引力非對稱收展動效**（`floating_bubble_motion.dart`、`home/view.dart`）：
  - 新增純函數引力加速緩動 `_gravityEase(t)`（`0.35 * easeInOutSine + 0.65 * t^2.2`，起手溫和零斜率、末段受引力加速收尾）與 C¹ 連續鏡像拋物線垂直位移 `_parabolicTopDy(p, apexDip, liftDistance)`（`apex = 0.24`，前段微沉蓄力 `+4.5px`［減弱 `+2.5px`］，過頂點後失重轉向並受 `v^2.4` 引力加速上拋）。
  - 維持總時長 `280ms`（收合）／`300ms`（展開）（減弱動效 `150/165ms`），並保持兩側按鈕緊貼搜尋欄右緣的單一連貫同步動作：初段與末段演化速度呈現鮮明非對稱物理節奏，展開時反向呈「快落入場 → 頂點緩衝 → 柔和回彈」。
  - 同步套用至 `evaluateTopBar(...)`（豎屏）與 `evaluateWideTopBar(...)`（Windows／Linux／Android 平板／Android 手機橫置），並將寬螢幕 `Transform.scale` 對齊點統一為 `Alignment.topCenter`。
- **第三代水晶清透毛玻璃質感**（`glass_surface.dart`、`floating_navigation_bar.dart`、`custom_toast.dart`、`app_bar_ani.dart`、`bubble_tab_bar.dart`）：
  - 保留高清晰模糊半徑（`sigma 12 / 16 / 22`，緊湊上限 `14`），進一步將底色透明度壓至接近純淨透明玻璃（輕層 `0.10–0.15`／標準層 `0.13–0.18`／抬升層 `0.16–0.22`；濃郁檔再降至 `×0.78`，夾限 `0.08–0.32`），淡化頂部乳白霧層（`0.07–0.10`、漸層收斂至 `0.0–0.32`）並提亮切面邊框（淺色 `white@0.62`／深色 `white@0.26`／OLED `white@0.30`）。
  - 同步調透懸浮底欄選中膠囊（`0.42 / 0.48`）、`CustomToast` 模糊底色（`0.14–0.30`）、播放器控制列暗幕（`0x0A → 0x2C`）與毛玻璃 `BubbleTabBar` 選中滑塊（`0.78 / 0.84`）。
- **頭像與通知按鈕等面積確認**：
  - 經元件層與佈局實測確認：已登入無白框頭像與左側通知按鈕（`Border.all` 繪製於盒內）在豎屏（`42×42`）、平板／桌面（`38×38`）及手機橫置（`36×36`）均為**完全相等的圓形面積**，無需改動結構，並補齊渲染尺寸相等元件測試。
- **測試與驗證**（`topbar_morph_and_glass_test.dart`、`phone_landscape_and_translation_test.dart`）：
  - 毛玻璃通透度斷言收緊至 `alpha < 0.35`；新增豎屏與寬螢幕非對稱拋物線引力速度比斷言、等圓尺寸元件測試與 `apexProgress` 拋物線頂點測試。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.10（2026-12-30）

**讓首頁已登入用戶頭像去除外圈白色毛玻璃圓框並放大至與通知按鈕完全同面積大小，並加快首頁頂欄收合／展開動畫，使其收合與展開皆比下方三按鈕懸浮氣泡更早完成（保留既有翻譯快取，`promptRevision = 11`）。**

- **已登入圓形頭像同面積無白框**（`home/view.dart`）：
  - 為 `userAvatar(...)` 新增可選 `size` 參數，已登入態改以 `SizedBox(width: avatarSize, height: avatarSize)` 與 `NetworkImgLayer(width: avatarSize, height: avatarSize)` 完整填滿直徑。
  - 新增 `_HomePageState._avatarBubbleSlot(size: ...)`：已登入時直接渲染 `PressableScale` + `userAvatar(..., size: circleSize)`，**移除外圍 `_circleBubbleShell` 白色毛玻璃圓框**，使其圓形面積與左側通知按鈕完全一致（豎屏 `42×42`、平板／桌面 `38×38`、手機橫置 `36×36`）；未登入時仍保留毛玻璃圓鈕以維持圖示按鈕質感。
  - 統一套用至豎屏 `customAppBar()` 與寬螢幕／橫屏 `_wideUnifiedTopRow()`。
- **加快首頁頂欄收合／展開速度**（`floating_bubble_motion.dart`）：
  - 頂欄收合時長由 `540ms` 調快至 **`280ms`**（減弱動效 `260ms → 150ms`），展開時長由 `580ms` 調快至 **`300ms`**（減弱動效 `280ms → 165ms`），確保收合與展開皆早於下方三按鈕懸浮氣泡（`360/390ms`、減弱 `190/210ms`）完成。
  - 維持 `Curves.easeInOutSine` 圓滑連貫的左上斜滑收展曲線不變。
- **測試與驗證**（`topbar_morph_and_glass_test.dart`）：
  - 新增斷言確認頂欄完整與減弱動效檔位的收合／展開時長皆嚴格小於底欄懸浮氣泡。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.9（2026-12-30）

**將首頁頂欄收合／展開統一為單一連貫同步動作（邊收窄搜尋欄、邊與緊貼右側的通知與頭像一同向左上斜滑縮小上提，吃滿 `540/580ms` 完整時間窗口更圓滑自然），並修復由首頁點擊進入 `SearchPage` 後空輸入框首次調起虛擬鍵盤時游標不可見的 Hero 衝突 Bug（保留既有翻譯快取，`promptRevision = 11`）。**

- **首頁頂欄單一連貫同步收合／展開動畫**（`floating_bubble_motion.dart`、`home/view.dart`）：
  - 總時長維持 `540ms`（收合）／`580ms`（展開）（減弱動效 `260ms`／`280ms`），將舊版分段式的「先縮搜尋欄、再三鈕一起上抬」統一為**單一同步動作**，充分利用整個時間窗口並改用圓滑的 `Curves.easeInOutSine` 緩動（移除猛收猛展的 `easeInOutCubicEmphasized`）：
    - 提示文字於 `0.00 → 0.30` 柔和淡出；
    - 搜尋欄收縮 `searchShrinkT` 與合併 `mergeT` 完全鎖定於 `0.00 → 0.85` 同步圓滑完成；
    - 整體縮放 `clusterScale`（`1.0 → 0.56`）與上提位移 `dy`（`0 → -34px`，減弱動效 `-20px`）自第 0 幀同步平滑啟動，並將豎屏 `Transform.scale` 對齊點改為 `Alignment.topCenter` 緊隨 `slotHeight` 上收。
  - 重寫 `layoutTopBarButtons(...)`：通知鈴鐺與頭像每一幀都**緊貼搜尋欄右側**（間距由 `8.0` 平滑微收至 `6.0`），隨搜尋欄收窄自動整體水平置中，與同步上提合成為連貫流暢的左上斜向收合弧線（展開精準同步反向；完整支援 RTL 鏡像與未登入雙鈕對稱置中）。
  - 同步微調寬螢幕 `evaluateWideTopBar(...)` 淡出起點至 `0.40 → 1.00`，使寬螢幕／橫屏與豎屏具有一致的視覺節奏。
- **修復 `SearchPage` 空輸入框首次調起鍵盤時游標不可見**（`search/view.dart`）：
  - 根因定位：`SearchPage._buildSearchField()` 直接將含 `FocusNode`／`TextEditingController` 的 `TextField(autofocus: true)` 包裹於無 `flightShuttleBuilder` 的 `Hero` 內，轉場期間 Flutter 會在 Overlay 複製第二個共用同一控制器與焦點節點的 `TextField`，落地銷毀 shuttle 時切斷輸入連線並停止游標計時器，導致首次點擊空輸入框調起鍵盤時游標不顯示（需輸入字元才恢復）。
  - 新增輕量靜態 `Hero.flightShuttleBuilder`（僅繪製純毛玻璃提示膠囊，絕不複製 `TextField`／`FocusNode`／`TextEditingController`）。
  - 啟用 Hero 轉場時關閉 `autofocus`，改於路由動畫 `AnimationStatus.completed` 後經 `addPostFrameCallback` 校驗有效 `TextSelection`（無效則重置為 `collapsed(offset: text.length)`）再請求焦點。
  - 顯式設定 `showCursor: true`、`cursorColor`、`cursorWidth: 2.0`、`cursorRadius: Radius.circular(1.0)`、`textAlignVertical: TextAlignVertical.center` 與點擊 `onTap` 選區自癒保護。
- **測試與驗證**（`topbar_morph_and_glass_test.dart`、`phone_landscape_and_translation_test.dart`）：
  - 擴充 100 步逐幀連續性斷言：每一幀驗證 `msgLeft - (searchLeft + searchWidth)` 緊貼 `[5.9, 8.1]`、`avatarLeft - (msgLeft + c)` 與之對稱、`searchLeft` 單調遞增、`searchRight`／`msgLeft`／`avatarLeft`／`dy`／`clusterScale` 全數單調向左上收攏且單步寬度變化 `< 5.0px`。
  - 新增 `Hero transition keeps empty TextField cursor visible on landing` 元件回歸測試，驗證轉場結束後空輸入狀態下 `hasFocus == true`、`selection.isValid == true` 且游標 `showCursor.value == true`。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.8（2026-12-30）

**緊急修復搜尋頁 `SearchPage` 搜尋框消失、輸入內容不可見的嚴重問題，並徹底重構首頁頂欄收合／展開動畫（豎屏三段重疊編舞＋寬螢幕即時收合），實現絲滑連續、零折返、零卡頓的高級動效質感（保留既有翻譯快取，`promptRevision = 11`）。**

- **緊急修復搜尋頁 `SearchPage` 搜尋框消失（P0 嚴重問題）**（`glass_surface.dart`、`search/view.dart`）：
  - 根因定位：`SearchPage` 是全庫唯一仍在 `SimpleScaffold(extendBodyBehindAppBar: true)` 下直接於原始 `AppBar` 內掛載 `flexibleSpace: GlassSurface(child: const SizedBox.expand())` 的頁面。`SimpleScaffold` 以無界 `maxHeight` 佈局 `appBar`，導致整個頂欄與其中的 `TextField` 輸入框佈局異常並消失。
  - 為 `GlassAppBar` 新增可選 `shape` 參數（僅於非表現力風格下透傳），將 `SearchPage._buildAppBar` 全面切換至帶 `ConstrainedBox(maxHeight: preferredSize.height + topPadding)` 約束的 `GlassAppBar`。
  - 在 `SearchPage._buildSearchField` 明確設定 `style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 15)`、`hintStyle: TextStyle(color: theme.colorScheme.outline)` 與 `contentPadding: EdgeInsets.zero`，確保輸入文字與游標於毛玻璃膠囊內垂直居中且清晰可見。
- **首頁頂欄收合／展開動畫徹底重構**（`floating_bubble_motion.dart`、`home/view.dart`）：
  - 專用更充裕的編舞時長（豎屏與寬螢幕頂欄收合 `540ms`／展開 `580ms`，減弱動效 `260ms`／`280ms`；底欄懸浮氣泡預設時長維持不變）。
  - 重寫 `evaluateTopBar(...)` 為 C¹/C² 連續的重疊三段曲線：文字淡出 `0.00 → 0.18`、搜尋欄收縮 `0.00 → 0.34`（`easeInOutCubicEmphasized`）、三鈕合併 `0.16 → 0.54`（`easeInOutCubic`）、磁吸縮小收起 `collapseT` `0.48 → 1.00`（零斜率起步，徹底消除頭像二次頓挫），搭配柔和微蓄力（`+2.5px`）與平緩上提（`-38px`）及尾段淡出（`0.64 → 1.00`）。
  - 升級 `layoutTopBarButtons(..., collapseT)`：搜尋欄改為**中心錨定對稱向內收縮**並平滑滑至合併位（預設 `mergedGap = 8.0` 與 `spreadGap` 嚴格對稱，尾段隨 `collapseT` 磁吸至 `5.0`），徹底消除舊版「先向左縮、再猛地折返向右」的生硬尖點。
  - 新增寬螢幕專用 `FloatingBubbleMotion.evaluateWideTopBar(...)`，左上角三枚獨立圓形按鈕自 `p = 0.0` 起即平滑縮小上提淡出，消除起手凍結死區。
  - 效能與不變樹重構：將 `msgSlotChild`／`avatarSlotChild`／`searchIconChild`／`searchHintChild` 與寬螢幕左側三鈕預建於 `AnimatedBuilder` 外層並包裹 `RepaintBoundary`；`_buildMorphingSearchPill` 移除 `if (showTextArea)` 動態裝卸，改為 `ClipRRect`＋`Stack` 恆定結構；頂欄改以 `Visibility(maintainState: true, maintainAnimation: true)` 常駐，徹底消除展開首幀冷掛載卡頓。
- **測試與驗證**（`topbar_morph_and_glass_test.dart`）：
  - 更新階段里程碑測試，新增 100 步逐幀連續性防閃現斷言（`searchLeft` 單調遞增、`searchRight` 前半單調內縮、`avatarLeft` 單調左移、`clusterScale` 單調縮小、單步透明度無跳變、`evaluateWideTopBar` 自 `0.0` 即時移動）。
  - 新增 `SearchPage GlassAppBar regression` 元件測試，驗證 `SimpleScaffold(extendBodyBehindAppBar: true)`＋`GlassAppBar`＋`GlassSurface`＋`TextField` 可正常渲染、無例外且輸入文字 `'bilibili'` 清晰可見。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.7（2026-12-30）

**重構首頁上方搜尋欄與通知／頭像的三段式收縮合併收合動效、全面大幅提升全站毛玻璃通透感與透光質感，並新增按需下載的英文（肖伯納字母 `en-Shaw`）轉寫器與 `Noto Sans Shavian` 字體（保留既有翻譯快取，`promptRevision = 11`）。**

- **首頁頂欄三段式收縮→合併→收合編舞動效**（`floating_bubble_motion.dart`、`home/view.dart`）：
  - 收合時：左側搜尋欄先於 `0.00 → 0.22` 極速向內收縮為僅含置中放大鏡圖示的圓形按鈕（提示文字於 `0.00 → 0.12` 淡出）；隨即於 `0.16 → 0.36` 與右側通知鈴鐺、用戶頭像合併至水平中軸線（**中間消息鈴鐺嚴格居於畫面中軸線**；未登入雙鈕時對稱居中）；最後於 `0.34 → 1.00` 三枚按鈕一併等比縮小並沿鏡像拋物線上拋淡出，與底部三按鈕氣泡遙相呼應。
  - 展開時以同一純函數精準反向驅動：三枚按鈕先一起變大回彈，再由搜尋圓鈕展開為完整搜尋欄並將右側兩鈕平滑推回右側。
  - 新增純幾何定位函式 `layoutTopBarButtons(...)`（完整支援 LTR／RTL 鏡像與零溢位裁切），並將豎屏通知鈴鐺／頭像統一包覆為與寬螢幕一致的圓形毛玻璃氣泡。
- **全站毛玻璃通透質感徹底重調**（`glass_surface.dart`、`floating_navigation_bar.dart`、`custom_toast.dart`、`popup_menu.dart`、`app_bar_ani.dart`）：
  - 徹底消除過厚半透明霧面感：`GlassStyle.resolve` 底色透明度大幅下調為 **輕層 `0.22–0.30`／標準層 `0.28–0.36`／抬升層 `0.34–0.42`**（濃郁檔進一步通透至 `×0.86` 並放大模糊半徑，基礎 `sigma` 提升至 `12 / 16 / 22`，緊湊上限 `14`），改配亮白半透玻璃邊緣（淺色 `white@0.58`／深色 `white@0.24`／OLED `white@0.28`）與柔和高光漸層，清楚透出底下內容與影片封面色彩。
  - 移除 `FloatingNavigationBar` 覆寫的 `0.80 / 0.86` 不透明底色，改走真實透光 `GlassTier.elevated` 並調透選中膠囊底色（`0.62 / 0.72`）。
  - `CustomToast` 模糊態底色降至 `0.28–0.52`、`showStaticPositionMenu` 移除 `0.90` 覆寫與 Elevation 遮罩、`AppBarAni` 播放控制列減淡暗幕（`0x14 → 0x46`）保留更強視頻透光感（隱藏期仍零模糊開銷）。
- **按需下載英文（肖伯納字母 `en-Shaw`）轉寫器與字體**（`tool/build_transliterator_packs.py`、`packs/transliterators/v1/en_shaw_pack.zip`、`lib/services/ui_translate/shavian_converter/`、`transliterator_pack_manager.dart`、`app_font.dart`、`app_language.dart`、`language_search.dart`、`ui_translate_service.dart`、`theme_utils.dart`、`ai_setting/controller.dart`、`ui_translate/view.dart`、`about/view.dart`）：
  - 緊鄰 `English` 下方新增 `English (Shavian)`（`en-Shaw`，Unicode `U+10450–U+1047F`），採與拉丁維文／傳統蒙文完全一致的**零預裝按需下載包**架構（`en_shaw_pack.zip`，`879,402 bytes`，SHA-256 校驗，內含純正向 `shavian_pack.json.gz`、自 `woff2` 轉出的 `NotoSansShavian-Regular.ttf` 與完整 MIT／CMUdict／CC BY-SA 4.0／OFL 1.1 授權檔；絕不含反向詞典）。
  - 以純 Dart 完整移植 `shavian-transliteratar v0.2.0` 正向引擎（CMUdict＋LTS 規則＋數字讀法＋US/UK 音位層＋專名點 `·`），通過官方 §5 **全部 9 組驗收向量**與佔位符／URL／郵箱保護測試。
  - 動態透過 `FontLoader` 註冊 `Noto Sans Shavian` 並於「AI 翻譯」底部「離線轉寫器管理」自動提供第三列刪除管理（使用中不可刪，刪除後切回強制重下）。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.6（2026-12-30）

**完成全站／全平台／全形態毛玻璃 Batch 3–5（彈層／底表／彈窗／選單／Toast／分段控制項、二級與設定頁、影音與圖集沉浸 HUD），實現播放期零模糊開銷並統一全應用毛玻璃強度與純黑 OLED 對比（保留既有翻譯快取，`promptRevision = 11`）。**

- **毛玻璃 Batch 3 — 彈層、底表、彈窗、選單、Toast 與分段控制項**（`glass_surface.dart`、`app_modal.dart`、`custom_toast.dart`、`bubble_segmented.dart`、`popup_menu.dart`、`theme_utils.dart`）：
  - 新增 `GlassAppBar`（實作 `PreferredSizeWidget`），供二級與設定頁統一承接延伸內容捲動毛玻璃頂列；
  - `showExpressiveDialog` 遮罩模糊強度隨 `AppDesignConfig.glassIntensity` 動態調整（輕柔 `4.5`／標準 `6.5`／濃郁 `9.0`）；`showExpressiveBottomSheet` 於 `useBlur` 且未覆寫底色時改以 `BackdropGroup` + `GlassSurface(tier: elevated)` 統一渲染；
  - `CustomToast`、`LoadingWidget`、`NotifyWarning` 全面升級為 `GlassSurface(tier: elevated, showShadow: true)`；`BubbleSegmentedControl` 外軌道預設導入 `GlassSurface(tier: subtle)`；
  - `showStaticPositionMenu` 與 `theme_utils.dart` 的 `dialogTheme`／`bottomSheetTheme` 統一對齊毛玻璃色調、純黑 OLED 底色與頂部高光細邊。
- **毛玻璃 Batch 4 — 二級與設定頁**（`setting/view.dart`、`common_setting.dart`、`layout_motion_setting.dart`、`color_select.dart`、`font_setting.dart`、`ui_translate/view.dart`、`about/view.dart`、`fav/view.dart`）：
  - 為設定主頁、7 個子設定頁（含 `common_setting.dart` 共用殼層）、外觀與動效、主題與色彩、字體設定、AI 翻譯、關於與我的收藏統一導入 `BackdropGroup` + `extendBodyBehindAppBar` + `GlassAppBar`，並補齊頂部內距避免內容被頂列遮擋；
  - `history/view.dart` 與 `later/view.dart` 維持原生 `MultiSelectAppBarWidget` 多選頂欄確保狀態行為不回歸。
- **毛玻璃 Batch 5 — 影音與圖集沉浸 HUD**（`app_bar_ani.dart`、`pl_player/view/view.dart`、`quality_downgrade_bubble.dart`、`audio/view.dart`、`gallery_viewer.dart`）：
  - 影片／直播播放器上下控制列 `AppBarAni` 升級為影院級毛玻璃 HUD（模糊半徑 `7.2 / 10.0 / 12.0` 上限 `12.0`，配微弱亮面邊線），並於控制列隱藏（`controller.value <= 0.01`）時**完全跳過 `BackdropFilter`**（正常播放期零 GPU 模糊開銷），外層由 `BackdropGroup` 共享離屏渲染通道；
  - `QualityDowngradeBubble` 移除零散 `BackdropFilter(sigma: 16)`，改用統一 `GlassSurface(tier: elevated)`；
  - 音訊播放頁新增全螢幕封面模糊環境光背景（`ImageFiltered(sigma: 36)` + 主題遮罩；停用模糊時自動回退漸層）、`GlassAppBar`、控制面板 `GlassSurface(tier: standard)` 與 `showExpressiveBottomSheet` 播放清單；
  - 圖集檢視器 `_buildIndicator` 於表現力模式下改為置中毛玻璃膠囊計數器。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.5（2026-12-30）

**新增按需下載的拉丁維文（`ug-Latn`，ULY 2008 規範、LTR 非鏡像介面）、將傳統蒙文（`mn-Mong` 詞典＋`Noto Sans Mongolian` 字體，安裝包瘦身約 689 KB）一併改為按需下載包，並推出全站／全平台／全形態毛玻璃 Batch 1–2（設計底座＋核心導覽與一級頁面；保留既有翻譯快取，`promptRevision = 11`）。**

- **按需下載維吾爾拉丁文（`UEY → ULY`）轉寫器與 `ug-Latn` 語言支援**（`tool/build_transliterator_packs.py`、`packs/transliterators/v1/uey_to_uly_pack.json.gz`、`uyghur_uey_to_uly_converter.dart`、`app_language.dart`、`language_search.dart`、`ui_translate_service.dart`）：
  - 在語言選擇器中緊鄰傳統維文（`ug`）下方新增 `Uyghurche (Latin)`（`ug-Latn`），採 LTR 非鏡像排版，並附上藍色拉丁維文按需轉寫說明；
  - 採零預裝資料包解耦架構：App 內僅保留純規則解釋器，完整 ULY 2008 映射表（含阿/波同形字清洗、詞首/詞中 `ئ` 哈姆扎、雙字母消歧 `n’gh`/`n’g`/`z’h`、標點映射）、專名／縮寫大小寫保護與離線高頻 UI 詞表均自 `uey_to_uly_pack.json.gz`（`1,573 bytes`）動態載入；
  - 翻譯管線先由 AI 產出傳統維文再於本地即時轉為 ULY 2008（句首支援 `é→É`／`ö→Ö`／`ü→Ü` 大寫並保留 `{0}`、URL 與英文縮寫），並透過 `isStaleTranslation` 攔截殘留阿文／漢字。
- **傳統蒙文（`mn-Mong`）詞典與字體一併改為按需下載**（`packs/transliterators/v1/mn_mong_pack.zip`、`pubspec.yaml`、`lexicon_store.dart`、`mongolian_converter.dart`、`mongolian_ui_translations.dart`、`about/view.dart`）：
  - 將 `cyrl_to_mong_lexicon.json.gz`（`353,082 bytes`）與 `NotoSansMongolian-Regular.ttf`（`335,932 bytes`）打包為單一 `mn_mong_pack.zip`（`469,114 bytes`），自 `pubspec.yaml` 移除預裝資產與字體（安裝包淨省約 **689 KB**）；
  - 下載後由 Flutter `FontLoader` 動態註冊 `Noto Sans Mongolian` 並立即刷新主題；卸載後清空記憶體詞典索引與離線查表。
- **零二次確認平滑進度條直下彈窗與離線轉寫器管理**（`transliterator_pack_manager.dart`、`transliterator_download_dialog.dart`、`ui_translate/view.dart`、`main/view.dart`）：
  - 點選 `ug-Latn` 或 `mn-Mong` 時若本地缺包，立即彈出毛玻璃下載彈窗直接下載（多源 CDN 鏡像回退＋SHA-256 校驗＋`.tmp` 原子落盤，附平滑插值進度條與即時百分比；取消／失敗保留原語言不變）；
  - 冷啟動自動補檢當前語言轉寫包；
  - 在「AI 翻譯」設定頁最底部新增「離線轉寫器管理」卡片，顯示下載狀態與磁碟大小；**僅在未選用該語言時可點擊刪除**，刪除後再切回強制重新下載。
- **毛玻璃 Batch 1 — 設計底座**（`glass_surface.dart`、`app_design_config.dart`、`storage_key.dart`、`storage_pref.dart`、`layout_motion_setting.dart`、`simple_scaffold.dart`）：
  - 新增 `GlassSurface`、`GlassTier`（`subtle`／`standard`／`elevated`）、`GlassStyle` 與 `GlassOverlayScope`，動態派生自 `ColorScheme`（含純黑 OLED 專項適配與頂部鏡面高光描邊），並於設定頁「氣泡毛玻璃效果」下新增三檔「毛玻璃強度」（輕柔／標準／濃郁）；
  - 為 `SimpleScaffold`／`ScaffoldLayout` 擴充 `extendBodyBehindAppBar`，並為 `RefreshIndicator`／`RefreshLayout` 補齊 `edgeOffset` 支援。
- **毛玻璃 Batch 2 — 核心導覽與一級頁面**（`floating_navigation_bar.dart`、`bubble_tab_bar.dart`、`home/view.dart`、`main/view.dart`、`rcmd/view.dart`、`hot/view.dart`、`live/view.dart`、`rank/view.dart`、`rank/zone/view.dart`、`pgc/view.dart`、`dynamics/view.dart`、`dynamics_tab/view.dart`、`mine/view.dart`、`search/view.dart`、`member/view.dart`）：
  - 統一使用 `BackdropGroup` + `BackdropFilter.grouped`（降低 Skia 離屏模糊開銷）覆蓋全形態首頁頂列與 5 個分頁、懸浮氣泡底欄、回退側欄、動態、我的、搜尋與 UP 主頁；滾動列表卡片本體維持無模糊高質感設計。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.4（2026-12-30）

**修復 UP 主個人頁切換按鈕同譯碰撞、全面補齊過去多版本遺漏的 AI 翻譯字串、新增 Android 手機橫置全量適配，並實現全平台頂部操作列與底部氣泡同步鏡像拋物線收合／展開（保留既有翻譯快取，`promptRevision = 11`）。**

- **UP 主個人頁切換按鈕消歧與響應式刷新**（`ui_translate_service.dart`、`member/controller.dart`、`member/view.dart`、`user_info_card.dart`）：
  - 在 `_pinnedTranslations` 釘住 10 語 `'主页'`／`'动态'`／`'投稿'` 短譯（例：日文 `ホーム`／`フィード`／`投稿`、英文 `Home`／`Feed`／`Uploads`、韓文 `홈`／`피드`／`업로드`、繁中 `主頁`／`動態`／`投稿`），徹底消除「動態／投稿」同譯碰撞與「主頁」截斷；
  - UP 主頁 Tab 列與 `UserInfoCard` 頂層 `Obx` 訂閱 `UiTranslateService.to.revision`，非同步譯文到位後即時更新；錯誤回退 Tab 改存原文避免雙重 `uiTx`；
  - 補接官方認證標題、公告欄、統計 Toast、預約彈窗文案的 `uiTx`，充電／大航海改用完整模板 `uiTxP('{0}人为TA充电', ...)`／`uiTxP('{0}人加入大航海', ...)`。
- **過去多版本新增未譯文字全面徹查與補接**（17+ 檔）：
  - 設定與工具：`danmaku_merge_setting.dart`（4 條相似度說明）、`setting/models/model.dart`（已屏蔽人數 `uiTxP`）、`style_settings.dart`（縮放比例與過渡動畫副標題）、`logs.dart`（日誌開關提示）、`sponsor_block_server_store.dart`（地區標籤）；
  - 播放器與影片：`header_control.dart`（副字幕間距與背景不透明度）、`header_mixin.dart`（彩色／進階、畫面參數與音訊延遲）、`video/view.dart`（互動影片選項響應式翻譯）、`reply_reply/tree.dart`（`ReasonType.desc` getter）、`video_popup_menu.dart`（dislike 提示與拉黑確認彈窗）；
  - 社群、登入與無障礙：`mine/controller.dart`（無痕模式說明）、`login/view.dart` 與 `login/controller.dart`（隱私聲明與全部登入／驗證錯誤 Toast）、`rich_node_panel.dart`（動態「全文」）、`at_me/view.dart` 與 `reply_me/view.dart`（消息範本）、`pgc/view.dart`（最近追番／追劇）、`opus_content.dart`（錯誤提示）與 `home/view.dart`（無障礙標籤）。
- **Android 手機橫置全量適配**（`layout_metrics.dart`、`storage_key.dart`、`storage_pref.dart`、`home/view.dart`、`floating_navigation_bar.dart`、`rcmd/view.dart`、`dynamics/view.dart`、`dynamics_tab/view.dart`、`mine/view.dart`、`video/view.dart`）：
  - 新增 `AppLayoutMetrics` 精準識別手機橫置（`width >= 600 && height < 500 && shortestSide < 600`）；
  - Android 手機預設開啟橫置並透過 `phoneHorizontalMigrated` 進行一次性升級遷移（後續手動關閉不覆寫），`fullScreenMode` 維持手機全屏自動旋轉；
  - 沿用平板統一氣泡介面並自動收緊垂直尺寸：頂列按鈕 `36px`、懸浮底欄 `52px`（圖示 `20px`／字號 `11px`／動態槽寬 `84..124px`）、資訊流底部留白 `76px`、動態頁頂部 UP 主欄自動左置且頂欄 `44px`、我的頁改為個人資訊卡＋快捷列左右並排、影片頁橫置分欄保護右側最小寬度 `240dp`。
- **全平台頂部操作列與底部三按鈕氣泡同步拋物線收合／展開**（`floating_bubble_motion.dart`、`home/view.dart`、`main/controller.dart`）：
  - 新增 `FloatingTopBarFrame` 與 `FloatingBubbleMotion.evaluateTopBar(...)`，共用底部氣泡關鍵影格（`0.24` / `0.34` / `0.56`），初段微沉蓄力、後段上拋淡出，展開時鏡像回彈；
  - 手機直屏整列搜尋框（佔位文字同步淡出）＋通知鈴鐺＋頭像、寬螢幕（Android 平板／手機橫置／Windows／Linux）左側 3 顆圓形氣泡按鈕組，與底部懸浮氣泡完全同步；桌面滾輪活動同步更新 `showTopBar` 與 `barOffset`。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.3（2026-12-29）

**修正寬螢幕左上角圓形按鈕位置與消息鈴鐺置中、加速平板與桌面冷啟動首頁載入、最佳化「動態取色／色彩自動輪換」切換及全應用多動畫聯動流暢度，並導入字幕與彈幕 5 項翻譯提速（保留既有翻譯快取，`promptRevision = 11`）。**

- **寬螢幕頂列圓形按鈕對齊與鈴鐺置中修正**（`home/view.dart`）：
  - 為 Android 平板、Windows 與 Linux 統一氣泡頂列加上響應式左側留白（`width >= 900` → `left: 28`、`right: 24`；否則 `left: 20`、`right: 16`），並將三顆按鈕間距從 `8` 調整為 `10`；
  - `msgBadge(..., compact: true)` 收緊為 `padding: EdgeInsets.zero`、`36×36`、`iconSize: 20` 與微調紅點錨點，徹底修正消息鈴鐺在各平台寬螢幕上的偏心問題；
  - 統一搜尋、關閉與未登入頭像按鈕尺寸為 `36×36`／`20px`，移除未登入頭像多餘的內層底色。
- **平板與桌面冷啟動首頁載入提速**（`feed_cold_start.dart`、`feed_next_page.dart`、`rcmd/controller.dart`、`main.dart`、`login_utils.dart`、`webview/view.dart`、`geetest_webview_dialog.dart`）：
  - `FeedColdStart` 與 `FeedNextPage` 支援在飛預取請求追蹤與接續（`takeOrAwait`），避免首頁與預取重複發包；
  - 寬螢幕 `RcmdMode.app` 首屏依欄數並行拉取第 `0+1` 頁並按 `aid` 去重（`RcmdMode.web` 自動提升至 `ps: 30`），封面預取數量隨欄數動態擴展（`10..28`）；
  - Windows 端移除 `runApp()` 前阻塞的 `WebViewEnvironment.getAvailableVersion()`／`create(...)`，改為 `addPostFrameCallback` 延遲單例初始化並在呼叫處按需等待。
- **「動態取色／色彩自動輪換」切換流暢度專門最佳化**（`color_select.dart`、`switch_item.dart`）：
  - 預熱 `MyApp.initPlatformState()`、加入防連點鎖 `_checkingDynamicColor`、快取 15 色塊與頂部 3 預覽 `ColorScheme`，並以 `RepaintBoundary` 隔離展開子面板與色塊群組；
  - `SetSwitchItem` 改為第 0 幀樂觀翻轉 `setState` 再非同步寫入儲存，消除點擊卡頓。
- **全應用多動畫聯動流暢度統一治理**（`smooth_transition_scheduler.dart`、`style_settings.dart`、`font_setting.dart`、`ai_setting/controller.dart`、`ui_translate/view.dart`、`layout_motion_setting.dart`、`bubble_segmented.dart`、`pressable_scale.dart`）：
  - 新增 `AppTransitionScheduler` 統一合幀／防抖 `Get.updateMyAppTheme()`、`Get.changeThemeMode()` 與 `Get.forceAppUpdate()`（頁面 `dispose()` 自動 `flushAll()`），避免開關動畫進行中同時觸發整棵應用重建；
  - 介面翻譯設定頁改用局部 `StatefulBuilder` + `RepaintBoundary` 取代整頁 `setState`，並為 `BubbleSegmented`、`_SectionCard` 與 `Switch` 補齊繪製邊界隔離；行動端跳過 `PressableScale` 閒置的 `AnimatedContainer` 矩陣配置。
- **字幕與彈幕翻譯 5 項提速**（`ui_translate_service.dart`、`subtitle_translate_service.dart`、`subtitle_translation_job.dart`、`video/controller.dart`）：
  - 播放期字幕與彈幕預翻譯啟用 `fastLane: true`（`auto` 檔直達實測最快的 `Index-Translate-2B`），避免靜默升檔至 `9B`/`35B` 拖慢開播；
  - 新增 `initialChunkSize: 8` 起播微塊策略：僅將播放位置所在分塊拆分為 `<= 8` 句的微塊（其餘維持 `20` 句），兼顧起播覆蓋與背景吞吐，並完整相容無 `chunkRanges` 的舊版檢查點；
  - `_translateBuiltinSubtitleBatch` 改用 `parseBuiltinBatchJson` 局部 JSON 救援，僅重翻無效／空缺槽位，不再因單行異常丟棄整批；
  - 播放期首個微塊改走 `AiStreamPool.interactive`（12 條連線池）與 `12s` 超時，彈幕預翻譯同步收緊為 `fastLane: true` + `12s` 超時。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.2（2026-12-29）

**新增光譜「色彩自動輪換」（預設開啟、冷啟動／熱返回換色、1–100 步循環、「永不重複」與色塊重按重置起點），並統一 Android 平板、Windows 與 Linux 寬螢幕 PiliBabel 新版氣泡介面與桌面滑鼠滾輪拋物線動效（保留既有翻譯快取，`promptRevision = 11`）。**

- **主題與色彩：「色彩自動輪換」**（`ThemeColorRotationService`、`color_select.dart`、`main.dart`）：
  - 預設開啟（若舊用戶已顯式開啟「動態取色」且未手動設定本開關，則保留關閉），與「動態取色」互斥；
  - 冷啟動於 `runApp` 前同步推進一步（零首幀閃色），熱返回透過全域永久 `WidgetsBindingObserver` 僅在 `paused`／桌面端 `hidden` → `resumed` 時推進（忽略 `inactive → resumed` 與畫中畫）；
  - 展開式子選項：「永不重複」開關（預設關閉；關閉時滿步數精準回到原起點色，開啟後以黃金分割共軛步長結合微幅彩度／明度調製回到相近色且長期不重複）、「每輪循環步數」整數輸入（`1–100`，預設 `50`）與起點狀態指示條；
  - 15 色塊精準狀態機：手動點擊其他色塊（或未輪換開的當前色塊）自動關閉輪換並選中該色；重新開啟輪換後以該色為新起點；開啟輪換且已輪換離所選色塊時，再次點擊該色塊會立即切回該色作為新起點並維持輪換開啟。
- **全平台寬螢幕統一新版氣泡介面（方案 B）**（`main/view.dart`、`home/view.dart`、`floating_navigation_bar.dart`）：
  - 在 `PiliBabel` 風格且啟用懸浮底欄時（未強制 `Pref.useSideBar`），Android 平板橫屏、Windows 與 Linux 統一改用置中底部懸浮氣泡導航，移除左側欄釋放空間，首頁影片流自然擴展為 6 列；
  - 寬螢幕頂列整合為單行：左側三個獨立 `38px` 圓形氣泡小按鈕（頭像、消息紅點、搜尋），中間對齊 `BubbleTabBar`，無邊框桌面端右側保留圓形關閉視窗按鈕並確保 `DragToMoveArea` 不攔截點擊；
  - 懸浮底欄改為按當前語言最長標籤動態計算槽位寬度，完整容納日文 `トップページ` 等較長譯文（圖示在上、文字在下）；
  - `PiliPlus` 原風格或手動開啟側欄的回退模式下，平板側欄亦收窄並改為 `NavigationRail` 圖示在上、文字在下。
- **桌面滑鼠滾輪拋物線收合／停滾展開**（`common_page.dart`、`main/controller.dart`、`floating_bubble_motion.dart`）：
  - Windows 與 Linux 桌面端在滑鼠滾輪**下滑或上滑**時，立即觸發底欄拋物線收合動畫；停止滾動 `350ms` 後自動沿拋物線展開；修正重複滾動訊號導致收合動畫重置的細節，並將 `Pref.hideBottomBar` 預設改為 `true`。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.1（2026-12-29）

**首頁推薦流「上次看到這裡，點擊刷新」改為橫向細氣泡分隔條並接入響應式翻譯，同時換新全部 45 語 README 頂部示範截圖（保留既有翻譯快取，`promptRevision = 11`）。**

- **首頁下拉刷新分隔條改版**（`RcmdLastSeenDivider`、`rcmd/view.dart`）：
  - 將原本佔據一整張影片卡片網格位的空白提示卡片，改為透過 `SliverMainAxisGroup` + `SliverToBoxAdapter` 橫跨影片流的**橫向細膠囊氣泡分隔條**（兩側配細線），不再佔用影片網格位並消除奇數新影片時的舊影片錯位；
  - 兼容 `PiliBabel`／`PiliPlus` 雙風格、彈性按壓回饋、平滑下滑讓位動畫與窄屏超長譯文自動省略。
- **補齊響應式 UI 翻譯與預熱**（`rcmd/controller.dart`、`prewarm_strings.dart`）：
  - 文案統一為單行 `「上次看到這裡，點擊刷新」`（源鍵 `'上次看到这里，点击刷新'`），以 `Obx` 訂閱 `UiTranslateService.to.revision`，非同步譯文到位或切換語言時即時重新整理；
  - 加入 `PrewarmStrings` 預熱清單並於推薦流首屏開啟 `savedRcmdTip` 時提前 `precache`。
- **更新 45 語 README 頂部示範截圖**：
  - 以新版英文／中文／日文三組共 9 張截圖替換 `assets/screenshots/readme_{en,zh,ja}_{home,dynamics,mine}.jpg`（`600×1333` RGB JPEG），各語種 README 所對應的截圖語言版本維持完全一致。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.13.0（2026-12-29）

**全平台品牌圖示全面換新（`C5-5D` 銳鋒五層新月螺旋巴別塔）：保留標誌性 `#000000 → #3A6DA2` 黑藍漸層與既有居中比例，徹底取代舊版橋洞塔與歷史綠色 `P` 圖示（保留既有翻譯快取，`promptRevision = 11`）。**

- **核心品牌圓標與桌面包裝**（`512×512` RGBA 圓形）：
  - 更新 `assets/images/logo/logo.png` 與 `assets/images/logo/desktop/logo_large.png`，同步覆蓋全部 **45 語 README 封面**、**動態頁左上角「全部」頭像**（`up_panel.dart`）、**關於頁**（`about/view.dart`）、**分享／儲存面板角標**（`save_panel/view.dart`），以及 **Linux `.deb`／`.rpm`／`.AppImage` 桌面與托盤圖示**。
- **Windows / macOS / iOS 封面圖示**：
  - 重新匯出 7 幀（`16→256px`）多解析度 RGBA 圓角方標 `windows/runner/resources/app_icon.ico` 與 `assets/images/logo/ico/app_icon.ico`（同步涵蓋 exe 圖示、視窗標題列、安裝程式與系統托盤）。
  - 全面替換 **macOS** `AppIcon.appiconset`（7 份，`84%` HIG 居中圓角方標）與 **iOS** `AppIcon.appiconset`（21 份，無透明通道滿幅 `RGB` 正方形，清理舊綠 `P`）。
- **Android 自適應向量、通知／靈動島與傳統圖示**：
  - 更新 `ic_launcher_foreground.xml`（5 段純白 `#FFFFFFFF` 獨立向量路徑，維持 `ic_launcher_background.xml` 固定黑藍漸層且不設 `<monochrome>` 防止系統染色）；
  - 更新 `ic_notification_icon.xml`（`24dp` 放大加粗純白五層塔，替換舊綠 `P`，覆蓋狀態列、後台媒體通知與 Android 16+ 靈動島／即時活動通知）；
  - 更新 `ic_launcher-playstore.png` 與 `mipmap-{mdpi..xxxhdpi}/ic_launcher.png`（6 份 RGBA 圓角方標）。
- **Android / iOS 啟動頁清理**：
  - 全面替換 Android 亮／暗色 `drawable*-*/splash.png`（10 份）與 iOS `LaunchImage.imageset`（6 份），以透明底居中圓形新標取代歷史綠色 `P`。
- **相容性與快取**：`promptRevision` 維持 `11`，既有翻譯快取完整保留；`flutter: 3.47.2` 鎖定不變。

## 3.12.5（2026-12-29）

**統一 AI 影片總結入口（方案 A）：預設啟用 B 站官方免費 AI 總結，整合自訂 OpenAI 相容 AI 對話於同一面板，補齊多語翻譯與引導，並合併收斂設定頁（保留既有快取，`promptRevision = 11`）。**

- **預設開啟統一 AI 入口並整合雙模式切換**：
  - `Pref.enableAiChat` 預設改為 `true`；影片詳情頁操作欄 `AI` 按鈕成為唯一預設入口（啟用時隱藏重複的 `_aiBtn` 小圖示，長按卡片選單同步放寬支援 `Pref.enableAiChat || Pref.enableAi`）。
  - `AiChatPage` 標題列下方新增 `BubbleSegmentedControl<AiSummaryMode>`（`官方總結`／`AI 對話`），未設定自訂 API 且無對話記錄時預設進入免費官方總結；已設定自訂 API 或已有對話時進入 `AI 對話` 並支援一鍵切換。
- **補齊 B 站官方免費總結狀態機與多語翻譯**：
  - `AiChatController` 整合 `AiOfficialSummaryState` 狀態機（`idle`／`loading`／`success`／`notLoggedIn`／`processing`／`unsupported`／`error`），複用 `UgcIntroController.aiConclusionResult` 快取，並新增 `clearChatMessagesOnly()` 確保重置對話不誤清官方總結快取。
  - `AiConclusionPanel` 將 `res.summary`、`item.title`、`part.content` 全數接入 `uiTx(...)` 並響應 `UiTranslateService.to.revision` 即時重繪；補強安全時間戳跳轉（`heroTag`／`onSeek`）與純文字格式化 `formatPlainText` 供一鍵複製。
  - 官方模式提供複製、重新整理、登入引導、底部「去配置」／「切換到 AI 對話繼續追問」操作列；未配置自訂 API 切至 `AI 對話` 時顯示 Material You 引導卡片。
- **設定頁合併與文案優化**：
  - 移除 `extra_settings.dart` 中重複易混淆的「啟用AI總結」開關，僅保留單一「AI 影片總結」入口並依狀態動態顯示副標題；
  - `AiSettingPage` 總開關更名為「啟用 AI 影片總結」，並新增目前接口狀態卡片（預設 B 站官方免費總結／自訂接口狀態）；同步補齊 `PrewarmStrings`。
- **驗證與發版**：`dart analyze --fatal-infos` 零新增問題、全量測試通過、45 語 README 與 `.github/release-notes.md` 同步完成（`promptRevision = 11` 不變）。

## 3.12.4（2026-12-29）

**介面細節翻新、切換動效最佳化與零白名單雙層安卓靈動島／即時活動適配：移除主題頁遺留底欄、修復風格切換卡頓閃現、更換更直觀的設定圖示、新增首頁下拉刷新極速氣泡動畫、徹底重構降畫質彈窗，並實作雙層零白名單 Android 即時活動（保留既有快取，`promptRevision = 11`）。**

- **移除「主題與色彩」底部遺留舊版底欄**（`color_select.dart`）：刪除底部未翻譯的靜態 `NavigationBar` 預覽與多餘匯入。
- **修復 `PiliBabel ⇄ PiliPlus` 雙向切換卡頓與閃現**：
  - `BubbleSegmentedControl` 新增 `alwaysAnimate`，切入經典風格時滑塊膠囊仍保持 `280ms` 平滑彈性滑移；
  - `AppDesignConfig.setStyle` 支援 `notifyTheme: false` 延遲套用全域主題，`LayoutMotionSettingPage` 於滑塊與 `_SectionCard` 圓角／背景／邊框 `AnimatedContainer` 變形完成後（`300ms`）再套用全域主題，退出頁面時自動兜底刷入；並修正 `AnimatedContainer` 與 `Material` 巢狀順序避免 `SwitchListTile` 斷言異常。
- **更換「佈局風格與動效」左側圖示**：設定列表與設定搜尋均改用更直觀的 `Icons.dashboard_customize_outlined`；次頁面「介面動效級別」標題圖示改為 `Icons.animation_rounded`。
- **首頁下拉刷新極速氣泡過渡**（零額外等待時間）：
  - `StaggeredEntrance` 新增零 `Timer` 的 `EntranceStyle.bubblePop`（第 0 幀即掛載卡片並併發載入封面，`210ms` 彈性縮放 `0.84 → 1.0`＋輕微錯峰）與 `EntranceStyle.shiftDown`（被頂下的舊卡片與「上次看到這裡」卡片保持不透明平滑下滑讓位 `200ms`）；
  - `RcmdController` 維護 `refreshEpoch`／`lastInsertedCount`，精簡／關閉／`PiliPlus` 原風格下自動收斂或零開銷直出。
- **重構網路不佳降畫質彈窗為統一 Material You 懸浮氣泡**（`quality_downgrade_bubble.dart`）：24px 大圓角氣泡、可選毛玻璃、彈性進出、圓形網路圖示、膠囊按鈕＋`PressableScale`、底部 `2.5px` 10 秒倒數條、`Wrap` 防譯文截斷與 `Obx` 譯文熱更新，含 tag 去重防堆疊與 `PiliPlus` 原風格回退。
- **零白名單雙層 Android 靈動島／即時活動適配**（涵蓋 Pixel、三星 Now Bar、小米超級島、OPPO 流體雲、榮耀靈動膠囊與舊版回退）：
  - **Layer A（媒體播放 `MediaSession` 強化）**：`audio_handler.dart` 補齊 `album`／`displayTitle`／`displaySubtitle`、唯讀同步譯文標題（`txCachedOnly`）、Android CDN `.webp → .jpg` 封面相容轉換，並在播放器與「聽視頻」頁即時同步播放倍速（`onSpeedChange`）。
  - **Layer B（Android 16+ 原生 `Notification.ProgressStyle`）**：新增 `POST_PROMOTED_NOTIFICATIONS`、`LiveUpdateHelper.kt` 與 `LiveUpdateService`（`500ms` 節流與簽章去重），將快取下載／本地下載與後台 AI 字幕翻譯進度原生推進系統即時更新膠囊（Android 7.0–15 自動回退標準進度通知），並於「佈局風格與動效」新增安卓專屬開關「靈動島與即時活動通知」。
- **快取與驗證**：`promptRevision` 維持 `11`，既有翻譯快取完整保留。

## 3.12.3（2026-12-28）

**收尾介面翻譯最佳化並擴展二級頁面覆蓋：清零全站殘留動態插值 `uiTx`、修正預熱批次除數、將尾部標題預譯擴展至搜尋／投稿／相關推薦／動態流，並將富文本合段佔位符翻譯擴展至動態轉發列表與專欄圖文（保留既有快取，`promptRevision = 11`）。**

- **動態插值與排程小項收尾**：
  - 將最後 3 處跨行寫法的動態插值 `uiTx` 遷移至參數化 `uiTxP`（`danmaku_rule.dart` 彈幕規則無法處理提示、`download/view.dart` 「全部視頻」分頁標籤、`header_control.dart` 目前解碼格式），經括號平衡的跨行掃描確認 `lib/` 內真實動態插值呼叫清零。
  - 修正 `_pumpWorkers()` 純預熱分支誤用可見批次大小（6）計算所需 worker 數，改用預熱批次大小（8），避免多拉起空轉 worker。
- **尾部標題預譯擴展至二級頁面**（均為低優先級預熱佇列，不佔用可見內容吞吐）：
  - 搜尋結果（綜合／影片／專欄）、UP 主投稿（含載入更多僅預譯新增分頁）、影片頁相關推薦與動態資訊流。
  - 中文關鍵詞搜尋沿用「按原文顯示」守衛，不發起多餘翻譯；動態流僅預譯與畫面實際請求完全一致的快取鍵（純文本描述與標題），避免寫入無法命中的合段模板鍵。
- **富文本合段翻譯擴展**：
  - 動態轉發列表與專欄／圖文正文（段落、引用、標題、清單）接入 `RichTextTranslationMerger`：連續內聯組件摺疊為佔位符、支援目標語序重排、`RichBreakSegment` 隔離內嵌圖片網格；程式碼區塊與 LaTeX 公式維持原樣不翻譯；轉發作者名改走次可見佇列。
- **文件同步**：45 語 `README*.md` 的技術架構段落（引擎檔位與熔斷、微批 JSON、連續 Worker 池與四級佇列、彈幕預譯連線池隔離）同步至目前實作，並新增 `3.12.3` 更新摘要。
- **快取與驗證**：
  - `promptRevision` 維持 `11`，既有翻譯快取完整保留。
  - 全量 `flutter test --no-pub` 通過；改動檔案 `dart analyze --fatal-infos` 無新增問題；45 語 `README*.md` 全量校驗通過。

## 3.12.2（2026-12-28）

**全面最佳化介面翻譯排程與吞吐（P0–P3）：根治首頁下滑約 20 秒停頓，將內建引擎吞吐提升約 5 倍，清零全站動態插值快取穿透，新增評論／動態富文本合段佔位符翻譯，並物理隔離彈幕預譯連線池與並發限流（保留既有快取，`promptRevision = 11`）。**

- **核心排程器重構（P0）**：
  - `PeriodicEventCoalescer` 真節流：`revision` 刷新的尾隨 700ms 防抖改為固定 250ms 週期節流，連續收到譯文時穩定漸進刷新，不再被餓死。
  - 連續流水線 Worker 池 + 四級有界 LIFO 佇列：移除 20 條 `Future.wait` 整窗 `_busy` 鎖，改為空閒即拉取、逐塊 `CancelToken` + 獨立看門狗、在飛去重（`_inFlight`）；可見主佇列（標題／正文／UI，上限 96、最新渲染優先）> 次可見佇列（`uiTxWide` 暱稱，上限 96）> 預熱佇列（上限 300，最多佔 10 路中的 3 路）；防抖收緊至 `100ms`。
  - `auto` 實時 UI 策略與首錯救援：內建 UI 接收逾時收緊至 `10s`，`auto` 模式下實時介面直連高速 `Index-Translate-2B`（手動鎖定 `9B`/`35B` 維持生效）；背景高檔探活改為完整句且逾時 `4s`；非 `2B` 模型首次遇瞬時錯誤／逾時立即以 `2B` 單次救援。
- **吞吐提升與資訊流預譯（P1）**：
  - 內建微批 JSON（可見 6 條／預熱 8 條／請求）：新增 `parseBuiltinBatchJson` 與 `_translateBuiltinUiBatch`，整批格式異常自動 4 路並發回退單條模板，個別槽位異常僅單條補翻。
  - 推薦流與熱門流尾部標題預譯：`UiTranslateService.precache` 支援傳入 `UiTextWidth`；`RcmdController`（含下一頁預取 `skip: 0`）與 `HotController` 自動將螢幕下方標題排入低優先級預熱佇列。
- **動態插值治理與非同步落盤（P2）**：
  - 修復 `uiTxPAsync` 為「先翻譯模板再回填參數」；全站遷移 **201 處**動態插值 `uiTx` 呼叫至參數化 `uiTxP`（剩餘掃描僅 2 行註解與 1 處字面量 `\$` 提示），避免計數器／時間戳／例外訊息穿透快取。
  - 移除 worker 熱路徑同步全表 `_persist()`，改為 `_cacheDirty`／`_queryCacheDirty` 髒標記 `4s` 防抖寫盤，並於 `MainApp` 切後台／退出生命週期強制落盤。
- **富文本合段翻譯與彈幕管線隔離（P3）**：
  - 新增純 Dart `RichTextTranslationMerger` 並接入評論（`reply_item_grpc.dart`）與動態（`rich_node_panel.dart`）：連續不可譯組件摺疊為單個佔位符、支援語序重排、`RichBreakSegment` 隔離內嵌圖片網格、佔位符丟棄或重複時安全回退原順序。
  - `AiChatService` 物理隔離 `interactive`（12 連線）與 `background`（6 連線）串流連線池；新增全域 `AsyncSemaphore` 限流與失敗冷卻追蹤；新增 `txCachedOnly` 同步唯讀查表供活體彈幕渲染與原位換文（絕不污染 UI 主佇列）；播放頁預譯改為 `3s` 步長 + `100ms` 桶完整掃描，分段載入改為增量送翻。
- **快取與驗證**：
  - `promptRevision` 維持 `11`，既有翻譯快取完整保留。
  - `dart analyze --fatal-infos` 所有 P0–P3 改動檔案 **0 error / 0 warning / 0 新增 info**；全量 `flutter test --no-pub` **523/523** 通過；45 語 `README*.md` 全量校驗通過。

## 3.12.1（2026-12-28）

**根因修復更新檢查器多項可靠性與競態缺陷：縮減請求體積、移除背景覆查誤關彈窗問題、新增免 REST 配額網頁重定向回退、縮短回前台節流，並補齊語意化預發佈版本比較（保留既有快取，`3.12.1+6605`）。**

- **縮減包體並放寬逾時**（`lib/http/api.dart`、`lib/utils/update.dart`）：
  - `Api.latestApp` 改為 `.../releases?per_page=10`，避免單次拉取 30 條完整說明（約 560 KB → 約 26 KB gzip）；補齊 `accept: application/vnd.github+json` 並將 Dio 逾時自 `4s` 放寬至 `10s`。
- **根除啟動 10 秒二次覆查誤關彈窗競態**：
  - 僅手動檢查更新時執行 `SmartDialog.dismiss()`，背景自動檢查絕不關閉已彈出對話框；新增在途去重（`_isAutoChecking`），並在首輪自動檢查成功或已提示後跳過多餘的 10 秒強制覆查。
- **GitHub `403/429` 限流止損與免配額網頁回退**：
  - 偵測到 `HTTP 403`／`429` 立即中止剩餘重試，避免繼續消耗出口 IP 配額；穩定版頻道於 API 無資料時改為併發探測 `/releases/latest` 的 `HEAD` 重定向 `Location` 提取最新正式版標籤。
- **縮短節流並完善版本比較**：
  - 回前台自動檢查冷卻窗口自 `30` 分鐘縮短至 `15` 分鐘。
  - `Update.compareVersion` 支援語意化預發佈排序（`dev < alpha < beta < preview < pre < rc < 正式版`），同時保留 Android commit 短雜湊與同版號相等的既有規則。
- **快取與驗證**：
  - `promptRevision` 維持 `11`，既有翻譯快取完整保留。
  - `flutter analyze --no-pub` 改動檔案 **0 issues**；全量 `flutter test --no-pub` **502/502** 通過（新增 `test/utils/update_check_test.dart`）；45 語 `README*.md` 全量校驗通過。

## 3.12.0（2026-12-28）

**正式重大更新：全面重構 Material You（M3 Expressive）氣泡介面風格與全域動效系統，完整保留既有 Material You 色彩主題體系與全部功能；新增懸浮氣泡底欄拋物線物理變形、「佈局風格與動效」設定與首裝低配自適應調整、全站譯文版面擴展聯動，並納入冷啟動帳號適配器修復與嚴格預發佈更新隔離（保留既有快取，`3.12.0+6604`）。**

- **Material You（M3 Expressive）氣泡介面與全域動效重構**：
  - 建立統一設計與動效 Token 體系（`design_tokens.dart`、`motion_tokens.dart`），全面翻新膠囊搜尋列、`BubbleSegmentedControl`、膠囊分頁列 `BubbleTabBar`、大圓角彈窗／底抽屜與分組氣泡設定卡片。
  - 全站導入觸覺微互動（`BouncyTap` 彈性按壓回饋、頁面／彈窗／清單過渡動畫），不改動既有 Material You 動態取色與自訂主題色彩系統。
- **懸浮氣泡底欄（預設開啟）與拋物線物理變形**：
  - 向下捲動時氣泡由兩側向中間收合並略微上揚至無形牆頂點，隨後加速下墜；向上捲動以精確鏡像回彈展開回全寬。
  - 單層統一連續變形：圖示自第 0 幀起與氣泡 1:1 同步連續縮放（無突變、無雙影）；文字於收合起步立刻上收進圖示處，展開過半後再向下自然展開。
  - 選中高亮改採歸一化分頁下標 `TweenAnimationBuilder<double>` 乘以當前幀 `slotWidth` 同步定位 `Positioned`，收合與展開全程 100% 鎖定目前分頁（零右移漂移、零左甩抖動），同時保留點擊切換分頁時的彈性滑移。
  - 加快大氣泡階段節奏：`morphT` 混入線性起勢（`0.45 * rawMorph + 0.55 * easeInOutQuad`），完整模式 `360ms / 390ms`、精簡模式 `190ms / 210ms`。
- **「佈局風格與動效」設定與首裝低配自適應**：
  - 設定頁新增顯眼入口 **佈局風格與動效**：支援一鍵切換 **PiliBabel 風格**（預設）與 **PiliPlus 原風格**、動效等級（**完整 / 精簡 / 關閉**）、跟隨系統減少動態、毛玻璃模糊、懸浮底欄開關與互動觸覺預覽卡。
  - 首次安裝非阻塞硬體探測（2 秒逾時）：偵測到低階裝置時自動設為「精簡」（絕不預設關閉），並在所有引導動畫播放完畢後彈出氣泡提示（「根據您目前的設定，已將介面動效調整為精簡」），內附「完整 / 精簡 / 關閉」三段滑動選擇器與直達設定頁按鈕。
- **全站譯文版面擴展與窄螢幕防截斷修復**：
  - 「我的」頁面快捷按鈕列（`离线缓存`、`观看记录`、`我的订阅`、`稍后再看`、`专栏投稿`）與數據列直接聯動「標題完全顯示」（`Pref.videoTitleFull`）：開啟時譯文顯示 2 行、關閉時 1 行，並以 `IntrinsicHeight` 維持等高對齊。
  - 全面排查並修復 `BubbleSegmentedControl`、`BubbleTabBar`、`FloatingNavigationBar`（`FittedBox.scaleDown`）、UGC／PGC／音訊 `ActionItem` 列、直播分區網格、離線下載卡、動態內嵌卡、PGC 標題、彈幕合併／AI 翻譯／播放頁標頭 `SegmentedButton` 與搜尋篩選標頭等處的長譯文截斷與溢出問題。
- **冷啟動穩定性、帳號自癒與更新隔離**：
  - 修復 `LoginAccountAdapter` 二進位欄位數不符問題（`writeByte(6)` → `writeByte(5)`）並加入無損 `account.hive` 截斷自癒、重寫壓縮與保底重置，支援無損覆蓋升級。
  - 修復首頁搜尋列 `Material` 祖先邊界問題；強化更新檢查嚴格過濾預發佈標籤，並將預發佈 CI 建置隔離為 Draft Pre-release。
- **全平台響應式適配（Android 手機／平板與 Windows／Linux 桌面）**：
  - 平板 `NavigationDrawer` 與桌面／平板 `NavigationRail` 在 PiliBabel 風格下統一納入懸浮圓角氣泡容器，消除重複內邊距並加入 `FittedBox` 標頭縮放與可捲動防溢出保護，適配短視窗與分割畫面。
  - `MainController.useBottomNav` 改為響應式 `RxBool`，`HomePage` 頂部搜尋列改與 `useBottomNav` 直接聯動，避免手機橫屏、窄視窗缺漏或大螢幕平板豎屏重複顯示控制列。
  - `BubbleSegmentedControl` 改採歸一化下標鎖定高亮並支援滑鼠指標游標；`LayoutMotionSettingPage` 寬螢幕限寬 `720px`；影片詳情頁 `BubbleTabBar` 移除人為 `maxWidth` 上限；`showExpressiveDialog` 加上零 sigma 模糊保護；首裝提示彈窗補齊 `SingleChildScrollView` 防橫屏溢出；`DevicePerfDetector` 區分桌面與行動端 CPU 門檻。
- **升級與驗證**：
  - `promptRevision` 維持 `11`，既有翻譯快取完整保留；`versionCode` 單調遞增（`3.12.0+6604`），支援由先前正式版或測試版無損覆蓋安裝。
  - `flutter analyze --no-pub` 改動檔案 **0 issues**；全量 `flutter test --no-pub` **497/497** 通過（含手機／平板／桌面跨平台適配回歸測試）；45 語 `README*.md` 全量校驗通過。

## 3.12.0-beta.7（2026-12-28）

**草稿隔離預發佈：修復懸浮氣泡收合／展開期間選中高亮右移與左甩抖動的根因問題，全程 100% 鎖定目前分頁；同時加快大氣泡段（收合前半／展開後半）變形節奏（保留既有快取）。**

- **選中高亮全程鎖定目前分頁**（`lib/common/widgets/floating_navigation_bar.dart`）：
  - 根因：原 `AnimatedPositioned` 直接對像素座標 `left`／`width` 做 360ms 彈性緩動，氣泡急劇縮窄或變寬時像素座標滯後於 `slotWidth`，導致收合時看似右移一格、展開時短暫左甩回首頁再彈回。
  - 修復：改用 `TweenAnimationBuilder<double>` 僅對歸一化分頁下標 `visualIndex` 做彈性緩動，再即時乘以當前幀 `slotWidth` 寫入同步 `Positioned`。收合與展開全程高亮與目前頁面 0 誤差鎖定，點擊切換分頁時保留原本流暢滑移。
- **加快大氣泡階段節奏**（`lib/common/design/floating_bubble_motion.dart`）：
  - `morphT` 改採 `0.45 * rawMorph + 0.55 * easeInOutQuad`，消除 `easeInOutCubic` 在 `p = 0` 附近的遲緩停頓；`labelReveal` 改採 `easeOutQuad`。
  - 調整關鍵點與時長：`labelCollapseEndProgress = 0.24`、`apexProgress = 0.34`、`morphEndProgress = 0.56`；完整模式 `360ms / 390ms`，精簡模式 `190ms / 210ms`。
- **快取保留**：`promptRevision` 維持 `11`，既有翻譯快取不受影響。
- **驗證**：`flutter analyze --no-pub` 改動檔案 **0 issues**；全量 `flutter test --no-pub` **492/492** 通過（新增 `selectedIndex = 0 / 1` 逐幀高亮鎖定回歸測試，並同步更新 `navigation_motion_test.dart`）。

## 3.12.0-beta.6（2026-12-28）

**草稿隔離預發佈：將懸浮氣泡底欄重構為單層統一連續變形——修復 Beta 5 雙層切換造成的圖示瞬間變小問題，改為圖示自第 0 幀起與氣泡 1:1 同步連續縮放；收合時文字立即向上收進圖示處，展開過半後再自圖示處向下展開（保留既有快取）。**

- **單層統一連續變形**（`lib/common/design/floating_bubble_motion.dart`、`floating_navigation_bar.dart`）：
  - **移除雙層縮略圖示切換**：徹底去除獨立的迷你圖示疊層，全程由同一組導覽列在膠囊內直接變形，杜絕圖示突變與雙影。
  - **圖示與氣泡 1:1 嚴格同步縮放**：移除 `0.16` 延遲，將 `iconScale` 直接綁定膠囊自身的 `morphT`（`1.0 → 0.62 → 0.56`），並採連續 `Align(widthFactor/heightFactor)`＋`Transform.scale`，從起點起每一幀都緊貼氣泡尺寸；內襯間距同步自 `4px → 3px` 平滑收緊。
  - **文字即時上收／過半下展**：
    - 收合（`0.0 → 0.26`）：文字立刻同步向上收合進圖示處並於氣泡略微縮小時完全消失，圖示隨即順滑置中並與膠囊一併縮小。
    - 展開（`1.0 → 0.0`）：完美鏡像反轉，膠囊撞牆回彈展開至過半稍過（`p ≈ 0.26`）時，文字從圖示處向下方自然展開出現。
  - **保留拋物線與提速節奏**：維持無形牆頂點（`dy = -16px`）、重力加速下墜、微光層與 `400ms / 440ms`（精簡 `210ms / 240ms`）節奏。
- **快取保留**：`promptRevision` 維持 `11`，既有翻譯快取不受影響。
- **驗證**：`flutter analyze --no-pub` 改動 3 檔 **0 issues**；全量 `flutter test --no-pub` **491/491** 通過（`floating_bubble_motion_test.dart` 驗證單調 1:1 圖示縮放、單層圖示數與零文字階段）。

## 3.12.0-beta.5（2026-12-28）

**草稿隔離預發佈：最佳化懸浮氣泡收合後的迷你膠囊內容（顯示縮略純圖示列、不含文字）並略微加快收起與展開速度約 23%，保留拋物線撞牆下落與鏡像展開手感（保留既有快取）。**

- **迷你膠囊縮略純圖示列**（`lib/common/design/floating_bubble_motion.dart`、`floating_navigation_bar.dart`）：
  - 膠囊收合至頂點與下落過程中，將目前所有底欄分頁的對應圖示（**不含文字**）於 `p ∈ [0.16, 0.40]` 順滑接棒顯現，杜絕空白氣泡感。
  - 目前選中項加上圓形 tonal 背景高光；圖示外包 `FittedBox(fit: BoxFit.contain)` 確保自訂圖示與動態角標在 `34px` 膠囊內清晰縮放不裁切。
  - 迷你膠囊寬度依分頁數自適應（2 欄 `61px`、3 欄 `86px`、4 欄 `111px`），同步微降微光層透明度讓圖示更銳利。
- **加快動畫節奏**：
  - 完整模式：收起 `520ms → 400ms`、展開 `580ms → 440ms`。
  - 精簡模式：收起 `260ms → 210ms`、展開 `300ms → 240ms`。
- **快取保留**：`promptRevision` 維持 `11`，既有翻譯快取不受影響。
- **驗證**：`flutter analyze --no-pub` 改動 3 檔 **0 issues**；全量 `flutter test --no-pub` **491/491** 通過（`floating_bubble_motion_test.dart` 新增迷你圖示與零文字斷言及時長校驗）。

## 3.12.0-beta.4（2026-12-28）

**草稿隔離預發佈：重構懸浮氣泡底欄的收起與展開動畫為「拋物線撞牆下落／鏡像回彈展開」物理軌跡，提升流暢感、高級感與夢幻感（保留既有快取）。**

- **懸浮氣泡拋物線收合與鏡像展開**（`lib/common/design/floating_bubble_motion.dart`、`floating_navigation_bar.dart`、`main/view.dart`）：
  - **上滑收起**：改為從兩側向中間收合變小並同時減速微幅上浮（彷彿撞上無形牆，`dy = -16px`，精簡模式 `-8px`），收合至最小膠囊（`66 × 34px`）時轉為緩慢下移，隨即受引力加速墜落並於尾段淡出消失。
  - **下滑展開**：以完全相同的純函數從 `1.0 → 0.0` 鏡像反向播放，自底部疾升撞擊無形牆後由中心向兩側優雅綻放展開。
  - **真實膠囊幾何與微光層**：直接動畫外層 `width`／`height` 與圓角半徑（杜絕 `scaleX` 變形），內部圖示標籤固定於 `OverflowBox` 內輕柔內收淡出；頂點與最小膠囊下落期間疊加柔和主色微光。
  - **雙模式驅動與風格相容**：`FloatingBubbleHideAnimator` 統一相容 `BarHideType.sync` 方向感知觸發與 `BarHideType.instant` 模式，支援完整（`520/580ms`）／精簡（`260/300ms`）／關閉三檔動效層級，**PiliPlus 原風格**維持原有平移方式。
- **測試維護**：將 `startup_smoke_test.dart` 的 Release Note 版本斷言調整為通用 `contains('PiliBabel v')`。
- **快取保留**：`promptRevision` 維持 `11`，既有翻譯快取不受影響。
- **驗證**：`flutter analyze --no-pub` 改動與新增檔案 **0 issues**；全量 `flutter test --no-pub` **491/491** 通過（新增 `floating_bubble_motion_test.dart` 6 例物理與元件測試）。

## 3.12.0-beta.3（2026-12-28）

**草稿隔離預發佈：全面排查並最佳化全應用譯文變長截斷與溢出問題，「我的」頁快捷按鈕列、分段控制項、互動列、直播分區、下載卡片、動態嵌入卡與設定頁控制項全面聯動 `Pref.videoTitleFull`（「標題完全顯示」）開關，開時一起開、關時一起關（保留既有快取）。**

- **全域 `Pref.videoTitleFull` 聯動（2 行／1 行同步切換）**：
  - **「我的」頁快捷按鈕與統計列**（`lib/pages/mine/view.dart`）：`離線快取`／`觀看記錄`／`我的訂閱`／`稍後再看`／`專欄投稿` 開啟時設為 **2 行**、關閉時設為 **1 行**（PiliBabel 風格採 `IntrinsicHeight` 等高對齊，字號 `11.5`；PiliPlus 原風格展開改用 `minHeight: 80` 防裁切）；`動態`／`關注`／`粉絲` 同步支援 2 行／1 行且放寬最大寬度。
  - **`BubbleSegmentedControl` 與 `BubbleTabBar`**（`lib/common/design/bubble_segmented.dart`、`bubble_tab_bar.dart`）：分段按鈕聯動 `2`/`1` 行並於展開時增高至 `50px`；固定寬度分頁標籤於展開時收緊水平內距至 `8px`。
  - **播放器互動列**（`action_item.dart`、`ugc/view.dart`、`pgc/view.dart`、`audio/view.dart`）：`ActionItem` 標籤聯動 `2`/`1` 行，列高隨開關切換 `58px`/`48px`。
  - **直播分區網格**（`live_area/view.dart`、`live_area_detail/view.dart`）：格子高度聯動 `96px`/`80px`，標籤聯動 `2`/`1` 行。
  - **下載與快取卡片**（`download/view.dart`、`download/detail/widgets/item.dart`）：音訊快取標題與分 P 標籤聯動 `2`/`1` 行。
  - **動態嵌入卡與番劇標題**（`module_panel.dart`、`additional_panel.dart`、`pgc/view.dart`）：音樂標題、嵌入卡標題／副標題、預約標題、商品名稱與番劇詳情標題聯動 `2`/`1` 行。
  - **設定與字幕分段按鈕**（`ui_translate/view.dart`、`danmaku_merge_setting.dart`、`header_control.dart`）：`SegmentedButton` 標籤聯動 `2`/`1` 行；更新「標題完全顯示」副標題說明；將彈幕合併「數量標記位置」移出 `ListTile.trailing` 改為獨立全寬列並補包 `uiTx`。
- **水平溢出與裁切防護**：
  - **懸浮氣泡底欄**（`floating_navigation_bar.dart`）：標籤外包 `FittedBox(fit: BoxFit.scaleDown)`＋`maxLines: 1, softWrap: false`，超長譯文自動微縮不裁切。
  - **搜尋篩選列**（`search_panel/article/view.dart`、`search_panel/user/view.dart`）：將 `Spacer()` 替換為 `Expanded`＋`TextOverflow.ellipsis`，防止窄螢幕水平溢出。
- **快取保留**：`promptRevision` 維持 `11`，既有翻譯快取不受影響。
- **驗證**：`flutter analyze --no-pub --no-fatal-infos` 20 項檔案 **0 errors / 0 warnings**（僅 1 條既有 `year2023` 棄用提示）；全量 `flutter test --no-pub` **485/485** 通過（新增 `translated_layout_expansion_test.dart` 4 例回歸測試）。

## 3.12.0-beta.2（2026-12-28）

**緊急修復與草稿隔離預發佈：納入 `v3.11.4` 冷啟動白屏 P0 修復與 `account.hive` 無損自癒，並修復首頁搜尋列屬性衝突、新增硬體探測逾時保護及強化預發佈版本過濾；三端 CI 對含 `-` 的 Beta 標籤自動以草稿預發佈隔離，確保一般使用者穩定停留於 `v3.11.5`（保留既有快取）。**

- **緊急修復與防護**：
  - **P0 冷啟動白屏修復與 `account.hive` 無損自癒**（`lib/utils/accounts/account_adapter.dart`、`lib/utils/accounts.dart`）：將 `LoginAccountAdapter.write()` 誤寫的 `writeByte(6)`（實際僅寫入 5 欄位，源自 `v3.11.4`）修正為 `writeByte(5)`；啟動讀取時遇到截斷紀錄（`availableBytes <= 0`）即無損還原全部已登入帳號，隨即重寫並壓縮 `account.hive`，覆蓋安裝免卸載、免重新登入；`Accounts.init()` 外層補上兜底重置防止極端磁碟損壞導致啟動白屏退出。
  - **首頁搜尋列 `Material` 斷言修復**（`lib/pages/home/view.dart`）：PiliBabel 風格下不再同時傳入 `borderRadius` 與 `shape`，修正 `assert(!(shape != null && borderRadius != null))`。
  - **啟動硬體探測逾時保護**（`lib/common/design/device_perf_detector.dart`）：為 `DeviceInfoPlugin().androidInfo` 加上 2 秒逾時，避免慢速平台通道阻塞啟動。
  - **更新檢查嚴格過濾預發佈**（`lib/utils/update.dart`）：抽出 `isPreReleaseEntry()` 與 `selectLatestRelease()`，穩定通道一律略過 `draft`、`prerelease: true` 以及任何含 `-` 的測試標籤。
  - **CI 草稿預發佈隔離**：`release.yml`、`win_x64.yml`、`linux_x64.yml` 對含 `-` 的標籤自動設為 `draft: true` ＋ `prerelease: true`，公網未認證 `/releases` 維持最新穩定版 `v3.11.5`。
- **沿用 `3.12.0-beta.1` 重構內容**：完整保留 Material You 配色與主題系統及全部既有功能；涵蓋「佈局風格與動效」設定頁、首次安裝低規格自動精簡提示、懸浮氣泡底欄預設開啟及六批次介面與動效重構。
- **快取保留**：`promptRevision` 維持 `11`，既有翻譯快取不受影響。
- **驗證**：`flutter analyze --no-pub` 改動與新增檔案 **0 issues**；全量 `flutter test --no-pub` **481/481** 通過（新增 `account_adapter_recovery_test.dart` 3 例與 `startup_smoke_test.dart` 5 例回歸測試）。

## 3.12.0-beta.1（2026-12-28）

**全面重構 Material You（M3 Expressive）氣泡介面風格與全域轉場微互動動效——完整保留既有 Material You 配色與主題系統（動態取色、種子色板、深色模式、純黑 OLED）及全部既有功能與內容（保留既有快取）。**

- **「佈局風格與動效」設定頁（`設定 → 佈局風格與動效`）**：
  - 隨時切換 **PiliBabel 風格**（預設）與 **PiliPlus 原風格**（完整還原重構前視覺排版與動效）。
  - 提供三段動效層級：**完整**（預設）／**精簡**／**關閉**，並支援**跟隨系統減少動態效果**、**半透明模糊背景開關**、**懸浮氣泡底欄**（**預設開啟**）及即時觸感預覽卡片。
- **首次安裝低規格裝置自動適配**：
  - 首次啟動檢測低記憶體、低核心數或較舊 Android 裝置時，自動將動效層級調整為**精簡**（絕不自動關閉）。
  - 待所有前置引導動畫播放完畢後彈出氣泡提示視窗，內建滑動選擇條（**完整**／**精簡**／**關閉**）與「進入調整介面」快捷按鈕。
- **導覽、分頁標籤與卡片互動**：
  - 懸浮氣泡底欄（支援可選磨砂模糊）與 `BubbleTabBar` 導入單一彈性滑移膠囊指示器，涵蓋首頁、動態、搜尋結果、收藏、歷史、稍後再看、關注、影片詳情與個人主頁。
  - 主分頁支援平滑 `PageView` 與淡入縮放過渡；首頁搜尋列到搜尋頁導入膠囊 Hero 轉場；全域路由切換接入 `ExpressivePageTransitionsBuilder`（保留 Android 預測返回）。
  - 影片／直播／動態卡片接入 `PressableScale` 與 `AsyncCardTap` 開啟指示器；首頁推薦加入輕量錯落進場；影片詳情頁加入自動播放封面淡出過渡。
- **彈窗、底板、播放器與設定頁打磨**：
  - 全面升級彈性模糊對話框與 28px 圓角底板（`showExpressiveDialog`／`showExpressiveBottomSheet`）。
  - 播放器 `AppBarAni` 改為彈性淡入滑動，同步升級 HUD 提示與 `ComBtn`、`ActionItem`、`ActionRowLineItem` 微互動。
  - 聽影片頁播放鍵改為 tonal 圓形氣泡並加入封面淡入切換；直播間按讚按鈕與 SC 卡片同步圓角與彈性回饋。
  - 設定頁與「我的」頁改採 M3 Expressive 分組氣泡卡片（`BubbleCardItem`／`BubbleSurfaceCard`），平板／桌面雙欄設定詳情加入淡入滑動轉場。
- **快取保留**：`promptRevision` 維持 `11`，升級不清空既有翻譯快取。
- **驗證**：`flutter analyze --no-pub` 改動與新增檔案 **0 issues**；全量 `flutter test --no-pub` **473/473** 通過（新增 6 組設計系統與動效測試共 28 例測試）。

## 3.11.5（2026-12-28）

**緊急熱修：修復 `v3.11.4` 離線冷啟動純白屏崩潰並提供 `account.hive` 無損自癒（直接覆蓋安裝即可恢復，免卸載、免重新登入）；同步強化穩定通道預發佈過濾（保留既有快取）。**

- **P0 冷啟動白屏修復**（`lib/utils/accounts/account_adapter.dart`）：修正 `LoginAccountAdapter.write()` 頭部誤寫 `writeByte(6)`（實際僅寫入 `0, 1, 2, 3, 5` 共 5 個欄位）為 `writeByte(5)`，消除 `refreshTokenIfNeeded()` 寫入 `expiresIn` 後下次冷啟動於 `GStorage.init()` 拋出 `RangeError: Not enough bytes available.` 並觸發 `exit(0)` 的問題。
- **`account.hive` 無損自癒與啟動兜底**（`lib/utils/accounts/account_adapter.dart`、`lib/utils/accounts.dart`）：
  - `read()` 偵測到 `v3.11.4` 截斷紀錄（`availableBytes <= 0`）時安全停止並完整保留已讀取的 5 個欄位；
  - `Accounts.init()` 隨即以正確格式重寫所有帳號並執行 `compact()`，徹底修復磁碟上的 `account.hive`；
  - 外層新增 `try/catch` 兜底（若遇無法自癒的極端磁碟損壞則重置該 box，避免啟動白屏退出）。
- **更新檢查嚴格過濾預發佈**（`lib/utils/update.dart`）：新增 `isPreReleaseEntry()` 與 `selectLatestRelease()`，穩定通道一律略過 `draft`、`prerelease: true` 以及任何含 `-` 的預發佈標籤。
- **升級說明**：受白屏影響的 `v3.11.4` 裝置直接覆蓋安裝 `v3.11.5` 即可無損恢復，既有帳號、設定與翻譯快取（`promptRevision: 11`）全數保留。
- **驗證**：`flutter analyze --no-pub` 改動與新增檔案 **0 issues**；`hotfix/3.11.5` 全量 `flutter test --no-pub` **448/448** 通過（含 `account_adapter_recovery_test.dart` 3 例二進位級 Hive 恢復測試）。

## 3.11.4（2026-12-27）

**同步上游 PiliNara 與 PiliPlus 改進：彈幕合併效能重構、應用內畫中畫生命週期清理、AI 影片助手多分 P 上下文與跨 P 時間戳跳轉、自動重新整理權杖、Geetest4 風控驗證、SponsorBlock AIGC 分類與節點切換，以及播放／直播間／桌面端多項修復（保留既有快取）。**

- **彈幕合併效能重構**：
  - 引入倒排索引候選檢索、列式 IPC 序列化、共享常駐背景 Worker、`cutoffProgress` 兩階段輸出與離線背景 protobuf 解碼；完整保留 `UiTranslateService` 與 `pretranslateLoadedDanmaku()`。
- **應用內畫中畫（PiP）生命週期與引用計數清理**：
  - 退出時清理計時器與控制器、平衡 `fromPop` 與 `_transferredPlayerRefToPip` 引用計數、加入非自動播放搶佔暫停保護、對稱化直播 PiP 引用計數並解耦 PiP 視窗縮放。
- **AI 影片助手升級**：
  - 支援自動附加多分 P 上下文、跨分 P 時間戳解析與直達跳轉（`timestamp_parser.dart`）、長文字橫幅 4 秒自動摺疊（`AnimatedSize`）及 MD3E 範本選單。
- **登入與帳號穩定性**：
  - 新增自動重新整理權杖流程（`lib/http/refresh.dart` 與 6 欄位 `account_adapter.dart`），並整合 Geetest4 風控驗證對話框（保留 Linux 桌面端 webview 支援）。
- **SponsorBlock 增強**：
  - 改為毫秒級直接跳過、片段合併與片尾處理；新增 AIGC 全片分類群組與子分類，以及可選伺服器節點清單（`assets/sponsor_block_servers.json`，預設 `bsb.prts.cc` 並保留 `/api/ready` → `status/uptime` 回退）。
- **播放、直播間與介面改進**：
  - AI 模型與字型設定接入可搜尋虛擬化選擇器（保留內置霞鶩文楷與雙欄儲存底欄）；熱門頁面加入分頁預算與請求節流。
  - 直播間強化：16 位元組 TCP 標頭防護、長按連續按讚（`like_button.dart`）、純文字複製留言／SC、全螢幕 SC getter、`startTrace`／`stopTrace` 與 `blackMids` 動態過濾。
  - 播放與音訊修復：CDN 換源強化（連接埠、HTTP／MCDN、`uparams`、`openFailureHint`）、音量增益 `alimiter` 目標與回退、重開保留 `>100%` 音量解鎖、背景純音訊恢復與 PiP 退出狀態、音訊 `playNext()` 自動進分 P，以及 Android 媒體通知切換圖示（`ic_player_skip_next.xml`／`ic_player_skip_previous.xml`）。
  - 介面與內容修復：影片分欄調整比例與手機把手開關、合集下載多分 P 確認、相關影片大字體排版、首頁 `hideTopBar` 即時漸層、PNG 剪貼簿轉碼、預設收藏夾編輯、設定匯出／匯入清空順序、專欄連結／CSS 變數色與 `fontLevel`、投票裝飾、影片 UP 主面板、`member_comic` 分頁與 `clipInfoList` 下載支援。
- **桌面端與建置修復**：
  - `audio_service_win` 升級至 `0.1.0`（`ref: upstream`）、macOS 重新開啟僅聚焦 `MainFlutterWindow`、Linux `minimumSize: null` 與 `-lgcc_s`、播放器 `_moreBtn` 緊湊尺寸，以及移除 `linux_x64.yml` 未使用的 `elfutils`。
- **快取保留**：`promptRevision` 維持 `11`，升級不清空既有翻譯快取。
- **驗證**：`flutter analyze --no-pub` 改動與新增檔案 **0 issues**；全量 `flutter test --no-pub` **445/445** 通過（新增 13 組測試檔共 107 例測試）；README 45/45（`3.11.4`，8 bands）與跨語種／繁體／蒙文校驗全過。

## 3.11.3（2026-12-25）

**修復定時關閉彈窗連續顯示三個 `0分` 與底部按鈕截斷問題；強化播放器右下角「音軌」切換入口並於「設定 → AI 翻譯」提供預設音軌二選一（保留既有快取）。**

- **定時關閉佔位符自癒與防呆**：
  - 新增 `UiTranslateService.hasMissingPlaceholders()` 並接入 `isStaleTranslation()`，啟動載入時自動清理遺失 `{0}` 等佔位符的舊快取（如 `{0}分钟 → 0分`），**維持 `promptRevision = 11` 不變**，不影響其餘既有譯文快取。
  - `_builtinTranslateOne()` 對含佔位符的原文追加硬約束提示，若譯文仍遺失佔位符則顯式拋出 `FormatException` 阻斷寫入快取。
  - 於 `_pinnedTranslations` 補齊 `{0}分钟`、`{0}小时`、`{0}小时{1}分钟`、`60分钟`（`ja`／`ko`／`en`）；`uiTxP()` 遇佔位符遺失時自動回退原文模板，杜絕再輸出 `0分`。
- **定時關閉版面與互動修復**（`shutdown_timer_service.dart`）：
  - 底部「倒計時結束:」與動作按鈕由不可換行的 `Row` 改為帶左右邊距的 `Wrap`，長日文標籤（如 `動画を一時停止`、`アプリを終了`）在窄屏下自動換行且完整可點。
  - `ActionRowLineItem` 的 `text` 改傳 `e._label`，消除雙重 `uiTx` 與多餘空格導致的快取失配。
  - `ShutdownPanel` 於 `UiTranslateService` 已註冊時監聽 `revision` 即時刷新譯文；修正 toast 模板 `uiTxP('设置 {0} 后定时关闭', ...)` 並補包 `uiTx('当前播放结束后关闭')`。
- **播放器右下角「音軌」切換按鈕強化**：
  - 保留 `BottomControlType.aiTranslate` 與 `PlayerLayoutControl.aiTranslate` 枚舉名以相容既有全螢幕佈局配置；將圖示由易混淆的 `Icons.translate` 改為 `Icons.record_voice_over_rounded`／`_outlined` 並加上「音軌」文字標籤，非原聲音軌時高亮顯示，tooltip 改為「切換音軌」，選單項透過 `Obx` 即時反映目前選中狀態並顯示勾選。
  - 同步更新佈局編輯器標籤與 `PlayerControlFace` 預覽為「音軌」。
  - `VideoDetailController.setLanguage()` 歸一化 `currLang.value ?? ''`（避免原聲狀態下重複重載），切換前將目前進度寫入 `playedTime` 實現無縫接續播放，並顯示「已切換音軌 · …」提示。
- **設定頁預設音軌二選一**（`lib/pages/setting/ui_translate/view.dart`）：
  - 將「設定 → AI 翻譯」原本的開關替換為 `SegmentedButton<bool>` 二選一（**跟隨應用語言**［預設］／**原聲音軌**，沿用 `Pref.audioTrackFollowUiLang`），附上雙態說明並清理重複註釋；同步擴充 `PrewarmStrings`。
- **驗證**：`flutter analyze --no-pub` 改動 8 個 `lib/` 檔與新增測試均 **0 issues**；全量 `flutter test --no-pub` **338/338** 通過（新增 `shutdown_and_audio_track_test.dart` 7 例回歸測試，含 `320px` 窄屏元件測試）；README 45/45（`3.11.3`，7 bands）與跨語種／繁體／蒙文校驗全過。

## 3.11.2（2026-12-24）

**修復內置翻譯極慢與大量譯不出問題：新增內置模型檔位切換與會話級自動熔斷降級、低優先級預熱佇列分離＋小窗口分片、`CancelToken` 真取消看門狗、冷卻退避重試、直連 Keep-Alive 連線池與字幕批次併發回退；保留既有快取。**

- **實測根因**：`2026-12-24` 實測 B 站官方免費閘道 `Index-Translate-35B-A3B` 出現嚴重過載，33 次請求全部逾時（其中 32 次卡在約 `30.3s` 觸發 `HTTP 504 Gateway Time-out`，成功率 `0%`）；同閘道 `Index-Translate-9B` 併發亦達 `80%` 逾時；而 `Index-Translate-2B` 單條 `0.8s`、10 併發 `100%` 成功且嚴格遵守術語表強制譯名、20 行字幕 JSON 契約與多模態識圖。
- **內置模型檔位選擇與自動熔斷降級**（`BuiltinTranslateModel`／`BuiltinModelCircuitBreaker`）：
  - 新增 `自動（極速優先 / 智能降級）`（預設）、`2B`、`9B`、`35B` 四檔位，並於「設定 → AI 翻譯」提供「內置模型檔位」即時顯示目前活躍模型（切換不清空快取）；
  - 自動檔冷啟動即用 `Index-Translate-2B`，啟動 2 秒後於背景以 `8s` 上限非阻塞探測 `35B / 9B`，健康才提升；高檔連續 2 次瞬時 5xx／逾時／連線異常即熔斷 `10` 分鐘自動降級回 `2B`，並當場以 `2B` 重試 1 次；
  - `pingBuiltin()` 補齊 `2B` 兜底探活（避免 `35B` 過載時誤報全站停擺）；`describeImage` 同步接入瞬時降級；手動鎖定檔位不漂移。
- **獨立低優先級預熱佇列與小窗口分片**（`nextFlushTier`／`takeQueueWindow`）：新增 `_pendingPrecache`，`precache()`／`prewarm()` 的 322 條預熱文案僅在 `urgent` 與 `visible` 佇列皆空時消化，可見文案命中預熱項時立即提升優先級；內置引擎每輪窗口上限 `visible/urgent ≤ 20`、`precache ≤ 10`（自備 API `160 / 80`）。
- **真取消 `CancelToken` 看門狗與歸還佇列**：每輪 `_flush()` 建立獨立 `CancelToken` 並透傳至 `AiChatService.streamChat`；內置單條接收逾時收緊至 `25s`（自備維持 `60s`），整輪看門狗調整為 `75s`；逾時／切語言／清快取／銷毀服務時立即中止在飛 HTTP 流，並將未完成分塊連同寬度聲明歸還原佇列，杜絕殭屍 worker 併發踩踏。
- **冷卻退避重試替代 `_failedOnce` 永久放棄**（`TranslationRetryTracker`）：按 `2s → 30s → 90s → 300s`（上限 5 分鐘，最多保留 2,000 條）冷卻退避並由單次計時器精準喚醒補譯，以 `queued` 旗標避免零延遲空轉；`_builtinTranslateOne` 遇空輸出或剝離元資訊後為空時改為顯式拋錯隔離重試。
- **直連 Keep-Alive 連線池**（`AiChatService.streamChat`）：復用共享 `Dio` 實例（`idleTimeout: 30s`、`maxConnectionsPerHost: 12`），每筆請求逾時僅透過局部 `Options` 傳遞不改寫共享設定；切網或連線級錯誤自動重建連線池；代理請求仍維持獨立建連與釋放；`AiApiException` 實作 `HasHttpStatusCode` 零循環傳遞狀態碼。
- **字幕／彈幕批次失敗優化**：`_translateBuiltinSubtitleBatch()` 單次逾時收緊至 `35s`，觸發熔斷降級時優先以新模型重試 1 次 JSON 批次；僅於格式或長度仍不符時才退回逐條模式，補齊透傳 `subtitleProxy` 與 `cancelToken`，改採 `4` 路有界併發並於連續 3 次瞬時故障後快速中止。
- **實測驗證（Dart Keep-Alive，同閘道 `Index-Translate-2B`）**：
  - 20 條併發（`c=10`）冷波：`20/20` 成功，總耗時 **`1.74s`**，均值 **`0.80s`**（P50 `0.98s`，最大 `1.06s`）
  - 20 條併發（`c=10`）熱波（復用 TLS 連線）：`20/20` 成功，總耗時 **`1.07s`**，均值 **`0.49s`**（最大 `0.63s`，較冷波再降 39%）
  - 20 行字幕 JSON 批次＋術語表強制提示：**`3.50s`**（TTFT `0.34s`，`20/20` 合法 JSON，術語全數命中）
  - `auto` 檔對 `35B-A3B` 探活 `8s` 上限：`8.13s` 乾淨逾時並維持 `2B`
  - `promptRevision` 維持 `11`，升級不清空既有翻譯快取。
- **驗證**：`flutter analyze --no-pub` 0 error（改動與新增 11 檔 0 issues）；全量 `flutter test --no-pub` **331/331** 通過（新增 13 例單元測試，涵蓋熔斷器、三級佇列、窗口切片與退避追蹤）；README 45/45（3.11.2，6 bands）與跨語種／繁體／蒙文校驗全過。

## 3.11.1（2026-12-23）

**`GlossaryMatcher` 效能重構：雙碼元前綴長度位掩碼索引＋單遍掃描＋O(1) 繁轉簡查找表＋零分配熱路徑；建索引快 7.6×、各類掃描快 102×～763×，匹配結果 100% 一致並保留既有快取。**

- **雙碼元前綴長度位掩碼索引**：取代舊版單字大桶 `indexOf` 掃描（`s: 5,265`、`「: 5,177`、`a: 4,443`、`t: 3,613`、`c: 3,407`），改為嚴格 O(N) 的雙碼元前綴＋64 位長度位掩碼（bit 0..51 覆蓋長度 2..53、bit 52 處理 ≥54 溢出）；純 ASCII 僅於詞首觸發並在分配子串前先驗詞尾邊界；同步涵蓋非 ASCII／混合詞條、1 字 CJK 角色集、片段兜底表與遊戲訊號詞。
- **單遍掃描消除重複開銷**：合併 `detectActiveGames()` 與 `promptHints()` 為單遍 `_scanLine()`，消除標題、長評論、字幕與彈幕批次（含 `sharedBatchContext: true`）上 2×～3× 的重複掃桶。
- **O(1) BMP 歸一化與零分配熱路徑**：於 `app_language.dart` 唯讀暴露 `hantToHansTable` 建立 128 KB `Uint16List(0x10000)` 查找表；重寫 `normalizeForm()`（無 RegExp，已歸一化字串原樣零分配返回）與 `_normalizeWithMap()`；`resolve()` 新增零分配單候選快路徑；`_build()` 移除約 36 萬個臨時 `Set` 分配；**保持 `promptRevision = 11` 不變**，升級用戶不丟失既有快取。
- **實測基準（Dart VM 3.13.7，同份 34,684 條真實詞表）**：
  - 建索引 `_build()`（3 次均值）：`1,985.8 ms` → **`259.8 ms`**（**7.6× 更快**，熱身 `168.6 ms`）
  - 精確查表 × 5,000：`64.40 ms` → **`1.84 ms`**（**35.0× 更快**）
  - 16 條中文資訊流標題（逐條／批量）：`128.44 / 128.26 ms` → **`0.55 / 0.38 ms`**（**233×／338× 更快**）
  - 16 條中英混合標題（逐條）：`1,391.95 ms` → **`2.11 ms`**（**660× 更快**）
  - 10 條 500 字長評論：`4,401.28 ms` → **`5.77 ms`**（**763× 更快**）
  - 20 行字幕（批量／逐條）：`36.18 / 51.03 ms` → **`0.17 / 0.50 ms`**（**213×／102× 更快**）
  - 200 條彈幕預譯（10 批）：`375.23 ms` → **`0.75 ms`**（**500× 更快**）
  - 語義一致性校驗完全一致（`HINTS_UI16`: `11/16`、`1,072` 字；`HINTS_SUB20`: `16` 行、`325` 字）。
- **驗證**：`flutter analyze --no-pub` 0 error（改動檔案 0 issues）；全量 `flutter test --no-pub` **318/318** 通過（新增 3 例效能與邊界回歸測試）；README 45/45（3.11.1，5 bands）與跨語種／繁體／蒙文校驗全過。

## 3.11.0（2026-12-23）

**術語表匹配補強（Phase B）、三輪權威多語術語庫擴充（Tier 1＋2＋3）與全 45 語 README 更新記錄大幅精簡。**

- **術語表匹配補強（Phase B）**：`kCommonNonGameWords` 擴充 **+64** 個日常 2 字詞防誤觸（如 `皇帝`、`魔王`、`四月`、`砂糖`、`灰燼`、`暴雨`、`初雪`、`風笛`、`鈴蘭`、`泥岩` 等）；來源側新增繁轉簡正規化（`normalizeScript(..., 'Hans')`＋`_extraHantToHans`），讓繁體標題／評論／字幕同樣可精準命中術語；`lib/pages/video/controller.dart` 將 `_currentVideoTitle()` 透傳為 `SubtitleTranslateService.translateChunk` 的 `contextHint`；新增 `sharedBatchContext` 讓單支影片的字幕／彈幕批次共享遊戲語境而不跨片串味；`glossary_matcher_test.dart` 補 4 例（共 21 例）；同步 `docs/glossary-manifest.json` 至 20 款遊戲。
- **三輪權威多語術語庫擴充（Tier 1＋2＋3）**：嚴格增量、零臆造、零回退，20 張詞表累計淨增 **+8,818 字段**（`zh +689`、`tw +1,617`、`en +339`、`ja +1,363`、`ko +4,810`），五語全齊由 `25,329`（73.1%）躍升至 **`31,014 / 34,663`（89.5%，+5,685）**；`game_glossary.dart` 內嵌詞條升至 **`34,684`**（`8,078,448` B，`aliases=24,788`）。重點涵蓋：`genshin`（`ko +3,366`、`tw +427`、`ja +15`，五語 +3,747，含 `{{tt|...}}` 解包）、`wuwa`（`ja +1,000`、`ko +998`、`zh +590`、`tw +580`，五語 +997）、`hi3`（`en/ja/ko` 各 +254～258）、`ak`（同步 2026-12-17 `ArknightsGamedata`，`tw +118`、`en/ja/ko +65`）、`ba`（**152/152 = 100%**，含 `Tendou Kei → 天童Kei`）、`bd`（**165/165 = 100%**，`Kasumi Toyama → 戸山香澄`）、`zzz`（`ko +71`，五語 99.7%）、`imas`/`holo`/`niji`（Wikipedia 繁中與日維跨語連結：`tw +419`、`zh/ko +30`）、`ananta`（由官方全球站五語 JS 包擴至 29 條／23 條五語全齊並擴充 `character`/`location`/`organization` 白名單全量嵌入）、`silverpalace`/`nikke`/`r1999` 補漏與 9 處殘留 wiki 標記清理。
- **45 語 README 精簡與更新**：更新全 45 語 README 至 `3.11.0`，將 `2.6.x → 3.10.35` 舊版 18 條明細大幅合併為 3 段里程碑摘要＋`3.11.0`；同步更新詞表規模說明（19 表／20,300+ → **20 表／34,600+**，補上 `Ananta`）。
- **驗證**：`flutter analyze --no-pub` 0 error（既有 14 warnings／147 infos）；全量 `flutter test --no-pub` **315/315** 通過；詞表衛生審計 `RUBY_=0`、`DOUBLE_BRACE=0`、`HTML_TAGS=0`、`ALIAS_CASE_DUPS=0`；README 45/45 與跨語種／蒙文／繁體校驗全過。

## 3.10.35（2026-12-23）

**術語表匹配引擎重構、跨遊戲語境消歧、2 字專名句中觸發與資料髒標記清理。**

- **多候選語境消歧與缺譯文回退（新建 `GlossaryMatcher`）**：以多候選索引取代舊版扁平 `Map`（先到先得）；識別標題／上下文／句中遊戲訊號進行消歧（如 `超导` 在白銀之城下譯 `電界共振`、原神下譯 `超電導`、無語境不強套；絕區零 `凯撒` → `シーザー`；明日方舟 `爱丽丝` → `アイリス`）；自動跳過目標語言缺譯文的候選（如 `卡夫卡` 回退至 `カフカ`）。
- **分級短詞匹配與重疊阻擋（修復 `阿芙` → `フウ` 失配）**：取消一刀切排除 1～2 字詞；2 字專有名詞（`kGlossaryProperShortIds` 1,328 條，含 `silverpalace|Alf`）無語境也可於句中觸發；日常／UI 詞（`kCommonNonGameWords`）無語境攔截、命中對應遊戲即解鎖；1 字角色名僅於遊戲語境＋非 CJK 邊界觸發；最長不重疊跨度（含缺譯文／同形佔位阻擋）杜絕 `阿芙洛狄忒` 誤拆出 `阿芙`。
- **資料清理與匹配精度提升**：清理 860+ 處 `RUBY_B#...}`、`{{Rubi|...}}`、殘缺 `{{Furigana` 與消歧／拼音後綴；消除別名大小寫衝突；統一中點與外層引號；全量 ASCII 詞條強制整詞邊界；掃描上限 `200 → 2000` 字、動態批次上限 `20～60`；片段表接入句中未覆蓋區兜底；補齊 `ananta`（無限大）於 `kGlossaryManifest` 與術語集設定頁（修正 `Aileen.tw` → `愛琳`）。
- **生命週期、搜尋詞反查與標題語境透傳**：修復 `rebuildGlossaryIndex()` 立即重建、異步翻譯／`flush`／搜尋前確保就緒（`promptRevision` 升至 `11`）；`translateQuery()` 接入術語表零延遲反查（`フウ` → `阿芙`、`ゼンゼロ` → `绝区零`）並注入 `_translateChunkToSource()`；`DanmakuPretranslateService` 同步擷取影片標題作為 `contextHint` 傳入彈幕預翻譯。
- **驗證**：`flutter analyze --no-pub` 0 error（既有 14 warnings，新增檔案 0 issues）；全量 `flutter test` **311/311** 通過（新增 17 例回歸測試）；README 45/45（3.10.35，18 bands）、跨語種審計、蒙文字符與尾句繁體校驗全過。

## 3.10.34（2026-12-23）

**同步 PiliPlus 空降助手新伺服器遷移、影片頁固定頭高度保護與底欄按鈕合併。**

- **空降助手（SponsorBlock）伺服器遷移（PiliPlus `e80cf062c`）**：舊預設伺服器 `https://www.bsbsb.top` 的 API 已全數 404；預設伺服器遷移至 `https://bsb.prts.cc`（新增 `SponsorBlockApi.server`／`bsbUrl`），健康檢查改為 `/api/ready`；請求層改以 `extra: const {'account': NoAccount()}` 隔離認證並移除 `AccountManager.blockServer`、`HttpString.sponsorBlockBaseUrl`；`Pref.blockServer` 對已持久化於舊版 `www.bsbsb.top`（含尾斜線與空字串）的設定自動回退遷移至新預設服（自訂第三方伺服器原樣保留）；重置伺服器改為刪除鍵並立即重新整理狀態與用戶資訊；`lib/http/init.dart` 補上 `kDebugMode || Pref.badCertificateCallback`；新增 `test/http/sponsor_block_server_test.dart`（4 例）。
- **影片頁固定頭高度保護（等價適配 PiliPlus `ff758a449`）**：於 `lib/pages/video/view.dart` 快取 `_lastPinnedHeight`，頁面離開前景（`!isShowing`）時維持原高度，避免返回瞬間由 `minVideoHeight` 退化至 `kToolbarHeight` 造成跳動。
- **播放器底欄控制項精簡（安全摘取 PiliPlus `72422c23d`）**：將 `BottomControlType.pre`／`next` 合併為 `skip`（保留 `manual: true` 與 `uiTx` 文案包裝，僅用於左側固定欄，不影響全屏自訂佈局持久化）；依賴升級、`material_ui` 與 `M3ELoadingIndicator` 變更因與本庫 `patch.ps1` 補丁及 `cdn_node_dialog.dart` 衝突未跟進；`b361d3e80` 因本庫無可變 `_isPortrait` 字段確定不適用。
- **驗證**：`flutter analyze --no-pub` 0 error（改動與新增 11 檔 0 issues）；全量 `flutter test` **294/294** 通過；README 45/45（3.10.34）、跨語種審計、蒙文字符檢查與尾句繁體校驗全過。

## 3.10.33（2026-12-23）

列表編輯器（屏蔽用戶、屏蔽關鍵詞等同類設定清單）新增篩選：點標題欄的篩選按鈕即可按關鍵詞或 UID 本地過濾條目（`Card` 按控制器 `ObjectKey` 復用，輸入態不丟），無匹配時顯示「沒有匹配的結果」；輸入時滾動位置自動復位（`ScrollController.jumpTo(0)` 替代整表重建），保存校驗失敗或存在未提交添加項時自動退出篩選態讓錯誤標註可見，空列表隱藏篩選按鈕，文案統一為「篩選」。自 PiliNara `4ff3ebf19` ＋ `7d5563896`（2026-12-19）移植，文案接入 `uiTx`。同輪上游評估：PiliPlus `ff758a449`（pinned header）與 `b361d3e80`（直播頭部橫豎屏）不適用（本庫無對應結構）；`e80cf062c`（SB 伺服器）與 `72422c23d`（依賴升級捆綁包，含 pre/next→skip 合併與 m3e 簡化）另批；評估詳見歸檔 `UPSTREAM-SYNC-2026-12-23.md`。驗證 `analyze` 0 error、全量 `flutter test` 290/290、README 45/45（3.10.33）。

## 3.10.32（2026-12-22）

複製口徑與展示一致：影片標題長按複製、播放器彈幕清單長按複製、用戶資料卡用戶名點按複製、評論「複製全部／自由複製」此前都會把**翻譯前的原文**放進剪貼板（介面上展示的已是譯文）。現改為全部取用介面展示的譯文——標題／彈幕清單／用戶名走與渲染相同的 `uiTx`（快取命中即譯文）；評論複製改走新增的異步取詞 `commentTextAsync`（等譯文到齊再複製，避免首次複製到手的仍是原文；官方「顯示翻譯」開啟時優先官方譯文，per-id「顯示原文」態仍複製原文）。新增 3 支單元測試。驗證 `analyze` 0 error、全量 `flutter test` 290/290、README 45/45（3.10.32）。

## 3.10.31（2026-12-20）

字幕翻譯與彈幕翻譯接入遊戲術語表：整行字幕或整條彈幕命中術語表詞條時直接採用官方譯名（不送模型、不佔配額）；句中出現的術語會注入翻譯提示詞作為強制譯法（字幕用一般寬度、彈幕用窄位簡稱）。內置模型的批次字幕路徑補上術語注入，術語表索引未就緒時會按需構建。驗證 `analyze` 0 error、全量 `flutter test` 287/287、README 45/45（3.10.31）。

## 3.10.30（2026-12-17）

修復「聽視頻」雙音頻重疊：影片仍在載入時進入聽視頻頁，載入完成的影片會在背後自動起播、與音頻重疊。現改為一次性抑制待起播的 autoplay（`PlPlayerController.suppressAutoplayOnce`），並在 `onInit` 對已作廢（`_abandonedForAudio`）的載入直接 stop、不起播；返回時清除抑制並重取流。驗證 `analyze` 0 error、全量 `flutter test` 284/284、README 45/45（3.10.30）。

## 3.10.29（2026-12-17）

遊戲術語庫大幅擴充：19→20 張表、19,457→34,668 條。恢復約 1.1 萬條先前被過窄分類白名單擋住的官方術語（原神玩法詞 5,856；星鐵／絕區零道具與技能；重返未來 1999 詞條）；新增 **Ananta（無限大）** 表（官方五語言遊戲名＋角色簡中名）；星布谷地擴至 443 條（生物／道具取自 BWIKI，其餘語言標未確認）；補全鳴潮／星鐵／絕區零可玩角色多語言。驗證 `analyze` 0 error、全量 `flutter test` 284/284、README 45/45（3.10.29）。

## 3.10.28（2026-12-17）

影片頁稿件編號只顯示一個：原本同時顯示 BV 號與 av 號（3.8.12 起），現改為**有 BV 號一律只顯示 BV 號**（含已分配到 BV 號的早期影片，BV 號由 av 號確定性推得），**僅當影片確實沒有 BV 號時才顯示 av 號**，兩者都沒有（如番劇單集）則不顯示；點按仍複製所顯示的編號。規則抽成 `IdUtils.videoIdLabel()`（`lib/utils/id_utils.dart`），新增 5 支單元測試（`test/utils/video_id_label_test.dart`）。同時修正 `CHANGELOG.md` 3.10.24 段落錯置於主標題之上的排版。

# 更新日志
## 3.10.24（2026-12-13）

多語言遊戲術語庫全庫刷新並擴充：《白銀之城》補至開服態（149 → 227 條，五語齊 151 條，含 21 名角色五語姓名稱號、戰鬥系統、抽卡貨幣、偵探行令與開服活動的官方五語名）；明日方舟同步國服 80.2.0（5,771 條，基線零損失）；崩壞：星穹鐵道擴充至 7,478 條；賽馬娘擴充至 364 條；內嵌詞條總數 20,381 → 21,442。


按 Keep a Changelog 的思路编写,留个记录,方便知道每次更新都改了什么,也方便用户查看更新内容.

## 3.10.27

**上游同步：雙指雙擊開關彈幕 ＋ HTTP/2 相容 http/1.1。**

- **雙指雙擊開關彈幕（PiliNara `8bbec15b2`）**：新增 `TwoFingerDoubleTapGestureRecognizer`，播放頁雙指雙擊螢幕快捷開關彈幕（帶「已開啟／已關閉彈幕」提示），控制鎖定或未啟用時不響應；設定新增「雙指雙擊開關彈幕」開關（`enableTwoFingerDoubleTapDm`，預設開）；含 12 項手勢辨識單測。
- **HTTP/2 相容 http/1.1（PiliPlus `0a095bd27`）**：`ConnectionManager` 的 `supportedProtocols` 由僅 `h2` 改為 `['h2', 'http/1.1']`，修正只提供 http/1.1 的伺服器在 TLS 握手階段以 `no_application_protocol` 拒絕的問題。
- **說明**：PiliPlus 12-13~16 其餘提交經逐條評估，多為本庫已自研覆蓋或不適用（依賴升級／平台渲染／macOS AppDelegate 等），其餘大改按 L 級另批，本次不併入。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 279/279、README 45/45（3.10.27）、尾句繁體校驗通過。

## 3.10.26

**改進更新檢查：回前景與啟動後補查，不再長期收不到新版本推送。**

- **回前景再檢查**：`AppLifecycleState.resumed` 時調用 `Update.checkUpdate()`（內部 30 分鐘節流 + 同版本去重），解決桌面端常駐不重啟就一直收不到更新提示的問題。
- **啟動後延遲二次重查**：進入主界面後延遲約 10 秒再強制補查一次（`force` 繞過節流），覆蓋「啟動瞬間網路／代理／DNS 未就緒」導致首查失敗的窗口。
- **失敗可見化**：延遲二次仍拉取失敗時給一次輕提示（「檢查更新失敗，請檢查網路」），不再完全靜默。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 267/267、README 45/45（3.10.26）、尾句繁體校驗通過。

## 3.10.25

**修復字幕分批翻譯卡住播放（當前段譯不出即降級放行，不再永久暫停）。**

- **當前段失敗／逾時即降級放行**：`SubtitleTranslationProgress` 新增 `currentChunkFailed`；`shouldBlockPlayback` 在當前塊已判失敗（接口拒絕／逾時／校驗不過）時不再阻塞，降級顯示原文並繼續播放，後台協調器仍會重試該塊——修復「播放中途突然停住、字幕卡死無法續譯、手動點開又被暫停、要等很久出現失敗提示才能繼續」。
- **手動播放寬限**：因字幕暫停後用戶手動點開播放，立即進入本段降級放行，不再被下一次緩衝判定拉回暫停。
- **看門狗兜底**：為等當前塊而暫停超過約 12 秒仍未譯出，自動放行原文繼續播，杜絕長尾卡死。
- **快速失敗**：播放頁單塊逾時 60s→15s、重試 2→1 次，配合降級放行使最壞等待從數分鐘降到十幾秒；並清理死代碼 `shouldPause`、統一 `canStart` 與放行判據。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 267/267、README 45/45（3.10.25）、尾句繁體校驗通過。

## 3.10.23

**便攜版真正便攜（數據寫入程式目錄）與圖片快取目錄可自訂。**

- **便攜版真便攜**：Windows 便攜包（`*_portable.zip`）在 exe 同目錄內置 `portable` 標記檔案，啟動時偵測到即把 Hive 設定、圖片快取、WebView 資料與預設下載目錄全部寫入 exe 旁的 `PiliBabelData` 資料夾，不再落到 `%APPDATA%\com.example\PiliBabel`；安裝版不含該標記，仍使用系統應用資料目錄，兩者互不影響。
- **圖片快取目錄可自訂**：桌面端設定新增「圖片快取路徑」，可像下載快取一樣指定、重置或複製圖片快取目錄（切換後重啟生效）；未指定時沿用預設位置。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 266/266、README 45/45（3.10.23）、尾句繁體校驗通過。
- 感謝 @masktao 的反饋。

## 3.10.22

**同步上游 PiliNara 2.2.1 改進、術語庫復核與擴充，以及 45 國語言 README 精簡與跨語種清理。**

- **多帳號續播優先級與手動拖進度恢復**：新增 `PlaybackResume` 狀態模型，並行查詢記錄與影片帳號初始進度（歷史入口顯式進度優先），在播放器開啟與緩衝完成前保護使用者手動定位與「從頭觀看」，並修正自動跳過廣告／片頭觸發時機；同步 `BlockMixin` 與 `VideoDetailController`、`UgcIntroController`。
- **聽視頻返回視頻頁進度雙向同步**：在聽視頻頁內的拖曳尋址、播放推進與播完事件即時回寫至對應的 `VideoDetailController`（支援 `autoPlay` 與重置隔離），返回視頻頁時直接將既有 `PlPlayerController` 定位至同步位置，無需重新開啟媒體流。
- **音量增強與播放模式隔離**：新增 `volume_boost` 與 `setVolumeCapped`，將初始音量安全限制在 100% 內再套用增益，隔離視頻、聽視頻與直播間音量邏輯，並將 `pubspec.lock` 中 `media_kit*` 相依更新至 `34610daf`。
- **操作與桌面端體驗改進**：
  - **分欄邊緣拖拽條**：優化 `VideoPaneResizer` 貼邊對齊與延遲懸停反饋（移植 `video_pane_resizer_test.dart` 29 項測試）。
  - **長按上滑鎖定倍速開關**：倍速設定新增 `enableLongPressSpeedLock` 開關，控制長按倍速時是否啟用上滑鎖定。
  - **推薦頁單批載入數量**：推薦設定新增 `rcmdLoadLimit`，搭配 `RcmdController` 批次數量控制並保留 PiliBabel 的推薦模式與預取鏈路。
  - **其它適配與細節**：直播切換點播時重置純音訊 `vid` 旗標；扁平化彈幕屏蔽規則入口列；修復大字型縮放下的評論保存面板佈局；修復下載詳情卡片與相關推薦橫向卡片（`adaptive: true`，同時保留 PiliBabel `#12` 單欄相關列表）的按鈕重疊；新增 `MainController.useBottomNav`；為桌面端 `window_manager` 補齊視窗位置邊界校驗與最大化狀態保護。
- **遊戲術語庫復核與擴充（19 張詞表，20,381 條內嵌詞條 / 7,450 別名 / 2,851 片段形式）**：擴充《白銀之城》（`141 → 149`）與《崩壞：因緣精靈》（`105 → 132`），補充《原神》（`11,644`）、《絕區零》（`5,169`）與《鳴潮》（`1,453`）已核驗條目；清理前期匯入的雜訊詞條與 72 處歷史殘缺模板儲存格（`0` 違規、`0` 重複鍵）。
- **45 語 README 精簡與校對**：將 45 份 README 後半部的版本更新紀錄精簡為 5 個階段摘要並加入 3.10.22 條目（各語種均以原生語言書寫）；修正繁體中文版段落錯位與字體譯名簡字（`霞鶩文楷`），清理波斯語／緬甸語／傳統蒙文 README 中的跨語種混入與缺逗號問題。
- **驗證**：`flutter analyze --no-pub` 0 error；全量 `flutter test` **266/266** 通過（含新移植 4 份測試）；45 份 README 一致性校驗、跨語種審計與繁體檢查全部通過。

## 3.10.21

**修復打開外部連結失敗時的容錯（不再彈出原始異常代碼）。**

- 內置 WebView 遇到 `intent://` 外部連結、設備上無對應 App（例如未安裝 Google Maps）時，`PageUtils.launchURL` 會自動把 `intent://host/path` 還原為 `https://host/path` 用瀏覽器打開；仍失敗才給友好提示「無法打開外部應用，可能未安裝對應的 App」，不再把 `PlatformException(ACTIVITY_NOT_FOUND, …)` 原文彈給用戶。
- 一般 https 連結啟動失敗亦改為友好提示（不再輸出英文 Could not launch）。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 211/211、README 45/45（3.10.21）、尾句繁體校驗通過。

## 3.10.20

**保存視頻封面改為默認原圖（最高分辨率）。**

- 保存封面時自動去掉 B 站圖片的 `@480w_270h_1c.webp` 等縮放/格式後綴（新增 `ImageUtils.originImgUrl`），下載原分辨率原圖，不再保存縮略圖；不影響界面顯示用的縮略地址。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 211/211、README 45/45（3.10.20）、尾句繁體校驗通過。

## 3.10.19

**修復傳統蒙文（mn-Mong）排版與數字：行高過大導致標題/按鈕溢出，數字標點未本地化。**

- 行高：語言為 mn-Mong 時，主題層全部 TextTheme 樣式套用 height 1.0 + even leading；首頁卡片標題 height 由 1.38 改為 1.0。修復四行標題被裁、多行按鈕（如「我的」快捷入口）第三行壓線/溢出。
- 數字/標點：譯文管線在傳統蒙文轉寫後，將阿拉伯數字 0–9 轉為蒙古文數字（U+1810–1819），並將常見西文句讀標點轉為傳統蒙古文標點（。᠃、，᠂、：᠄、！᠅、…᠁）；跳過 {0} 佔位符；動態數字（播放量/時長等）不全局替換；括號/引號等無傳統蒙文對應者保留。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 211/211、README 45/45（3.10.19）、尾句繁體校驗通過。
- 備註：行高預設 1.0 待真機微調。
- 感謝 @masktao 的反饋。

## 3.10.18

**放寬即時字幕的播放放行條件：當前位置字幕譯出即續播，不再等整集。**

- 「實時字幕不足時自動暫停」開啟時，播放放行改為只看「當前播放位置所在的字幕分塊是否已譯」——譯出即繼續，不再要求前方連續 N 秒覆蓋、也不再用「譯到結尾」兜底，修復長視頻下退化成「等整集翻譯才播」的問題。
- 「緩衝閾值」語義修正為「向前預取字幕秒數」（5~120 秒，預設 15）：僅影響翻譯提前量/lookahead，不再阻塞播放；設置頁文案同步更新。
- 「等翻譯完成再播放」仍預設關、「實時字幕不足時自動暫停」仍預設開。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 211/211、README 45/45（3.10.18）、尾句繁體校驗通過。
- 感謝 @masktao 的反饋。

## 3.10.17

**重構內建傳統蒙文（`mn-Mong`）翻譯管線為「官方西里爾蒙文單次翻譯＋本機離線高精度轉寫」（方案 A）＋ 修復 3.10.16 彈幕／字幕／介面字體被 `Noto Sans Mongolian` 覆蓋問題。**

- **傳統蒙文（`mn-Mong`）內建翻譯管線重構（方案 A）**：
  - 實測確認 B 站免費內建模型 `Index-Translate-35B-A3B` 對傳統蒙文提示詞成功率低（易退回西里爾蒙文或漏翻原文），3.10.16 的二次重譯機制導致大量介面與彈幕逾時丟失；現改為直走高成功率、單次請求的官方西里爾蒙文（`mn`）提示詞（約 1–3 秒返回），徹底移除二次重譯回退。
  - 將 MIT 授權的 `@gege-mn/gege-converter` / `@gege-mn/mongol-bichig` 完整轉寫演算法移植為純 Dart 模組（`lib/services/ui_translate/mongolian_converter/`），並隨應用打包壓縮詞典 `assets/mongolian/cyrl_to_mong_lexicon.json.gz`（353,082 bytes ≈ 345 KB）與 `assets/mongolian/GEGE-LICENSE.txt`，於本機離線即時轉寫為傳統蒙文（`U+1800–U+18AF`）。
  - 新增 87 條高頻 UI 離線傳統蒙文對照表（`mongolian_ui_translations.dart`），首頁／導航／設定等常見文案零請求即時命中；自備 API 仍直譯傳統蒙文，僅對零星混入的西里爾單詞作原地離線轉寫。
  - `UiTranslateService.isStaleTranslation` 自動識別並淘汰 3.10.16 殘留的西里爾蒙文／漢字快取，切回語言即可自動自癒重翻。
  - 語言選擇器（`LanguageSearchList`）中的傳統蒙文項目由原本紅色「官方清單外」提示改為藍色傳統蒙文標註，說明其由內建轉寫器自西里爾蒙文轉寫。
- **修復彈幕、字幕與一般介面的字體覆蓋回歸**：
  - 使用 `fontTools.subset` 將 `assets/fonts/NotoSansMongolian-Regular.ttf` 精簡為純傳統蒙文字形子集（388,172 → 335,932 bytes ≈ 328 KB，保留 175 個蒙文區塊與必需控制字形及完整 GSUB 連寫查找表，移除 346 個誤夾帶的 ASCII／拉丁字母／數字與 CJK 標點字形）。
  - 將 `Pref.enableCustomDanmakuFont` 預設值由 `false` 改為 `true`（未主動切回系統字體時預設跟隨全域字體如「霞鶩文楷」或自選字體），並修復字體設定頁兩處「重置」同步將彈幕字體恢復為跟隨全域。
  - `canvas_danmaku` 僅於彈幕內容實際包含傳統蒙文字元時才掛載蒙文回退字體，避免全域污染其餘彈幕排版；同時修復 `DanmakuScreen.didUpdateWidget` 在切換字體或回退清單時未觸發 `_updateOption` 重繪的問題。
  - 全量排查字幕、評論區與主題樣式：`ThemeUtils` 於系統預設字體下僅在目標語言為 `mn-Mong` 時附加蒙文回退字體（切換語言即時刷新主題）；播放器字幕改直接繼承主題字體回退（移除無條件強制掛載）；語言選擇器僅在 `mn-Mong` 條目掛載蒙文回退；確認評論區正文無硬編碼字體、正常繼承全域字體。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` **211/211** 通過（含傳統蒙文轉寫、字體子集與彈幕渲染像素回歸、`mn-Mong` 藍色標註元件測試）、`verify_readmes.py` 45/45 一致且 `check_tail_traditional.py` 繁體檢查通過。

## 3.10.16

**新增《藍色星原：旅謠》五語術語集（`azurpromilia`）＋ 傳統蒙文（橫排從左至右）README 與應用內翻譯目標 ＋ 內建無襯線傳統蒙文黑體字型 `Noto Sans Mongolian`。**

- **《藍色星原：旅謠》術語集（`azurpromilia`）**：依據五大官方網站（簡中、繁中、英文、日文、韓文）與 Biligame、PromiliaDex、wikiru.jp、Fandom 等資料來源交叉核對，收錄 263 條專有名詞（角色 24 條、奇波 215 條、地點 13 條、種族勢力 3 條、專有系統概念 8 條，其中五語全齊 210 條；無官方／維基來源者嚴格留空不機翻）；術語庫擴增至 **19 張表**、內嵌 **20,140** 條（`glossary_tables.dart` 與 `game_glossary.dart` 同步更新，零污染單元格）。
- **應用內新增傳統蒙文（`mn-Mong`）與字型內嵌**：
  - 於 `appLanguages` 新增 `mn-Mong`（自稱 `ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ`，現代常見水平從左到右橫寫、`isRtl == false`、`nativeScript: 'mongolian'`，緊鄰西里爾蒙文 `mn` 之後），補齊英文／中文搜尋別名與 `mn_Mong` locale 解析，並於內建／自備 API 介面與字幕翻譯中加入傳統蒙文字母（`U+1800–U+18AF`）約束及西里爾／漢字混入自動重譯。
  - 內建無襯線（黑體）傳統蒙文字體 **Noto Sans Mongolian**（`assets/fonts/NotoSansMongolian-Regular.ttf`，388,172 bytes ≈ 379 KB，`SIL Open Font License 1.1`），透過 `AppFont.bundledFontFallback` 掛載至全域主題（`ThemeUtils`）、語言選擇列表（`LanguageSearchList`）、播放器字幕（`PlPlayerController`）、彈幕（`canvas_danmaku` 與 `DanmakuOptions`）及「關於」頁內建字體致謝，不依賴系統字體即可清晰識讀。
- **多語 README 擴展與同步**：新增水平從左至右橫排傳統蒙文版 [`README.mn-Mong.md`](README.mn-Mong.md)，並同步全部 **45 份 README**（語言切換欄、清單外語言數 6 → 7、術語表數 18 → 19 與 20,100+ 條更新）。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 201/201（含 `traditional_mongolian_language_test.dart` 新增 6 條斷言）、`verify_readmes.py` 45/45 一致且 `check_tail_traditional.py` 繁體檢查通過。

## 3.10.15

**未登入狀態支援客戶端本地觀看記錄（預設 200 條）＋ 修復多連接代理（MediaProxy）結尾卡頓問題。**

- **未登入本地觀看記錄（PR #16）**：未登入時將投稿視頻、番劇／影視／課堂、直播與專欄觀看記錄持久化存儲在客戶端本地 Hive（`GStorage.localHistory`），預設保留最近 200 條；觀看記錄頁、歷史搜尋頁及「我的」頁橫向快捷卡片自動切換為本地數據，支援分類篩選、簡繁相容搜尋、單條／多選／已看刪除、清空與暫停／恢復記錄、拖動進度立即落盤與任意入口自動續播；並在「設置 → 其他設置 → 本地觀看記錄上限」新增條數上限設定（調小後自動清理超出上限的舊記錄）。
- **MediaProxy 結尾卡頓修復（PR #17）**：開啟多連接代理時，由「一次性平分剩餘文件」改為「首片 512KB + 穩態 2MB」階梯滑動窗口分片拉取（單片失敗自動重試、及時歸還 keep-alive 連接池），避免後半段長連接閒置觸發 TCP Zero Window 被 CDN 超時斷開；響應寫完後顯式關閉並透傳 mpv 的 `User-Agent`/`Referer`、快取文件元信息；同時在 `_checkPlaybackStall()` 增加視頻最後 3 秒保護，避免收尾階段誤觸發換線／重載。
- **審查微調**：設置項「本地觀看記錄上限」改為參數化 `uiTxP` 佔位符避免改數字觸發重複翻譯；`GStorage.clear()` 同步清理 `LocalHistoryService` 內存快取；`MediaProxy` 首片回源退回單連接時立即中止已預發分片並修正註釋；補充 `History`/`HistoryItemModel` JSON 往返單測。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 195/195、`verify_readmes.py` 44/44（3.10.15）。
- 感謝 @mklm1525 透過 PR #16 與 PR #17 貢獻這兩項改進。

## 3.10.14

**「實時字幕不足時自動暫停」的恢復閾值改為可調（5~120 秒，預設 15），新增滑軌、數字輸入框與實時秒數顯示。**

- 此前「緩衝到 60 秒後自動繼續」為固定值；現可在「我的 - 設置 - AI 翻譯」調節：滑軌 5~120 秒、旁邊數字輸入框可直接輸入（5~120，輸入後滑軌同步），滑軌下方小字實時顯示當前秒數。預設 15 秒。
- 翻譯預取範圍與「恢復播放」判定均跟隨該閾值；「實時字幕不足時自動暫停」仍預設開啟，「等翻譯完成再播放」仍預設關閉。
- 修復此前「只關『翻譯完了再播放』仍因字幕緩衝反覆暫停」的體驗（該暫停實際來自預設開啟的『實時字幕不足時自動暫停』，現其恢復閾值可調小以更快續播）。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 192/192、`verify_readmes.py` 44/44（3.10.14）。
- 感謝 @masktao 的反饋。

## 3.10.13

**術語表全量刷新 + 三張原本空著的術語集補齊。**

- 術語表刷新（18 表全部對到最新遊戲版本）：原神重採 HoYoWiki 官方資料（11,506 → 11,643 條）；崩壞：星穹鐵道升到 4.7（6,301 → 6,407）；絕區零換用 3.3 版社群翻譯庫並重採 Fandom「Other Languages」（4,963 → 5,169）；鳴潮日文名補到 4.0（1,448）；明日方舟換用 2026-11-13 客戶端資料（5,619 → 5,718）；崩壞3／蔚藍檔案／妮姬各有增量；NIJISANJI 官方站重採（239 → 241）。
- 內嵌條目 19,482 → **19,876**；全量資料 31,810 → 32,520 條。
- 補齊三張原本空著的術語集：
  - **白銀之城（Silver Palace）21 條**，簡中／繁中／英文／日文／韓文五語齊全（官方網站語系包 + Fandom）。
  - **崩壞：因緣精靈（Honkai: Nexus Anima）105 條**，其中 104 條五語齊全（Fandom 逐頁 Other Languages）。
  - **星布谷地（Petit Planet）25 條**，簡中 14 條、英文 25 條；日文與韓文暫留空——官方日／韓站尚未發布實體名，不音譯、不機翻。
- 三個遊戲名同步寫進術語表清單（簡中／繁中／英／日／韓），並在術語集頁面顯示。
- 修掉兩個會污染詞表的問題：絕區零重建時會靜默丟掉 3,148 條 Fandom 補充條目（已補回）；NIJISANJI 有 32 條詞條的簡中／韓文被寫成企劃名「彩虹社／니지산지」（已清除 64 個錯誤單元格）。
- 驗證：19,876 條內嵌內容、別名 7,339、片段 2,827 形態；六張常量表零重複鍵，`dart format` 完整解析通過，獨立 Dart 工程實跑載入斷言通過。

## 3.10.12

**修復切換 AI 翻譯目標語言後翻譯停擺（需重啟）的問題；術語庫新增 3 個空術語集。**

- 翻譯調度：切換目標語言時強制復位翻譯閘門（取消定時器、作廢舊一輪 flush），單條請求超時改為 60s、每輪 flush 加 150s 看門狗——修復「某語言請求卡住導致 `_busy` 永久為真、之後切任何語言都不翻譯、只能殺進程重啟」的問題。
- 術語庫：新增 3 個空術語集（當前 0 條，待後續補）：白銀之城（Silver Palace）、星布谷地（Petit Planet）、崩壞：因緣精靈（Honkai: Nexus Anima）。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 192/192、`verify_readmes.py` 44/44（3.10.12）。
- 感謝 @masktao 的反饋。

## 3.10.11

**「標題完全顯示」預設值按目標翻譯語言自動設定，且始終可手動調整。**

- 目標語言為 簡體中文／繁體中文／粵語／簡體吳語／繁體吳語／台灣閩南語 時，預設關閉（卡片標題最多 2 行，與原版一致）；其餘語言（含 Tâi-gí 白話字台灣閩南語）預設開啟（多行留余量，因外語譯文通常更長）。
- 未開啟翻譯時預設關閉。
- 「標題完全顯示」按鈕始終可手動調整並即時生效（不會被自動重置）。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 192/192、`verify_readmes.py` 44/44（3.10.11）。
- 感謝 @masktao 的反饋。

## 3.10.10

**修正 WebDAV 設置備份文件名（piliplus → pilibabel），並相容恢復舊備份。**

- 設置備份文件名由 `piliplus_settings_<platform>.json` 改為 `pilibabel_settings_<platform>.json`（不再帶 piliplus 後綴）。
- 恢復時若無新文件名，自動回退讀取舊 `piliplus_settings_<platform>.json`，老備份仍可恢復。
- 另：issue #14 經提出者確認——重新下載 3.10.8 便攜包版本無誤，之前是覆蓋到舊目錄所致，非發佈缺陷。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 192/192、`verify_readmes.py` 44/44（3.10.10）。
- 感謝 @masktao 的反饋。

## 3.10.9

**隱藏標題欄後左側導航欄底部新增「關閉窗口」按鈕。**

- 桌面端隱藏系統標題欄時，左側導航欄（NavigationRail／單欄）底部自動出現「關閉窗口」按鈕，點擊即關閉窗口；顯示標題欄時不顯示。
- 另：核驗 3.10.8 便攜包內 exe 與 app.so 均為 3.10.8.6557，發佈產物正常（issue #14 為用戶側舊文件／覆蓋解壓所致，非發佈缺陷）。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 192/192、`verify_readmes.py` 44/44（3.10.9）。
- 感謝 @masktao 的反饋。

## 3.10.8

**修復相關視頻側邊欄變兩列、「標題完全顯示」開關失效。**

- 相關視頻：側邊欄固定單列（窗口播放不再被擠成兩豎列）。
- 標題完全顯示：修復該開關對首頁推薦失效的問題；`videoTitleFull` 默認改為緊湊 2 行（與網頁/plus 一致），開啟後可完整顯示 4 行；AI 翻譯開啟時仍自動完整顯示長譯文。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 192/192、`verify_readmes.py` 44/44（3.10.8）。
- 感謝 @masktao 的反饋。

## 3.10.7

**主頁推薦視頻卡片固定 2 行標題、排版更緊湊，與網頁一致。**

- 主頁推薦（rcmd）視頻卡片標題最多顯示 2 行，網格不再為「完整標題」額外抬高 38px，單行標題卡片不再留大塊空白；與網頁/plus 保持一致。
- 其它頁面的「完整視頻標題」設定保持不變，長譯文標題仍可完整顯示。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 192/192、`verify_readmes.py` 44/44（3.10.7）。
- 感謝 @masktao 的反饋。

## 3.10.6

**修復倍速設定無法重複修改，以及 CDN 列表測速全部失效、所選 CDN 對點播不生效導致的卡頓。**

- 倍速設定：「默認倍速」「默認長按倍速」兩行現可直接點擊，彈出倍速選擇器設為默認，可反覆修改（此前點擊無反應）；底部選單改用當前 context 的 `Navigator` 關閉。
- CDN：修復 APP 同源播放時把 APP 直鏈當測速樣本、導致 CDN 列表全部 403 失效的問題（改為自取 Web 樣本，取樣失敗給明確提示）；用戶顯式選擇自訂 CDN 或非預設 CDN 服務時，點播改走 Web 直鏈，使所選 CDN 真正生效、改善卡頓；預設用戶不受影響。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 192/192、`verify_readmes.py` 44/44（3.10.6）。

## 3.10.5

**播放器「彈幕數」控件：全屏佈局可選顯示當前分 P 的彈幕數。**

- 全屏播放器佈局編輯器新增「彈幕數」控件，可由使用者拖入或隱藏。
- 視頻頁頂部在「正在看人數」同一行展示當前分 P 的彈幕數；數據複用 `DanmakuDensityTrend.fetchAll`，按分 P 緩存，進入或切換分 P 時自動拉取並可取消。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 192/192、`verify_readmes.py` 44/44（3.10.5）。

## 3.10.4

**直播控制器拆分為 11 個 mixin 模組（結構重構、行為不變），新增介面文本接入 AI 翻譯。**

- 直播控制器重構：`live_room/controller.dart` 拆分為 11 個 `controller_mixin`（data／block／time／size／like／sc／dm／dm_stream／dm_trim／trace／medal），檔案由約 1330 行降至 554 行，使用者功能不變。
- 介面翻譯：9 個頁面／控制元件的新增文字接入 `uiTx`／`uiTxP`（粉絲牌、彈幕回覆縮進、全螢幕佈局編輯、播放器控制面、動態富文本面板等）。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 192/192、`verify_readmes.py` 44/44（3.10.4）。

## 3.10.3

**上游同步收尾：完整線程評論、文章倒序、proto 更新與直播模型遷移。**

- 完整線程評論：`ReplyThreadedIndentBox`、折疊/展開、可折疊評論列表（`FoldCard`/`FoldList`）；`ReplyItemGrpc` 增加 depth/reason/collapsed/toggleCollapse/onScrollLeft。
- 文章正文倒序：`ArticleOpus`/`OpusContent` 改用 `SliverListReverse`；19 處 `/articlePage` 統一 `PageUtils.toArticlePage`。
- proto/模型：`ReplyInfo` 按上游 f521 整類同步（修正 tag 18 衝突）、`HotReplyInfo`、`HotspotCard`、`MixedCard.hotspot`、`FoldCard`/`FoldList`；`live_dm_block` → `live_info_by_user` 遷移。
- 直播/外殼：直播彈幕屏蔽規則管理卡片與開關、live trace start/stop、main ESC 返回 `maybePop`。
- 未包含：11 個 controller mixin 拆分、`dmCount`、68fb reduce rebuilds（明確不做）、上游 scaffold/tabs 補丁（依賴 material_ui 新版）。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 192/192、`verify_readmes.py` 44/44（3.10.3）。

## 3.10.2

**修復「主頁 → 消息 → 收到的讚」頁面的介面翻譯。**

- 「最新／累計」、讚了我的彈幕／評論／視頻、點讚者暱稱、我的評論／彈幕內容與視頻標題現在都會進入翻譯。
- 「點讚詳情」頁的業務／標題、點讚者暱稱與「讚了我」同步翻譯。
- 驗證：`flutter analyze` 0 error、全量 `flutter test` 192/192、`verify_readmes.py` 44/44（3.10.2）。

## 3.10.1

**播放器佈局編輯、雙欄比例與豎屏／macOS 修復。**

- **全屏播放器佈局編輯**：控件可在標題／操作／底部／左右區域間拖拽排序與隱藏，保存後按橫豎屏恢復；入口在播放器「…」菜單。
- **播放頁雙欄比例**：可拖拽分隔條 + 「頁面比例」入口，比例持久化。
- **豎屏佈局編輯**：安全區、預覽寬度 460、隱藏返回主頁／電池／時鐘。
- **macOS 雙擊全屏**：延遲到雙擊確認後切換（Windows／Linux 不變）。
- **下載面板 UI、動態 fold_action**：同步上游收尾。
- **兼容說明**：佈局兼容舊鎖定／截圖／電池／在線開關；本庫無彈幕數統計，佈局編輯器不提供 `dmCount`。
- **驗證**：`flutter analyze` 0 error、全量 `flutter test` 192/192、`verify_readmes.py` 44/44（3.10.1）。

## 3.10.0

**同步上游 PiliPlus 2.2.1 / PiliNara（阶段 1～4），並修復一批下載、播放、賬戶問題。**

- **播放器／彈幕**：彈幕屏蔽規則開關與暫停提示、已加載規則恢復；緩存視頻彈幕密度進度條；線程化評論（簡化縮進／折疊）；動態 `fold_action` 的「全文」跳轉與 `ArticleType` 統一入口。
- **內容頁**：評論用戶名稱關鍵詞過濾；專欄列表倒序；`parseRedirectUrl` 簡化；空列表首次屏蔽頻道／標題修復。
- **下載／離線**：離線音量均衡（保存、更新、離線播放讀取）；下載清晰度變化後刷新隊列；DASH 空流保護；下載條目缺音量信息修復。
- **直播**：觀看 trace 上報；粉絲勳章管理頁（`/fansMedal`，個人主頁菜單入口）；自動佩戴直播間粉絲牌（默認關，修復 `lookupV2` 場景）；`UinfoMedal` 等值比較。
- **賬戶／網絡**：匿名 buvid 獲取修復；mpris 換上游 fork；Material 補丁更新；手工補 `ParentReplyMember` proto 字段；懸浮底欄改版；簡介緩存按鈕顯隱開關。
- **兼容說明**：粉絲牌管理採用兼容式落地，未拆 controller mixin、未遷移 `live_dm_block`；線程評論未移植上游縮進／折疊組件，採用簡化實現；階段 5（全屏佈局編輯／雙欄比例）不在本版。
- **驗證**：`flutter analyze` 0 error、全量 `flutter test` 192/192 通過、`verify_readmes.py` 44/44（3.10.0）、尾句繁體校驗通過。

## 3.9.10

**修復 @masktao 回報的兩個播放器／桌面問題（#7、#8），感謝回報！**

- **播放器時間字體太小且無法調整（#7）**：底部控制欄的時間顯示（當前位置／總時長）此前把字號寫死在 10，既不跟隨「設定 → 字體 → 字號」，也沒有任何地方可以單獨調整。現在基準字號放大到 12，並隨應用字號一起縮放——調大字號後播放器的時間會同步變大，不再是固定的小字。
- **隱藏標題欄後視窗無法拖拽（#8）**：無邊框視窗沒有系統標題欄可抓，關閉「顯示視窗標題欄」後只能卡在原地（只能再進設定打開它）。現在視窗頂部有一條透明拖拽區：按住即可移動視窗，雙擊最大化或還原；在應用內全屏（右鍵影片）或桌面畫中畫下，更可以直接按住影片畫面拖動視窗。
- **驗證**：`flutter analyze` 0 error、全量 `flutter test` 192/192 通過、`verify_readmes.py` 44/44（3.9.10）、尾句繁體校驗通過。桌面拖拽手勢與字體觀感尚未真機驗證。

## 3.9.9

**「聽視頻」與視頻載入徹底解耦：影片載不出來時，退路不再陪著一起死。**

- **聽視頻頁自己取流**：進頁面即以自己的 gRPC 取流（`Listener/PlayURL`）直接起播，**不再接手視頻頁透傳的那條 `audioUrl`**。那條直連是視頻頁那一次取流的產物——視頻載不出來時它要麼根本沒拿到，要麼是一條在當前線路上拉不動、甚至已過期的地址；照它開，聽視頻就跟著視頻一起卡死，而聽視頻本來正是「影片放不出來」時的退路。只有本地快取音頻（`file://` 直鏈）仍從參數進來。
- **進頁面時把視頻那側的載入整條作廢**：在飛的取流結果直接丟棄（回來才重新取一次）、字幕任務全部停掉（聽視頻頁沒有字幕，不必替它載入）、卡在「正在載入」的播放器**卸載當前媒體**，把線路整個讓給音頻。刻意用 `stop()`（只清播放列表）而不是 `dispose()`：`dispose()` 會把單例連同 `_playerCount` 一起歸零，之後 `setDataSource` 會因 `_playerCount == 0` 直接中止，返回視頻頁就再也建不出播放器。視頻本來就已經起播時不走這套，只暫停，回來瞬間續上。
- **起播失敗自動換線**：一次取流拿到的全部候選地址按序當備用線路，主地址起不來就換下一條；全部換完再重新取流（最多 2 次，拿新令牌／新主機）。新增起播看門狗：10 秒還沒拿到任何媒體資訊就算這條地址拉不動，不必再盯著兩個一動不動的 00:00。
- **載入有話說**：載入中、切換備用線路、重新取流三個階段都在進度列左側給提示（既有文案全部接入 AI 翻譯並進預熱清單）。
- **附帶**：`Player.create` 失敗不再讓整頁永久空轉（`_hasInit` 會復位，下次仍可重試）；「下載音頻到本地／快取音頻」的稿源資訊在本頁也能自洽——視頻頁詳情取不到時改用本頁播放列表條目，不再只會提示「音頻資訊還沒載入好」。
- **驗證**：`flutter analyze` 0 error（85 條既有 info，改動檔案零告警）、全量 `flutter test` 192/192 通過、`verify_readmes.py` 44/44（3.9.9）、`check_tail_traditional.py` 通過。真機鏈路未驗證（線路切換時長與提示觀感）。

## 3.9.8

**修復 @masktao 回報的兩個字體設定問題（#5、#6），感謝回報！**

- **寬視窗（雙欄）下字體改動無法保存（#5）**：雙欄佈局中字體頁以內嵌方式呈現、沒有 AppBar，而「重置／確定」按鈕只放在 AppBar 上——字體改動從而**沒有任何保存入口**，重啟後悄悄回退（手機豎屏是推入全頁、按鈕在，所以只在桌面寬窗必現）。現在同一對按鈕在內嵌時落在字體頁頁腳；同時修掉確定後 `Get.back()` 誤把整個設置頁彈掉的連帶問題（內嵌時本頁沒有自己的路由）。
- **設定搜尋搜不到字體（#6）**：搜尋索引此前只聚合七個類別頁的細項，**字體／AI 翻譯／主題／WebDAV／關於五個頁面級入口完全缺席**，搜「字體」一無所獲。現已入索引，點按直接跳轉對應頁面。
- **驗證**：`flutter analyze` 0 error、全量 `flutter test` 192/192 通過、`verify_readmes.py` 44/44（3.9.8）、尾句繁體校驗通過。

## 3.9.7

**新增「跟隨系統語言／鎖定自選語言」開關；啟動語言同步統一為一段引導動畫。**

- **跟隨系統語言（預設）**：每次啟動偵測系統語言，「選擇應用語言」與它不一致時自動跳到設定頁，以引導動畫先滾到 AI 翻譯區、再一步一步走到「選擇應用語言」欄位，打開語言選擇器並在 1.5 秒後自動選中系統語言（這段時間自己點了別的語言或取消，以你點的為準）；選擇器關閉後整個介面隨即以新語言重建。在開關上切回「跟隨」時，若當前語言與系統語言不一致也會立刻彈出選擇器對齊一次。
- **鎖定自選語言**：選到右側後不再自動切換——啟動時不偵測、不打擾，以你在「選擇應用語言」裡選的語言為準。
- **首裝流程統一**：原本只在首次安裝出現的「自動開啟＋已開啟彈窗」引導撤掉；新裝用戶仍會靜默自動開啟 AI 翻譯（內建官方模型），但語言切換與所有用戶一樣走這一套同步動畫。
- **新文案全部接入 AI 翻譯**：開關兩檔「跟隨系統語言／鎖定自選語言」與兩條說明文字都走 uiTx，隨介面語言翻譯。
- **偵測修正**：`zh_Hant` 等帶文字子標籤的 locale 現在正確歸為繁體中文；3.8.10 已下線的語言代碼（簡體粵語、大陸閩南語）不再被映射產出；藏文 README 補回 3.9.6 漏標的版本句。
- **驗證**：`flutter analyze` 0 error、全量 `flutter test` 192/192 通過、`verify_readmes.py` 44/44（3.9.7）、尾句繁體校驗通過。

## 3.9.6

**非首頁搜尋框全部改為輸入即出結果；分段資訊條自動換行，不再把字縮到看不清。**

- **輸入即出結果（200 毫秒防抖，不必回車）**：歷史記錄、收藏夾內容、稍後再看、關注列表、下載列表五個搜尋框由「輸入＋回車」改為停頓即檢索；直播、UP 主空間（投稿/動態）、視頻內評論三組雙欄搜尋同步接入。清空輸入回到未搜尋的初始態；回車仍是立即檢索（直播輸入純數字房間號時，僅回車跳轉，避免逐位輸入時亂跳）。搜尋詞解析與簡繁變體沿用 3.9.5 鏈路，AI 翻譯內部有按詞快取與並發去重，連續輸入不會放大請求量。動態話題/@用戶/設定頁/語言選擇器/音樂視頻列表原本就是實時的，不變。
- **分段資訊條自動換行**：視頻下方那條畫著分段名的進度條，此前標題比分段寬時會把整段文字**等比縮小**——原文長、譯文更長時字被壓到特別細完全看不清。現在改為在所屬分段寬度內**自動換行、最多 3 行**（放不下出省略號），字號恆定 10px 不再縮放；條高按最高分段自動長高，單行時外觀與原版完全一致（15px）。譯文到貨後隨最新內容重排。
- **驗證**：`flutter analyze` 0 error、全量 `flutter test` 187/187 通過、`verify_readmes.py` 44/44（3.9.6）、尾句繁體校驗通過。
## 3.9.5

**全 App 搜尋框簡繁通用，AI 翻譯搜尋詞流程補齊。**

- **簡繁自動相容**：所有搜尋框的輸入詞都會按字級等價表自動展開成簡體、繁體兩套字形，各搜一次再合併結果——輸入「歷史」能搜到「历史」的內容，輸入「历史」也能搜到「歷史」的內容。多候選字（發/髮、幹/乾、臺/檯/颱）另外做單字替身補搜，「頭髮」「乾隆」這類內容不會漏。映射表由 OpenCC 字級字典（Apache-2.0）生成，只做字形歸一、不碰詞彙差異。
- **主搜尋結果頁**：原有的「譯名+原文」兩路合併推廣為「譯名 + 原文 + 簡繁變體」，補搜僅在第一頁生效，翻頁沿主詞繼續。
- **使用者資料搜尋（歷史記錄/收藏夾/稍後再看/關注）**：主詞（原文）零結果時自動改用另一字形頂上——繁體用戶的收藏幾乎都是簡體標題，不能因為字形不合就給個空頁；有結果時把另一字形的命中按條目鍵去重併入。
- **搜尋聯想詞**：輸入繁體時按簡體形請求聯想，聯想位與主內容字形一致。
- **AI 翻譯搜尋詞補齊**：直播搜尋、UP 主空間搜尋（投稿/動態）、視頻內評論搜尋、發動態的話題搜尋與 @用戶搜尋此前直接拿輸入詞去查，現在統一走「界面語言 → 簡體中文」的搜尋詞解析與簡繁變體；下載列表、音樂視頻列表、設定頁搜尋三個本地過濾框也接入回譯候選與簡繁歸一匹配（本地列表顯示的是譯文標題，照著看到的字打也能搜到原文條目）。
- **繁體輸入不再送 AI 回譯**：繁體輸入此前會被當成外語送去模型回譯成簡體，現在認定為「中文原文」直接檢索——簡繁互轉交給確定性的字形變體，不依賴模型，也不會把繁體詞翻得面目全非。語言選擇器的搜尋摺疊同樣疊加了字形歸一，「吳語/吳語」兩種寫法都能搜到。
- **驗證**：`flutter analyze` 0 error、全量 `flutter test` 187/187 通過（新增簡繁相容測試 9 條）、`verify_readmes.py` 44/44（3.9.5）、尾句繁體校驗通過（nan 的「做伙」為教育部辭典標準寫法，按片語白名單豁免）。

## 3.9.4## 3.9.4

**聽視頻頁的上載圖示改回「下載音頻到本地」。**

- **根因**：聽視頻頁（播放界面）右上角的下載圖示接的是 `AudioCacheService`——那是**軟件內緩存**，檔案寫進 App 自己的儲存區、列在「離線緩存 → 緩存音訊」裡。圖示在字面上承諾的是「下載」，實際上你選的資料夾裡永遠不會出現任何檔案。上一輪 AI 把入口接錯了線。
- **修法**：圖示改接 `LocalDownloadService.downloadAudio`，與「下載到本地 → 下載音頻」同一條路徑——存進你設定的下載資料夾，並在「離線緩存 → 下載音頻」裡帶進度顯示。沒設定過下載位置時直接彈系統資料夾選擇器，不再把人甩去設定頁。
- **緩存入口保留**：原本的「緩存音頻」沒刪，移進右上角 ⋮ 選單；兩條入口都補了副標題，直接寫明檔案落在哪（「存進 App 的緩存區，可在『離線緩存』裡查看」／「存成檔案放進你選的資料夾，可在『下載音頻』裡查看」）。同名兩條入口本來就是這次混淆的來源。
- **音質面板共用且會跟著變**：`showAudioCacheQualityPicker` 新增 `title` 參數，標題與說明跟著入口走（緩存音頻／下載音頻到本地），不再一律寫「緩存音頻」。
- **兩條路徑其餘行為不變**：保持原容器不轉碼、所選音質拿不到時降到最接近的一檔、失敗留檔可重試。
- **驗證**：`flutter analyze` 0 error（84 條 info 全在既有檔案）、全量 `flutter test` 178/178 通過、`verify_readmes.py` 44/44（3.9.4）。

## 3.8.9

**彻查清单全量销项：两个「自动翻译」开关补齐、翻译缓存按语言隔离、弹幕翻译提速、发布流程加固。**

详见 [`glossary/AUDIT-DEEP-3.8.8-2026-11-11.md`](../glossary/AUDIT-DEEP-3.8.8-2026-11-11.md) 附录 D 的 24 条销项表。要点：

- **P1（开关形同虚设）**：`_startSubtitleTranslation` 新增 `manual` 判据，自动路径读
  `Pref.uiTranslateAutoSubtitle`，用户手动点按钮/重试/选轨一律绕过开关；弹幕分段
  批量预翻译也读 `Pref.uiTranslateAutoDanmaku`；后台预翻译后续 0–5 个视频在开关
  关闭时归零。关掉开关后，**所有自动字幕/弹幕翻译都会真的停**。
- **P2 缓存**：反向缓存改按语言分桶、落盘带语言码（换语言重启不再串）；新增
  「译文→原文」反向索引，搜索归一化从 O(n) 变 O(1)；`_putCache` 统一写入并加
  5000 条/语言上限；换翻译引擎时重算弹幕翻译开关默认值。
- **P2 字幕/弹幕**：不再写死 `idx = 1` 选 AI 轨；原位换文合并到帧末只扫一次；
  15 秒预译窗口改整段批量；术语表检查改走 App 网络层并加并发取消。
- **P3 健壮性**：失败批次回填重试一次、输出条数异常计数、重译提示会从头开始、
  开启弹幕翻译提示会重新加载、术语表清单来源与信任边界说明、按需下载迁移路径。
- **P3 流程/文档**：`verify_readmes.py` 新增语言数量自动校验（含 5 种数字写法），
  **并发现英文基准 README.md 从来没进过校验循环**——已纳入；新增
  `archive_release_notes.py` 自动归档旧 Release Note；本地清代理流程写进
  `00-READ-ME-FIRST.md`；30 处空 Obx 候选逐条复核为误报（Rx 取值器会间接订阅）；
  44 语言 README 的「覆盖范围」bullet 补上白话字版；docs 的 151+6 → 151+7。
- **验证**：全量测试 179/179、`flutter analyze` 0 error、
  `verify_readmes.py` 44/44（含语言数量校验）、`audit_readme_lang.py` clean。

## 3.8.8

**修好「选择应用语言」里那个完全失效的搜索框，并新增两个「自动翻译」开关。**

- **搜索框修复（3.8.2 起一直坏的）**：搜索监听器只更新了查询变量、**从不触发重建**，列表永远不过滤——输入任何内容都没有反应，按回车也没有。3.8.2 那次「实时出结果」的改造把 `setState` 弄丢了，而当版的 Release Note 却写着「实时出结果无需回车」。现在搜索框抽成独立组件 `LanguageSearchList`（自己持有状态），**输入即过滤，不用回车**；中文输入法组合态也能实时出结果。
- **新增两个开关（默认都开）**：
  - 「自动翻译字幕」——点开视频时自动在后台预翻译字幕；关掉后需要手动点封面上的「翻译字幕」。
  - 「自动翻译弹幕」——点开视频时自动在后台预翻译弹幕；关掉后需要手动点封面上的「翻译弹幕」。
  - 两个开关只影响「自动」这一层，翻译功能本身不受影响；文案已接入 AI 翻译并进预热清单。
- **白话字版台湾闽南语（`Tâi-gí`）挪位**：现在排在「大陆闽南语」与「臺灣閩南語」**之间**，一眼能看出是同一语族的另一种书写；同样带「官方清单外 · 建议自备 API」的小红字提示。
- **语言清单自查**：选择器渲染的就是 `appLanguages` 全集（158 条 = 官方 151 + 清单外 7），已加测试锁住「清单条目与可选列表一一对应」，并新增 `Tâi-gí` 与漢字版台湾闽南语都在列表里的断言。
- **验证**：全量测试 178/178（新增 12 项回归）、`flutter analyze` 0 error、44 语言 README 同步、`verify_readmes.py` 44/44。

## 3.8.7

**AI 翻译语言清单新增 `Tâi-gí` —— 台湾闽南语的纯白话字版本（系统内置名「台湾闽南语（白话字）」，英文名 Taiwanese）。**

- **新增语言项**：代码 `nan-TW-latn`，界面按自称显示 `Tâi-gí`，与汉字版「臺灣閩南語」同组，标为「官方清单外」（与粤语、吴语、闽南语、壮语一致）。
- **只用白话字**：提示词硬性要求全篇以白话字（Pe̍h-ōe-jī，POJ）书写——只能出现拉丁字母、声调附加符号、连字号与标点，**一个汉字都不能出现**；不得汉罗夹用，不得用括号或注释补汉字；人名、地名、作品名等专有名词一律按闽南语读音转写成 POJ。
- **汉字一律算「没翻」**：这一条**刻意不标中文家族**，字幕校验因此在译文里发现任何汉字都会判成未翻译并重试、整轨拒挂——与汉字版「臺灣閩南語」的汉字豁免正好相反。
- **搜索**：`tâi-gí` / `tai-gi` / `taigi` / `Taiwanese` / `POJ` / `白话字` / `闽南语` 都能搜到（自称名的声调符号普通键盘打不出来）。
- **验证**：全量测试 168/168（新增 5 项回归），`flutter analyze` 0 error。

## 3.8.6

**播放栏 HiRes 标识终于真正显示出来了，并按 B 站官方 App 的交互补全：点亮/熄灭可点按切换。**

- **根因**：3.7.0 就加了 `BottomControlType.hires` 和对应控件，但它在一个 `Obx` 里读取 `currentAudioQa`——那个字段当时是**普通字段而不是 Rx**。GetX 的 `Obx` 一旦读不到任何 observable 会直接抛「improper use of a GetX has been detected」，这个控件一构建就异常，所以标识**从 3.7.0 起一次都没渲染过**，并非后来被删掉。
- **改为响应式**：`currentAudioQa` 改成 `Rxn<AudioQuality>`，切轨后标识自动刷新。
- **按规格重做**：
  - 位置移到播放栏「分段信息」的**左侧**；
  - 只显示 `HiRes`，去掉了官方那两个字「无损」；专有名词不接入翻译；
  - 视频**没有** HiRes 音轨时**完全不显示**；
  - 当前音轨是 HiRes 时点亮（主题色描边+淡底），不是则熄灭（灰）；
  - **点按在亮/灭之间切换**：亮→灭 弹「HiRes 音质已关闭」并自动降到 HiRes 以下的最高一档；灭→亮 弹「HiRes 音质已开启」并切回 HiRes。
- **降档取「本条视频真实存在的最高非 HiRes 轨」**，而不是按音质等级硬推——视频可能根本没有杜比轨，硬推会切到不存在的档位。只有连一条非 HiRes 轨都没有时才按等级退化。
- **不写回设置项**：这是一次性开关，不会把默认音质永久改成 HiRes 或永久降档。
- **两条弹窗文案接入 AI 翻译并进预翻译清单**，视频页打开即预热。
- **容错**：音质枚举的 `fromCode` 用 `!` 解包，B 站新增音质码会让播放栏崩溃；新增 `maybeFromCode`，遍历音轨处一律宽松处理。
- **验证**：全量测试 163/163（新增 10 项回归）、`flutter analyze` 无 issue。

## 3.8.5

**字幕翻译改为按「实际起播时间戳」开始加载：从中间续播/带时间戳进入时，先翻你正在看的那一段并向时间轴后方推进，历史分块排到最后；从 0 秒进入行为完全不变。**

- **根因**：点开视频时，后台字幕预翻译在 `onInit` 就先建好了翻译会话，那时播放器还没取流、位置恒为 0；之后播放页 `attach` 用的是**同一个缓存身份键**，协调器（`SubtitleTranslationCoordinator`）命中既有会话后只提升优先级、**不会重新创建 job**，于是播放页传入的 `positionSeconds` 被静默丢弃。而位置监听 `ever` 默认不 `fireImmediately`，视频又正被字幕缓冲策略暂停、位置不动，连「靠播放推进来纠正」的退路也没有。两者叠加导致分块队列永远按位置 0 排序——续播到 30:00 也要先把前 30 分钟逐块翻完，才轮到正在看的那段。
- **修法**：新增 `SubtitleTranslationJob.primePosition()`（`<= 0` 为空操作）与订阅侧透传；播放页在 `attach` 后、挂监听前先写入真实 `position`；后台任务入口新增 `startPositionSeconds`，从 `args['progress']`（毫秒）或 `playedTime` 取续播点，创建 job 时即带上。两条路径互为兜底。
- **实际排序**（每块 20 句，位置 1500 秒）：`74`（上下文依赖块）→ `75`（正在播放块）→ `76 → 77 → 78 …` → 最后才轮到 `0、1…`。
- **未改动**：进入视频默认暂停、等待首屏字幕就绪、缓冲不足自动暂停（`SubtitleRealtimeBufferPolicy`）全部保持原样。
- **验证**：全量测试 153/153（新增 3 条回归）、`flutter analyze` 0 error/0 warning。

## 3.8.4

**并入 saukhoai 贡献的加固（PR #3/#4，适配当前架构）：翻译代理路由 60 秒超时 + 弃置 waiter 清理；新增「实时字幕不足时自动暂停」开关（默认开启）+ 播放等待判据收敛 + 字幕任务放弃后必恢复播放；越南语固定标签 +11。**

- **代理路由超时**：等待翻译代理槽位超过 60 秒即超时；超时的请求会把自己从等待队列移除，避免被弃置的 waiter 在槽位释放时偷走它。超时值纳入共享池身份。
- **自动暂停开关**：新增开关决定实时字幕缓冲跟不上时是否允许暂停播放（默认开，等同原行为）；关掉后视频继续播，缺口处显示原字幕。阻塞判据收敛到单一策略函数，且字幕任务放弃时播放必定恢复。
- **未并入**：他的字幕轨道标签解耦与重试 bound —— 本仓库 3.7.3+ 的字幕重构已覆盖（标签不经 GetX 服务解析、卡死会话已有上限并落成可重试失败）。

## 3.8.3

**品牌图标显示修复：动态「全部投稿」头像与保存面板的应用图标恢复真实全彩 logo。**

- 3.8.0 换图标时沿用了旧「描边城堡」所需的单色着色参数，而满幅渐变图一旦着色会把所有不透明像素刷成同一颜色——头像变成纯白圆盘、保存面板 logo 变成纯灰团。两处着色均已移除，现在与「关于」页一致显示真实彩色图标。

## 3.8.2

**3.8.1 热修复：切换镜像布局不再黑屏，语言搜索第二轮打磨。**

- **镜像切换黑屏**：3.8.1 的翻转动画在动画期间同时挂载了两棵应用树（同一个 GlobalKey 下的两个 navigator），切入/切出镜像语言都会黑屏。改为**单树两阶段翻转**：当前视图转到侧面消失，在该瞬间原地换向，再展开——navigator 不复制，页面状态不丢失。
- **语言搜索**：粘贴的自称名常带不可见双向控制符（RLM、isolate、零宽空格），看着一样却匹配不上，现在比对前剥离；搜索框按输入内容自适应方向（RTL 自称在 LTR 界面下也右对齐）；结果实时更新无需回车；首强方向判定不再把中性字符（空格、标点）当作从左到右。

## 3.8.1

**镜像切换翻转动画 + 语言选择器搜索修复 + 3.7 系收官 Release Note。**

- **镜像切换翻转动画**：切到/切出镜像语言时整层绕 Y 轴翻转 450ms（旧画面转出、新画面转入），替代「卡一下直接切」。
- **语言搜索修复**：此前搜索只按自称名原文比对——维吾尔语自称 'ئۇيغۇرچە' 用不同键盘变体码点（ي/ی/ى、ك/ک、ه/ة/ە）打不出来。现在比对前做**阿拉伯文字母折叠归一**，并给全部非拉丁自称语言加**英文搜索别名**（Uyghur / Arabic / Hebrew / Persian / Kurdish… 44 组），提示文案同步更新。
- **Release Note**：3.7.0→3.8.1 全程改动综述（见 .github/release-notes.md）。

## 3.8.0

**动态「投稿了视频/文章」角标与保存面板的应用角标从旧绿底城堡图标统一换为现行黑蓝渐变 PiliBabel 图标；闲置的 logo_2.png 资产移除。**

## 3.8.0（追加）

**平板横屏：左侧抽屉宽度改为随翻译到货实时重算——此前宽度在响应式范围外按中文原文算死，译文（如「タイムライン」）比原文长时标签溢出指示框。**

## 3.8.0

**弹幕原地切换译文：发出时译文未就绪的弹幕先显示原文，后台翻译完成后在屏幕上自动原地切换为译文，无需重播。封面三按钮改横行排列；首启介绍按左/中/右描述。**

- **canvas_danmaku 收编**：Starfallan fork 整包 vendor 到 `third_party/canvas_danmaku`（path 依赖），`DanmakuItem.content` 改可变并新增 `replaceContent(newText)`——作废图像缓存，下一帧按当前选项重建段落并重新量宽高，xPosition（飞行轨迹）不动。
- **原位换文扫描**：弹幕 view 在 revision 变化时遍历 `scrollDanmaku`/`staticDanmaku` 活体条目；添加时「uiTx 原样返回」的源文本记入等待集合，仅对集合内条目做缓存查译并替换（已换/非源文不重复处理），集合上限 600 防泄漏。mode 7 高级弹幕不做。
- **横行三按钮**：纵列改横行（识图贴角→字幕→弹幕），让位动画沿横行；RTL 跟随阅读方向。
- **首启介绍**：左=识图翻译、中=字幕、右=弹幕。

## 3.7.12

**封面三按钮新增取消/撤销：加载中再点=停止任务+清空已写缓存+复位；已完成（绿勾）再点=撤销+清空后台缓存。**

- **识图**：加载中点按经 `CancelToken` 中止在途请求（下载与推理 POST 均可取消），复位状态；完成后点按清除完成标记（图片翻译无持久缓存）。
- **字幕**：服务新增 `_activeSubscriptions/_activeJobMeta` 注册表；取消=停协调器会话+删检查点文件；撤销=删除该视频/分P/语言的全部产物（vtt+检查点）与注册表条目。播放页已挂载的译文轨不强制卸载（重开视频即回原文）。
- **弹幕**：任务携带取消标志，分段拉取与翻译批次在检查点排空（不再发请求）；已翻译文本按任务内容清单（持久化 `danmaku_pretranslate/<task>.json`）从持久缓存精准移除；撤销同样支持重启后操作。

## 3.7.11

**封面三按钮从纵向改为横向排列：识图翻译贴角锚定不变，字幕、弹幕依次向右延伸；变大/复位动画与让位适配改为沿横行方向；RTL 镜像跟随阅读方向（RTL 时识图贴右角向左延伸）。**

## 3.7.10

**v3.7.9 的重新发布（内容完全一致：RTL 界面镜像）——v3.7.9 的 CI 在 Flutter Setup 步骤因基础设施故障失败，同内容改以 v3.7.10 发布。** my/ug 两语言的 RTL 尾句此前误写版本号 3.7.8，本轮一并修正为 3.7.10（3.7.9）。

## 3.7.9

**从右到左（RTL）界面镜像：界面语言为阿拉伯语、希伯来语、维吾尔语及其他 arab/hebr 文字变体时，导航/列表/对齐/留白自动镜像；图片与视频内容永不翻转，播放器时间轴强制从左到右；封面按钮列与时长角标跟随阅读方向换边。**

- `AppLanguage.isRtl`：按主代码（ar/he/ug）与文字系统后缀（arab/hebr/thaa/syrc；`urd-latn` 等拉丁转写天然排除）判定。
- `_builder` 全局 `Directionality`：切语言经 `Get.forceAppUpdate()` 即时生效。
- 播放器整体强制 LTR（视频时间轴/手势不镜像的国际惯例）。
- 卡片三按钮列与时长徽章：RTL 时贴右侧（手工切 Positioned left/right）。

## 3.7.8

**首次说明弹窗介绍全部三按钮；点开视频自动预翻译弹幕；弹幕预翻译改并发 worker 池（看齐字幕速度）；识图请求按点击顺序串行 + 5xx/连接中断自动重试 + 友好报错。**

- 首次说明弹窗改为三行介绍（弹幕/字幕/识图），文案照旧英文原文+优先翻译。
- `_autoStartDanmakuTranslation()`：与字幕同一触发点、同一身份键，服务内部解析分段与时长，拿不到静默放弃。
- `pretranslateDanmaku` 从顺序逐批改为并发 worker 池（并发度复用 `Pref.subtitleConcurrency`，1~5），进度回调原子计数。
- 识图：全局 FIFO 串行队列（点击顺序=出结果顺序，修「同时点多个封面先点的反而报连接中断」）；504/5xx/连接中断按 2s/5s 退避重试最多 3 次，首次 5xx 自动切换直发图片地址；异常不再原文送翻译模型（以前 DioException 会被模型"翻译"成一大段说明文），改为映射固定短句。

## 3.7.7

**封面按钮改为「弹幕 / 字幕 / 识图」三按钮纵列，统一小↔大动效与完成绿勾；识图环改真实下载进度；弹幕预翻译获得独立按钮；UP 主名一律术语全称，スターレイル 补独立简称 スタレ。**

- **三按钮纵列**：从上到下弹幕、字幕、识图翻译。平常 13px 小号、加载 17px 大号环、完成绿色对勾缩回小号；任意一个变大时上方按钮平滑上移让位（200ms 同曲线动效），七种加载组合（上/中/下/上中/中下/上下/上中下）边角互不遮挡。
- **弹幕预翻译按钮**：点击拉取该视频全部 6 分钟分段弹幕并整段批量预翻译入持久缓存，完成绿勾后进播放页弹幕即译文；完成标记持久化，重启不丢；未登录/无弹幕显示置灰而非失败。
- **识图真实进度**：环的 0~55% 是封面图片下载的真实字节进度，55~95% 是推理阶段缓动估计，出结果瞬间跳满并弹窗——按钮同时变绿勾，与另两按钮同一套设计。
- **点击提示条**：三个按钮点击时各自弹出「正在翻译弹幕…/字幕…/图片…」（接入 AI 翻译）。
- **UP 主名全称**：新增 uiTxWide（署名场景一律全称），卡片/弹窗的 UP 名调用点全部切换；翻译队列按入队宽度携带术语选型（标题 tight→简称、UP 名 wide→全称、弹幕预翻译 tight），提示词按每源宽度选形态。
- **词表**：hsr 增加裸形态条目（スターレイル/Star Rail/스타레일/星穹铁道），复用社区简称（スタレ/HSR/붕스）；内嵌 11,741→11,742（game 表 8→9 行）；exact-dup 检查 0。

## 3.7.6

**封面两个按钮的进度环统一成「顺时针填充」，批量任务不再永远转圈。**

- **按钮圆环回归确定进度**：没有精确进度的阶段（准备中、校验中、识图）以前
  走的是不定态转圈，用户既看不出加载到哪一步，也判断不出有没有结束。现在
  一律改成确定进度：顺时针从无到有地填充，没有真实进度时按缓动估计走一小段，
  等真实进度或完成态接管。
- **下方识图按钮与上方按钮规格统一**：以前上方（翻译）是 17 像素的环、下方
  （识图）还是 13 像素的小圈，一大一小像两套控件。现在两个按钮共用同一个
  进度环控件（17 像素、描边 2、底环可见），图标尺寸也一并对齐。
- **合集／多P 批量任务永远转圈的根因修掉了**：批量父任务以前把状态写在
  「选中那一P」的任务键上，于是那个分P被判定成「已在运行」而从不启动，
  批量的运行计数永远降不到 0，界面就一直转圈、永远不完成。现在父任务用独立
  状态键（`…#batch`），批量能正常收尾，选中的那一P 也真的开始翻译。
- **僵尸状态清理**：任务键升级（如 `ep<id>` → `BV…`）后旧键上残留的「准备中」
  会被清掉，不再让按钮读到一条永不结束的旧状态；预检阶段加兜底与看门狗，
  任何异常退出都不会再把按钮卡在准备中。
- **顺带修掉一个自定义接口地址的拼接 bug**：地址里没写 `/v1` 时以前会拼出
  字面量 `$u/v1`，导致所有请求都失败。

## 3.7.5

**弹幕翻译真正生效 + 翻译队列不再饿死新标题 + 封面按钮环满即勾。**

- **弹幕翻译真正生效**：以前弹幕只在播放进度前 15 秒逐条排队翻译，内置引擎
  一条一个请求根本赶不上弹幕出生速度，弹幕上屏那一刻译文没到就永远显示中文
  ——看起来就像「翻译没生效」。现在弹幕分段加载时整段批量预翻译，弹幕上屏
  时就是译文；开关切换也会把已加载弹幕整段预热。
- **下拉刷新的新标题不再被饿死**：界面预翻译文案以前全部挤进最高优先队列并
  排他取空，刚刷出来的标题要等几十秒才轮得到。现在预翻译走普通队列、两个
  队列交替取，新标题一两轮内就有译文。
- **封面按钮圆环画满即变勾**：加载到 100% 立刻显示对勾并保持，不再停在一个
  不消失的整圆环上；圆环也加大了一圈，中间空隙更大，加载进度更好看清。
- **旧译文轨不再白白重翻**：旧版只带主标签命名的译文轨（如 `zh-app-ai`）
  现在从元数据里恢复出完整目标语言代码再匹配，繁中生成的旧文件切回繁中时
  直接复用；字形对不上的仍然拒挂。
- **翻译速度评估落地了前两项**：队列轮转与弹幕批量是本次提速主因；
  字幕分块管道本身的进一步提速（并发/批量结构）评估后留待下版。
- 归档与清理：release-notes 归档补齐 3.4.0–3.7.2 共 34 版；清理 17 处
  异步文件检测调用。

## 3.7.4

**修复「字幕缓存按钮可能永远转圈」——把批量收尾、状态键、轨道名里所有会让按钮停不下来的路径一次修干净。**

- **批量预翻译可能永远转圈**：合集批量任务的收尾只靠结束时的定时器清理，子任务被播放页
  同一任务接管后定时器先退场，父任务就永远停在「翻译中」。现在收尾跟着状态走，
  任何分P没跑完都继续盯，全部到终态才收；某个分P没字幕也计入「已处理」，
  不再让整组卡在「正在检查视频列表」。
- **同一集从不同入口打开会翻两遍、播放页查不到译文**：卡片用 `ep<集号>` 启动、
  播放页用 bvid 查询，两套键对不上。现在身份解析出真实编号后统一到规范键，
  产物、缓存、状态、删除全链路同一个键。
- **翻译完成/失败没有提示**：状态键迁移后通知会丢，命中已有任务时又会重复弹。
  现在通知跟着任务走，不丢不重。
- **校验失败后按钮一直转**：译文校验不通过的退出路径没有复位「翻译中」状态，
  按钮永远转圈。现在所有退出路径都会把状态归位并给出可点重试的失败提示。
- **越南语界面轨道名显示中文**：轨道名从硬编码改成统一翻译管道时漏了离线词典和
  预热清单，越南语用户会先看到中文、没配翻译引擎时永远是中文。现在固定轨道名
  离线秒回，并补进离线词典与预热清单。
- **下载/导出字幕只认主地址**：只下发 `subtitle_url_v2` 的轨会被跳过；现在主备地址
  逐个尝试。损坏或旧校验版的译文产物不再被复制进离线视频。
- **翻译器卡死防护补回归测试**：连续三轮无进展必须收尾的逻辑新增测试钉住，
  不再靠运气。

## 3.7.3

**逐条审计字幕全链路（12 项清单），把「番剧翻完了播放页看不见」「连点两次变成失败」这类边角问题一次修干净。**

- **番剧（pgc）身份键没贯通到底**：上一版把播放页/卡片的读取侧统一成 `ep<集号>`，
  但后台写缓存和产物时还在用 `bvid ?? 'av<aid>'`。番剧没有 bvid，键就变成 `avnull`
  ——后台翻完、产物也写好了，播放页按 `ep<集号>` 查不到，重进视频又从头翻一遍；
  「删除译文」按 `ep<集号>` 算缓存键，删不掉真正的缓存文件，留下孤儿 JSON。
  现在全链路都用同一个身份键（bvid → aid → epId → seasonId 降级），普通视频仍是 bvid，
  旧缓存与旧产物继续命中。
- **连点两次按钮会把已成功改成失败**：启动检查在 `await` 之前，两个回调都能看到
  「还没开始」，同一份任务被挂两遍；完成时各跑一次「替换缓存 → 重命名正式缓存」，
  第二次重命名找不到源文件而抛错，把已经成功的任务覆盖成失败。新增入口锁，重复启动直接忽略。
- **简繁/粵吳切换后挂错译文**：下载缓存的译文轨以前只写主标签 `zh-app-ai`，
  四种字形共用一个名字；现在写完整目标语言（`zh-Hant-app-ai`），旧的中文家族缓存
  不再被当成现成译文，其它语言继续沿用旧缓存。
- **乱序字幕被误删**：时间轴清洗改成先按开始时间稳定排序再判重叠，外部/本地 VTT
  里一条长 cue 不会再把它后面所有正常句子判成「第 4 条重叠」丢掉。
- **空字幕伪装成下载成功**：清洗后没有任何 cue 时返回空串而不是 `"WEBVTT"`，
  播放页不会挂上一条一个字都没有的字幕轨，也不会出现「播放页说有字幕、后台说没有」。
- **日语/韩语目标被误判「模型没翻」**：汉字词本来就与中文原文一字不差，
  整块照抄判定现在对中西文混合目标（中/日/韩）豁免，英/越等仍会拒收。
- **多分P状态互相覆盖**：一个视频有多个分P时，状态别名从单跳映射改成一对多聚合，
  卡片不会再有「其实还有分P在跑却显示已完成」或反过来的情况。
- **字幕反馈文案补齐全**：预热从 16 条扩到 60 条，封面按钮第一次出现时的
  进行中/校验/失败提示不再只显示中文。
- **「没有中文字幕」不再点不动**：未登录导致的空字幕列表，登录后可以直接点按钮重查。

## 3.7.2

**修掉字幕翻译「永远失败、从不成功」，并让进度和结果都能看见。**

- **主因：逐行「译文 = 原文」判死。** 翻译结果校验原来对每一行都要求译文与原文不同，
  可簡→繁、中→日汉字词、人名、数字这些行本来就会一字不差。于是几乎每个分块都抛异常，
  整条轨永远翻不完。现在只拒绝空译文；「模型整块照抄」改成整块判定（带汉字的行 ≥2 行、
  其中 80% 以上照抄才判失败），且中文家族目标（简/繁/粤/吴/闽南）整个豁免。
- **批量 JSON 快路径失败会拖死整块**：接口 4xx/5xx、代理抖动、流中断时异常直接冒出去，
  没有回退。现在批量异常吞掉后走逐条模板重来一次；逐条译文被剥空也不再静默返回原文，
  而是抛错让上层看到真实失败。
- **坏 cue 让整条轨不可用**：`fromBody` 现在过滤零长度/倒序 cue，避免单个坏时间戳
  被「整条轨时间线」检查一票否决。
- **红环闪一下后无限转圈**：协调器在「一个分块都没翻出来」时仍会无限重试、永不收尾。
  现在连续 3 轮没有任何新增已校验分块就主动收尾并交回失败；启动失败的消息里也带上
  真实异常类型（401 / 超时 / 校验拒绝），不再只剩一句含糊的「无法开始」。
- **翻译完成/失败有反馈了**：单集结束给一句 toast（完成 / 失败可重试），合集批量只在
  全部结束时统一提示「全 N 个分P字幕已预翻译完成」，不再每集弹一次。
- **未登录错误页接入界面翻译**：动态页的「账号未登录」「点击重试」以前是 B 站接口原样
  返回的中文，非中文用户看不懂；现在统一走 `uiTx`。

## 3.7.1

**封面上的「翻译字幕」改成一个干净的小图标，点开视频就自动预翻译；顺手修掉「点了必失败且重试没用」。**

- **字幕按钮改纯图标**：原来是「图标 + 文案」的小胶囊，比旁边的封面翻译按钮宽一倍，挤在角落很显眼。
  现在删掉文字，尺寸、圆角、底色与封面翻译按钮完全一致（28×28 命中区、13px 图标、black54 圆角 4），
  位置挪到它正上方；进度用环形进度圈，完成变对勾，失败变刷新图标，点整块即重翻。
- **「点击必失败」的根因**：启动翻译要重新拉一次 `/x/player/v2` 拿字幕列表，
  而**未登录时这个接口对「确实有 CC」的视频也返回空数组**。旧代码只判 `null`，空数组溜过去，
  一路走到「无法下载用于翻译的源字幕」并按失败处理 —— 于是 100% 失败、重试永远无效。
  现在空列表单独归为「没有可用字幕」：不算失败、不给重试，按钮显示灰色 `subtitles_off`；
  未登录和真没字幕还会给不同的提示。
- **失败不再吞原因**：启动流程原来 `catch (_)` 全吞，只剩一句「无法开始翻译字幕」；
  现在消息里带异常类型，一眼能定位。
- **首页首次说明弹窗**：第一次进首页时解释封面左下角两个按钮 —— 上方预翻译字幕、下方识别封面并翻译，
  右下角「知道了」。文案写英文原文并走最高优先级翻译，弹出来就是用户自己的语言。
- **「已开启 AI 翻译」弹窗**：改英文原文 + 优先翻译（原来是简体中文，非中文用户看不懂）。
- **点开视频自动预翻译**：进入播放页拿到 bvid/aid/cid 的那一刻就把字幕排进后台队列，
  用户看到画面时译文往往已经就绪，不用再去点封面角落的按钮。只翻当前这一集，整季批量仍留给封面按钮。
- 目标语言是简体中文、或没开 AI 翻译时，封面上的字幕按钮直接不渲染（以前它照样出现，点了必然失败）。

## 3.7.0

**HiRes 无损标识、听视频 seek/重进修复、视频播放音频丢失自愈 + 进度条屏闪修复。**

- **HiRes 标识**：播放栏在「选集」和「自适应」之间显示 HiRes，音频满足无损时变主题色，否则白色 54% 透明。
- **听视频右拨进度条误判播完**：`completed` 监听器没检查拖拽状态，加 `isDragging` 判断。
- **听视频退出再进变 00:00**：`onClose` 里 dispose 后没重置 `_hasInit`，重进时初始化被跳过。
- **视频进度条屏闪**：`completed` 与 `position` 监听都没检查 `isSeeking`，补齐守卫。
- **视频突然无音频**：新增 `_checkAudioTrackLost()`，用 mpv `audio-params` 判断音频是否还在输出，
  连续 10 秒空则同线路同画质无损重开并回到原位置。
- **CI 编译修复**：`Get.put(AiSettingController>())` 括号写错、`member_favorite/controller.dart` 漏
  `ui_translate_service` import —— 两处真实错误被本地 Flutter 版本差异造成的预存错误淹没，已一并修复。

## 3.6.9

**字幕按钮等比缩小、首启动自动配置、播放栏分段信息接入翻译、声轨缓存键带语言、toast 查漏补缺。**

- 字幕按钮在窄封面下不再挤掉封面翻译按钮，按比例缩小。
- 首次启动识别系统语言 → 自动开启 AI 翻译 → 引导动画 → 单按钮弹窗（3.7.1 起改为英文原文 + 优先翻译）。
- 播放栏的「分段信息」接入界面翻译。
- 声轨缓存的键带上目标语言，切换语言后不再复用旧语言的音轨。
- 补掉 14 处未翻译的 toast，并预翻译 16 条高频文案。

## 3.6.8

**AI 字幕翻译系统：中文 CC 字幕实时翻成界面语言（PR #2 合并 + 泛化适配）。**

- 分块翻译：每批 20 句 + 前 4 句上下文（`CONTEXT_ONLY_JSON`），行数必须严格对齐，错位宁可重试也不串行。
- 实时缓冲：开播 60 秒内优先翻当前与紧随其后的分块，暂停超过 15 秒降级为后台补翻。
- 断点续翻：每块完成即落 checkpoint，关掉 App 再回来接着翻，不用从头再来。
- 轨道管理：官方轨优先，AI 译文单独成轨（可删除、可还原），手动切轨后记住选择。
- 越南语离线字典（309 条）+ HTTP/SOCKS5 代理池 + 卡片按钮。
- 目标语言跟随界面翻译语言；`SubtitlePrefType` 五档偏好整合。
- 附带修复二维码竞态与选流容错。

## 3.6.7

**修「15 个术语集全开却显示 14/15」，并逐条核对每个词表显示的数字。**

- **14/15 的根因**：3.6.4 做「默认全部关闭」迁移时，把内嵌术语表 id 的**全部前缀**
  都写进了禁用集合，其中包含 `game`（`game|zzz` 等 8 条游戏名条目的前缀）。
  术语集页面只渲染 15 个有清单的词表、没有 `game` 的开关，于是 15 个开关全打开后，
  集合里仍残留 `game` 删不掉，计数 `15 - 禁用数` 永远停在 14/15；
  而且运行时那 8 条游戏名简称（ゼンゼロ／スタレ…）也被连带永久禁用。
  现在：计数不再做减法，改为只遍历清单里的词表逐个判断（`enabledGlossaryTableCount`），
  设置主页与术语集页面共用；`game` 前缀直接视为启用（它没有开关）；
  页面加载时顺带把集合里的历史残留清掉并回写，老用户自动痊愈。
- **逐条数字核对**，发现并修了三处：
  - 《重返未来 1999》显示 **0 条**（100 条其实全部没被内嵌）——分类字段被某次
    重建回退成 `term`，不在内嵌白名单里。已修回，现在 100 条。
  - BanG Dream 少 3 条、异环少 1 条：CRYCHIC / sumimi / Glitter☆Green / 环 等
    乐队名、组织名被白名单排除，已纳入（165 条、25 条，与采集全量一致）。
  - 清掉模板残片脏数据（`37}}`、`{{rubi`、含换行的键、68 条 `{{tt` 尾巴），
    避免这些垃圾被当作译名显示出去。
- 内嵌数小于采集全量的（原神/星铁/绝区零/鸣潮）是**设计如此**：只内嵌核心子集，
  全量留在构建侧。副标题措辞相应从「N 条术语」改为「**已内置** N 条术语」，
  不再让人误读成数字对不上。
- 内嵌术语总数 11,637 → **11,741**。

## 3.6.6

**修三个术语/界面问题：姓氏片段被译成全名、术语集页面只剩两个紫标签且点不动、词表正确译名被旧缓存压住。**

- **「马斯克」被译成「エラ・マスク」**（严重）：之前把「艾拉·马斯克」按分隔符拆出的
  片段「马斯克」注册成了指向**整条记录**的别名，命中后返回全名，于是所有马斯克
  （包括埃隆·马斯克）都被译成艾拉·马斯克。
  现在片段单独走一张**片段译名表**：`马斯克 → マスク`、`蕾法爱菈 → レファエラ`，
  即「译文的对应片段」而不是整条记录的全名。片段只断言了其中一段，
  与上下文指的是谁无关，所以两种情况都对。
  生成期做了三重保护：只有**所有语言分段数一致**时才建立对应（不一致就不猜）；
  同一写法对应多个不同译法时整条丢弃（如「艾拉」有歧义，交给模型）；
  与任何真实词条名重合时丢弃（独立词条优先，如「菲欧妮」仍走它自己的词条）。
  同时清掉了 build 数据里 13.7 万条这类有害片段别名。
- **术语集页面点开只剩「游戏」「企划」两个标签、且点不动、颜色固定紫色**：
  该页误用了 `flutter/material` 的 `SwitchListTile.adaptive` + 裸 `Scaffold`，
  而全项目统一用 `material_ui`（只有它提供的控件才跟随 App 的明暗主题与调色板）。
  现已改为 `SimpleScaffold` + `material_ui` 的 `SwitchListTile`，
  整页裹 `Obx` 以便译文异步回来后刷新，分组标题不再写死颜色。
- **「桑多涅」译成「サンドロネ」而不是词表里的「サンドローネ」**：3.6.4 为性能把
  查找顺序改成「缓存 → 术语表」，导致模型早先翻错的译文永久压住词表里的正确官方名
  （缓存以原文为 key、命中即返回，词表根本没机会介入）。
  而 3.6.5 已移除昂贵的子串扫描，`_glossaryTranslate` 现在只是一次 O(1) 查找，
  当初的性能理由不再成立，故把顺序改回**术语表优先于缓存**（`_tx` 与 `_txUrgent` 同步）。

## 3.6.5

**修好「整段中文里嵌了一个术语就整段不再翻译」；术语集界面跟随主题配色；术语表恢复默认全开；修版本号自报错误。**

- **版本号自报错误**（3.6.4.1 遗留）：发 `v3.6.4.1` 时 `pubspec.yaml` 仍是 `3.6.4`，
  而 APP 的版本号只从 pubspec 取，于是它自报 3.6.4、却看到比它新的 tag 3.6.4.1，
  就**反复提示更新**。Flutter 的 `version:` 只接受 `x.y.z+build`，四段写不进去，
  所以规则是「tag 的数字部分必须等于 pubspec 的 x.y.z」。
  现在 `build.ps1` 加了自洽校验：tag 与 pubspec 不一致就直接让构建失败，
  从根上杜绝这类自相矛盾的发布。
- **标题里术语用回简称**：以前「绝区零」在标题里会译成全称 `ゼンレスゾーンゼロ`
  而不是简称 `ゼンゼロ`。原因是句内术语改成走提示词注入后，注入时**写死了
  `UiTextWidth.normal`**，没有把调用处的宽度传下来。现在宽度会一路传进去，
  标题这类窄场景照旧用简称。

- **严重逻辑错误修复**：以前句中的术语会被**就地替换**成目标语言的名字，然后把整段
  当作译文返回。于是「一大段简体中文里只要出现一个术语」，该术语变成日文、其余
  仍是中文；而这条混合文本又因为含有日文字符，被判成「本来就是日文」，
  导致**整段中文彻底不再翻译**。
  现在改为：句中命中术语 **不再就地替换**，整段照常交给模型翻译，
  同时通过提示词把命中的术语作为「强制译法」注入，模型会使用官方译名并
  把其余部分正常翻成目标语言。
- **术语集界面配色跟随主题**：原来这里用的是裸 `Scaffold`、开关也没套主题，
  所以在深色主题和自定义调色板下会显示成白底黑字紫按钮，和整个 App 割裂。
  现在改用与设置页相同的 `SimpleScaffold` + `ViewSafeArea`，标题、分组标题、
  说明文字与开关全部从 `Theme.of(context).colorScheme` 取色，
  跟随当前主题与调色板风格。
- **术语表恢复默认全部开启**（按用户要求改回）：不再默认关闭，
  开箱即用；仍然可以在术语集页面单独关掉不想看的作品。
- **性能**：术语注入的扫描改成与句内匹配一致的**首字符分桶**，
  开销从「按术语表大小」（每条文本遍历五万四千条 ≈ 百万次比较）
  降到「按文本量」（通常几十次），不会再出现术语表一多就翻译极慢甚至闪退。

## 3.6.4.1

**紧急修复：3.6.4 打开后一直纯黑屏、也不闪退。**

- **根因**：3.6.4 为了把术语索引的构建挪到后台，在 `UiTranslateService.onInit`
  末尾调了 `warmGlossary()`，而它内部通过 `to.enabled` 解析服务实例。
  `onInit` 执行时这个服务**还在注册过程中**，此刻解析自身实例会抛异常；
  异常从 `onInit` 冒出去，而 `onInit` 是由 `main()` 里 `..put()` 同步调用的、
  发生在 `runApp` 之前——启动链在渲染第一帧之前就断了，所以既黑屏又不会闪退
  （没有帧循环可崩）。
- **修复**：`warmGlossary()` 不再解析 `to`，改成直接读 `Pref.uiTranslateEnabled`，
  并把整个预热包在 `try` 里。预热只是性能优化，任何异常都不允许影响启动。
- 顺带补回被误删的 `rebuildGlossaryIndex` 文档注释，并修正文件末尾缺失的换行。

## 3.6.4

**紧急修复：3.6.3 打开 AI 翻译后页面加载不出来并闪退。同时把所有术语表改为默认关闭。**

- **闪退根因**：3.6.3 引入的「术语嵌在句子里」用的是一段
  「替换 → 从头重扫 → 只要还有命中就再来一轮」的循环。但绝大多数术语是
  **自我包含**的——实测 53953 个形态里有 45601 个，其译文的小写形式仍然含有原文
  （例如键 `genshin impact` 的译名就是 `Genshin Impact`；日文名常与日文键相同）。
  于是替换完同一个形态又被找到，循环永不退出，每一轮都新建字符串缓冲并让文本
  不断变长，内存很快耗尽、进程被杀——表现就是「点进去什么也加载不出来，然后闪退」。
  现改为**单趟游标扫描**：命中后游标跳过匹配段，已写入的内容不再参与匹配，
  终止性由构造保证，不再依赖数据性质。
- **另一个隐患**：术语索引与分桶是首次调用时**在渲染首帧同步构建**的，
  五万多条的结构会直接把那一帧卡死。现在启动后延迟预热（`warmGlossary`），
  未预热完成前热路径直接跳过术语表，界面不会因此卡顿。
- **术语表默认全部关闭**：内置的 15 个词表改为默认不启用，用户按自己的需要
  在设置 → 术语集里逐个打开。这样也顺带消除了「没打开任何词表却仍在做术语匹配」
  的开销。

## 3.6.3

**修 AI 翻译开启后界面卡顿；术语集改成可逐项开关的独立页面；新增 hololive / NIJISANJI / 偶像大师；术语表全部补齐五语。**

- **修卡顿**（重要）：以前开启 AI 翻译后界面明显变卡，关闭就正常。
  根因是每次取译文都先做一遍术语表查找，而整串没命中时会退化成遍历
  五万多个术语形态做子串扫描，每个控件每帧一次。现在：
  ① 缓存提到术语表之前；② 子串扫描只对 80 字以内的短文本启用；
  ③ 术语按首字符分桶，实测比较次数从 53953 降到 18~323（少 167~2997 倍）。
- **术语集独立页面**：设置里的那一项改名为「术语集」，点进去是独立页面，
  按「游戏」「企划」两类列出全部 15 个术语集，每项一个开关、**默认全开**，
  可以关掉不玩的作品，避免它的专有名词被套用到别的语境。
- **新增三个词表**：hololive（83 位）、NIJISANJI（239 位）、偶像大师（282 位）。
- **15 个词表全部补齐五语**（简中/繁中/英/日/韩），共 769 条新增记录零缺口；
  其中 1236 条是根据社区通行译名补的，均带来源备注，方便后续校正。
- **修「检查更新」必然失败**：清单地址原来指向一个从未创建的 `glossary`
  分支，永远 404。现改为随主分支发布的 `docs/glossary-manifest.json`。
- **修两处未翻译**：「声轨跟随界面语言」的说明、「选择应用语言」下方的备注，
  它们调用了翻译但没包在会重建的 `Obx` 里，所以永远停在中文。
- BanG Dream 顺带修了 36 条日文名为 `{{ruby` 模板残片的坏数据。

## 3.6.2

**术语表大改：短名/片段都能命中、支持句子内匹配、新增四款游戏、成组词条同构、二级界面预翻译。**

- **短名与片段全部可匹配**（这是「菲欧妮翻成日文还是错的」的真正根因）：
  以前术语表只存每个语言的**一个**标准名，而标题/评论里出现的是**短名**。
  采集时其实带着别名，但生成时被整个丢弃了。
  现在把全名拆成**每一段**：`菲欧妮・蕾法爱菈` → `菲欧妮` + `蕾法爱菈` + 全名，
  `フィオニー・レファエラ` → `フィオニー` + `レファエラ` + 全名，
  `Phoenix Reffaella` → `Phoenix` + `Reffaella` + 全名。共 12280 条（歧义泛词已剔除）。
- **支持术语嵌在句子里**：以前要求整串完全等于某个术语，所以
  「【绝区零】菲欧妮实战演示」这类标题永远命中不了。现在先试整串，
  失败则按**长形态优先**扫描句子并替换其中的术语。
- **新增四款游戏**：赛马娘（321 条）、BanG Dream!（101 条，MyGO/Ave Mujica
  是该企划内的乐队，同一来源覆盖）、重返未来 1999（100 条）、异环（25 条）。
- **成组词条构词统一**：中文「缓存视频 / 缓存音频」是「动作+对象」并列结构，
  译文必须同构。以前模型给出「動画をキャッシュ」（动宾）+
  「キャッシュ音響」（名词复合）混搭，现在整组钉死为名词复合
  （キャッシュ動画 / キャッシュ音響），提示词规则也改写成可判定的形式。
- **二级界面弹窗预翻译**：进离线缓存、设置、我的这些枢纽页时，
  把它们内部**点开才出现**的菜单项与确认框文案提前排队翻译
  （新增 `PrewarmStrings` 集中维护清单），用户点开时直接就是译文。
- 绝区零词表从 2907 行（含 634 行空占位）改善为 **4965 行、四语 99.8%**。

## 3.6.1

**找到新的社区数据源，补上鸣潮与崩坏3 的日文/韩文专有名词。**

- **鸣潮日文名 28 → 58 条**：数据来自 `wikiwiki.jp/w-w`（日文社区 wiki，
  最后更新 2026-10-29，表格覆盖到 3.8 版本）。Fandom 没有鸣潮的日文子站、
  官网是单页应用、第三方 API 已失效——这是目前唯一能拿到**最新**日文名的来源。
  新增了 3.8 的リリー、3.7 的鎖暝、3.6 的景燃等新角色。
- **崩坏3 日文名 19 → 33 条、韩文名 0 → 27 条**：日文来自
  `wikiwiki.jp/houkai3rd`（侧边栏按女武神分组列出全部 90 个战斗装甲），
  韩文来自 `namu.wiki` 的「붕괴3rd/발키리」页面（2026-09-24 修订）。
- 两个 wiki 的命名体系与国服 BWIKI 不同（前者按女武神/战斗装甲、后者按角色），
  没有共享 id，所以按女武神级逐一人工对齐，对不上的宁可不填也不猜。

**仍在缺**：鸣潮韩文名、崩坏3 英文名、原神部分 NPC 韩文名——这些在公开源里确实
找不到，明细见 `docs/outstanding.md` 第九节。

## 3.6.0

**更新弹窗：去掉 Markdown 排版符号；译文改走最高优先级，不再让你盯着未翻译的弹窗干等。**

- **去掉排版符号**：更新说明是 GitHub Release 的 Markdown 原文，之前直接显示，
  于是 `**`、`` ` ``、`###`、`-`、`[文字](链接)` 这些排版标记会原样出现在弹窗里。
  现在先压成纯文本再显示——代码块/行内代码/图片/链接/标题/引用/列表/分隔线/
  粗斜体/删除线/表格全部剥离，只留可读内容与换行结构。
- **更新弹窗译文最高优先级**：弹窗在 App 启动那一刻就出现，而主界面同一时间会
  把几十条界面文案一次性排进翻译队列。之前弹窗正文和大家一起排队，所以往往要
  等很久才看到译文。现在弹窗正文走**独立的优先队列**：
  - 优先队列不攒批、不防抖，入队即发
  - 每轮翻译先把优先队列翻完，才轮到普通队列
  - 两个队列互斥，同一串文字不会被翻两遍
  效果：进 App 后更新弹窗的中文/日文等译文会最先出来，主界面文案随后跟进。

## 3.5.9

**修复热搜条目展开后变成三行：应当是一行 → 两行。**

- 3.5.6 做「热搜条目两行化」时，`maxLines` 写成了 `full ? 3 : 1` —— 展开后是
  **三行**，而不是设计的两行，所以很多热搜看起来莫名多出一行空白。
- 现在改为 `full ? 2 : 1`：**默认一行，打开「标题完全显示」后两行**。
- 之所以之前留了三行，是担心「文字占满两行时标签被裁掉」；但标签是 `WidgetSpan`
  （跟着文字流走、不独占行），两行足够容纳「关键词 + 标签」，三行纯属多余。

## 3.5.8

**绝区零术语表大幅补全；术语表支持自动检查更新；直播间新增「保存封面」。**

- **绝区零术语表换源补全**：原来的源 2024-07 就停更了，只覆盖 1.0/1.1 版本，
  导致中日韩三语覆盖率只有 6%。现改用社区复核的多语言术语库（标注覆盖到 3.3）：
  行数 **1057 → 2907**，简中 **94 → 2270**、日文 **61 → 2256**、韩文 **61 → 2257**。
- **术语表自动检查更新**：设置 → AI 翻译页新增「游戏术语表」条目，可手动检查，
  也会在 24 小时内有条件地自动检查一次。检查只拉一个几 KB 的版本清单（不下载词条），
  逐游戏比对版本号与哈希，有更新会提示「有 N 款游戏的术语表可更新」。
  清单地址可用 `Pref.glossaryManifestUrl` 换成自建镜像。
- **直播间新增「保存封面」**：原来直播间右上角菜单只有复制链接 / 分享直播间 /
  浏览器打开 / 分享至消息，**没有保存封面**。现在加上了，与视频页「保存封面」
  使用同一套保存实现；取不到封面时该项不显示。

**仍待补全（缺数据源，非功能缺陷）**：鸣潮的日文/韩文名、崩坏3 的英日韩名、
原神部分 NPC 的韩文名——这些在现有公开数据源里就不存在，明细见
`docs/outstanding.md` 第九节。

## 3.5.6

**搜索：热搜接入翻译并改成上下两行；听视频：通知栏/系统媒体面板状态修好；字幕：按界面语言自动选中。**

- **热搜条目上下两行**：每条热搜的关键词最多两行、后面的小标签另起一行。译文通常比
  中文原文长得多，横排并着标签会把关键词挤成省略号。这个布局跟随设置里的
  **「标题完全显示」**（原「视频标题完全显示」，本版改名），关掉就回到单行。
- **听视频页的媒体会话**：该页用的是自己的 media_kit 播放器、没有 `PlPlayerController`
  实例，而 handler 的「有播放器才上报」门槛只认后者，于是这个页面一次状态都没上报过
  —— 通知栏与系统媒体面板里的播放/暂停图标、进度都停在初始值。现在门槛也接受该页
  挂上来的真实播放状态查询。
- **字幕跟随界面语言**：字幕偏好保持默认时，界面语言不是简体中文会优先选**与界面
  语言一致**的那条轨（日语界面 + 视频自带日语字幕 → 直接显示，不用再翻一遍）；
  没有同语言轨才退回原来的规则：开中文轨、后台翻译成界面语言。
- 「完整榜单」页（bilibili热搜）的条目行数同步跟随「标题完全显示」。

## 3.5.5

**新增：搜索页热搜接入 AI 翻译。**

- 「大家都在搜」「搜索发现」两个标题以前是写死的中文，现在跟随界面语言。
- 热搜条目的关键词、以及部分条目右侧的推荐理由（接口字段 `recommend_reason`）都接入了
  翻译；点进去搜索用的仍是原文关键词，不会因为显示译文而改变搜索词。
- 「完整榜单」页（bilibili热搜）的榜单条目同步接入。
- 条目后面的小标签**没有接**：它们是图片 ——「直播中」是内置动图
  `assets/images/live/live.gif`，「新 / 独家 / 梗」等是服务端下发的 `icon` 图标，
  图里的文字没法用文本翻译替换。
- 这三处都包了 `Obx`，译文回来后自动刷新，不用退出重进。

## 3.5.4

**新增：官方「AI 原声翻译」声轨跟随界面语言自动选中。修复：切了声轨其实没声音、耳机暂停键无效。**

- **新增 · 声轨跟随界面语言**：稿件带 B 站官方 AI 原声翻译声轨（播放器的
  「AI原声翻译（Beta）」），且其中有与界面语言一致的一轨时，打开即自动选中该轨，
  并在切换成功后提示一次。设置入口在 AI 翻译设置页「声轨跟随界面语言」，默认开启。
  - **口径**：官方没有对应语种就**保持原声**。界面是韩语、官方只有英/日时不会退而
    求其次挑「最接近的一门语言」，也不做本地合成配音（评估过，明确不做）。
    反向同样成立：外语原稿带 AI 中文轨时，界面是中文就切到中文轨。
  - 未登录不会自动切：匿名请求里 `cur_language` 被服务端直接忽略，切了只会让界面
    与声音不一致；且只认服务端回显，回显不等于目标语言就按失败处理、照原声播。
  - 切换发生在**开播前**，不会先听到原声再被换成外语；每个分P 只试一次，
    手动选过（含「关闭翻译」）之后不再自动干预；分P 之间沿用已选的轨。
- **修复：切换声轨其实没有声音变化。** 默认「直链走官方 APP 同源」时，媒体地址取自
  gRPC `PlayView`，而 `PlayViewReq` **没有任何语言参数**，Web 侧的 `language`
  只是当元数据搬过来 —— 结果是界面显示「已切 English」、耳朵里还是中文，
  这个功能在默认设置下整体无效。现在指定了语言就不走 APP 同源
  （两边直链的令牌指纹相反：APP 不带 Referer、Web 必须带，也不能混用）。
- **修复：戴耳机时播放/暂停键按得出播放、按不出暂停。** `audio_service` 的 Android 侧
  把 `KEYCODE_MEDIA_PLAY` / `PAUSE` / `PLAY_PAUSE` / `HEADSETHOOK` 全部路由到
  `handler.click(MediaButton.media)`（按键语义永远是「切换」而非「暂停」），
  而它的默认实现判断依据是 `playbackState.playing` —— 那是我们**上报给系统**的值，
  只在 `setPlaybackState` 通过三道门槛（后台播放开关、已注册 mediaItem、
  `PlPlayerController` 实例存在）时才被更新。「听视频」页用的是自己的 media_kit
  `Player`、没有 `PlPlayerController` 实例，于是那份上报值永远停在初始的 `false` →
  每次按键都走 `play()` 分支。现在覆写 `click()`，改读播放页/控制器的**真实**播放状态。

## 3.5.3

**修复：视频页「音频缓存」实际缓存的是视频。**

- **现象**：视频界面右上角菜单里的「音频缓存」打开后，出来的仍是缓存视频的面板；
  点具体条目也只缓存视频，不会产出音频文件。只有「听视频」页的「缓存音频」是真的。
- **根因**：缓存面板（`DownloadPanel`）是视频/音频共用的，但 `isAudio` 参数
  **只用于「查看缓存」按钮跳转的模块**，点条目的动作写死走
  `downloadVideo` / `downloadBangumi` —— 音频那条链路根本没接上。
- **修复**：
  - 新增 `_onAudioCache()`，与「听视频」页共用 `AudioCacheService`，
    按面板顶部选的**音质**落盘为纯音频文件（m4a/flac…）；
    分P 缓存以所属分集（parent）的 aid/bvid/封面为准，避免合集里串成同一个视频；
  - `_onDownload` 在「多分P需选具体P」判断之后分流到音频路径，交互与视频一致；
  - **缓存状态按模块分开判断**：音频看 `AudioCacheService.isCached`，视频看 `cidSet`，
    避免「已缓存视频」被误判成「音频也缓存好了」而静默跳过；
  - 音频面板隐藏「画质」选择，只保留「音质」（原来能选画质但对产出毫无影响）；
  - 「缓存全部」走同一入口，自动跟随音频路径。

## 3.5.2

**简称机制落地生效：标题与评论区优先使用社区通行简称。**

- **简称真正铺到界面上**：此前 `txTight()` 只有实现没有调用方，简称规则实际没生效。
  现在接入 **31 处窄位界面**：
  - **列表/卡片标题 23 处**：视频卡片（横/竖）、动态视频卡、动态附加卡、直播卡、
    图文内嵌卡、音频列表、下载列表与详情、专栏列表、搜索建议、消息、UP 主主页等；
  - **导航标签 7 处**：首页 Tab、底部导航（浮动/标准/固定三变体）、抽屉、侧栏、
    以及侧栏宽度测量（测量与渲染必须同形态，否则宽度算不准）；
  - **评论区**：`commentText` 改走窄位选型——评论区本身就是社区语境。
- **分层效果**（以纯文本术语为例，实测同一套数据）：

  | 术语 | 标题 / 评论区 | 正文 |
  |---|---|---|
  | 绝区零 | ゼンゼロ / 젠존제 / ZZZ | ゼンレスゾーンゼロ / 젠레스 존 제로 / Zenless Zone Zero |
  | 崩坏：星穹铁道 | スタレ / 붕스 / HSR | 崩壊:スターレイル / 붕괴: 스타레일 / Honkai: Star Rail |
  | 蔚蓝档案 | ブルアカ / 블아 / BA | ブルーアーカイブ / 블루 아카이브 / Blue Archive |
  | 明日方舟 | アクナイ / 명방 / AK | アークナイツ / 명일방주 / Arknights |

- 新增顶层便捷入口 `uiTxTight(src)`；`uiTxP` 等模板翻译行为不变。
- 术语表口径说明：带 `inferred` 标记的条目**已正常启用**，资料里标黄仅用于
  区分「官方来源」与「推断来源」，不是待办项。

## 3.5.1

**新增《明日方舟》术语表（第八款游戏）+ 修复三种异常弹窗。**

- **明日方舟术语表**：五服官方数据（国服 cn / 台服 tw / 英文 en / 日文 ja / 韩文 kr，
  `ArknightsAssets/ArknightsGamedata` 每日自动同步的客户端数据表）按同一套 ID 精确对齐，
  共 **5663 条**（干员/NPC/敌人/道具/技能），繁中直接来自台服官方数据（非机械转换）。
  游戏名自带通行简称：アークナイツ→**アクナイ**、명일방주→**명방**、Arknights→**AK**
  （社区俚语简称直接转正口径）。
- **修复「换主机重试」拼出坏地址（弹窗里 `https://https//app.bilibili.com/...` 的根因）**：
  主机清单存的是带 scheme 的完整 URL，换主机时直接拼 `scheme://$host` 产生
  `https://https://app.bilibili.com`，Uri 解析后就是截图里的坏 URL，重试必然失败；
  且清单项与裸主机名比较永远不相等，导致「换主机」其实从未切换过。两处都已修正。
- **修复错误弹窗泄露完整请求 URL**：此前弹窗直接拼接完整 uri，query 里的
  `access_key`/`sign` 凭证一起上屏（截图即外泄），且动辄十几行长文。现改为
  只显示 `scheme://host + path`、超长截断，与文案之间补上分隔空格。
- **加固 cookie 头处理**：请求头里的 cookie 若为 List（dio headers 是
  `Map<String, dynamic>`），此前 `as String?` 直接抛
  `type 'List<dynamic>' is not a subtype of type 'String'`（用户实测弹窗之一的高概率来源），
  现已兼容 String/List 两态。类型错误的原文信息按用户要求继续原样上屏，便于截图查证；
  根因彻底定位后再移除。

## 3.5.0

**新功能：游戏术语表 + 全称/简称机制。** 界面翻译在命中专有名词时直接使用官方译名，
不再依赖模型自由发挥；长的官方名（如 ゼンレスゾーンゼロ）在窄界面自动降级为官方简称
（ゼンゼロ）。

- **七款游戏术语表**：原神 / 崩坏：星穹铁道 / 绝区零 / 鸣潮 / 崩坏3 / 蔚蓝档案 / 妮姬，
  覆盖简中/繁中/英/日/韩五语，内嵌约 4900 条核心词条（角色/武器/圣遗物/组织/地点 +
  游戏名本身）。数据来自官方渠道（HoYoWiki 官方 API、游戏解包文本 StarRailRes /
  ZenlessRes）与社区维基转录（Fandom / BWIKI），五语按官方 ID 精确对齐。
- **两条生效链路**：
  1. **精确匹配**：待翻文本命中术语（任一语言的全称或简称形态）时直接返回官方译名，
     不走缓存、不发请求、不被模型覆盖；
  2. **提示词注入**：批量翻译前扫描本批原文，把命中的术语作为「强制译法」写进
     system 提示词，保证句子内的专有名词也一致。
- **全称/简称机制（不再与单条原文锁死）**：
  - 术语表带通行简称字段（ゼンレスゾーンゼロ→ゼンゼロ、崩壊:スターレイル→スタレ、
    ブルーアーカイブ→ブルアカ、젠레스 존 제로→젠존제、Wuthering Waves→WuWa 等），
    官方简称与社区俚语简称一视同仁；
  - **社区口径**：B 站游戏视频的评论区本身就是社区的一部分，社区俚语简称在翻译中
    名正言顺、推荐使用——凡有通行简称的词条默认即用简称，详情正文展开全称；
  - 运行时按调用处宽度层级选型：`tx(src)` 默认普通宽度；新增 `txTight(src)` 供
    列表标题/按钮/Tab 等窄位显式调用，命中术语时倾向用简称；
  - 旧版 `_pinnedTranslations` 里硬编码的「绝区零→ゼンゼロ」已移除，改由通用规则产生。
- 提示词版本号 +1（9），升级后旧译文缓存会自动重译一次。

## 3.4.10

**真正的根因：`fnval` 里多 OR 了一个非法位 `4096`，导致**所有音频取流**被服务端判为
`-400 请求错误`。这就是「视频下载都正常、音频下载全部失败」的原因。**

- **现象**：所有「下载音频到本地」都报 `错误(-400): 请求错误`，文本完全一致；
  而「下载视频到本地」正常。
- **根因**：音频取流（下载音频、缓存音频两处）传的是
  `fnval: 4048 | 4096` = **8144**。按 B 站 playurl 的规范，`fnval` 是二进制位掩码，
  合法位只有 `1`（mp4）/`16`（dash）/`32`/`64`（HDR）/`128`（4K）/`256`（杜比），
  **`4096` 并不是合法位**。视频走的 DASH 路径用的是默认 `4048`，一直正常；
  只要再加上 `4096`，服务端就整个请求判为非法 → `-400`。
  由于是**参数非法**，服务端在解析阶段就拒绝，所以每次都失败、且错误文本完全一致。
- **修复**：两处都改回 `fnval: 4048`，不再 OR 4096；Hi-Res 轨本来就随 DASH 响应下发，
  不需要这个位。
- 附带说明：这与「音视频合并」功能无关 —— 合并发生在取流**成功之后**，
  取流这一步失败，根本走不到合并。

## 3.4.9

**修复「下载视频/音频到本地」报 `-400 请求错误`：取流参数改用详情接口的权威值。**

- 3.4.8 的诊断版暴露了真实错误码：`错误(-400): 请求错误` —— 说明**请求参数本身不合法**，
  不是登录态、也不是风控。
- **根因**：能正常工作的「缓存音频」用的是详情接口返回的权威值
  （`videoDetail.aid / bvid / cid`），而「下载到本地」用的是页面态
  `aid / bvid` 加 `seasonCid ?? cid.value`。其中 `seasonCid` 是**合集内选中的那一集**，
  与「当前正在播放的 cid」并不总是同一个 —— 一旦两者不同步（刚切分 P、刚点合集条目、
  详情还没加载完），`cid` 就会和 `bvid` 对不上，服务端直接判为 `-400 请求错误`。
- **修复**：两处下载调用都改为**优先使用详情接口的权威 `aid` / `bvid` / `cid`**，
  取不到时才回退到页面态；同时 `cid` 不再用 `seasonCid`，改为当前播放的 `cid`。
  这与「缓存音频」的参数来源保持一致。

## 3.4.8

**诊断版本：下载取流失败时会显示服务端返回的真实原因，不再只有一句空泛提示。**

- 3.4.7 的取流失败提示里只有「取流失败，无法下载到本地」这一句，没有任何原因 ——
  因为三处取流只判断了 `Success`，**服务端返回的 code / message 被整个丢弃**。
- 本版新增 `_fetchErrReason`，把 `Error.errMsg` 附在提示后面，例如：
  「取流失败，无法下载到本地：错误(-404): 啥都木有」。
  这样再遇到失败时，一眼就能看到是登录态、风控、无音频流还是地址问题，
  不必再靠猜。
- 其余改动（番剧参数补齐、失败留档可重试、绝区零→ゼンゼロ）同 3.4.7。

## 3.4.7

**修复「下载音频/视频到本地」报「取流失败」；失败也留档可重试；日语「绝区零」固定为「ゼンゼロ」。**

- **取流失败根因（真正的 bug）**：下载服务里的三处取流（单文件视频 / DASH 高清视频 /
  音频）全都写死 `videoType: VideoType.ugc`，且**从不传 `seasonId` / `epid`**。
  番剧（PGC）稿件取 `playurl` 必须带 `ep_id` / `season_id`，否则服务端直接不返回流 ——
  于是整条下载链路在第一步就失败了，用户看到的就是「取流失败，无法下载到本地」。
  这解释了为什么**某些**视频必然失败：凡是番剧类稿件都会中招。
  现在三处都改为 `epId == null ? ugc : pgc` 并带上 `epid` / `seasonId`；
  视频页调用处也把 `epId` / `seasonId` 一并传下来（UGC 时传 null）。
- **取流失败也留档**：以前取流失败只弹一个 toast，列表里什么都没有，用户既看不到
  「这条下过但失败了」，也没法重试。现在失败时会写入一条 `failed` 档案，
  在「离线缓存 → 下载视频 / 下载音频」里可见，并可直接点「重新下载」重试。
  （占位路径不会真的产生文件，档案的失败标记才是列表判定依据。）
- **日语固定译名**：`绝区零` → `ゼンゼロ`（游戏专有名词，模型常给出
  「ゼンレスゾーンゼロ」这类又长又不统一的说法，走人工固定译名表钉住）。

## 3.4.6

**「离线缓存」改为四个平级页签；翻译新增「平行变体风格一致」约束；APK 精简生效。**

- **缓存界面改版**：「我的 → 离线缓存」原本是「缓存视频 / 缓存音频 / 下载情况」三个入口，
  点「下载情况」还要再进一层才有「下载视频 / 下载音频」。现在四者全部提到**同一层页签**：
  **缓存视频 / 缓存音频 / 下载视频 / 下载音频**，不再需要二级跳转。
  （「下载情况」这个二级页本身仍保留给既有入口，但主界面不再需要点进去。）
- **翻译新增「平行变体风格一致」约束**：此前模型会把成组词条译成风格不一致的形式
  （例如日语里「缓存视频」译成动词短语、「缓存音频」却译成名词复合，读起来不是一套）。
  现在提示词明确要求：结构相同的并列词条必须使用**同一构词模式**（相同词序、相同语法形态，
  只在对象词上不同；原文明明是「名词+名词」就译成名词复合，是「动词+宾语」就译成动宾）。
  这条规则对**所有目标语言**生效，不止日语。
  由于旧缓存存的是风格不统一的译法，`promptRevision` 提升到 8，会清一次缓存让这些词条重译。
- **APK 精简**：Release 构建显式限制 `--target-platform android-arm,android-arm64`
  （配合 `abiFilters`），丢掉 x86/x86_64 两种架构的 FFmpeg 原生库。
  本版为验证这一改动的实际体积效果。

## 3.4.5

**修复 3.4.4 合并后仍残留无声原视频：目录里会出现「xxx (1080P+).mp4」（无声）和「xxx (合并).mp4」（有声）两个文件。**

- **原因**：合并产物用 `uniquePath` 生成了一个**新名字**（`标题 (合并).mp4`），
  然后再尝试删掉原来的视频轨。删除用的是单次 `deleteSync`，而下载器刚关闭写句柄的
  一瞬间，部分平台（尤其 Windows）会短暂占用文件，删除失败后又被静默 `catch` 吞掉 ——
  于是「无声的原视频」被留了下来，用户就看到了两个文件。
- **修复**：
  1. 合并先输出到**临时文件**，校验非空后再落位，避免中途留下半成品；
  2. 删除分轨改为**带重试**（最多 6 次、每次间隔 150ms），等占用方释放句柄；
  3. 删除成功后把合并产物**改名成原视频文件名**（保留画质后缀，如
     `标题 (1080P+).mp4`），最终目录里**只有一个**文件，且名字与单文件档位一致，
     再也不会出现「(合并)」这种多余文件；
  4. 万一原视频轨确实删不掉（极端占用），则保留合并文件并明确返回其路径，
     宁可多一个文件也不丢用户能播的那份。
- **导出文件名不再带「（合并）」**：合并产物最终用**视频原有的标题**（保留画质后缀，
  如 `标题 (1080P+).mp4`），括号标记只是内部实现细节，不该出现在用户看到的文件名里。
- **精简安装包体积**：加入 FFmpeg 后 APK 从 75.9MB 涨到 105.2MB。`_min` 变体已是最小
  功能集，但它默认给 5 种 CPU 架构都打了 `.so`。现限制为手机真正需要的两种
  （`arm64-v8a` 现代机型 + `armeabi-v7a` 老 32 位机型），丢掉只有模拟器/极少数
  ChromeOS 才会用的 x86/x86_64 —— 预计可省下十几 MB。桌面端（Windows/Linux）不受影响。

## 3.4.4

**高画质下载自动合并成单个可播放视频；修掉「下载中误报本地文件已删除」。**

- **高画质（1080P60 / 4K / HDR / 杜比 / 8K）下载到本地时自动合并**：这些档位在服务端
  只有 DASH **分离流**，落盘本来是「视频轨 + 音频轨」两个文件，单独都播不了，
  用户也会觉得「怎么多出一个音频」。现在两轨下完后，用 App 内打包的 FFmpeg 做
  **容器层 remux（`-c copy`，不重新编码）**合并成一个带索引前置
  （`-movflags +faststart`）、可直接双击播放的 MP4，成功后自动删掉两个分轨。
  合并失败则保留分轨并明确提示，绝不会「下载完什么都没有」。
  画质**不做任何限制**——所有档位都照旧可选。
- **FFmpeg 随 App 打包**：依赖 `ffmpeg_kit_flutter_new_min`（最小变体，不含 GPL 组件）。
  Android 进 APK 的原生库，Windows / Linux 进安装包，**用户不需要自己装 ffmpeg**，
  三端行为一致。（Android minSdk 相应提到 24；Linux 构建补 `libjson-glib-dev`。）
- **下载进行中不再误报「本地文件已删除」**：`fileMissing` 是实时检测文件是否存在，
  而下载中文件还没落盘，必然为 true —— 于是界面一边走进度、一边红字说文件已删除。
  新增 `shouldCheckIntegrity`（仅「已完成」或「已失败」才检测），
  列表红字与「重新下载 / 清理档案」菜单都改用这个判断。

## 3.4.3

**修复 3.4.2 引入的回归：缓存界面封面又变大了。**

- **原因**：3.4.2 里我把 `DetailItem` 的封面固定高度去掉了，理由是「它所在网格的
  `mainAxisExtent` 固定为 100」。**这个前提是错的** —— `DetailItem` 同时被两种网格复用：
  - 「缓存视频 / 文件夹」：硬编码 `mainAxisExtent: 100`
  - 「正在缓存 / 下载搜索」：走 `GridMixin`，会随「标题完全显示」加高到 148
  去掉固定高度后，它在后两页又按可用高度把封面撑大了。
- **修复**：`DetailItem` 重新自己钉死封面高度，且按**最矮**的容器取值：
  `100 − 上下内边距各 5 = 90`。新增 `Style.cardHCoverHeightCompact` 并写明原因，
  避免以后再出现「按其中一个容器算、被另一个容器打破」的情况。
- **顺带做了一次全量核查**：扫描全部横向卡片封面，确认其余 26 处均已固定高度；
  未固定的 9 处经核对均为竖向卡片（封面在 `Column` 里按宽度推导，不受容器高度影响），
  只有 `DownloadFolderCard` 在 `Row` 中，但它只用于固定 100 的网格，无风险。

## 3.4.2

**根治「视频封面变大」这一类问题，并修掉缓存界面的两处布局缺陷。**

- **封面高度的契约收敛成一个常量**（`Style.cardHCoverHeight`）。根因是：横向卡片里
  封面用 `AspectRatio`，而 `Row` 给子项的宽度约束无限，`AspectRatio` 会**按可用高度
  反推宽度**；网格的 `mainAxisExtent` 又随「标题完全显示」开关 +38，于是**每张卡片都
  必须自己记得把封面高度钉死**。这个契约此前散落在 20 多个文件里各写一遍，所以只能
  发现一处补一处。现在 26 处横向卡片与骨架屏统一改用该常量，容器加高只把空间给右侧
  文字区，封面尺寸恒定。
- **缓存界面「封面变小、右侧文字栏却没缩回」**：`DetailItem`（缓存视频 / 正在缓存 /
  文件夹页）所在网格的 `mainAxisExtent` 固定为 100，本就不该再套固定高度；此前多套了
  一层比可用高度（100 − 上下内边距各 5 = 90）还高的 `SizedBox`，封面被压缩而右侧
  仍按旧宽度分配。已移除，布局回到正确比例。
- **模块栏可横向滚动**：「缓存视频 / 缓存音频 / 下载情况」三项译文在某些语言下明显变长，
  固定 `Row` 会把最右侧文字挤出屏幕且无法查看；改为横向滚动后放得下正常显示、
  放不下可左右滑。
- **「下载情况」不再显示成主题蓝**：它是入口而非模块切换项，配色改为与未选中的模块
  按钮完全一致（`colorScheme.outline` + 13px），不再看起来像被选中。

## 3.4.1

**缓存 / 下载的三处体验修复 + 合集自动建子文件夹。**

- **缓存失败可以重试了**：此前失败的条目点击会跳去「正在缓存」页（那里只显示排队任务，
  失败项什么也做不了），而「重新缓存」只藏在右上角菜单里，用户看到的就是
  「没有重新下载的按钮、点了也没反应」。现在：
  - 点击失败条目**直接重新缓存**；
  - 封面上新增**可见的「重新缓存」按钮**（不再需要翻菜单）。
- **「正在缓存 / 缓存列表」的封面不再变大**：`DetailItem` 的封面也是 Row+AspectRatio
  （按可用高度反推宽度），会随「标题完全显示」把格子加高而变大；现已固定为原始高度。
- **缓存 / 下载页面的默认标签跟随入口**：
  - 点「缓存视频」→ 缓存界面默认停在**缓存视频**；点「缓存音频」→ 默认停在**缓存音频**
    （此前固定沿用上次停留的模块，所以点音频也会落在音频、点视频也可能落在音频）。
  - 点「下载视频 / 下载音频」→ 下载情况页默认停在对应标签。
- **合集自动建子文件夹**：下载到本地时，若该视频属于合集（ugc_season），会在所选目录下
  建一个以**合集标题**命名的子文件夹；普通多 P 视频则用视频标题建子目录。
  后续再下载同一合集的其它分集会自动落进同一个文件夹。合集名会做文件名净化
  （去掉 `\ / : * ? " < > |` 等非法字符、截断过长名称）。

## 3.4.0

**本轮大修（3.0.5 起）收尾版本。**

这一轮从 3.0.5 一路做到 3.4.0，主线是「海外网络体验 + 对标官方 + AI 翻译落地」。
3.4.0 本身不含新功能，只做收尾与定版：

- **静态分析归零**：`flutter analyze` → **errors 0 / warnings 0**（infos 从 373 降到 53，
  剩余全部为评估后刻意保留的噪音，明细与理由见 `docs/outstanding.md`）。
  其中借助 CI 的 `dart fix --apply` 批量修掉了 296 处 `prefer_const_constructors` 等有官方修正的项，
  其余（缓存/列表的级联写法、匿名类型、onReorder 迁移、cancel_subscriptions 等）逐处手工处理。
- **视频封面尺寸补漏（第二批）**：历史记录、收藏（视频/番剧/专栏/笔记）、成员收藏、
  成员搜索、系列、排行榜、搜索专栏、订阅、评论搜索、番剧骨架等 **13 处**卡片封面此前仍会
  随「标题完全显示」把格子加高而变大，现已统一固定回原始高度；封面尺寸不再受开关影响。
- **UP 主主页翻译补齐**：大会员 / 年度大会员标识、个性签名、「xx 人为 TA 充电」
  「xx 人加入大航海」、IP 属地与 UP 主自定义分类标签（同属服务端下发的 spaceTag）、
  「主页 / 动态 / 投稿」等 Tab 标题、关注按钮各状态文案、关注时间、
  「等 N 人也关注了 TA」——现在都走 `uiTx` / `uiTxP`。
- **文档闭环**：44 份语言 README 全部带 AI 翻译声明；中英 README 的更新记录补到 3.4.0；
  剩余待办、阻塞项、刻意不做项、与官方 APP 的行为差异，分别写入
  `docs/outstanding.md` 与 `docs/known-differences-vs-official.md`。
- **分支与仓库整理**：删除全部临时 `diag/**` 诊断分支，远端只保留
  `feat/ai-ui-translate` / `main`（本地另有工作分支 `work/v3.3.7-fixes`）。
- **明确不做**：换播放内核（用户决定本轮不换）、首页 feed 迁 gRPC（缺 proto）、
  主搜索迁 gRPC、动态主 feed 迁 gRPC（gRPC 正文会退化）。

本轮各阶段的主要成果见 README 的「Changelog: 2.6.x → 3.4.0」与下方 3.3.x 各版本条目，
其中影响最大的三件事是：
1. **图片管线改为直连**，修好「封面需下拉刷新」并消除了自解析隧道挤爆导致的数据面全挂；
2. **数据请求默认直连**，加载速度相对 3.0.5 明显提升；
3. **音视频默认多连接分片传输**，缓存持续领先进度条、拖动 seek 大幅变快且不再崩溃。

## 3.3.25

**修复：「标题完全显示」开关在部分页面切换后不生效、要重启才能看到变化。**

- **原因**：`GridMixin` 的 `gridDelegate` 原本是 `late final`，只在首次访问时按当时的
  `Pref.videoTitleFull` 算一次；而搜索、收藏、历史、稍后再看等页面都带
  `AutomaticKeepAliveClientMixin`（State 一直活着），所以设置里切换开关后，
  网格仍然用着旧的格子高度与旧的标题行数 —— 表现就是「点了没反应，非得重启」。
- **修复**：`gridDelegate` 改为 **getter**，每次构建都按当前设置重新取；
  页面一旦重建（下拉刷新、切页返回、列表重排）就会立即用上新设置，不再永久停留在旧值。
- 另补一处 `@override` 标注（音频播放控制器的 `onClose`）。
- **说明**：清单第 68 条剩下的几条 info 检查后**刻意不改** ——
  `reply_controller` 那处 `Object? boxed` 是为了绕开 v3.3.3 的编译器问题而故意写的，
  `retry_interceptor` / `live_room` 的 lambda 与初始化形参涉及签名类型，
  为消 lint 改动反而有引入回归的风险。

## 3.3.24

**补齐 3.3.23 漏改的部分：加载时的骨架屏、以及其它自定义卡片的封面仍会被格子高度撑大。**

- **现象**：开启「视频标题完全显示」后，封面尺寸已正常，但**加载瞬间会先闪出一个大尺寸占位块**，
  随后才缩回正常尺寸。
- **原因**：3.3.23 只固定了真实卡片（`VideoCardH`）的封面高度，**骨架屏**
  （`VideoCardHSkeleton`）和其它自定义卡片的封面仍是 `Row + AspectRatio`——
  `AspectRatio` 按可用高度反推宽度，格子一加高就变大。
- **修复**：把这些封面统一钉死成原来的高度（100）：
  - 骨架屏 `VideoCardHSkeleton`
  - 收藏详情卡、稍后再看卡、成员投稿卡、音乐卡、订阅详情卡
  - 成员页的漫画 / 音频 / 专栏 / 文章列表卡、课程卡
  现在骨架屏与真实卡片的封面尺寸完全一致，加载过程不再跳变；其余竖向卡片
  （按宽度推导高度）不受影响，无需改动。

## 3.3.23

**紧急修复 3.3.22 的封面变大回归；标题行数改为按各界面原设计「翻倍」。**

- **回归**：3.3.22 给网格加了高度补偿（`+38`）以容纳 4 行标题，但 `VideoCardH` 是横向卡片、
  封面用 `AspectRatio`——Row 给子项的宽度无限，`AspectRatio` 会**按可用高度反推宽度**，
  于是格子一加高，封面就跟着放大，右侧标题/UP 主被挤成很窄的一条。
  **修复**：把封面高度钉死为原来的 100（旧格子 110 − 上下 padding 各 5），
  多出来的高度只留给右侧内容区。封面尺寸从此与格子高度解耦。
- **标题行数规则改为「翻倍」**（对齐各界面原有设计，不再一律变四行）：
  - 原本默认 **2 行** → 开启「标题完全显示」后 **4 行**
  - 原本默认 **1 行** → 开启后 **2 行**
  已覆盖：首页/推荐等横向卡片、搜索（含「全部」页）、收藏详情、收藏视频、历史
  （保留「多分 P 只给 1 行」的原设计并按倍数翻倍）、稍后再看、成员投稿、订阅、
  订阅详情、音乐、成员主页、我的页、番剧卡片、漫画、会员购、专栏、音频、课程等。
- **高度补偿统一内置**到 `Grid.videoCardHDelegate()`，搜索「全部」页等所有调用方自动跟随，
  不会再出现某页漏加补偿导致第 4 行被裁。
- 「关注的人」日语译名仍固定为「フォロー中」。

## 3.3.22

**修复：视频标题行数没有统一跟随「标题展开（两行→四行）」开关；搜索结果标题被固定高度裁掉第 4 行。**

- **现象**：搜索结果的视频标题固定只有两行多一点（开了「两行变四行」也还是两行），
  偶尔会显示三行多一点、第 4 行只露出最上面一点。
- **根因有两层**：
  1. `GridMixin` 的网格 `mainAxisExtent` 固定 110，而卡片里标题区是按
     `Pref.videoTitleFull ? 4 : 2` 渲染的 —— 110 只够 3 行多，第 4 行被格子裁掉。
     其它网格（推荐流、直播、成员页等）早就各自加了同样的 38px 补偿，唯独这个共用的
     漏了，于是所有共用 `GridMixin` 的页面（搜索、收藏、历史、稍后再看…）一起受影响。
  2. `VideoCardH` 里「已翻译标题」那条分支把 `maxLines` 写死成 2，不跟随开关。
- **修复**：
  - `GridMixin` 的 delegate 加上 `+ (Pref.videoTitleFull ? 38 : 0)` 补偿。
  - `VideoCardH` 翻译分支改为 `maxLines: Pref.videoTitleFull ? 4 : 2`。
  - 全 App 排查后，把其余视频标题渲染点一并接到开关上（收藏详情、收藏视频、历史、
    稍后再看、成员投稿、订阅、订阅详情、音乐、成员主页收藏共 9 处），
    并在缺少省略号的地方补上 `TextOverflow.ellipsis`。
- **另**：「关注的人」这个评论标签的日语译名固定为「フォロー中」（新增「人工固定译名」
  机制，命中即直接返回，不走缓存也不发请求）。

## 3.3.21

**修复：评论的多个标签被做成了上下堆叠，应保持左右并排（各自内部折行）。**

- **现象**：3.3.20 把「UP主觉得很赞」「相互关注」两个标签渲染成上下两行，而官方原版是
  **左侧一个、右侧一个并排**。
- **修复**：改为横向 `Row`，每个标签一个独立的 `Flexible` + `Text`，标签间留 8px 间距 ——
  两个标签保持左右并排；**每个标签自己**最多折两行（译文不长就不折），仍不跨标签断词；
  外层 `Expanded` 继续保证右侧点赞等按钮留在屏幕内、可点击。

## 3.3.20

**修复：评论的多个标签被拼成一段折行，导致跨标签断词。**

- **现象**：一条评论同时带「UP主觉得很赞」「相互关注」两个标签时，3.3.19 把它们用空格
  拼成一个字符串再折两行，结果折行发生在**标签内部**，出现
  「投稿主がいいねしま／した 相互フォロー」——一个词被劈成两半、后面又跟着另一个标签。
- **原因**：3.3.19 的修法把多个标签 `join('  ')` 成一个 `Text`，折行自然跨标签发生。
- **修复**：改为**每个标签各自独立渲染**（纵向 `Column`，逐条 `Text`），
  每个标签自己最多折两行、不长就不折；仍用 `Expanded` 限制在剩余空间内，
  右侧点赞等按钮保持可点击。标签之间的语义边界因此不再被破坏。

## 3.3.19

**修复：评论标签翻译后变长，会把右侧的点赞等按钮挤出屏幕导致点不到。**

- **现象**：一条评论同时带「UP主觉得很赞」「相互关注」这类标签时，AI 翻译后文本变长，
  右侧点赞按钮被挤出屏幕外，用户无法点击。
- **根因**：标签那个 `Text` 在 `Row` 里没有任何宽度约束，长文本会按内容宽度铺开，
  把后面的 `Spacer` 和右侧按钮一起顶出可视区域。
- **修复**：给标签加 `Expanded` 约束，限制在剩余空间内；超长时**允许折两行**
  （与「我的」页「离线缓存」等处一致），而不是一行省略，避免译文被截断丢失；
  两行仍放不下才走省略号兜底。右侧按钮因此永远留在屏幕内、可点击。

## 3.3.18

**继续收 analyze 尾巴（清单第 68 条）：自有代码的级联写法与废弃 API，行为完全等价。**

- `segment_progress_bar`：`markNeedsPaint()` 并入上方的级联调用
- `author_panel`：`blockedMids.add(mid)` 并入级联
- `vote_decoration`：`color.alpha`（0~255，已废弃）改为 `color.a == 1.0`（0~1，等价）

**以下刻意不改**，理由记在这里以备日后查阅：

- `lib/common/widgets/flutter/` 下 11 处 `cascade_invocations`、23 处 `deprecated_member_use`：
  这些是从 Flutter SDK 源码复制来的文件（带 Flutter Authors 版权头），改动会在
  升级 Flutter 时增加合并成本，收益只是消掉 lint。
- `onReorder` → `onReorderItem`（下载文件夹管理 / 下载排序）：新回调会自动修正
  `newIndex`，旧回调需要我们算。直接替换会**改变排序结果**，属行为变更，不为消 lint 而动。
- `LinearProgressIndicator.year2023: true`：这是产品外观选择（2023 vs 2024 进度条样式），
  为消 lint 改它会改变 UI。

## 3.3.17

**代码质量清理（清单第 68 条 analyze 尾巴）：静态分析 warnings 42 → 0，errors 保持 0。**

不改变任何界面与功能行为，纯粹收掉静态分析告警：

- **unused_import 16 处、duplicate_import 3 处**：逐一核对确认确实未被引用后移除
- **dead_code / dead_null_aware_expression 各 5 处**：`x` 已非空却仍写 `x ?? ''`，删掉永远不执行的分支
- **unnecessary_non_null_assertion 5 处**：多余的非空断言 `!`
- **invalid_use_of_protected / visible_for_testing_member 2 处**：下载页直接用 `ChangeNotifier.notifyListeners()`，改为子类暴露 `notify()`
- **override_on_non_overriding_member 1 处**：音频页 `onDownloadAudio` 误标 `@override`
- **unused_element 1 处**：评论区 `_buildTranslateBtn` 已无调用方（遗留死代码），删除
- **unused_field / unused_local_variable / unused_element_parameter / invalid_null_aware_operator / unawaited_return_in_try_block 各 1 处**

> 清理期间 CI 抓到一处我误删 import 导致 `member_opus` 留下悬空的 `hide` 续行（2 个 error），已修复并复验归零。

## 3.3.16

**拖动 seek 加固：seek 等待不再可能无限挂起。**

- `seekTo` 里原本有一处 `await …stream.buffer.first`（拖动时等首帧、防抖动）**没有超时**。拖动到未缓存位置时，缓冲事件可能长时间不来，这个 await 就让 `seek` 永远不执行——用户看到的就是「拖过去以后一直不动 / 停在 99%」。现给 600ms 上限，到点照常执行 seek，由内核自己去取新位置的数据。

## 3.3.15

**紧急修复 3.3.14 拖动进度条的崩溃/黑屏，并做稳定性收尾 + 文档补全。**

- **拖动 seek 崩溃 / 卡 99% 后换线跳回 00:00（3.3.14 引入）**：两个原因。
  1) `MediaProxy` 分段请求此前只拒 ≥400 的响应，未校验是否真为 206+对应区间。B 站 CDN 偶尔对带 Range 的请求回 **200 全量**（等于忽略 Range），于是整段文件被塞进其中一段，回吐字节数与 `Content-Length/Content-Range` 对不上 → 内核解析失败 → 判成「网络差」自动换线并跳回 00:00。现严格校验 206，不合格就整体回源单连接。
  2) 拖动会为同一媒体地址重发 Range 请求，旧请求仍挂在「99%/黑屏」状态上继续读上游抢带宽，把新请求拖到超时。现按同一上游地址互斥：新请求起来即终止同类旧请求。
- **媒体代理上游强制直连**：`MediaProxy` 上游显式 `findProxy = DIRECT`，避免用户关闭「网络直连」后 N 段并发变成 N 条 DnsProxy 隧道（3.3.11 同型风险）。
- **README 文档补全（清单第 84–86 条）**：44 份语言 README 统一补 AI 翻译声明；核对确认缓存音频/下载到本地小节各语言均已具备。

## 3.3.14

**播放流畅度优化：音视频默认走多连接分片传输，贴近官方「边播边缓存不停、拖动秒开」。**

- **问题**：播放内核此前单连接顺序拉流。高延迟线路上单连接吃不满带宽 → 缓存被播放进度追上 → 周期性卡一下；拖动到未缓存位置只能单连接重拉 → 数秒甚至超时触发换线。官方 APP 靠多连接分片做到底层带宽吃满、缓存始终领先进度条。
- **修复**：`MediaProxy`（App 内本机代理，把一次 GET 拆成 2~4 段并发、拖动时断旧连接、异常自动 302 回源）的连接数**默认值 0 → 2**，视频与音频都生效。
- **音频接入**：音频此前完全没接这套代理，现已接入；同时补上音频侧缺失的 lavf 重连参数（此前音频断流只能重开）。
- **重连等待收紧**：`reconnect_delay_max` 10 秒 → 2 秒，断流后不再干等最多 10 秒。
- 仍可在设置里把「媒体层多连接代理」调回关闭。

## 3.3.13

**加载速度优化：数据请求默认改走直连，不再经本机自解析代理。**

- **问题**：自 3.3.0 起所有请求都经本机 DnsProxy（127.0.0.1 CONNECT 隧道）做自解析。该隧道的每条连接都要重新自解析 + 建连 + TLS，上游连接也不复用，实测整体比 v3.0.5 的直连慢约 2~3 倍。
- **修复**：数据请求默认直连（`Pref.netDirect`，默认开），HTTP/2 连接池与全局 HttpClient 都不再挂本机代理；图片下载额外保持 `findProxy = DIRECT` 双保险。全程 HTTPS + SNI 下自解析的抗劫持收益很小，直连的速度收益更实际。
- **可回退**：设置里新增「网络直连（关闭后走自解析代理）」开关，若你的网络下直连不通、只有自解析能访问，关掉即可切回（切换后立即重建连接池，无需重启）。

## 3.3.12

紧急修复 v3.3.11 引入的严重回归：首页、动态、我的收藏、浏览历史等**数据全部加载不出来**。

- **根因**：v3.3.11 把图片连接层的并发上限去掉后，图片请求变成无上限并发，而自 3.3.0 起所有 HttpClient 都经 `HttpOverrides` 指向本机 DNS 解析代理（127.0.0.1 CONNECT 隧道）。首屏大量封面瞬间开出成百上千条隧道，把本机代理的 socket / 事件循环挤爆，**同样经该代理的 API 数据请求一起被饿死** —— 于是不只是图，整个数据面都挂。v3.3.10 的「每主机 6 条」上限其实一直在替代理兜底。
- **修复**：图片 client 明确 `findProxy = DIRECT` **绕开本机解析代理直连**（图片域名用系统解析足够，不需要自解析），代理只留给数据请求；同时把并发上限从 6 放宽到 32，贴近 v3.0.5 的图片并行度，既解决封面需刷新才显示，又不会再把代理拖死。

## 3.3.11

修复自 3.3.0 起稳定出现的图片加载回归：首页视频封面、动态照片（动态图/表情包/UP主头像）进 APP 后大量加载不出，需下拉刷新才显示、部分刷新后仍长期灰块（v3.0.5 无此现象）。

- **图片连接层整体回退到 v3.0.5**：此前图片管线统一时把图片下载收口到一个每主机仅 6 条并发连接的共享 client（主数据链路是 16，v3.0.5 图片是无上限），首屏大量封面并发时把连接池挤爆，部分请求落在 10s 连接超时内没抢到连接 → errorBuilder 落回灰占位块、且不再自动重试，只能等下拉刷新重建 widget 才重新加载。现去掉该共享连接上限，恢复 v3.0.5 的库内默认连接并行度，UA/Referer/解析代理由全局 HttpOverrides 兜底不变。

## 3.3.10

本轮修复基于 v3.3.8/v3.3.9 实测反馈：

- **更新弹窗响应提速（真赛马）**：更新检查从「等最慢那一路」改为「谁先有数据谁胜」——此前多路并发用 `Future.wait` 会等最慢的直连（最长十几秒），导致进 APP 后约 5~10 秒才弹更新；现在任一路最早返回非空 releases 即立刻弹窗，显著缩短等待
- **评论区排序文案翻译加固**：「最热评论/最新评论」「最热/最新」等串加入翻译预热缓存，避免首次进入显示原文（若你的场景在目标语言非简体时仍显示原文，请反馈，可能是个别入口未走翻译链路，我再逐点查）
- **缓存/下载界面全量接入 AI 翻译**：本地缓存视频标题、UP主名、正在下载视频的状态文案（含「获取播放地址」）、文件夹空态/标题、音频缓存项、删除缓存确认弹窗等全部接入 uiTx + Obx 异步刷新
- **下载防卡死兜底**：取播放地址（表面显示「获取播放地址」）给整段加 45 秒硬超时上限，超时自动重试，试满后转「获取播放地址失败」并 toast 明确提示，杜绝之前「完全静止无反应」的卡死
- **首页封面加载**：封面预取不再跳过首屏懒加载，本批全量并发预取，减少「进首页不刷新很多封面加载不出来、需下拉刷新才恢复」的情况

## 3.3.9

- **测试能否收到更新提示而发布的版本**：App 代码与内容相比 v3.3.8 完全不变，仅版本号升级到 3.3.9。目的：在仍装着更老版本的设备上安装本版后，验证更新检查是否能正确找到更高的 v3.3.9（或后续更新）并弹出「发现新版本」提示。Release Note 已写明这是更新检测验证用版本

## 3.3.8

- **图片加载退回 v3.0.5 处理方案**：修复首页首屏封面约 10 秒才全部加载出来的延迟问题（v3.0.0 引入的"有界队列 + 并发≤2 + 40ms 间隔逐个发"导致首屏封面撞上慢节奏队列，而封面其实是能加载出来的，只是被拖慢）。现在主页视频封面、动态封面、表情包、UP主头像全部按 v3.0.5 的"foreach 全量立即 resolve"实现恢复。评论区不受影响
- **评论区排序文案接入 AI 翻译**：左上角「最热评论/最新评论」、右上角「最热/最新」在视频评论、动态详情、主回复、动态通用等所有入口都重新接入 AI 翻译
- **根治"收不到更新弹窗"**（连续多版一直没解决的根因）：更新检查从"只请求一次 + 单路 + 失败静默吞"改为——多路并发赛马（主链路与裸 HttpClient 直连同时发起、先到先得）+ 有界退避重试（最多 3 轮）+ 失败留痕。不再因为某次启动撞上网络瞬时抖动就永远错过更新提示
- 保留 v3.3.7 的评论区空态 EmptyPlaceholder 修复（不回退）

## 3.0.5

- 修复「点进视频后一直黑屏 + 0% 加载动画、永远不自动调整」：播放器的停摆看门狗要求「位置推进过」才启用（避免把开播缓冲误判成停摆），因此首条直链根本不可用（403 / TLS 失败 / 零吞吐）时无人处理。现在新增首载超时自愈：14 秒未出画 → 换到一条**探测通过**的备用线路 → 再 16 秒 → 重新获取播放地址 → 再 16 秒 → 切成可点的「加载失败，点击重试」。每级留 8 秒建连窗口、总阶段封顶 3 次，不会无限重开；用户主动暂停时不触发
- 说明：这是本轮海外网络审计 P0 项的修复，P1–P3 计划未包含在本次版本中

## 3.0.4

**海外视频卡顿专项**（「播四五秒卡四五秒」的针对性修复）：

- CDN 测速探针从 64KB 加大到 512KB：CDN 对海外的限速普遍在突发额度之后才生效，此前 64KB 探测整个落在额度内、快慢节点测出来一样快，等于没测；512KB 能测出持续吞吐，被限速的节点（约 100KB/s）会直接撞上探测超时被判不可用
- 测速结果跨会话持久化（7 天内有效）：此前结果只存内存 30 分钟，每次冷启动后的第一波视频全靠静态猜节点；现在重启后直接吃上一次会话的实测最优节点，后台仍会定期重测自愈网络变化
- 无实测结果时的静态挑选改为分层优先：Akamai 全球边缘（anycast，海外各洲一般都近）> B 站海外 upos 镜像（mirror*ov）> 香港边缘（cn-hk-eq-bcache / bilivideo.tv，对欧美方向常被限速）；此前按服务器下发顺序取第一条
- 「发现新版本」弹窗里的 Release 说明正文接入 AI 翻译：弹窗先以原文出现，译文后台翻好后自动刷新（缓存按语言持久化，同一版本只翻一次）

## 3.0.3

- 修复每进一个视频必弹「服务器异常，请稍后重试！+ URL」的问题：视频页会请求播放器增强信息接口（字幕列表 / 分段时间轴 / 上次播放位置），该请求此前缺 Referer——在全局 UA 已是浏览器指纹的情况下，缺 Referer 会被服务端风控判为伪装浏览器而拒绝；现在请求带上与桌面 web 一致的 Referer
- 兜底：该接口属于非致命增强信息（播放本身走 APP 同源不受影响），失败时不再弹「服务器异常」弹窗，改为静默降级

## 3.0.2

**海外网络体验专项**（本轮为 PiliBabel 诞生以来最大的网络层改动）：（本轮为 PiliBabel 诞生以来最大的网络层改动）：

- HTTP/2 多路复用**默认开启**：此前所有网络请求（含首页、评论这些 APP 接口）都跑在 HTTP/1.1 上，每个并发请求都要单独建连（海外高延迟下每次握手多花两三个来回）；官方 APP 的请求全部走 HTTP/2 长连接复用，这正是海外「评论慢、首页刷新慢、起播慢，所有网络领域都慢」的最大单一原因。开启后全部请求共享少量长连接，已显式关闭过该设置的用户不受影响
- 启动预热连接：启动 1.5 秒后自动对 api.bilibili.com 与 app.bilibili.com 预建连接（DNS + TCP + TLS），首屏各请求不再各付一遍握手成本
- Web 接口请求头从裸 Dart UA 换成真实浏览器 UA：裸客户端 UA 是风控的明显特征（海外 IP + 非 浏览器特征容易被降速甚至拒绝）
- 首页推荐流封面预取：每页预拉后续 10 张封面进缓存，滚动时直接命中，不再等图
- 修复评论区投票标记中「已投"xxx"」未接入 AI 翻译的问题（红方/蓝方/投票 前缀此前已翻译，选项描述现在一并翻译）
- 说明：动态列表经评估未迁 gRPC——当前可用的 gRPC 动态接口正文为纯文本（无表情/富文本），迁过去会造成内容退化；动态接口已在 api 主域上，与本轮传输层改动同样受益
- 修复 v3.0.0 / v3.0.1 构建失败：image_utils 新增的图片库导入与项目自有 CacheManager 类重名，hide 掉解决

## 2.6.6

- 下载视频 / 音频的画质、音质选择器新增「推荐档位」提示：按你在 我的-设置-音视频设置 里配置的默认画质 / 音质（WiFi 与蜂窝数据各一份），结合当前网络自动推断一个推荐档位，在选择器里用蓝色加粗 + 对勾标出来，并附一行说明；只做提示不代选，最终仍由你自己点
- 推荐档位若在你设置的档位基础上不可用（如设置 4K 但当前列表里没有 4K），自动向下取最接近的最高档标蓝
- 新增文案全部接入 AI 翻译

## 2.6.5

- 修复登录大会员后「下载到本地」选高画质（1080P60、1080P 高码率、4K、杜比、HDR、8K）失败：这些档位在服务端只有 DASH 分离流，单文件 MP4 接口（fnval=1）拿不到——要么降级要么返回空地址；现在这些档位自动改为下载「视频轨 + 音频轨」两个文件（mp4 + m4a，进度合并在同一条记录里并标注「分离流」），1080P 及以下仍是落盘即播的单文件 MP4；画质选择器对高画质档位标注了「分离流下载」
- 修复下载 Hi-Res 无损音频拿不到的问题：取流参数缺 Hi-Res 位（fnval 4096），之前即使是大会员也永远拿不到 Hi-Res 轨、静默退成 320K；现在能正确取到，所选画质 / 音质不可用时也会明确提示实际按哪一档下载
- 「下载情况」的视频 / 音频记录右侧三点菜单新增「重新下载」：仅在「下载失败」或「本地文件已删除」时出现，点一下就按当时的画质 / 音质原地重新下载，不用回视频页重新找视频、重新选画质音质

## 2.6.4

- 播放已缓存的音频时不再显示「缓存音频」入口：此前从「缓存音频」列表点开播放页，右上角还会出现下载小标，点下去会把同一音频再缓存一遍；现在播本地文件时右上角按钮与「更多」菜单里的缓存条目都会隐藏，切到播放列表里其它未缓存的曲目会自动恢复
- 缓存音频的进度在百分比之外同时显示下载速度与已加载 / 总容量，例如「45% 358K/s 3.4M/12.6M」，只用阿拉伯数字与 K / M / G 单位字母，任何语言都看得懂
- 缓存音频开始时新增提示弹窗「开始缓存音频: 标题」，与「下载到本地」的开始提示同款，文本同样接入 AI 翻译
- README 移除各语言版本末尾的「AI 撰写声明」（台语版保留）

## 2.6.3

- 修复「下载到本地」视频失败、导出 0B：durl 整段 MP4 的直链签名与 host 绑定，之前会把 host 改写成 Akamai，服务端判签名不匹配直接 403，于是每条线路都失败、文件留在 0 字节；现在不再改写 host，直接用服务端给的地址并依次用备用地址兜底，同时改用 b 站下载器的 UA 与带尾斜杠的 Referer
- 全部线路都失败时删掉空文件，不再在文件夹里留一个 0B 的假视频
- 「我的 - 离线缓存」新增「下载情况」入口：分「下载视频」「下载音频」两个分条，每条看得到封面、UP 主、已下载多少 / 总容量与进度条；本地文件被删掉会显示「本地文件已删除」
- 每条右侧三点菜单：「删除」删掉本地文件（档案保留、转为「本地文件已删除」），「清理档案」只在本地文件已删除时可点，点掉才从列表消失；删除前有确认弹窗
- 修复切换界面语言后旧语言译文残留：译文缓存改成按目标语言分桶，切换瞬间仍在飞的老语言请求不再写进新语言的缓存（此前那几条会永久停在旧语言、还会落盘，只能手动清缓存）
- 新增俄语 README（README.ru.md），全部语言版本的切换栏都补上俄语入口

## 2.6.2

- 修复「缓存音频」「下载到本地」找不到入口的问题：入口改成视频播放页右上角菜单里的三行——「视频缓存」「音频缓存」「下载到本地」，原来的「离线缓存」改名为「视频缓存」
- 「下载到本地」独立成一项，不再藏在缓存分支里：点开先选「下载视频」还是「下载音频」，再选画质 / 音质，然后落到你选的文件夹
- 没设置过下载文件夹时直接弹出系统文件管理器让你选一个，不再跳到设置页
- 听视频页顶栏在排序 / 定时关闭 / 更多三个按钮左侧新增「缓存音频」按钮

## 2.6.1

- 新增「下载到本地」：缓存时先选「软件内缓存」还是「下载到本地」，后者直接存进你自己选的文件夹
  - 设置里新增「下载到本地位置」，用系统文件管理器选目录，可随时更换或清除；没配置过会自动跳过去
  - 视频走 fnval=1 的单文件流，落盘就是能直接播放的 MP4；音频保持原格式不转码
  - 文件按视频标题命名，重名自动加序号，不覆盖已有文件
- 「缓存视频」「缓存音频」两个入口都改成软件内缓存 / 下载到本地双分支
- README 与 Release Notes 新增章节，重点说明「缓存音频」与「下载到本地」这两个与 PiliPlus / PiliNara 不同的能力

## 2.5.1

- 新增「缓存音频」：把视频（含听视频页）的音轨单独缓存到本地，入口在视频播放页「缓存视频」下方、听视频页「更多」菜单里
- 缓存界面拆成「缓存视频」「缓存音频」两个模块，默认缓存视频；切到哪个模块下次进来就还是哪个
- 音质从 Hi-Res 无损到 64K 按预设档位可选，和视频画质预设放在一起
- 音频按原始格式落盘（m4a / mp3 / flac / wav / aac / ogg），不做转码
- 缓存音频点开直接进音频播放界面，支持单条删除与多选删除

## 2.4.5

- 搜索词是简体中文时不再过 AI 翻译，直接按原文搜索，搜索结果里的标题等也按原文显示
- 简体中文按字形判定：含汉字、不含日文假名或韩文谚文，且每个汉字都必须是简体字或繁简共享的传承字（排除繁体专属字形与日文汉字新字体）
- 搜索词是外文时，除了译成中文搜索，还会用原文再搜一次，两路结果按各自名次交替合并去重

## 2.4.1

- 修复安卓桌面图标没生效的问题：自适应图标的前景/底色在 Android 12+ 上取的是系统主题色（`system_neutral2_700` / `system_accent1_100`），还带 `monochrome` 图层，所以各设备上显示的都是随主题变的紫底灰塔，2.4.0 换的图标根本用不到。现在自适应图标改为固定的矢量斜向渐变底（左上 `#000000` → 右下 `#3a6da2`）+ 纯白塔，并删除 `values-v31`、`values-night-v31` 的系统主题色覆盖与 `monochrome` 图层。

## 2.4.0

- 更换 app 图标：安卓 / Windows / Linux 的桌面图标与 README 顶部的圆形 logo 统一改为纯白塔 + 左上 `#000000` 到右下 `#3a6da2` 的斜向渐变底，形状、尺寸与塔的比例不变。
- 托盘图标（`Assets.logoIco` / `Assets.logoLarge`）同步换色。
- 内置 Index Translate 故障检测与引导切换正式可用（2.3.11 引入，2.3.12 修复编译错误）：启动时探测官方接口，不可用时提示并引导切到自备 API；官方恢复后再询问是否切回。

## 2.3.12

- 修复 2.3.11 的编译错误：翻译引擎选择器新增命名参数时漏了闭合的 `}`，导致 Linux 构建失败。

## 2.3.11

- 新增 B 站官方翻译（Index-Translate）故障检测：启动时若发现官方接口不可用，弹英文提示，可在「知道了」与「改用我自己的 AI 翻译配置」之间选择；后者会当着用户的面引导到 我的 → 设置 → AI 翻译 → 翻译引擎 并替用户切到自备 API。
- 官方接口恢复后，如果用户当初是被故障引导切到自备 API 的，再弹一次提示，可选择保留当前配置或切回官方免费模型；该弹窗文案接入 AI 翻译。

## 2.3.10

- 日语环境下界面标签改用固定短译：「已关注」译为「フォロー中」（不再译成过长的「フォローしました」），「关注」译为「フォローする」（不再译成「フォロー」）。只在整条内容本身就是一个独立标签或按钮文字时套用；这些词出现在句子或正文里仍按正常翻译处理。
- 提示词版本号提升到 6，旧的「フォローしました」等缓存译文会被清掉并重译。

## 2.3.9

- 修复 2.3.8 引入的搜索历史气泡文字下沉：搜索历史条目改为按各自行数自然撑高，不再使用统一固定高度（固定高度会把短关键词的气泡也撑高，文字被压到底部、与气泡下边重叠）。
- 长关键词换行后完整显示，气泡随行数变高，上下留白对称。

## 2.3.8

- 修复搜索历史里长关键词换行后多行文字挤在一起的问题：搜索历史条目高度改为按实际行数计算，不再固定为单行高度。
- 修复搜索关键词被 AI 翻译误判的问题：搜索历史、搜索联想词等用户输入不再送去翻译，避免问题式关键词（如「AI发展到什么程度了」）被当成提问、返回答案并写回搜索历史，影响搜索结果和搜索历史。

## 2.3.7
- 修复图片翻译的两个输出问题：
  1) 图上只有一两个字时，模型会退化成无限重复（一直输出空的「原文／译文」
     或反复刷同一两句）。原因是提示词只说了「有几段就分几组」，没有终止约束，
     图里没有可枚举的内容时模型就一直补。现已加上「每组只出现一次、不要补空条目、
     发现重复立刻停止」的约束，并补上 max_tokens 上限。
  2) 画面描述经常被跳过。现已改成必须输出，并在输出侧加兜底：
     丢掉空条目、切掉重复的循环尾巴、限制总行数。

## 2.3.6
- 修复图片翻译「图片下载失败」：图床下载改为直连优先，失败才退回系统代理。
  此前一律走系统代理，代理到图床这一段不通时就一直报
  Network is unreachable (errno 101)；而 app 里的封面图是直连加载的，
  同一时刻封面正常、只有图片翻译失败，就是这个差异造成的。
- 接口请求（翻译 API）仍走系统代理。

## 2.3.5
- 修复图片翻译「图片下载失败」反复出现：下载或请求失败后立刻丢弃缓存的 HTTP 客户端，
  下一次重试会重建客户端、重新解析 DNS 并重新建连。
  2.3.3 把客户端改成长期缓存后，一旦解析到不可达的地址就会被一直复用，
  表现为 Network is unreachable (errno 101)，只能重启 app 恢复。

## 2.3.3
- 修复图片翻译偶发「图片下载失败」（SocketException: No route to host，errno 113）：
  图片下载与翻译请求改走统一的 HTTP 客户端，套用 app 的代理设置，并在网络变化后重建连接。
  此前用的是裸 Dio()，既不套代理配置，也不在网络切换时重建，卡在坏连接后只能重启 app 恢复。
- 图片下载补上 connectTimeout。
- 图片下载改为每个候选地址各重试一次，不再一次失败就报错。

## 2.0.0

### PiliBabel v2.0.0

Two milestones since 1.0.0: the whole interface can now be read in your own language, and
image translation reaches every corner of the app. A round-up of what changed in between.

**Translation itself**

- **Built-in engine, no API key.** PiliBabel ships with Bilibili's own free Index-Translate
  model, so translation works the moment you install it. Your own API settings are kept and
  can be switched back to at any time. The language list grew from 29 to 157 entries,
  keeping regional and script variants as separate entries rather than merging them.
- **The whole player, not just its chrome.** The listen-video page, chapter names on the
  progress bar and roughly two hundred strings that used to reach the screen untranslated
  - settings subtitles, danmaku presets, the log viewer, context menus, publish dialogs and
  more - all go through the translation table now.
- **Subtitles follow your interface language.** Bilibili pre-generates translated subtitle
  tracks server-side; PiliBabel now picks the one matching your interface language by
  scoring, and attaches the other as a secondary track.

**Image translation**

- Tap the corner button on a cover, a comment picture or an article illustration and the
  text in it is read, translated and the picture described. Around seventy files were
  touched so that every video cover in the app carries it - the home feed, dynamics,
  favourites, search, subscriptions, music, downloads, rankings, member pages and the live
  lists. Animated images are skipped on purpose, and quoted videos in dynamics are covered
  too.

**Reading long titles**

- English, French, German and Japanese titles are longer than the Chinese original, so a
  two-line cap used to cut them off. A new option in AI translation settings stretches the
  card blocks vertically - the home feed, member pages, rankings, live and search grids -
  and gives titles up to four lines. It follows the translation switch and can be turned
  off by hand.

**Comment and dynamics reading**

- **Expand comments by default** and **expand dynamics by default**, two switches under
  Settings - Other, open every "show more" without a tap. Both are off by default.

**Playback and appearance**

- Audio output on Android now prefers AudioTrack, matching Bilibili's own app, which fixes
  the half-beat lag on Bluetooth headsets.
- A truncated video segment on some CDN hosts used to leave audio playing over a black
  picture; bad hosts are now excluded per host, with ffmpeg stream reconnection.
- A Material You style theme and colour page with live preview cards, and LXGW WenKai
  embedded as the default font for both interface and danmaku.

**Reliability**

- Fixed a GetX pitfall where a widget that read no observable rendered as a grey block, and
  hooked up `FlutterError.onError` so build failures are recorded and visible in the app log
  instead of disappearing.

Downloads are below.

## 1.11.0

### PiliBabel v1.11.0

- **New: expand dynamics by default.** A switch under Settings - Other, right below the
  comment one, opens every "show more" in an uploader's dynamics so long posts read in full
  without a tap. Off by default.
- Quoted videos in dynamics now follow the title switch as well.

Downloads are below.

## 1.10.9

### PiliBabel v1.10.9

- **Quoted videos in dynamics follow the switch too.** When an uploader forwards someone
  else's video, that quoted card kept a single-line title no matter what the option said.
  Its title now shows two lines with the option on and one line with it off, matching the
  dynamics feed itself.

Downloads are below.

## 1.10.8

### PiliBabel v1.10.8

- Fixed a syntax error introduced in v1.10.7 by converting a grid delegate that lived
  inside a method instead of on a class; that file is back to its original form.
- The home feed grid delegate is still recomputed on every build, so the blocks follow the
  switch: on stretches them to four title lines, off puts them back right away.

Downloads are below.

## 1.10.7

### PiliBabel v1.10.7

**The home feed blocks now grow and shrink with the switch.**

- The grid delegate on the home feed was a `late final` field: it was computed once and
  then cached, so rebuilding the page never picked up the new height. It is a getter now
  and is recomputed on every build.
- Turning the option on stretches the home blocks to fit four title lines; turning it off
  puts them back immediately. The same applies to the member, ranking, live and search grids.

Downloads are below.

## 1.10.6

### PiliBabel v1.10.6

- **Turning the option off now actually shrinks the blocks back.** The grid reads its
  height when it is built, so switching the option off left the home feed blocks stretched
  until the page was recreated. Toggling the switch now forces a rebuild, so the home feed
  and the dynamics feed both return to their original size immediately.

Downloads are below.

## 1.10.5

### PiliBabel v1.10.5

- **The switch is now where it belongs.** "Show full video titles" lives in AI translation
  settings, right under "Enable AI translation" - the previous build had it on the wrong
  page, so it was not visible.
- **It follows the translation switch.** Turning AI translation on turns it on, turning it
  off turns it off, and you can still flip it by hand at any time.
- **Dynamics titles get two lines too.** A dynamics video title was capped at one line;
  with the option on it now takes two, and the dynamics entry grows with it. The same
  switch controls both the home feed and the dynamics feed.

Downloads are below.

## 1.10.4

### PiliBabel v1.10.4

- **The title option now has a switch of its own.** It sits in AI translation settings,
  right under the AI video assistant toggle, and is on by default - turn it off and cards
  go back to their original height and two-line titles.
- The taller block itself shipped in v1.10.3: the title area grows by 38px in every cover
  grid, so translated titles really do fit instead of being clipped.

Downloads are below.

## 1.10.3

### PiliBabel v1.10.3

**The extra title lines now actually fit.**

- Raising the title to four lines was not enough on its own: the card block has a fixed
  height, so the third and fourth lines were being clipped and only a sliver of the third
  line was visible - worse than before. The block is now genuinely taller: the title area
  grows by 38px in every cover grid (home recommendations, member pages, rankings, live
  lists, search) when the option is on.
- Comments can also be expanded by default now, from Settings - Other.

Downloads are below.

## 1.10.2

### PiliBabel v1.10.2

- Fixed a missing import that broke the v1.10.1 build.
- **New: expand comments by default.** A new switch under Settings - Other turns every
  "show more" in the comment section into an already-expanded state, so long comments are
  fully readable without a tap. Off by default.

Downloads are below.

## 1.10.1

### PiliBabel v1.10.1

- Fixed a broken settings key that made v1.10.0 fail to build.
- **New: expand comments by default.** A new switch under Settings - Other turns every
  "show more" in the comment section into an already-expanded state, so long comments are
  fully readable without a tap. Off by default.

Downloads are below.

## 1.10.0

### PiliBabel v1.10.0

**Long translated titles get room to breathe.**

- **Video blocks stretch when needed.** Titles translated into English, French, German or
  Japanese are longer than the Chinese original and were being cut off after two lines. The
  title area now takes up to four lines when the new option is on, and the block grows with it.
- **On by default, and yours to turn off.** The option follows the translation feature: it
  starts enabled, and can be switched off at any time in AI translation settings.

Downloads are below.

## 1.9.0

### PiliBabel v1.9.0

**Image translation is now everywhere, not just on some cards.**

- **Every video cover in the app has the button.** The dynamics feed - the one that was
  missing it - plus favourites, search, subscriptions, music, downloads, rankings, the
  member pages, the live lists and the rest. Around seventy files were covered in this pass,
  on top of the ones done earlier.
- **Comments, articles and quoted videos too.** Pictures in comments and article illustrations
  were already done; video covers embedded in articles and forwarded dynamics now carry the
  button as well.
- **One tap, one action.** Tapping the picture still opens it full size; only the button in
  its bottom-left corner starts a translation.

Downloads are below.

## 1.8.18

### PiliBabel v1.8.18

**The translate button on comment pictures actually responds now.**

- **Taps were being swallowed.** The comment image grid runs its own hit test and only ever
  recorded the grid cell itself, never asking the cell's children - so the button inside the
  picture never received a tap, and the grid's own handler opened the full-size image instead.
  The grid now lets its children hit test first. Tapping the picture still opens the full-size
  image; tapping the button in its bottom-left corner translates it.
- **Both dialog buttons look the same.** "Close" was drawn in the outline colour, which read as
  a disabled button. It uses the same colour as "Detect again" now.

Downloads are below.

## 1.8.17

### PiliBabel v1.8.17

**The covers that used to spin forever should stop doing that.**

- **The fetch is width-capped now.** A few covers were taking so long to come down that the
  whole request timed out before the model ever saw them - typically very large uploads on a
  slow image node. The picture is now requested at 720px wide and 60 quality, which is still
  plenty for reading the text, and the original is only used if that fails.
- **Downloads give up sooner.** Send and receive limits on the image fetch are 10 and 20
  seconds, so a stuck node no longer eats the whole budget before the fallback is tried.
- **Plain http image addresses are upgraded to https.** Some covers are served over http,
  which Android can stall on.

Downloads are below.

## 1.8.16

### PiliBabel v1.8.16

**Image translation: faster, and it now covers comments and articles.**

- **Much faster on big images.** Recognition used to fetch the original picture - often a
  megabyte or more - and upload it in full. It now asks the image service for a compressed
  copy first and only falls back to the original if that fails, which is where the long
  waits were coming from.
- **Comments and article illustrations too.** The button is no longer only on video covers:
  pictures in comments and images inside articles get it as well. It is called "image
  translation" everywhere now.
- **Animated images are skipped.** GIFs, and WebP files that carry an animation block, are
  refused with a short message instead of being sent for recognition.

Downloads are below.

## 1.8.15

### PiliBabel v1.8.15

**Cover recognition no longer gives up after 15 seconds.**

- **The wait was too short.** Reading a cover means downloading the image, uploading it and then
  waiting for a vision model to answer - far slower than plain text translation, and slower
  still on a poor connection. The 15 second limit was cutting the request off before the model
  could reply; it is now 60 seconds, which is what the HTTP layer was already allowing.
- **The timeout message says something useful.** Instead of the raw exception text, it now
  explains the wait and points at the "detect again" button.

Downloads are below.

## 1.8.14

### PiliBabel v1.8.14

**Cover translation now translates the text instead of reading it out.**

- **The prompt asks for a translation.** It was describing the writing on the cover in its
  original language - a Japanese interface got back the Chinese text it was looking at. It now
  asks for the text to be recognised and translated into the interface language first, and to
  describe the picture afterwards. Guessing at characters is still forbidden: only what is
  actually on the cover gets translated.
- **The dialog gained a "detect again" button.** Bottom left re-runs the recognition if the
  result is not good enough; bottom right closes it.

Downloads are below.

## 1.8.13

### PiliBabel v1.8.13

**Cover translation stops inventing text that is not there.**

- **The prompt now forbids guessing.** It asks for the text on the image, a description of what
  the image shows, and nothing else: no inferring, no filling in the blanks, no inventing
  characters that are not on the cover. Anything illegible or uncertain is to be reported as
  illegible rather than guessed at.

Downloads are below.

## 1.8.12

### PiliBabel v1.8.12

**Cover translation describes the picture, not just its text.**

- **The prompt changed.** It used to ask only for the text on the image and to answer "no text
  found" when there was none. It now asks for a translation of the text first and a
  description of what the image shows second, so a cover without any writing still comes back
  with something useful.

Downloads are below.

## 1.8.11

### PiliBabel v1.8.11

**The cover image is sent with its real format.**

- **Why the server answered 500.** The cover was always declared as `image/jpeg`, but the
  Bilibili CDN hands WebP to a mobile user agent. The server tried to decode WebP bytes as
  JPEG and failed. The format is now read from the image's own header - WebP, PNG, GIF and
  JPEG are all recognised.
- **A fallback for the data URI.** If the server rejects an inline image with a 5xx, the
  request is retried once with the plain image URL, which is how the endpoint originally
  expected to receive it.
- **Failures stay readable.** A failed image download, an empty response and an HTTP error
  each report themselves, so the reason is visible rather than guessed.

Downloads are below.

## 1.8.10

### PiliBabel v1.8.10

**Cover translation actually sends the image now.**

- **A string escape had swallowed the payload.** The base64 data URI was written with an
  escaped dollar sign, so instead of the encoded image the request carried the literal text
  `${base64Encode(bytes)}`. The escape is corrected.
- **Everything from 1.8.9 still applies.** The app downloads the cover itself (with the
  Referer the CDN expects) and sends it inline, so no server side fetch is left to fail;
  request failures surface their own message instead of a generic one; and the result dialog
  uses the same `SmartDialog` + `AlertDialog` + `ColorScheme` style as the update dialog.

Downloads are below.

## 1.8.9

### PiliBabel v1.8.9

**Cover translation works, and the dialog matches the rest of the app.**

- **The cover is fetched by the app now.** The image used to be handed to the model as a
  plain Bilibili CDN URL and the server did the fetching, which fails silently because that
  CDN expects a Referer. The app downloads the cover itself and sends it inline as a data
  URI, so there is no server side fetch left to fail.
- **Failures are readable.** The request layer no longer swallows its exceptions: a failed
  image download, an empty response or an HTTP error each surface as their own message in the
  dialog instead of the generic "no content returned".
- **The dialog follows the app theme.** It uses the same `SmartDialog` animation, `AlertDialog`
  and `ColorScheme` as the update dialog, so it picks up the current theme instead of being a
  hardcoded dark card.

Downloads are below.

## 1.8.8

### PiliBabel v1.8.8

**The cover translation strings go through the translation table again.**

- **Interface text is translated.** The progress toast, the dialog title and the close button
  were hardcoded while chasing the dialog bug; they run through the translation table now, the
  same way the rest of the app does. Failure messages use the template form so each distinct
  error does not turn into its own dictionary entry.
- **Everything else is unchanged from 1.8.7.** The result dialog is a plain container that does
  not depend on any Material context, failures are printed verbatim instead of being swallowed,
  and the button stays the topmost element of the cover stack with its original small size and
  a 28x28 tap target.

Downloads are below.

## 1.8.7

### PiliBabel v1.8.7

**The cover translation result now actually shows up.**

- **The dialog no longer fails to build.** It was an `AlertDialog`, which depends on
  `MaterialLocalizations`; the app level overlay that hosts it does not necessarily provide
  that context, so building it failed and all that was left was the dimmed barrier behind it.
  It is now a plain container that depends on nothing, with its own close button.
- **Failures are shown, not swallowed.** Whatever goes wrong - a request error, a timeout, an
  empty response - is printed verbatim in the dialog, so a failure can be read instead of
  guessed at.
- **Tap handling kept from 1.8.6.** The button is the topmost child of the cover stack, its
  tap target is a fixed 28x28 block, the visible icon stays at its original 13 pixels, and a
  press shows a toast and starts the spinner immediately.

Downloads are below.

## 1.8.6

### PiliBabel v1.8.6

**The cover translation button, take three.**

- **Build fix.** 1.8.4 and 1.8.5 never produced a release: 1.8.4 shipped with an unbalanced
  parenthesis and 1.8.5 called a dialog API this codebase does not have. Both are corrected.
- **Nothing can sit in front of the button.** It is now the last child of the cover stack,
  which makes it the topmost element and the first one a tap reaches. It used to be inserted
  right after the cover image, leaving the badges painted after it.
- **The dialog no longer depends on the card.** It opens through the app level dialog rather
  than the card's own context, so a list rebuild or a recycled card cannot swallow a result
  that has already arrived.
- **Immediate feedback.** A tap shows a toast and starts the button spinner before the request
  goes out, and the request carries a 15 second timeout.
- **Original size.** The visible button keeps its 13 pixel icon and 3 pixel padding; the tap
  target underneath is a fixed 28x28 block.

Downloads are below.

## 1.8.5

### PiliBabel v1.8.5

**The cover translation button is now the topmost element on the cover.**

- **Nothing can sit in front of it any more.** The button used to be inserted right after the
  cover image, which left the badges painted after it. Stack hit testing walks children from
  the last one backwards, so anything painted later gets first claim on a tap. The button is
  now the last child of the cover stack, making it the topmost element and the first one a tap
  reaches.
- **The dialog no longer depends on the card.** It opens through the app level dialog rather
  than the card's own context, so a list rebuild or a recycled card can no longer swallow a
  result that has already arrived.
- **Explicit hit area.** The tap target is a fixed 28x28 block with an opaque hit test, while
  the visible button keeps its original 13 pixel icon and 3 pixel padding.

Downloads are below.

## 1.8.4

### PiliBabel v1.8.4

**The cover translation button is now the topmost element on the cover.**

- **Nothing can sit in front of it any more.** The button used to be inserted right after the
  cover image, which left the badges painted after it. Stack hit testing walks children from
  the last one backwards, so anything painted later gets first claim on a tap. The button is
  now the last child of the cover stack, which makes it the topmost element and the first one
  a tap reaches.
- **The dialog no longer depends on the card.** It is opened through the app level dialog
  rather than the card's own context, so a list rebuild or a recycled card can no longer
  swallow a result that already arrived.
- **Explicit hit area.** The tap target is a fixed 28x28 block with an opaque hit test, while
  the visible button keeps its original 13 pixel icon and 3 pixel padding.

Downloads are below.

## 1.8.3

### PiliBabel v1.8.3

**The cover translation button reacts the moment you press it.**

- **Immediate feedback on press.** A tap now shows a toast and starts the button spinner
  before the request goes out, so there is never a silent gap between pressing and seeing
  something.
- **The request can no longer hang.** It carries a 15 second timeout; a stalled connection
  ends in the failure dialog instead of leaving the button spinning forever, which is what a
  dead button looked like from the outside.
- **Back to the old size.** The icon is 13 again with the original 3 pixel padding, so the
  button looks exactly as it did before. The tap area underneath is an invisible 28x28, which
  is what makes it easy to hit.
- **Ripple instead of a bare gesture detector.** The button now uses an `InkWell` inside a
  transparent `Material`, so a press is visibly acknowledged.

Downloads are below.

## 1.8.2

### PiliBabel v1.8.2

**The cover translation button is back.**

- **Why it vanished in 1.8.1.** The button's state container had been simplified to a plain
  widget, and the `Obx` wrapper around it was left with no observable to read. GetX throws
  when an `Obx` builder reads nothing, so the whole button subtree failed to build and simply
  was not drawn. The same mistake sat in the dialog body on the branch that shows a
  successful translation.
- **What changed.** The button no longer wraps a stateless container in `Obx` - it has no
  reason to rebuild when a translation lands. The dialog keeps `Obx` only where the label
  genuinely reads the translation, and the body is a plain `Text`.
- **Kept from 1.8.1.** The larger tap target (a fixed 32x32 area with an opaque hit test) and
  the guarantee that every tap ends in a dialog, whether the request succeeds or fails.

Downloads are below.

## 1.8.1

### PiliBabel v1.8.1

**The cover translation button answers every time it is pressed.**

- **No more dead taps.** The button used to bail out silently in three cases: an empty cover
  URL, the translation service not being registered yet, and the request throwing an
  exception. Any of them made a tap do nothing at all - not even a spinner. All three now end
  in a dialog: the translation on success, and the reason for the failure otherwise.
- **Bigger tap target.** The icon grew from 13 to 19, and the button now reserves a fixed
  32x32 area with an opaque hit test, so the padding around the icon is tappable as well.
- **Tooltip removed from the tap path.** It sat between the gesture detector and the icon and
  could swallow the press on some platforms.

Downloads are below.

## 1.8.0

### PiliBabel v1.8.0

**Subtitles and covers translate themselves now.**

- **Built-in Chinese subtitles are translated.** When a video ships a Chinese subtitle track
  (including Bilibili's `ai-zh` auto-generated one) and the interface language is anything
  other than Simplified Chinese, that track is opened automatically and its lines are
  translated into the interface language. Simplified Chinese is left alone, since the source
  is already Simplified Chinese, and a video with no subtitles keeps them off. Auto-opening
  only applies while the subtitle preference is still at its default; if you have picked a
  preference yourself, your choice wins. Translation itself is not optional: whatever Chinese
  track is on screen gets translated.
- **Cover translation.** Every video cover now carries a small button in its bottom-left
  corner. Tapping it asks the built-in multimodal model what the text on that cover says and
  shows the answer in the interface language; a cover with no text says so. The request only
  goes out when you tap.
- **Badges translate too.** The charging-exclusive and interactive-video labels next to the
  video title, and the badges on video cards, used to be hardcoded or taken straight from the
  API and stayed Chinese. They go through the translation table now.
- **Search boxes on the list pages.** Watch history, favourites, following and watch-later
  each have their own search box, and typing in the interface language found nothing because
  Bilibili's search only understands the Chinese original. They now resolve the query the
  same way the video search page does, and fall back to exactly what you typed when
  translation is unavailable.

Downloads are below.

## 1.7.0

### PiliBabel v1.7.0

**Interface translation now covers the whole player, not just the chrome.**

- **Listen-video page.** The audio page only translated its buttons and tooltips; the
  body it renders — video title, UP name, description, playlist entries — went out in
  the source language. All of it goes through the translation table now, and the panels
  refresh themselves the moment a translation lands.
- **Chapter names on the progress bar.** The segment labels an uploader writes are
  painted by a RenderBox that only repainted when the playback position moved, so the
  translation arrived after the last repaint and never showed. It repaints on the
  translation revision now.
- **The rest of the app.** A sweep of the tree added ~200 more strings that reached the
  screen without going through the translation table: settings subtitles, danmaku merge
  presets, log viewer, search include/exclude dialogs, history controls, player
  fullscreen and lock buttons, live danmaku block, favourite tabs, login tabs, the
  context menus, publish and repost dialogs, and the list goes on. Enum labels, static
  field initializers and interpolated strings were left alone on purpose — their values
  double as request parameters and comparison keys.
- **README language inventory corrected.** The old text claimed 150 official languages
  plus four minority languages and three dialects that PiliBabel added. Cantonese,
  Tibetan, Uyghur and Miao were already in the official list; the real split is 151
  official plus six the official list does not cover — Traditional Chinese, Simplified
  and Traditional Wu, mainland and Taiwan Hokkien, and Zhuang. All 12 translations of
  the README carry the corrected numbers now.

Downloads are below.

## 1.6.4 - PiliBabel - 2026-10-12

### Changed
- **语言列表统一行样式**：去掉组头的加粗和缩进，所有语言名同一字重、同一左边距。
  选择器不再需要「组头/变体」这套区分，`_pickerRows` 从 `List<(AppLanguage, bool)>`
  改成扁平的 `List<AppLanguage>`。
- **顺序改为「常用优先」**：1.0.0 之前内置的那 29 种保持当年的先后整块排在最前 ——
  简体中文、繁體中文、English、日本語、한국어、简体粤语、繁體粵語、简体吴语、繁體吳語、
  大陆闽南语、臺灣閩南語、العربية、Filipino、Français、Deutsch、עברית、Hmong、
  Bahasa Indonesia、Italiano、Bahasa Melayu、Монгол、Русский、Español、ไทย、
  བོད་སྐད་、Türkçe、ئۇيغۇرچە、Tiếng Việt、Vahcuengh；其余 128 种沿用原有英文名
  A–Z 顺序跟在后面。常用语言不用滚就能点到。

### Added
- **语言选择器新增搜索框**：按语言的自称名检索（输 `한국어` 找韩语、输 `français` 找法语），
  同时也匹配语言代码（输 `ko` 也能中）。搜索框下方有一行说明。

## 1.6.3 - PiliBabel - 2026-10-12

### Fixed
- **修复「选择应用语言」弹窗只剩 6 种语言**：界面语言为默认简体中文时，列表里只有官方清单外
  的 6 种（繁體中文、简体吴语、繁體吳語、大陆闽南语、臺灣閩南語、Vahcuengh），151 种官方
  语言全都不显示，且**无法选回简体中文** —— 新装用户一打开就是这个状态。
- 丢的是渲染，不是数据：`appLanguages` 里 151 条官方 + 6 条清单外一条不少，弹窗说明段那句
  「覆盖 151 种语言」也一直是对的。
- 根因在每行的 `Obx`：官方条目 `subtitle` 为 `null`，整行不调 `uiTx`，这个 `Obx` 里
  **一个 observable 都不读**，于是那一行构建失败；release 构建不会弹红屏，只是静默丢行。
  清单外那 6 条在 `subtitle` 里调了 `uiTx`，所以只有它们活了下来。
- 现在每行都显式读一次 `UiTranslateService.to.revision.value`，与页面 body、「取消」按钮
  同一写法，151 种官方语言恢复显示。

### Note
- 已经装上旧版本、界面语言被切到非简体中文又切不回来的，清一次应用数据即可复位（该偏好存本地）。

## 1.6.2 - PiliBabel - 2026-10-12

### Added
- **新增「跟随界面语言」字幕偏好**：B 站的自动翻译字幕是**服务端预生成的独立字幕轨**
  （官方说明：识别外语语音生成外文字幕，同时自动翻译生成中文字幕；方向含
  中文→英/泰/印尼/越、英/日/韩→中），在字幕菜单里以「中文（自动翻译）」单独一条
  出现。官方 APP 那个「界面语言设成英语就自动出英文字幕」，就是客户端在已下发的
  轨里挑对一条 —— 不需要调任何翻译接口，零额外成本。
- 选轨按**语言贴合度打分**而不是判等：B 站同一门语言有多种写法（`zh-CN`、
  `zh-Hans`、`ai-zh`），界面语言又是另一种写法。界面英语时能选中 `ai-en` 这类
  AI 译文轨；界面简体中文时也不会因为字符串不同而输给繁体轨。
- 选中译文轨时自动把另一条挂成**副字幕**（同语言多条时优先中文），对齐官方
  「双语字幕」；只补空位，不覆盖用户已选好的副字幕。
- 挑不到同语言的轨时退回原规则（静音时开第一条），不会变成没字幕。

### Note
- 界面语言只能**在服务端已下发的轨里挑**，不会凭空生成字幕轨。
- 新偏好追加在枚举末尾，既有三项偏好的存储值与行为完全不变。

## 1.6.1 - PiliBabel - 2026-10-12

### Fixed
- **修复「音频在走、画面全黑」**：B 站某条 CDN 地址会把视频分片的响应**截断**
  （实测 835 KB / 956.9 MB、3.7 MB / 284.8 MB 就断），ffmpeg 把它当成**文件结束**
  —— 视频轨再没有数据包、一帧都解不出来，而音频是 EDL 里另一条独立流、照常播，
  于是表现为「声音和进度条在走、画面全黑」。此前这几类错误只写日志、不做处理。
- 新增**按主机**的坏节点排除集：同一个主机常出现在候选列表的**多个下标**上，只按下标
  拉黑时换线仍会落回同一台机器 —— 这是此前「无损重开救不回来」的根因。现在一出现
  截断就记下该主机，换线时跳过它。
- 网络源补上 ffmpeg **断流续传**：`--stream-lavf-o=reconnect=1,reconnect_streamed=1,
  reconnect_delay_max=10`，让 HTTP 断流不再直接等于文件读完。
- 出现截断时立即触发恢复阶梯，不必再等看门狗判定「视频轨假活」。

## 1.6.0 - PiliBabel - 2026-10-11

### Changed
- 一级设置项「AI 功能」改名为「**AI 翻译**」，只保留界面翻译相关设置；页内分节标题
  「AI 界面翻译」去掉 —— 大标题就是这一项，不必再说两遍。
- 「**AI 视频总结**」移回 我的 → 设置 → 其它设置（与 PiliNara 同位置，在
  「番剧片头/片尾跳过类型」与「检查未读动态」之间），点进去仍是原有的
  「AI 视频总结设置」页：总开关 / API 配置 / 模型选择 / 提示词模板。
  该段此前在「AI 功能」页里是重复的一份，移出后无功能损失。
- 「其它设置」的备注文案由「…收藏、ai、评论…」改为「…收藏、ai视频总结、评论…」。

## 1.5.0 - PiliBabel - 2026-10-11

### Changed
- **Android 默认音频后端改为 AudioTrack 优先**：`--ao` 由 `opensles,aaudio,audiotrack`
  改为 `audiotrack,aaudio,opensles`，对齐 B 站官方 APP 的音画同步方案。`--ao` 是
  **优先级列表**，mpv 取第一个能打开的后端，所以顺序即优先级；此前把 OpenSL ES 排在
  第一位，而它上报的是**估**出来的输出延迟（固定 250ms 软缓冲 + 一个未必拿得到的
  `androidGetAudioLatency`），蓝牙耳机上估不准就会让音频时钟偏、画面被提前呈现，
  听感上就是「耳机里的声音晚半拍」。AudioTrack 上报的是**实测**延迟
  （`getPlaybackHeadPosition()` 取已播出帧数 + `getTimestamp()` 设备呈现时间戳，
  `getLatency()` 兜底），与官方「已写入采样数 − 已播出采样数 = 系统音频输出延时」
  的做法同源。`opensles` 保留在最后只作兜底；用户仍可在
  设置 → 视频 → 音频输出设备 里自行调整选择与顺序。

### Fixed
- 修「加载图标 / 进度条 / 百分比到 100 后全部消失，音频在播而画面全黑、零提示」：
  加载指示器的三个判据（loading / isReloading / isBuffering）**没有一个**能反映视频轨
  有没有出画 —— 缓冲够了 `isBuffering` 就是假，而此时视频输出可能一帧都没出
  （`cache-buffering-state` 到 100 也只代表缓存填满）。新增 `videoStalled`：看门狗拿到
  肯定证据（position 在推进 且 mpv `estimated-vf-fps` 读到 0）并持续 6 秒后，把指示器
  重新顶上来，显示「画面加载中，点击重试」，点一下即重载。位置停止推进（暂停/缓冲）
  或恢复出画时该标志复位。
- 「音频在走、视频不出画」的自愈动作改为**先无损重开**（同线路、同画质、回到当前
  位置），重开一次仍不出画才进入原有的换线 / 降档阶梯。此前一上来就拉黑线路去换线，
  会把一条好线误判成坏线，坏情况下还会在候选之间反复重开。
- 上述检测与无损重开不受「带宽不足时询问是否降画质」「卡顿时自动换线路」两个开关
  约束：它既不降画质也不换线路，属于故障自愈而非替用户做决定。

### 体积
- 未新增依赖与资源。

## 1.1.0 - PiliBabel - 2026-10-10

### Added
- **Material You 风格的「主题与色彩」**（设置 → 主题与色彩）：参照 animeko 重做为
  主题 / 色彩两段。主题段把「浅色 / 深色 / 跟随系统」从弹窗换成**三张即时预览卡**，
  每张都用该模式实际会套用的配色把界面画成缩略图（「跟随系统」那张是左上浅色、
  右下深色的对角拼接）；预览与实际生效的配色同源，开了动态取色也不会对不上。
  下方补上**动态取色**、**高对比度深色**（纯黑界面）与**播放页固定深色**。
  色彩段保留原有 FlexScheme 调色板：**19 种色相**之外多一个独立的**「调色板风格」**，
  决定同一色相下所有容器色怎么衍生，与挑哪个色相互不干扰。
- **内嵌霞鹜文楷（LXGW WenKai）并设为默认字体**：装完即得，不用自己去字体清单里
  翻；界面与弹幕同时生效。仍可改回系统字体、挑系统上任何已安装字体，或导入自己的
  `.ttf` / `.otf` / `.ttc`。**升级前明确选过别的字体的用户，选择原样保留**。
- 播放重载时在加载动画下方显示**已加载百分比**（细进度条 + 阿拉伯数字，无文字）。
- 关于页新增字体署名条目（SIL OFL 1.1 要求随分发提供许可与署名）。

### Fixed
- 修「点重新加载后长时间黑屏」：加载指示器的旧判据要求 `playerStatus.isPlaying`
  为真，而 mpv 的 cache-pause 会同时把 `pause` 置真、media_kit 的 `playing` 又正是
  由 `pause` 推导 —— 真正「在等数据」的时候这个条件反而不成立，最该提示的那种卡顿
  恰恰什么都不显示。另一个空窗在重开媒体期间：`dataStatus` 仍是 `loaded`、
  `isBuffering` 也可能为假，两个条件全不成立。新增 `isReloading` 覆盖这段，
  并去掉 `isPlaying` 前置条件（用户主动暂停时 `isBuffering` 本就为假，不会误触发）。
- 修字体设置页两处硬编码中文（「系统默认弹幕字体」与预览区的说明文字）未接入
  AI 界面翻译。

### Changed
- 设置主列表的「应用主题」更名为**「主题与色彩」**；原先单列的「主题模式」并入该页，
  由预览卡取代弹窗；「纯黑主题」在页内改称**「高对比度深色」**，与 animeko 的叫法对齐。
- 加载提示不再显示「加载中...」等文字，只保留动画与百分比数字；直播没有总时长、
  算不出百分比，此时只显示动画，不给一个恒为 0 的假进度。
- 设置 → 界面的「当前主题：…」副标题此前是插值硬编码，未接入翻译，现已改为
  `uiTxP` 模板。

### 体积
- 内嵌字体源文件 25 MB（未压缩），实际安装包增量以各平台打包压缩后的结果为准。

## 1.0.1 - PiliBabel - 2026-10-10

### Added
- **从旧版升级的一次性告知**：此前用过本应用、且是从 0.3.x 升上来的用户，
  更新后首次启动会看到「翻译已内置 B 站官方模型」的说明，点「去看看」会跳到
  设置页、滚到 AI 翻译那一段并直接打开「翻译引擎」，想切回自备 API 伸手就能点。
  **只出现一次**（靠一个布尔量，不记版本号）；新装用户走的仍是原有的英文开启引导。

### Fixed
- 修语言选择器里「官方清单外 · 建议自备 API」**有时不翻译**：弹窗的标题与取消按钮
  包了 `Obx`、列表行没包，译文是异步到的，于是每行停在构建那一刻的值，能否纠正全看
  滚动时机。现已整行包 `Obx`。同类隐患另修两处：页面标题（在 body 的 `Obx` 之外，
  永远不会刷新）与引擎选择器（弹窗打开那一刻求值，冷缓存下整个弹窗停在中文）。
- 修「测试翻译」在**内置引擎**下误报「请先配置」：它读的是自备 API 专用的
  `Pref.uiTranslateApiUrl` / `Model`（选内置时必然为空），改为读引擎解析后的值。
- 把 5 处「先插值再 uiTx」的字符串改成 `uiTxP` 的 `{n}` 模板 —— 插值会让每个不同取值
  变成一个新的翻译 key，缓存永远命不中。

### Changed
- 「思考模式」与「测试翻译」移入「自备 API」区块（内置的官方模型直接出译文，
  实测官方接口完全忽略 `enable_thinking`，传 true/false 返回逐字节相同的结果）。
  内置路径现在固定发送 `false`。**「清空缓存」两种引擎都保留**。

## 1.0.0 - PiliBabel - 2026-10-10

> 说明：本文件下方是**继承自上游 PiliNara / PiliPlus 的更新日志**（2.0.x / 2.1.x，
> 沿用上游的版本号体系）。PiliBabel 自己的版本从 0.3.x 走到 1.0.0，两套编号互相独立，
> 这里只记录 PiliBabel 自身的改动。

### Added
- **内置 B 站官方免费翻译模型**：新增翻译引擎「内置」，默认使用 bilibili 开源的
  Index-Translate（免费公网接口，**无需 API Key**），装完即可翻译。原有「自备 API」
  完整保留，两者共用同一份语言清单。
- **语言清单从 29 条扩到 157 条**：与 B 站官方 Index-Translate 的 150 种语言清单合并
  去重，并保留官方的地区 / 字形变体**各自独立成条**（阿拉伯语 5 条、库尔德语 3 条、
  塞尔维亚语 / 乌兹别克语 / 乌尔都语 / 印地语 / 挪威语各 2 条），即「从分不从合」。
- 语言选择器新增**覆盖范围说明**：标明官方清单外的语言（繁體中文、吴语、闽南语、壮语
  等）仍可选但建议自备 API；并说明自备 API 可翻译清单外的任意语言。
- 首次启动引导新增一键开启：同意后自动开启翻译、选中内置模型、跳到设置页并弹出语言
  列表（默认英语）。

### Changed
- 翻译引擎由「只能用自备 API」改为「内置优先」。**从 0.3.x 升级过来的用户，原先填的
  接口地址 / Key / 模型原样保留**，只是引擎默认切到内置；切回「自备 API」即可复用。
- 内置引擎按官方推荐方式**逐条请求**（官方接口免费，不必为省请求冒险用批量格式）；
  自备 API 仍走批量。
- README 扩到 **12 种语言**（新增 粵語、Français、Deutsch、Español、한국어、العربية、
  Tiếng Việt、Bahasa Melayu、Bahasa Indonesia），且语言切换改为**页内锚点**，
  不再跳转到单独的文件页面。

### Fixed
- 修复信息流出现**灰色色块**的问题：信息流卡片把标题与 UP 名包在 `Obx` 里，而 GetX 在
  `Obx` 整次构建没读到任何可观察量时会抛异常；`uiTx` 遇到空串会提前返回，于是没有
  UP 名的条目（如充电专属）每次必中，release 下被渲染成灰色的错误框。
- 补齐 `FlutterError.onError`：此前构建异常**没有任何记录**，现在会进项目日志，
  可在「设置 → 日志」查看。release 下出错子树不再渲染成灰色板砖，而是留空。

## [Unreleased]

### Added
- **视频参数面板新增音频延迟**：播放器三点菜单的「视频参数」面板在原五项画面参数基础上新增音频延迟调节（±1000 ms，步进 10 ms），对应 mpv 的 `--audio-delay`，用于补偿蓝牙耳机等设备造成的音画不同步。是否跨视频保留跟随「播放器设置仅对当前生效」开关。

### Changed
- 播放器三点菜单入口与面板标题由「视频画面参数」更名为「视频参数」，以涵盖新增的音频延迟项。

## 2.3.2

### PiliBabel v2.3.2

- The frozen-picture line switch from 2.3.0 did not compile: it passed the flag as a
  named argument on the recovery method, and the compiler refused it even though the
  parameter was declared. The flag now travels on a field that the recovery method reads
  once, which compiles and behaves the same. Nothing else changes.

Downloads are below.

## 2.3.1

### PiliBabel v2.3.1

- 2.3.0 did not compile: the new reload message called the translation helper without
  going through its singleton. Corrected. Everything else from 2.3.0 is unchanged.

Downloads are below.

## 2.3.0

### PiliBabel v2.3.0

**Playback: measured CDN picking, a working reload button, and recovery when the picture freezes**

Four things, all aimed at the same complaint - overseas playback stalling and feeling far
slower than the official app.

- **CDN nodes are now measured, not assumed.** Overseas, B站 hands out several candidate
  URLs and the first one is often a mainland mirror that is throttled to roughly 100KB/s
  from abroad. The video stream starves while the much smaller audio stream keeps up, so
  the picture freezes and the sound carries on. The app used to just take the first
  overseas candidate and hope. It now probes the candidates (a ranged read of 64KB each),
  scores them on throughput and time-to-first-byte, and prefers the measured winner. The
  probe is asynchronous because the selection path cannot wait, so the first play still
  uses the original order and the following fetches, line switches and quality switches
  use the measured result. The existing "CDN speed test" switch - which until now did
  nothing at all - controls this.
- **The reload button no longer goes silent.** Reload is ignored while a previous stream
  request is still in flight, which is exactly what happens when the network is slow, and
  it was ignored without any feedback: no message, no spinner. It now tells you it is
  fetching the play address, and if the previous request has been outstanding for more
  than 20 seconds it is treated as stuck and the reload goes through.
- **A frozen picture recovers by switching lines.** When the audio plays on but no video
  frame comes out, the app already reopened the same source once. If that fails it now
  switches to another line even when the "switch line when stalling" option is off - that
  option is off by default, which left the picture frozen with nothing to do about it.
  The switch is still gated behind the availability probe, so it only moves to a line
  that actually answers with 200/206.
- **Buffering tuned toward the official app.** The start threshold was 10.6 seconds,
  meaning ten-plus seconds before anything appeared; it is now capped at 6. The backward
  cache is capped at 8MB instead of matching the forward cache, freeing memory for the
  buffer that actually prevents stalling.

A separate document assesses what replacing the playback engine would cost. Short version:
not worth it now - the stalling is a network-layer problem, not a decoding one.

Downloads are below.

## 2.2.3

### PiliBabel v2.2.3

- The timestamp popup fix from 2.2.2 did not compile: the edit that made the tap handler
  asynchronous landed on a different handler earlier in the same file, so the two `await`
  calls sat in a synchronous closure. Corrected here. Nothing else changes.

Downloads are below.

## 2.2.2

### PiliBabel v2.2.2

**The "jumping to 12:34" popup is translated now**

- Tapping a timestamp in a comment seeks the player and shows a small popup naming the
  position. That popup stayed Chinese in every interface language, for two reasons
  stacked on top of each other: the timestamp was interpolated into the string before it
  was handed to the translation table, so every different timestamp became its own entry
  that the cache could never hit, and a toast is drawn once and never redrawn, so even a
  cache hit would have arrived too late.
- It now goes through a template - one entry, filled in with whatever the timestamp is -
  and waits for the translation before showing. The failure popup next to it had the same
  problem and is fixed the same way.

Downloads are below.

## 2.2.1

### PiliBabel v2.2.1

**The video page's tab labels no longer overlap in a foreign language**

- On a tablet in landscape the right column opens with a row of small labels - the
  intro, comments, playlist. In a language other than Chinese they were drawn on top of
  each other.
- The tab bar was not scrollable and its label padding was zero, so every tab was given
  an equal share of the row: two or three Chinese characters fit, a longer word does not.
  The labels were also set to keep their overflow visible, so instead of being clipped
  the excess was painted straight over the neighbouring tab.
- The bar now lays its tabs out by their own text width and keeps spacing between them,
  so a long label pushes the row wider and scrolls instead of colliding. This applies to
  every place the video page uses this bar, including the bottom layout.

Downloads are below.

## 2.2.0

### PiliBabel v2.2.0

A layout pass for the sidebar, and for the screens where it appears.

**The sidebar now sizes itself to your language**

- On a tablet in landscape, the left column is a drawer, and its width was pinned at
  130 logical pixels. That fits two or three Chinese characters; a word like
  "Recommendations" in a longer language does not, so the first entries came out cut in
  half. The drawer now measures the longest navigation label in the current language and
  sizes itself accordingly, up to 45% of the screen so a very long language cannot eat
  the content area.
- The icon-and-label rail used elsewhere had the same problem from the other direction:
  Flutter's default minimum width of 72 pixels, with labels laid out inside it. It now
  takes the measured label width as well, so the rail widens instead of clipping.
- Both keep a single-line ellipsis as a last resort, so nothing is ever hard-cut again.

**Phone in landscape no longer gets a vertical sidebar**

- The breakpoint only looked at width. A phone in landscape is wide enough to qualify
  for the sidebar but only 360 to 420 pixels tall, which is not enough height for the
  navigation entries plus the header above them. Mobile devices under 480 pixels tall
  now stay on the bottom navigation bar, where the height is not a problem.

**What this covers**

- Phone portrait and landscape, tablet portrait and landscape, and desktop all share the
  same sidebar code, so the sizing fix applies to every one of them. Desktop windows are
  unaffected by the short-screen rule, which is limited to mobile.

Downloads are below.

## 2.1.3 -[Remielle] - 2026-09-10

本版的重点是**后台自动只听音频**——进入后台 10 秒自动断开视频流只保留声音，回到前台自动恢复画面。视频播放器新增**画面参数调节面板**（亮度、对比度、饱和度、伽马、色相），AI 对话补全了 Markdown 渲染全面修复。评论输入框支持 LaTeX 转 Unicode，定时关机终于会报时了。Side 项目重构了直播弹幕屏蔽的实现，删掉了大量冗余代码。同时修复了一批弹窗字体、小窗手势、看完人数残留等问题。

### Added
- **后台自动只听音频**：进入后台或息屏 10 秒后自动切开视频轨道只保留音频，回到前台恢复画面。设有独立开关（默认关，父开关是后台播放），手动标记为纯音频的视频不触发，PiP 开启时保持画面不切入只听，回到前台按当前进度通过 playerInit 稳定恢复画面，直播走 queryLiveUrl。
- **视频画面参数调节面板**：播放器三点菜单中新增画面参数入口，支持亮度、对比度、饱和度、伽马、色相五项调节，可实时预览效果，参数持久化保存。（#273）
- AI 视频助手小屏紧凑布局：手表/小折叠屏等窄高设备自动压缩间距与控件密度，保持可读性。（#284）
- （上游改动）评论输入框新增 LaTeX 转 Unicode：输入 LaTeX 公式自动渲染为 Unicode 字符，支持矩阵、分式、根号等常见语法。（#2792）
- （上游改动）定时关机显示剩余时间：视频页顶部、音频页面和直播全屏头部均显示定时关机倒计时，菜单项也同步展示剩余时间。（#2461）
- （上游改动）收藏夹支持翻页排序：收藏夹内可按收藏时间升/降序排列，方便管理大量收藏。
- （上游改动）分组关注列表支持排序：关注分组列表可选择按"最近关注"或"最常访问"排序。（#2772）
- （上游改动）Linux 端接入桌面 WebView，网页功能从系统浏览器升级为内嵌窗口。（#2843）
- （社区改动）推荐流过滤新增 UP 名称关键词：可在推荐过滤设置中添加 UP 名称关键词，按 UP 名字屏蔽不想要的推荐视频。
- （社区改动）定时关机显示剩余总时长。（#2461）
- （社区改动）Android 音频页接入音量均衡，听视频页与视频页音量输出一致。（#2598）

### Changed
- **直播弹幕屏蔽重构**：删除了大量冗余代码（－347 行），屏蔽规则/屏蔽用户列表改为直接复用视频侧的实现，避免两套独立维护的数据结构。
- **音频恢复状态机简化**：去掉分段状态监听（导入/跳转/文件解析监听），改为统一保底重开路径，代码行数减少一半。
- 列表编辑弹窗保存交互完善：增加焦点检测与未修正项校验，保存被拦截时给出明确提示。
- （上游改动）评论区 gRPC API 从字段分页迁移到游标分页，对齐 B 站最新协议。
- （上游改动）发布面板统一重构：动态、回复、私信等输入面板统一内部结构，优化空间与 FocusNode 管理。
- （上游改动）直播弹幕消息数量限制与截断，避免 OOM。
- （上游改动）UID 偏移量修正、AppFontWeight 优化。
- （上游改动）dyndio 预览与组件多项优化：点赞、转发、话题标签等。

### Fixed
- 修复 AI 视频助手在深色模式下 Markdown 渲染异常（h4-h6、表格、引用块等文字不可见）：为全部 14 个自定义 TextStyle 添加 `inherit: false`，切断 deep dark theme 样式残留。（#283）
- 修复弹窗面板（收藏/投币等）未正确继承设置字体的问题：Theme.of 被 material_ui 覆盖后失效，改为从外层 Material 继承。
- 修复收起顶部控制栏后观看人数行残留高度的问题：添加不可见占位行保持布局稳定。（#271）
- 修复小窗手势与控制按钮竞争：缩放/拖动手势改用 GestureDetector 全权控制，移除与 onTap/onDoubleTap 共享的 ScaleGestureRecognizer 路径。
- 修复 Android 应用内 WebView 遇到非 https 链接报错的问题。（dom, #2638）
- 修复 Linux 端二次启动打开新实例而不是激活已有窗口：GApplication 生命周期注册首次窗口后，重复调用自动激活已存在的窗口。（#2884）
- 修复注销账号后未被持久清除的问题：登出账号从持久化列表中移除，重启后不再显示已删除的账号。（#2797）
- 修复 SponsorBlock 部分请求的 Cookie 没有绑定到请求账号的问题。（#2794）
- （上游改动）修复视频画质可用性判断、文章页面布局、WebView 导航、评论楼中楼等多项问题。
- （社区改动）修复弹幕下载并发过高导致 OOM 的问题，限制同时下载数。（#2800）
- （社区改动）修复自定义字体在字体设置页的默认字重显示不正确。（#2787）
- （社区改动）修复部分场景下的举报信息显示异常。（#2771）
之后规划的功能和修复会记录在这里,等到正式发布后再移到下面对应的版本里（画饼.


## 2.1.2 -[Nihilux] - 2026-08-30

本版的重头戏是**自定义字体系统重构**：支持一次导入多套字体、识别 ttc 字体集合，字体名直接取自文件内部名称，选字更直观。同时给桌面端补齐了**系统媒体控制**：Windows 接入 SMTC、Linux 接入 MPRIS(感觉可能不是很完善，等上游那个PR吧)，在系统媒体面板里就能切歌切集。直播间可以佩戴粉丝勋章了，备注昵称也支持替换显示。另外修复了一批暗色主题、音频焦点、小窗适配和字体迁移问题。

### Added
- **自定义字体系统重构**：导入池支持多套字体同时管理，按内容哈希自动去重，重复导入同一文件不再占用空间；字体名读取字体文件内部名称（支持中文名/字重区分），非字体文件自动回落文件名。
- **弹幕字体并入统一字体池**：弹幕字体与应用字体共用一套导入池，不再维护独立目录；移除正在使用的字体时立即回落，不会留下指向已删字体的设置。
- **Windows 系统媒体控制（SMTC）**：播放视频/音频时接入系统媒体传输控制，支持播放/暂停、上一集/下一集、快进/快退，封面本地加载优先。（#251）
- **Linux 系统媒体控制（MPRIS）**：接入 audio_service_mpris，支持进度拖动、随机/循环/倍速，桌面环境自动拉取封面。
- **直播间粉丝勋章佩戴**：输入面板新增粉丝勋章按钮，MD3E 风格底部面板展示勋章列表，支持佩戴/取消佩戴，自动分页加载。（#266）
- **备注替换昵称**：新增全局开关，开启后备注首行替换原昵称显示，覆盖视频卡片、评论区、动态、关注列表、播放页等 13 处名字位；外发内容、持久化数据、他人内容均保留原昵称。
- **楼中楼评论默认排序独立设置**：二级评论可单独设置排序方式，未设置时回退到主楼设置，互不影响。（#250）
- 字体设置页布局优化：选择器改为 M3 菜单（选中高亮+圆角），行高紧凑，导入/删除按钮与下拉对齐。
- （上游改动）自定义字体设置页：支持按需导入 ttf/otf/ttc 字体，含字体库预编译支持。
- （上游改动）支持了Android 文档提供器（DocumentProvider）：文件管理器中直接浏览应用缓存/下载目录。
- （上游改动）分 P 列表显示分集序号。
- （上游改动）桌面端图片保存对话框新增“复制”按钮。
- （上游改动）移动端下载条目菜单新增“复制缓存路径”。
- （社区改动）Wi-Fi 与蜂窝网络的默认编码格式可分别设置，Wi-Fi 用更高码率、蜂窝用省流量编码。（#2571）
- （社区改动）二级评论新增独立排序设置（设置-其他设置-二级评论展示），默认按时间排序，避免热度排序下对话链断裂。（#2655）
- （社区改动）macOS 推荐页支持 Command+R 刷新。（#2537）
- （社区改动）播放设置新增流损坏自动恢复：连接断开时自动重连，NAL 损坏自动刷新播放器（5 秒节流）。（#2446）

### Changed
- **全量迁移 flutter/material → material_ui**：修复暗色模式下“我的”界面卡片标题不可见等 23 处 fork 独有文件的主题读取问题。
- **字体加载改用 dart:ui loadFontFromList**：支持 ttc 字体集合，去除 services 依赖；字体族名改为纯 ASCII 哈希命名，避免与 Flutter 字体包名冲突。
- 观看人数行改为几何平移贴合标题行框下沿，恢复与原版一致的边距，不再影响标题原始位置。
- 音频焦点处理重构：播放/暂停所有入口统一走底层播放路径，双击中间、底部按钮、键盘空格均参与焦点生命周期；允许同时播放时对竞品以 GAIN 抢焦点的情况也保持豁免。
- HyperOS 4 小窗异常 padding 修复改用相对阈值：独立检测顶部/底部异常，不再因单侧异常而跳过修复。
- （上游改动）升级 Flutter 到 3.47.2，多项依赖升级。
- （上游改动）多处 UI 优化：主题样式、设置文字样式、弹窗、下拉菜单去下划线、投票卡片等。
- （上游改动）回复/举报对话框内容检查重构，非法内容检测更完善。
- （上游改动）下载条目支持 bcc 字幕扩展名。

### Fixed
- 修复字体升级迁移白屏：字体族名含 `/`、空格、中文与 Flutter 字体包名约定冲突，改为纯 ASCII 哈希命名后修复。
- 修复字体导入 loading 不消失：SmartDialog 关闭目标修正为 loading 层。
- 修复切换字体需点两次才生效：选中即反馈，装载在后台完成。
- 修复 Windows SMTC 封面不显示：Windows 媒体弹窗不加载 WebP，改用 jpg 变体。
- 修复 Windows SMTC 从未启用：补调 setupServiceLocator 打通初始化链路。
- 修复 Windows 安装器与 PiliPlus 冲突：AppId 改为独立 UUID，避免安装目录被重定向、卸载注册表互相覆盖。
- 修复合并上游引入的 BiliDocumentsProvider/Utils 包名与 provider authorities（piliplus→pilinara）。
- 修复预测性返回动画相关 Flutter 补丁构建问题。
- （上游改动）修复主页布局、播放器流损坏、回复排序等问题。
- （社区改动）修复 Star History 图表显示异常。（#2557）
- （社区改动）修复下载搜索接口 apiType 使用错误。（#2697）
- （社区改动）修复登出操作选中的账号问题。（#2666）
- （社区改动）修复绑定 WebDAV 客户端未跟随当前设置的问题。（#2667）
- （社区改动）修复应用内 WebView 加载异常。（#2713）

## 2.1.1

### Fixed
- **修 2.1.0 的编译错误**：长图提示词的三元表达式末尾多了一个逗号；图片翻译等待译文时 `await` 写在了 `setState` 的同步闭包内部。两处都只在编译期暴露，2.1.0 的 Linux / Windows 构建因此失败。
- 版本号补到 `2.1.1`：v2.1.1 这个 tag 打在版本号改动之前的提交上，所以该 Release 的 asset 文件名里仍是 `2.1.0+6178`，功能与 2.1.1 一致。

## 2.1.0.2 -[Snezhnaya] - 2026-08-14

本版把重心放在播放体验上：应用内小窗迎来大改版（收起/展开动画、记住位置、捏合/滚轮缩放、直播控制栏），倍速锁定升级为“上滑锁定”，弹幕合并更快也更可控，专栏终于可以投币了。网络不好时可以自定义视频 CDN 域名、按区域挑节点并测速。同时修复了一批小窗、画质、字幕和键盘控制相关问题。

### Added
- **自定义视频 CDN 域名与区域节点选择**：视频设置新增 CDN 节点选择器，可自定义视频 CDN 域名、按区域挑选节点，并支持测速对比延迟。
- **应用内小窗增强**：新增收起/展开过渡动画；记住拖动位置与缩放档位；支持双指捏合（移动端）和滚轮（桌面端）连续缩放；双指缩放支持旋转画面，松手自动吸附直角；直播小窗新增底部控制栏（播放/暂停/刷新），直播卡死时可直接在小窗内自救。
- **倍速上滑锁定**：长按倍速时上滑越线即可锁定，无需一直按着；锁定阈值改为按播放器实际高度自适应，降低误触发。
- **合并弹幕字号随数量放大新增总开关**：关闭后合并弹幕与普通弹幕字号一致。
- **专栏支持投币**，图标与视频投币保持一致。
- 全屏锁定按钮可设置显示在右侧，方便单手操作。（#230）
- “我的”界面历史/稍后再看卡片进度支持显示总时长。
- 桌面端视频/音频分享对话框也显示“分享视频”选项，点击复制标题+UP主+链接。
- **平板端键盘控制**：ESC 全平台返回生效，外接键盘可直接返回上一页；视频页支持方向键/PgUp/PgDn 滚动，长按连续滚动。
- （上游改动）评论/动态新增表情选择。
- （上游改动）文本换行时支持显示省略号。
- （上游改动）直播超级聊天卡片显示开始时间。
- （社区改动）视频小窗同视频复用并统一 heroTag，从外部入口打开小窗中正在播放的视频不再重复加载。
- （社区改动）macOS 修复标题栏透明/不透明相关问题，恢复不透明标题栏。（#2448，#2534）
- （社区改动）iPadOS 导航栏避开窗口控制按钮，避免被遮挡。（#2482）
- （社区改动）弹幕不透明度/字号可调档位增加，微调更精细。（#2452）
- （社区改动）历史记录支持从录制账号的播放进度恢复。（#2458）
- （社区改动）README 补充 Arch Linux AUR 安装方式（pilinara / pilinara-bin）。
- （社区改动）直播推荐列表新增反馈功能，可对直播流进行反馈。（#2456）
- （社区改动）下载缓存复用 HTTP 客户端，缓存性能提升。（#2473）
- （社区改动）修复远程菜单中未知 scheme 及常显打开菜单的问题。（#2474）

### Changed
- **弹幕合并性能优化**：词频预计算、同步热路径、播放头驱动的有界预取，缩短首屏弹幕延迟，下载并发也更合理。
- 应用内小窗按钮触控目标参照系统 PiP 分级，竖屏窄窗下自动收缩不溢出；缩放上限统一至 0.95×短边，双击档位与捏合/滚轮上限一致。
- 小窗默认尺寸按设备分档；屏幕旋转或窗口缩放后自动钳回屏幕内，不再停在越界位置。
- 全屏切换画质逻辑优化：播放器内改画质按场景写回，全屏改画质不再误写半屏默认画质；自动切全屏只升不降，减少闪屏。
- 本地缓存导入导出逻辑优化，弹幕过滤规则不再单独提供导入导出。
- （上游改动）升级 Flutter 到 3.47.0，多项依赖升级。
- （上游改动）Android target SDK 升级到 37。
- （上游改动）Windows 端禁用 Impeller 渲染，提升兼容性。
- （上游改动）刷新指示器重构并新增 Flutter 补丁，拖动范围优化。
- （上游改动）文本选择组件从 SelectableText 迁移到 SelectionArea，桌面端右键菜单更完善。
- （上游改动）多处 UI 优化：主题样式、设置滑块、图片查看器、滚动行为、iOS 动画、跑马灯等。
- （上游改动）评论/动态风控检测结果对话框优化。（#2501）
- （上游改动）首页推荐过滤不可播放的充电视频。

### Fixed
- 修复无痕模式下 CC 字幕消失的问题。（#228）
- 修复关闭进度预览时播放器灰屏的问题。
- 修复悬停播放器时滚轮连带滚动页面、视频被收起的问题。
- 修复画面平移后没有还原按钮的问题。
- 修复应用内小窗多个问题：小窗与视频页共享播放器 GlobalKey 导致偶发播放器失效；按 X 关闭后返回视频页黑屏；小窗恢复后控制栏状态卡“打开”导致高能条延迟与首点失效；持有直播小窗时点击视频导致后台继续播放；直播小窗恢复后元数据缺失（切换路线灰屏、开播时长不显示、投屏失效）；小窗恢复后被遗弃的旧直播 controller 泄漏（弹幕连接、媒体通知残留）。
- 修复弹幕合并时空弹幕分片阻塞前段合并、整个视频无弹幕的问题。（#217）
- 修复倍速锁定提示 toast 高度跳变与淡出时速度值突变。
- 修复专栏投币未补传 upid 的问题。
- 修复应用内 WebView 遇到非 http(s) 链接报 ERR_UNKNOWN_URL_SCHEME 的问题。（#2454）
- 修复预测性返回动画 bug（新增 Flutter 补丁）。
- （上游改动）修复主页动态角标刷新、楼中楼评论排序、深色主题背景色等问题。（#2485，#2491，#2494）
- （上游改动）修复回复 UP 标签、图片保存圆角、菜单内搜索、主题切换、状态栏亮度、视频进度条渲染等细节问题。
- （社区改动）修复画中画窗口缩放动画不同步及双击偏移问题。
- （社区改动）修复直播小窗双击缩放后窗口位置异常的问题。


## 2.1.0.1 -[Himeko] - 2026-07-13（合并版，含 2.0.9.2 内容）

### Added
- **双语字幕**：支持主字幕和副字幕同时显示，字幕选择面板改为主/副双栏；只有一条字幕时保留旧版单列菜单。
- **副字幕样式设置**：副字幕可独立调整字号、全屏字号、字重、描边和背景不透明度，并支持调整主副字幕间距。
- **播放器进度预览增强**：桌面端进度条新增悬停预览和反馈，移动端拖动预览体验同步优化。
- **界面 UI 优化**：弹出菜单、弹窗、图片网格、下载页等界面样式刷新，符合 MD3E 设计规范，提升视觉一致性和交互体验。
- **下载页继续播放与多选导出**：已缓存视频支持从下载页快速继续播放上次播放的视频，也支持导出选中的下载条目。（#151）
- **过滤系统增强**：动态页面新增 UP 主本人评论和置顶评论的豁免，同时重构屏蔽优先级，提升黑名单和商单屏蔽的优先级，减少误屏蔽。
- **SponsorBlock**：新增“快进到片段中间时跳过”设置，手动拖动进度进入片段时也能自动跳过。该功能默认关闭，可到设置中开启。（#179）
- **直播间 DLNA 投屏**：直播页新增 DLNA 投屏入口，并优先使用 HLS 播放源提升兼容性。
- 视频播放器顶部新增电池充电状态显示，并可随系统充电状态变化更新。
- 播放设置新增“手动切集后显示播放控件”选项，手动切换上一集、下一集或分集列表后可保留控制栏。（#188）
- 搜索支持 b23.tv 短链，输入短链可直接跳转对应视频。
- （社区改动）新增第三方网页登录；点赞、投币在 Cookie-only 情况下增加 fallback。
- （上游改动）动态支持表态和话题折叠展示，评论区支持投票卡片。
- （社区改动）新增当前页面刷新设置，并扩大 UP 主信息区域点击范围。
- （上游改动）专栏和图文选择支持跨行选择。（#2437）
- （上游改动）直播间会记住上次选择的流、格式、码率和地址。

### Changed
- AI 接口地址按用户填写的版本路径使用，不再自动拼接 `/v1`；请求失败时会显示实际请求 URL，并写入错误日志。
- 应用内小窗不再显示字幕，避免双语字幕挤占小窗画面；系统 PiP 保持原行为。
- 全屏字幕默认字号调整为 110%，副字幕默认字号更适合双语显示。
- 评论和请求中的风控通过提示改为非阻塞提示，减少操作打断。
- 下载缓存初始化方式调整，提升与原版共存时的兼容性。（#150）
- 弹出菜单、弹窗、图片网格、下载页等界面样式刷新，选中状态颜色与系统主题更一致。
- （上游改动）字幕导出支持 JSON、WEBVTT、SRT 格式，文件名会带上 UP 主信息，保存格式选择更直接。
- （上游改动）视频简介面板、展开动画和手势交互优化，标题、UP 主信息和标签区域操作更顺畅。
- （上游改动）视频页头部、热搜头部、动态详情页桌面布局和多处列表网格排版优化。
- （上游改动）动态 UP 列表、动态详情刷新控制器、嵌套滚动和进度条相关逻辑优化。
- （上游改动）直播封面显示、Opus 内容、表情 HTML 解析、点赞按钮和投票卡片样式优化。
- （上游改动）搜索页、直播间、动态发布页面和直播竖屏识别等细节优化。
- （上游改动）默认 Android 硬解码设置更新，桌面端按需设置亮度。
- （上游改动）图标资源和多处 UI 资源优化，减少图片资源使用。（#2426）
- （上游改动）升级 Flutter 到 3.44.6，并更新多项依赖。

### Fixed
- 修复切换分 P、换视频或播放本地缓存时副字幕轨道残留，导致字幕选择互相干扰的问题。
- 修复 AI 流式响应异常时可能只显示空回复、不提示失败原因的问题。
- 修复升级后默认视频编解码偏好可能被覆盖的问题。（#2444）
- 修复小窗和主播放器状态不同步、旧视频页面 owner 释放异常、关闭后媒体会话残留等问题。
- 修复返回上一视频时共享播放器被暂停的问题。
- 修复视频画质重载判断使用请求画质导致重复或错误重载的问题。（#167）
- 修复竖屏锁定后仍可能自动旋转的问题。（#156）
- 修复富文本输入和输入法远端值同步异常的问题。（#158）
- 修复下载集合使用自定义标题时识别异常的问题。（#161）
- （上游改动）修复 RichTextField 桌面端文本替换和删除相关问题。
- （上游改动）修复视频结尾附近点击播放按钮不能按“重新播放”处理的问题。
- （上游改动）修复三连被中断后仍继续执行的问题。
- （上游改动）回退 WebView UA 相关改动。
- （上游改动）精简 Linux x64 构建依赖，改善构建流程。（#2441）


## 2.0.9.2 -[Himeko] - 2026-07-11（预发布，未正式发布）

### Added
- **播放器进度预览增强**：桌面端进度条新增悬停预览和反馈，移动端拖动预览体验同步优化。
- **界面 UI 优化**：弹出菜单、弹窗、图片网格、下载页等界面样式刷新，符合 MD3E 设计规范，提升视觉一致性和交互体验。
- **下载页继续播放与多选导出**：已缓存视频支持从下载页快速继续播放上次播放的视频，也支持导出选中的下载条目。（#151）
- **过滤系统增强**：动态页面新增UP主本人评论和置顶评论的豁免同时重构屏蔽优先级，提升黑名单和商单屏蔽的优先级，减少误屏蔽。
- **SponsorBlock**：新增“快进到片段中间时跳过”设置，手动拖动进度进入片段时也能自动跳过。该功能默认关闭，可到设置中开启。（#179）
- **直播间 DLNA 投屏**：直播页新增 DLNA 投屏入口，并优先使用 HLS 播放源提升兼容性。
- 视频播放器顶部新增电池充电状态显示，并可随系统充电状态变化更新。
- 播放设置新增“手动切集后显示播放控件”选项，手动切换上一集、下一集或分集列表后可保留控制栏。（#188）
- 搜索支持 b23.tv 短链，输入短链可直接跳转对应视频。
- （社区改动）新增第三方网页登录；点赞、投币在 Cookie-only 情况下增加 fallback。
- （上游改动）动态支持表态和话题折叠展示，评论区支持投票卡片。
- （社区改动）新增当前页面刷新设置，并扩大 UP 主信息区域点击范围。
- （上游改动）专栏和图文选择支持跨行选择。（#2437）
- （上游改动）直播间会记住上次选择的流、格式、码率和地址。

### Changed
- 评论和请求中的风控通过提示改为非阻塞提示，减少操作打断。
- 下载缓存初始化方式调整，提升与原版共存时的兼容性。（#150）
- （上游改动）视频页头部、热搜头部、动态详情页桌面布局和多处列表网格排版优化。
- （上游改动）动态 UP 列表、动态详情刷新控制器、嵌套滚动和进度条相关逻辑优化。
- （上游改动）直播封面显示、Opus 内容、表情 HTML 解析、点赞按钮和投票卡片样式优化。
- （上游改动）默认 Android 硬解码设置更新，桌面端按需设置亮度。
- （上游改动）图标资源和多处 UI 资源优化，减少图片资源使用。（#2426）
- （上游改动）升级 Flutter 到 3.44.5，并更新多项依赖。

### Fixed
- 修复小窗和主播放器状态不同步、旧视频页面 owner 释放异常、关闭后媒体会话残留等问题。
- 修复返回上一视频时共享播放器被暂停的问题。
- 修复视频画质重载判断使用请求画质导致重复或错误重载的问题。（#167）
- 修复竖屏锁定后仍可能自动旋转的问题。（#156）
- 修复富文本输入和输入法远端值同步异常的问题。（#158）
- 修复下载集合使用自定义标题时识别异常的问题。（#161）
- （上游改动）修复 RichTextField 桌面端文本替换和删除相关问题。
- （上游改动）修复视频结尾附近点击播放按钮不能按“重新播放”处理的问题。
- （上游改动）修复三连被中断后仍继续执行的问题。
- （上游改动）回退 WebView UA 相关改动。
- （上游改动）精简 Linux x64 构建依赖，改善构建流程。（#2441）


## 2.0.9.1 -[Mydeimos] - 2026-06-15

### Added
- **首页推荐流合并模式**：新增 App+Web 推荐流合并显示选项，可在设置中切换，重启后生效。
- （上游改动）直播间支持切换流/格式/码率/地址。
- （上游改动）新增自定义缓冲区大小设置。（社区贡献，#2370）
- （上游改动）新增自定义播放器音量和最大音量范围设置。（#2199，#2358）
- （上游改动）登录时新增 Cookie 有效性验证。
- （上游改动）极验全屏弹窗优化。（社区贡献，#2385）

### Changed
- **弹幕密度高能进度条改用高斯核算法**，优化稀疏弹幕下的曲线平滑度，提升数据缺失时的可用性。
- 直播弹幕输入框回车行为改为发送而非换行。
- 选择推荐模式对话框添加重启生效提示。
- （上游改动）优化视频和直播页 UI，改善弹幕发送和播放器焦点逻辑。
- （上游改动）音频缓冲配置优化。
- （上游改动）富文本输入框更新，图标优化。
- （上游改动）登出和主页逻辑优化。
- （上游改动）依赖升级（含 Flutter 3.44.2）。

### Fixed
- 修复切换分P、合集视频时误用旧播放进度的问题。
- 修复缓存视频在通知栏无法切换上下集的问题。
- 修复换源期间自动心跳污染新视频进度的问题。
- 修复小窗（PiP）模式下通知栏控制失效、上下集按钮消失的问题。
- 修复小窗恢复后分段进度条、高能进度条和 SponsorBlock 失效的问题。
- 修复从列表点击小窗正在播放的视频时后台继续播放的问题。
- 修复关闭自动播放时从小窗恢复到视频页显示封面但声音在播放的问题。
- （上游改动）修复动态解析、视频进度、RichTextField 文本替换和选择等多个问题。（#2305，#2308，#2342，#2350，#2351，#2365，#2374，#2378，#2386）
- （上游改动）修复开发者构建问题。
- （社区贡献）修复字幕和视频截图相关问题。（#2364）
- （社区贡献）修复所有音乐成就相关问题。（#2363）

## 2.0.8.1 -[Mydeimos] - 2026-06-05（预发布，未正式发布）

### Added
- 下载页新增文件夹缓存删除选项，支持删除单个视频或整个合集的缓存文件，含智能确认对话框展示文件大小。
- （上游改动）画中画（PiP）新增快进/快退按钮，可通过 PiP 内控制按钮直接跳转。（#2251）
- （上游改动）浮动操作按钮（FAB）动画扩展至动态话题、关注、UP 主专栏/视频、评论等多个页面。（#2265）

### Changed
- **Android 原生代码重构**：JNI 层从 Kotlin 迁移到 Java + jnigen binding，引入 AndroidHelper/MediaHelper 架构。（社区贡献，#2244）
- 缓存管理器重构，优化图片缓存和下载缓存的依赖管理。（社区贡献，#2266）
- 日志系统重构，简化日志处理和存储逻辑。（社区贡献，#2216）
- 改用静态弹出菜单定位，避免布局异常导致的定位问题。
- （上游改动）画中画功能整体重构，优化 PiP 操作逻辑和生命周期管理。
- （上游改动）Android 系统栏处理从自定义 MethodChannel 方案改为 Flutter 补丁方案，减少原生代码维护负担。
- （上游改动）发布页面 UI 和逻辑优化。
- （上游改动）视频底栏弹窗优化，改善 FractionallySizedBox 和页面工具逻辑。
- （上游改动）聊天消息展示优化。（#2292）
- （上游改动）图片网格组件优化。
- （上游改动）依赖升级。
- （社区贡献）Windows 平台 Win32 API 优化。（#2246）
- （社区贡献）账号切换描述文案优化。（#2280）
- （社区贡献）Java 层代码优化，移除 volatile 等不必要修饰。（#2255）

### Fixed
- 修正缓存视频导出目录结构，保留 c_{cid} 层级与官方一致。（#132）
- （上游改动）修复协议跳转相关问题。（#2233）
- （上游改动）修复主控制器相关问题。（#2226）
- （上游改动）修复 Opus 专栏解析和投票模型问题。
- （上游改动）修复投币页面相关问题。（#2295）
- （上游改动）修复开发者构建问题。
- （社区贡献）修复 Hive 缓存文件残留问题。（#2276）

## 2.0.7.4 -[Hyacinthia] - 2026-05-26

### Added
- 分段进度条开关状态持久化，跟随临时播放器设置保存。（#123）
- 图片长按/右键菜单添加「复制图片」功能。
- AI 对话新增无字幕柔性降级策略：无字幕时禁用模板分析按钮并 toast 引导，注入警告占位提示，System Prompt 新增无字幕兜底规则。
- 下载页支持导出离线缓存视频到公共 Download 目录，支持单个导出和批量多选，带字节级进度追踪，智能差异检测跳过未变更文件。（仅 Android）
- 系统媒体控制（通知栏/锁屏）动态显示上一集/下一集按钮，根据当前是否为多P/合集/播放列表自动调整布局。
- 动态详情页获取全文后回调更新列表数据，临时解决动态显示"undefined"的问题。（#117）
- 支持自动侧边栏切换，支持配置宽度阈值。（#124）

### Changed
- 弹幕合并性能优化：IPC 序列化改用 Protobuf 二进制格式、按模式分区活跃聚类减少搜索空间、O(1) 精确匹配查找大幅减少循环次数。
- （上游改动）播放器手势和亮度/音量调节优化。（#2134）
- （上游改动）投币功能重构优化，抽象 triple_mixin 复用逻辑。
- （上游改动）播放器新增自定义倾斜角度阈值设置。（#2140）
- （上游改动）发布动态/评论/弹幕增加发布节流防抖。（#2152）
- （上游改动）LayoutBuilder 从本地 patch 迁移为 Flutter 补丁方案。
- （上游改动）UP 主空间头部信息优化，页面切换过渡动画优化。
- （上游改动）升级 Flutter SDK 至 3.44.0，多项依赖升级。

### Fixed
- 修复全屏切换画质相关问题：返回视频页后全屏加载错误视频（didPopNext 未重注册回调）、切换画质时跳过正在请求中的视频防止加载上一个视频。
- 修复全屏切换时系统栏不隐藏，以及 resume 时系统栏错误显示而非隐藏的问题。
- 撤回上游自定义 MethodChannel 临时方案，改用 Flutter issue 中建议的官方 workaround。
- 修复动态列表 API 返回"undefined"文本时触发全文请求，修复首行换行动态显示异常，移除上游重复的 linkFolded 检测逻辑。
- （上游改动）修复 Opus 专栏 nullType 处理异常。（#2148）
- （上游改动）修复直播间自定义表情消息类型未处理。（#2196）
- （上游改动）修复收藏夹收藏/新建文件夹 toast 提示。
- （上游改动）修复投币页面相关问题。（#2192）
- （上游改动）修复播放器 setEnabledSystemUIMode 相关问题。
- （上游改动）修复 LayoutBuilder 补丁相关问题。（#2171）
- （上游改动）推荐流优化。（#2208）
- （上游改动）修复 #2209。
- 适配上游依赖更新的 breaking changes。

## 2.0.7.3 -[Helektra] - 2026-05-16

### Added
- **收藏夹/分P/合集支持随机播放**：播放列表新增三态切换（顺序/倒序/随机），收藏夹随机模式通过随机挑页 + Fisher-Yates 洗牌实现，分P/合集直接本地洗牌，随机模式下播完不循环。（#114）
- AI 设置页模板自动同步内置模板内容变更（同名模板 prompt 不同则更新），新增「恢复默认」按钮一键重置为内置模板。
- （社区贡献）动态支持投票 URI 跳转。（#2105）

### Changed
- AI 对话系统架构重构：引入通用问答/视频分析双模式，用动态系统提示词替代单一 Prompt；视频字幕以静态 system message 注入顶部触发 prefix caching；状态跃迁时截断旧对话历史，UI 插入分割线视觉隔离；字幕过长阈值从 10 万字调整为 2 万字。
- AI 对话输入框替换为自定义 RichTextField，与直播间弹幕输入框行为一致，改善手机端输入体验。
- （上游改动）播放器手势识别器改进，水平滑动灵敏度优化，移除图片动画检查。
- （上游改动）文字选择补丁改进。（#2106）
- （上游改动）图像动画补丁添加。（#2107）

### Fixed
- 修复 AI 对话多个问题：手机端软键盘换行误触发弹幕输入框、时间戳正则匹配错误、输入焦点管理不佳等，整体交互体验大幅改善。
- 修复画中画（PiP）多个问题：预测性返回手势下 PopScope 注册到错误 route 导致小窗不触发、dispose 时未兜底检查重试状态导致后台播放、视频上下文 key 替代实例比较修复生命周期判断、SponsorBlock 监听器未同步清除等。
- 修复随机模式下插入位置越界崩溃。
- 修复跨视频/分P切换时画质缓存未重置，导致半屏清晰度不跟随设置的问题。
- 修复下载页 HttpError 组件 isSliver 属性错误。
- （上游改动）修复资源路径相关问题。（#2112）
- （社区贡献）PGC 剧集标题、ColorScheme、mpv API 版本、日志处理、下载等多项细节优化。（#2100）

## 2.0.7.2 -[Helektra] - 2026-05-14

### Added
- **全新 AI 字幕分析功能**：视频详情页可对当前视频字幕发起 AI 多轮对话分析，支持自定义 OpenAI 兼容 API 地址和模型，含时间戳跳转、模板预设、对话持久化等。AI 设置页新增总开关，可控制视频详情页 AI 按钮是否显示，默认关。
- 尝试支持了直播心跳功能，支持粉丝团亲密度积累。
- 搜索结果新增客户端本地关键词过滤，支持对搜索结果按关键词包含和排除的选择
- 搜索目前也支持应用推荐过滤器（只过滤标题和用户），彻底拜托你屏蔽的内容。
- 新增半屏默认画质设置，支持半屏和全屏各自独立选择画质。
- 新增"显示视频推荐理由"设置项，默认开启，关闭后可以关闭首页视频卡片的“已关注”显示。
- 新增投币页面显示当天已获取的经验数与上限。（#103）

### Changed
- （上游改动）播放器手势处理优化：移除主页长按阈值限制（#2075），改进鼠标交互和手势识别逻辑，直播间的双击/缩放等手势行为调整。
- （上游改动）桌面端 UI 缩放适配修正，视频/直播页窗口模式判断逻辑优化。（#2002）
- （上游改动）直播房间进出时播放器状态刷新逻辑优化。
- （上游改动）视频尺寸判断为竖屏时触发动画过渡。
- （上游改动）多项细节优化，涉及收藏搜索、进度条、骨架屏、下载页等。（#2032）
- （上游改动）依赖升级。

### Fixed
- 修复画中画（PiP）相关多个问题：跨视频竞态导致小窗异常、部分场景视频页返回时小窗无法启动、关闭小窗后残留等。
- 修复全屏切换画质崩溃及画质匹配逻辑，修复全屏切画质跳到旧视频、半屏 fallback 时 UI 显示不一致的问题，全屏画质切换回调跳过直播场景。
- 修复搜索页"继续加载"按钮卡死、下滑加载过快、过滤结果为空时无法继续加载的问题，增加请求完成后冷却防抖。
- 修复 AI 对话的多个问题：对话持久化失效、时间戳范围跳转、软键盘换行误发送、模板迁移、输入框体验等，并用自定义 InlineSyntax 重构时间戳解析以支持全格式。
- 修复直播心跳 30 秒间隔问题，改用正确的 appKey；改用平板端 UA 对齐全局。
- 修复屏蔽/白名单列表在 allowEdit: false 时无法删除项及手动输入添加失效的问题。
- 修复应用内小窗返回视频/直播页时未关闭不匹配小窗的问题。
- AI 视频分析功能默认值改为关闭，避免对无需求的用户造成干扰。
- （上游改动）修复播放器手势识别器在被竞技场拒绝时未正确取消的问题。（#2087）
- （上游改动）修复桌面端自定义 UI 缩放下 SafeArea 和窗口模式判断异常。（#2002）
- （上游改动）依赖升级。
- （社区贡献）多项细节优化，涉及 1080p 画质、导入导出、下载页、骨架屏、SponsorBlock seek 等。（#2032）

## 2.0.7.1 -[March7th] - 2026-05-07

### Added
- 弹幕屏蔽列表支持导入/导出，方便使用AI进行编辑和跨设备迁移或备份。（#100）
- 「我的」页卡片板块新增编辑功能，可自定义显示/隐藏各板块，并新增「稍后再看」卡片板块支持。
- 评论过滤新增"保留 UP 主觉得很赞的评论"和"保留 UP 主参与回复的评论"两项豁免选项，豁免优先级仅次于白名单；同步调整过滤执行顺序（等级→屏蔽用户→关键词→带货），并修正等级屏蔽的文案说明。
- UP 主备注现在支持显示在动态页和视频详情页的作者名称后。
- （上游改动）桌面端音频播放页支持调节音量。（#1950）

### Changed
- （上游改动）优化 Android 倾斜设备角度触发横竖屏切换的逻辑。（#1953）
- （上游改动）评论区转发到动态的文字按钮改为图标按钮。（#1937）
- （上游改动）直播间发送弹幕面板的半透明背景改为透明。（#1944）
- （上游改动）Opus 专栏图片支持点击查看大图。
- （上游改动）自定义图标更新，多处图标样式优化。

### Fixed
- 修复直播间小窗（悬浮窗）未受应用内画中画开关控制的问题。（#98）
- （上游改动）修复评论区布局问题。（#1925）
- （上游改动）修复 iOS 侧滑手势与底部弹出冲突的问题。（#1929）
- （上游改动）修复部分 Android 设备无法降低系统亮度的问题。
- （上游改动）修复关闭二级页面时其余手势被意外取消的问题。（#1947）
- （上游改动）升级 Flutter SDK 至 3.41.9。
- （社区贡献）修复视频横竖屏方向切换相关问题。（#1926）
- （社区贡献）修复搜索结果标题中 HTML 符号字符显示异常的问题。（#1956）

## 2.0.6.1-[Cyrene] - 2026-05-02

### Added
- UP 主空间页和关注列表新增自定义备注功能，支持在空间页三点菜单或备注区点击编辑，数据持久化本地存储，清空保存则删除备注。
- 过滤列表编辑体验增强：关键词列表支持就地点击编辑（失焦或回车保存），用户屏蔽列表改为可长按复制的可选文本，操作更直观。
- （上游改动）直播全屏模式下的 SuperChat 展示宽度支持自定义调节。（#1910）

### Changed
- （上游改动）SuperChat 结束时间计算逻辑优化，显示更准确。
- （上游改动）浮动列表头部（SliverFloatingHeader）行为修复与优化。（#1917）

### Fixed
- 修复 iOS 从小窗（PiP）返回全屏后播放器意外暂停的问题（surface 脱离为异步操作，将状态恢复延迟至下一帧执行，并正确保留小窗期间的播放意图）。
- 修复 Android 重启应用后应用内音量未恢复至上次设置值的问题。
- （上游改动）修复 Android 端手动调低亮度后亮度被异常重置的问题。
- （上游改动）更新 iOS BottomSheet 补丁，修复相关崩溃。（#1929）
- （社区贡献）修复播放器横竖屏方向切换相关问题。（#1935）

## 2.0.5.2-[Cifera] - 2026-04-30

### Changed
- （上游改动）**重新启用**图片预览时自动隐藏系统状态栏与导航栏（上个版本因稳定性回退，此次修复后重新上线）。
- （上游改动）收藏夹排序、关注分组排序、底栏按钮排序的拖拽交互逻辑统一优化，体验更流畅。
- （上游改动）直播间消息列表在需要时自动刷新，减少后台切回后弹幕断流的情况。
- （上游改动）折叠屏尺寸处理优化，展开/折叠状态下的界面适配更准确。
- （上游改动）直播 SuperChat 卡片、动态、收藏夹等多处 UI 细节微调。
- （上游改动）iOS 平台 BottomSheet 弹出行为修复。（#1906）

### Fixed
- 修复直播间弹幕列表自动滚动异常（滚动位置跳动），以及从后台切回后弹幕停止更新的问题。
- 修复多账号场景下跨视频跳转时错误恢复至上一条视频旧进度的问题。
- （上游改动）改善 Android 小窗与分屏模式下的窗口处理逻辑。（#1908）

## 2.0.5.1-[Castorice] - 2026-04-29

### Added
- 离线缓存视频新增 CC 字幕下载与离线播放支持，下载时自动抓取字幕文件，播放本地缓存时可正常显示字幕。（#84）
- 播放器新增应用内音量控制功能，支持在不调整系统音量的前提下独立控制应用音量。（#85）
- 评论区过滤功能增强：新增按用户 ID 屏蔽和按账号等级过滤，帮助更精准地屏蔽低质内容。（#82）
- （上游改动）关注分组新增自定义排序支持，可手动调整分组顺序。
- （上游改动）创建收藏夹或关注分组后自动将当前视频加入，减少重复操作。
- （上游改动）动态投票卡片支持查看投票配图。
- （上游改动）用户空间搜索切换为 gRPC 接口，数据更完整，支持更多视频信息展示。
- （社区贡献）评论列表新增"添加到关键词过滤"快捷入口，可直接从评论操作菜单将内容加入过滤列表。（#1903）

### Changed
- （上游改动）视频卡片新增视频尺寸预检，可提前识别竖版/横版视频并优化卡片布局，适用于历史、收藏、搜索等多处列表。
- （上游改动）动态/话题页的可拖动底部面板重构优化，拆分为独立组件，交互更流畅。
- （上游改动）文本选择交互优化，移除冗余的自定义 Flutter 实现，改用 SDK 原生支持，减少维护成本。
- （上游改动）音频响度归一化处理逻辑优化，提升不同视频间的音量一致性体验。
- （上游改动）横向视频卡片数据模型统一，减少冗余定义，提升一致性。
- （上游改动）图片浏览手势交互优化。
- （上游改动）视频页退出/返回处理逻辑优化。
- （上游改动）投稿面板改为实时获取视频时长，显示更准确。
- （上游改动）**撤回**上个版本"图片预览时自动隐藏系统栏"功能（该功能存在稳定性问题）。
- （社区贡献）定时关闭功能在退出前自动同步当前视频播放进度，避免关播记录丢失。（#1896）

### Fixed
- 修复应用内小窗（PiP）返回主界面时视频自动暂停的问题。
- 修复小窗模式返回后无法切换"仅音频"模式的问题。（#83）
- 修复离线缓存视频在开启弹幕合并时弹幕不显示的问题。（#91）
- 修复音量增强功能二次确认手势判断不准确的问题。
- 修复评论区关键词过滤在上游存储格式变更后失效的问题（新旧格式兼容）。
- 修复 Opus 专栏正文字体过小的问题（新格式用 font_level 字符串替代了数字 font_size，导致回退到默认字号）。（#1897）
- 修复使用 AAudio 输出时系统压低音量（如来电通知）触发应用内音量指示器误弹的问题。（#1899）
- （上游改动）修复收藏夹排序操作不生效的问题。
- （上游改动）修复图片手势识别异常的问题。
- （上游改动）修复播放器控制器相关问题。（#1904）
- （上游改动）修复 SVG 图片加载失败时错误展示逻辑不正确的问题。
- （上游改动）iOS 上禁用屏幕亮度自动重置行为，避免播放后亮度异常。

## 2.0.4.1-[SliverWolf] - 2026-04-20

### Added
- 直播超级聊天（SC）卡片新增发送时间显示，可以在播放器设置中设置（#81）
- 新增评论区点赞/点踩按钮位置交换选项，现在可在设置中调整布局顺序。（#79）
- （上游改动）评论区新增翻译按钮，当服务端返回 showTranslate 时显示，支持在线翻译评论内容。
- （上游改动）Linux 平台新增 Geetest 极验登录支持，通过 linux_webview_window 实现验证码界面。（#1889）

### Changed
- 点击底栏首页或动态 Tab 触发刷新时，新增固定位置的刷新指示器，不再随列表滚动位置变化而跳动。（#80）
- （上游改动）图片查看器全屏预览时自动隐藏系统状态栏与导航栏，提升沉浸感。
- （上游改动）播放器新增"移除安全边距"选项，允许视频画面延伸至系统栏区域。
- （上游改动）Android 横竖屏切换逻辑进一步优化，提升稳定性。
- （上游改动）滚动视图交互行为优化与修正。
- （上游改动）头像悬挂组件（pendant avatar）点击区域与渲染逻辑优化。
- （上游改动）设置页数据模型拆分重构（extra_settings / style_settings / model），SwitchItem 组件同步调整，便于后续维护扩展。
- （上游改动）直播间页面结构调整，将部分控制逻辑从 Controller 移入 View 层。

### Fixed
- （上游改动）修复 iOS 切换网络时 Dio 适配器未重置导致请求失败的问题。（#1885）
- （上游改动）修复桌面端 RichTextField 文本光标 affinity 判断错误的问题。
- （上游改动）修复弹幕 proto 字段编号不足导致扩展字段解析失败的问题。
- （上游改动）修复请求重试时账号管理器判断逻辑错误。
- （上游改动）修复竖向拖动手势识别器 isDyAllowed 初始值错误的问题。
- （上游改动）修复 iOS 构建问题。

## 2.0.3.1-[Nicole] - 2026-04-13

### Added
- 离线缓存播放新增元数据持久化，播放本地缓存时可完整恢复章节进度条与 SponsorBlock
- 弹幕合并设置新增"代表性时间点"百分位配置（默认20%），合并后弹幕时间戳的决定将基于更具代表性的时刻，而不再固定取最早一条，对话场景下效果更自然，不会出现提前出现的情况。
- 首页 App 端推荐视频卡片新增充电专属角标，方便快速识别充电视频。（#68）
- 倍速纳入单独视频设置，切换视频或复用播放器时自动重置为默认倍速，避免上一条视频的临时倍速影响下一条。
- 动态页关键词屏蔽新增快捷添加入口，可直接从视频菜单将相关词加入屏蔽列表。
- 检查更新新增"检测预发布版本更新"选项（默认关闭），开启后自动检查时将检测 pre-release 版本更新；"不再提醒"改为按版本号跳过，不再全局关闭自动检查，下个版本发布后仍会正常提示。
- （上游改动）新增 Bubble 页（大会员泡泡页），支持展示泡泡动态、分类浏览及相关 URL Scheme 跳转，并在历史记录、个人页等多处补充入口。
- （上游改动）Android 新增桌面快捷方式，支持从桌面长按应用图标快速跳转到下载或搜索。

### Changed
- 章节分割点在进度条上的视觉效果进一步优化，底部控制栏按钮顺序同步微调，视觉层次更清晰。
- （上游改动）进度条拖动交互行为优化。（#1887）
- （上游改动）视频页状态栏显示逻辑优化。
- （上游改动）重构 Android 屏幕方向处理逻辑，横竖屏切换更稳定，这个有反馈说效果不好，更新后麻烦多试几次看看还有没有问题，有问题我之前有写一套基于原本2.0.2版本基础优化的方案可以回退。

### Fixed
- 修复 PopupMenuButton 在预测性返回手势激活期间偶发崩溃的问题。
- 修复多账号配置下番剧缓存误报"需要大会员"的问题。
- 修复多账号配置下"回到上次观看位置"在番剧上失效的问题。（关闭 #66）
- 修复跨视频复用播放器时未重置临时播放器设置（倍速、画面比例等）的问题，避免上一条视频的临时设置意外延续到下一条。
- 调整缓存详情界面画质标注文本为（"目标画质"）。
- （上游改动）修复部分场景下返回按钮失效的问题。（#1883）

## 2.0.2.2-Linnea - 2026-04-08

### Added
- 离线缓存新增“全部视频 / 文件夹”双视图，支持本地文件夹管理、多对多归类、批量添加到文件夹，以及按当前文件夹顺序播放与连播，解决缓存内容越来越多后难以整理和查找的问题。
- 离线缓存支持手动排序，并补齐文件夹排序能力，让用户可以按照自己的观看习惯组织缓存内容，而不再只能依赖默认顺序。
- 下载合集内容时会自动创建并复用对应文件夹，避免同一合集的缓存视频散落在总列表里，降低后续整理成本。
- 动态流与推荐流新增共享白名单，并支持在视频菜单和作者面板中一键加白，减少用户反复屏蔽或放行同一位 UP 主的操作成本。
- Android 新增预测性返回支持（须设置过渡动画为Native），并提供开关项，让系统返回预览动画与应用页面切换更加一致。
- “我的”页面新增类似收藏区的历史记录卡片预览，方便用户快速继续最近看过的内容。
- 搜索结果列表新增“已点击视频标题变灰”效果，帮助用户快速区分已看与未看的搜索结果。
- Android 更新体验优化，支持自动识别设备架构并匹配更合适的 APK 下载入口，更新不再需要手动选择下载。
- （上游改动）用户主页新增更多空间页能力，包括预约按钮、舰长信息展示、舰长榜入口，以及 Android 用户快捷方式支持，方便高频访问常看的 UP 主。

### Changed
- 离线缓存卡片的删除、更新弹幕、添加到文件夹等操作统一移入右下角菜单，让长按专门用于进入多选，交互方式与收藏、稍后再看更一致。
- 快速收藏相关提示文案进行了调整，更加直观。
- 视频菜单、动态作者面板以及“允许与其他应用同时播放”等部分文案与操作顺序进行了微调，减少误解并提升可发现性。
- 章节进度条显示方式进一步优化，支持更直观地展示当前章节名称与章节分割点，降低用户在长视频中定位章节的成本。
- 升级了 GetX 相关实现，替换为自己的Fork版本，为预测性返回、提供底层支持。

### Fixed
- 修复离线缓存播放从小窗展开时出现灰屏、无响应，提升 PiP 与缓存播放之间的切换稳定性。
- 修复“从小窗展开后进入听视频再返回”时播放器消失的问题，避免播放器状态恢复不完整导致页面空白。
- 修复多账号配置下无法正确恢复上次观看进度的问题，避免用户被错误定位到开头或无法继续上次播放位置。
- 修复 API 签名中空格编码不一致导致的搜索 `API key error`，提高搜索请求的兼容性与稳定性。
- 修复预测性返回相关的界面闪烁与视频页顶部白线问题，让返回动画与页面渲染更加平滑。
