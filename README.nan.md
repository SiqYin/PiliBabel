> **聲明**：未經允許分發 PiliBabel 安裝包是侵權行為。請干焦對官方 [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases) 下載。完整聲明看 [STATEMENT.md](STATEMENT.md)。

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <p><sub><i>標誌寓意：用抽象前衛 ê 銳鋒刃尖起五層螺旋起去 ê 巴別塔，象徵多元語言做伙匯聚、拍破隔膜。</i></sub></p>
    <h1>PiliBabel</h1>
    <p><b>有 AI 翻譯功能的第三方嗶哩嗶哩（Bilibili）客戶端。</b></p>
    <p>巴別塔 —— 拍破言語的高牆，予逐家用家己的言語享受 bilibili。</p>
    <p>有 151 種 bilibili 官方支援的言語，閣加 7 種官方無的：傳統華語、簡體佮傳統吳語、台灣的閩南語，閣有壯語佮 Tâi-gí。</p>
    <p>內建 B 站官方的免費翻譯模型，裝好就用，免 API Key。</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <b>台語</b> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_zh_home.jpg" width="32%" alt="首頁" />
    <img src="assets/screenshots/readme_zh_dynamics.jpg" width="32%" alt="動態" />
    <img src="assets/screenshots/readme_zh_mine.jpg" width="32%" alt="我的" />
</div>

<br/>

> **免責聲明。** PiliBabel 是**非官方的開源第三方**客戶端，**佮 bilibili / bilibili Inc. 無關係，嘛無受著認可抑是贊助**。所有的 API 攏是對官方公開的入口仔提著的；**付費內容無破解、嘛無解鎖**。請詳細看後壁的[免責聲明](#免責聲明)佮[開源協議](#開源協議)兩節。

## PiliBabel 是啥物？

PiliBabel 是一个**獨立、綴佇 [PiliNara](https://github.com/Starfallan/PiliNara) 頂懸的第三方分支**，伊繼承 PiliNara 所繼承的全部：

```
bilibili (官方公開 API)
        ▲
   PiliPala / PiliPalaX        — 上早的專案
        ▲
   PiliPlus                    — 猶閣咧維護的分支
        ▲
   PiliNara                    — PiliPlus 的分支（個人加的功能）
        ▲
   PiliBabel  ← 你佇遮          — PiliNara 的分支
```

PiliBabel 保留 PiliNara / PiliPlus **所有的功能**（請看後壁的[繼承功能清單](#繼承功能清單來自-pilinara--piliplus)），閣加怹無的**兩項關鍵功能**：

> **用 AI 翻譯介面佮內容** —— 規个應用程式（介面字、影片標題、UP 主名、評論、動態、搜揣，連咧走的彈幕）攏會用**你家己揀的言語**顯示出來。

而且對 1.0 版開始，**裝好就用**：翻譯模型是**內建**的。bilibili 共怹家己的翻譯模型 [Index-Translate](https://github.com/bilibili/Index-Translate) 開源，閣提供免費的公開入口仔。PiliBabel 預設就按呢設定好矣，所以裝好就會使翻譯 —— 免註冊、免 Key、免開錢。若你想欲用家己的模型，「自訂 API」彼條路嘛是一揤就會使。

> **掛耳機仔嘛袂落後** —— 用藍牙抑是有線耳機的時，聲袂閣較慢影片一步。官方應用程式做會著；PiliNara 佮 PiliPlus 預設做袂著。PiliBabel 這馬先問 mpv 的 **AudioTrack** —— 伊佮官方客戶端仝款，是真正**量**出來的音訊延遲 —— 毋是用干焦**臆**的 **OpenSL ES**。

## 主要功能

- **耳機的聲有對同。** 播放器這馬預設用 mpv 的 **AudioTrack** 後端（順序 `audiotrack,aaudio,opensles`），毋是用 **OpenSL ES**。AudioTrack 會報**量過的**輸出延遲 —— 伊讀真正播出去的影格數佮裝置的顯示時間戳 —— 官方 bilibili 應用程式佮 Android 家己的 `MediaSync` 就是按呢予聲佮影對同。OpenSL ES 干焦是**臆**的，所以藍牙耳機的聲的時鐘會走去，影就走到頭前。實測起來，落後的狀況差不多無去矣。順序若想欲換，隨時會使：設定 → 影片 → 音訊輸出裝置。

- **AI 翻譯，逐位攏有。** 導覽列、影片卡、詳細頁、評論、動態，閣有「我的」/「收藏」/「歷史」/「訊息」/「搜尋」攏有；全域處理蓋著**超過 ~1650 條介面字**，加減動態內容（標題、UP 主名、互動數字）。

- **兩種引擎，一個開關。** *內建*（預設）走 B 站官方 **Index-Translate** 免費介面（支援 `自動 / 2B / 9B / 35B` 檔位，`自動` 預設直連緊速 `Index-Translate-2B`，有熔斷佮即時 `2B` 救援），無免設定；*家己 API* 保留原本行為，會使接任何 OpenAI 相容 `/chat/completions`。AI 影片總結佮 AI 翻譯**各自獨立**設定。

- **兩種引擎，仝一份言語清單。** 目標言語的清單無分引擎 —— 揀佗一个引擎，看的是仝一份清單。伊共 bilibili 官方模型**支援的 151 種言語**佮**官方無的 7 種**（傳統華語、簡體佮傳統吳語、台灣的閩南語、壯語、Tâi-gí）囥做伙。地區佮文字版本是**分開的項目**，無合做一个：摩洛哥 / 埃及 / 納吉德 / 黎凡特阿拉伯語逐个算一个，塞爾維亞語、烏茲別克語、烏爾都語的斯拉夫／拉丁、西里爾／拉丁嘛是按呢。
- **蓋的範圍講清楚。** 官方清單內面的言語，模型攏蓋會著。官方無的彼幾種 —— 傳統華語、簡體佮傳統吳語、台灣的閩南語、壯語佮 Tâi-gí —— 嘛囥佇清單內面閣加註記，予你隨知影：欲有較好的結果，可能著用家己的模型。

- **翻一遍就定去矣。** 每一條原文**干焦翻一遍**，結果囥佇本機，後擺開仝一个畫面**袂閣翻** —— 佮官方客戶端仝一个原則，予翻譯穩定、袂亂振動。

- **每一條評論攏有「原文 ⇄ 翻譯」開關**（是一个細細的圖示，毋是華語字）。`@標記 / [表情符號] / #主題# / 連結` 攏照原樣保留做完整的記號，**有連結的評論嘛會翻譯，而且連結猶原會使揤**。

- **彈幕翻譯** —— 佇播放器倒手爿的頂懸控制列有一个獨立開關，**預設是關的**，而且有一个確認視窗，彼个視窗的文字嘛會翻譯。開了後，佇播放位置的頭前會**一逝一逝**（逐逝約 15 秒）先翻譯，跳到中間嘛處理會著（毋是對頭開始），所以彈幕走出來的時，翻譯通常已經好矣。

- **思考模式開關**（`enable_thinking`），予你佇品質佮速度中間揀；設定頁閣有「**測試翻譯**」佮**清除快取**兩个掣。

- **換言語真緊**：分批請求 + 限制並行 + 永久快取；換言語的時，目前的畫面會強制重畫一遍，予你袂一直看著未翻譯的字。共 AI 翻譯關起來，規个介面就還原轉去原文，而且**完全袂發任何請求**。

- **頭一擺開起來有提示。** 頭一擺開應用程式的時，有一个英文視窗問你欲毋欲開翻譯。若應好，就會開翻譯、揀內建模型、開 AI 設定頁，隨問你欲佗一个言語 —— 按呢新用戶對裝好到有一个翻譯好的應用程式，兩揤爾爾。

- **全世界攏順的播放。** PiliBabel 揀 bilibili 的 `playurl` 照地理路線建議的海外節點（全球 **Akamai**、`mirror*ov`、`cn-hk-eq-bcache`），毋是硬縛佇中國大陸的節點（阿里雲／深圳）—— 所以中國大陸以外的用戶袂閣搪著「有聲無影」。CDN 嘛會使佇設定頁手動固定。

- **Material You 風的「主題佮色彩」頁。** 光／暗／綴系統用**三張會動的預覽卡**來揀 —— 逐張共真實介面的縮圖用彼个模式會用的色畫出來（「綴系統」彼張對角切開：光的疊佇暗的頂懸）。下跤閣有：**動態色彩**（佇支援的裝置提系統桌布的色彩）、**高對比的暗主題**（真正烏的背景，暗時較順目）、佮**播放器永遠暗色**。色彩的彼半爿保留 FlexScheme 全套 —— **19 種基本色**，閣有一个獨立的「**配色風格**」，決定基本色欲按怎生出所有的容器色，佮你揀佗一个基本色無關係。

- **LXGW WenKai 隨應用程式來。** 字體 **LXGW WenKai**（霞鶩文楷）是**內建而且預設**的 —— 一个燒烙、清清楚楚的華文字體，裝好就有，免去字體清單內面揣。伊會用在規个介面**佮**彈幕。你嘛會使換轉去系統字體、揀任何系統內底的字體，抑是家己匯入 `.ttf` / `.otf` / `.ttc`；進前明確揀過的字體，升級的時會保留。字重佮字大小照舊會使調。

## 離線音訊快取佮下載到本機（PiliBabel 獨有）

兩項 PiliNara / PiliPlus 無的功能 —— 兩項攏是欲予你真的共家己的媒體囥佇離線。

### 音訊快取（干焦快取音軌）

- **是音軌，毋是影片。** 「音訊快取」囥佇影片頁選單內面「影片快取」的下跤，聽影片頁的頂欄嘛有一个家己的音訊快取掣。
- **會使揀音質。** Hi-Res 無損、Dolby Atmos、192K、132K 抑是 64K —— 佮影片品質彼份清單仝款的選項。
- **照原本的容器，無轉檔。** 檔案照 CDN 送來的原樣寫落去：`m4a`、`mp3`、`flac`、`wav`、`aac` 抑是 `ogg`。
- **家己一个模組。** 快取頁分做「已快取影片」/「已快取音訊」，會記得你頂擺佇佗一个模組。
- 揤已快取音訊的項目，連鞭入去音訊播放器；會使一項一項刪，嘛會使幾項做一擺刪。

### 下載到本機資料夾

- **家己一个選單項。** 「下載到本機」佇影片頁選單內面是一个獨立的項，就佇「音訊快取」的下跤：應用程式內面的快取佮囥落本機資料夾是兩件無仝代誌。
- **下載影片抑是下載音訊。** 彼个項會先問你欲佗一个，才問品質（揀影片品質／音訊品質）。
- **你的資料夾，你作主。** 透過系統的檔案管理員揀任何資料夾（設定 → 「下載到本機資料夾」），隨時會使換抑是清掉。若猶未揀資料夾，檔案揀選器會隨開起來。
- **揣落來就會使播的檔案。** 影片是請求一个已經合起來的流（`fnval=1`），所以寫落去的是普通的 MP4，交予任何播放器攏會使 —— 免家己共兩條流接起來。
- **音訊保持原本的格式** —— 無轉檔，佮內部的快取完全仝款。
- 檔案用影片標題號名，袂共已經下載過的檔案蓋過去。

## 兩个翻譯引擎

| | 內建（預設） | 自訂 API |
|---|---|---|
| 模型 | B 站 **Index-Translate**（`自動 / 2B / 9B / 35B`） | 任何 OpenAI 相容模型 |
| 入口仔 | `index-translate.bilibili.com/v1` | 你的 base URL |
| API Key | **免** | 你的 |
| 開銷 | 免費 | 照你的供應商 |
| 請求方式 | 微批 JSON（看有 6／預熱 8）＋4 路單條回退 | 批次（每擺 ≤ 16 條） |
| 加言語 | — | 你的模型識的言語 |

**內建引擎 ê 微批 JSON 策略。** PiliBabel 佇內建引擎用細包 JSON 微批（看有 6 條／預熱 8 條／請求），減省約 6–8× 往返開銷。若是格式走精，干焦補翻壞去 ê 格仔抑是自動用 4 路併發退轉單條請求。

**對 0.3.x 升級。** 你自訂 API 的設定 —— base URL、Key、模型 —— **攏照你原本輸入的保留**。只是預設引擎是內建模型，所以升級了後頭一擺開起來會佇免費的 bilibili 模型頂懸；開 *設定 → AI → AI 功能 → 翻譯引擎*，換轉去 *自訂 API* 就會隨轉去進前的設定。

## AI 介面翻譯是按怎運作的（技術細節）

這个 repo **無 i18n / ARB 彼層** —— 介面字是拍死佇華語內面的。PiliBabel 無共逐个 widget 重寫，是佇頂懸加一層薄薄的翻譯層：

1. **全域的搜揣包裝。** `lib/services/ui_translate/` 提供一个上層函式 `uiTx(String src)`。本來是 `Text('中文')` 的文字，變成 `Text(uiTx('中文'))`。一个**程式碼改寫腳本**共伊套佇規个專案（`tool/ui_translate_*.py`）—— 差不多 **223 个檔案 / ~1650+ 條** —— 自動共會拍死 `const` 的所在提掉（包含 `const X<T>(...)` 這種泛型佮 `const Positioned.fill(...)` 這種有點的號名，`static const` 的串列佮對照表改成 `static final`）。

2. **`GetxService` 核心**（`ui_translate_service.dart`）：
   - 一个**原文 → 譯文**的永久快取（用 GetStorage），所以每一條干焦翻一遍，後擺一直用；
   - `tx()` 先讀 `RxInt revision`，才判斷：關起來 → 還原原文；目標是**簡體華語（`zh-CN`）** → 直接還原原文，無發 API（bilibili 的內容大部份本來就是簡體華語）。其他目標 —— 包含傳統華語、粵語、吳語佮閩南語 —— 攏照你設定的引擎走；屬華語家族無代表免翻譯。紲落去就是對快取抑是入**排隊**；
   - 排隊的字由一个**工人池**處理，**一段一段照順序套用**（逐段轉來的部份會共 `revision` 加一，所以文字是漸漸換過去），結果**寫落去保存**（有節流）。批的大小佮並行數照引擎：內建模型**一个請求一條**，自訂 API **一擺 ≤ 16 條、上濟 10 條咧飛**。

3. **引擎的選擇。** `TranslateProvider`（`builtin` / `custom`）決定傳輸用佗一个 URL、Key 佮模型；其他的部份，兩種引擎共用仝一份程式碼佮仝一份言語清單，所以換引擎是一个設定爾爾，袂變成無仝的功能。

4. **傳輸**用仝一條經過驗證的**串流**管線，佮 AI 影片摘要仝款 —— `AiChatService.streamChat` → `{base}/chat/completions`，`stream: true`（相容干焦支援串流的閘道）—— 閣擴充予翻譯用**家己的** `apiUrl` / `apiKey` / `model` 佮 `enable_thinking` 開關。這个改變**向後相容**，所以影片摘要免改照舊會走。

   - 排隊文案由**連續流水線 Worker 池**佮四級有界 LIFO 佇列（`urgent` ↔ 主可見 96 > 暱稱 96 > 預熱 300、上濟 3 路）消化，配合 `250ms` 週期節流刷新 `revision`，佮髒標記 `4s` 防抖加背景寫盤。批次：內建 **6／8 條**，家己 API **≤ 16 條、併發 ≤ 10**。

6. **言語表**（`app_language.dart`）：逐个 `AppLanguage` 有一个予人看的家己的名、一个 `toModel` 的 prompt 字（交代文字佮地區的慣例），閣有一个講伊敢是 bilibili 官方清單有蓋的。寫法規則（簡體佮傳統的差別、方言一致性的指示）是透過 prompt 到模型的，了後才由一个客戶端的確定性正規化步驟共走精的字改掉。

7. **評論**走 `uiTxComment(text, id)`，共 `@ / [表情符號] / #主題# / 連結` 當做完整的記號保留；有連結的格式化文字會翻譯，連結的辨識嘛留落來，逐个評論的 id 集合咧管「原文 ⇄ 翻譯」開關。

8. **彈幕**（`danmaku/view.dart`）：拍開了後，預譯用 `3s` 步長＋`100ms` 桶完整掃 `[播放頭, +15 秒]`，透過隔離 ê 後台連線池（`6` 連線＋信號量限流）處理；當咧走 ê 彈幕干焦讀同步 `txCachedOnly` 快取，袂污染主介面佇列。

9. **儲存的 Key**：`uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`。**設定介面**：一个第一層的「AI 功能」頁（`lib/pages/setting/ui_translate/`），內面 AI 影片摘要佮 AI 翻譯各有獨立的區塊。

**全世界的 CDN（`VideoUtils.getCdnUrl`）。** 流的連結是有簽名的，改 URL 的 host 會予服務端用 403 拒絕 —— 所以播放永遠無改 host。PiliBabel 還原 bilibili 照 IP 發的彼个地理路線 URL，而且候選清單內面若有海外節點（`*.akamaized.net`、`mirror(cos|ali|hw)ov`、`cn-hk-eq-bcache`），就優先揀伊。下載的時陣，改 host 是安全的，所以閣較優先揀全球的 Akamai 節點，線若定去抑是拒絕接續下載，就換去下一条有簽名的候選。無處理的 P2P `/v/resource` 連結猶原走現有的 relay，避免 404。

**交換佮已知的限制。** 因為字是佇原位包起來，毋是抽去資源檔，所以一寡毋是 `Text` 的字參數佮一寡格式化的範圍猶是加減咧補。有一寡字**同時是程式的記號**（用 `==` 比、抑是當做 `简介` 這種頁籤名、抑是切換項的標籤）的，**刻意無**攏總包起來，才袂弄歹行為。彈幕翻譯是佇會當捲的畫布上盡量做：流若真密，你可能會看著一瞬間的原文，翻譯才到。翻譯需要網路；無網路，非華語的目標就袂生效。內建的入口仔是 bilibili 維護的免費公開服務；若有一日限制頻率抑是收起來，應用程式會共你講，你會使換去自訂 API。

## 建置佮驗證

應用程式用改過的 Flutter SDK 佮改過的 `material_ui` / `cupertino_ui` 套件，透過 `lib/scripts/patch.ps1` 佮 `lib/scripts/build.ps1` 建置（佮 PiliNara / PiliPlus 完全仝款）。GitHub Actions 逐擺 push 攏會做一个 **debug APK**（`.github/workflows/ui-translate-debug.yml`），**發 `v*` 的 tag 就會自動建置閣發佈 Android、Windows 佮 Linux 的產物**（`.github/workflows/release.yml`、`win_x64.yml`、`linux_x64.yml`）。

<br/>

## 平台支援
- [x] Android
- [ ] iOS
- [ ] Pad
- [x] Windows
- [x] Linux

PiliBabel 佇 Releases 提供 **Android（APK）、Windows 佮 Linux** 的建置；這个分支這馬無包 iOS/Pad。

<br/>

## 下載

去 **Releases** 提建置，抑是 clone 落來家己建置。

### Arch Linux

感謝 [@nlsdt](https://github.com/nlsdt) 的打包（PiliNara 的 recipe 嘛搬會過 PiliBabel）。

```bash
sudo pacman -S pilinara      # 對 Arch Linux CN 的 repo
paru -S pilinara-bin         # 抑是對 AUR：pilinara-bin（現成的建置）/ pilinara（對原碼）
```

<br/>

## 更新記錄：2.6.x → 3.13.31

各階段更新摘要，逐項完整歷史看 `CHANGELOG.md`。

- **2.6.x–3.8.x** —— 離線音訊快取 kap 本機下載、海外 CDN kap gRPC 基礎、自適應緩衝播放、多語遊戲／VTuber 術語庫、即時 AI 字幕 kap 彈幕批量預譯，koh ū RTL 介面鏡像。
- **3.9.x–3.10.21** —— 同步上游 PiliNara、簡繁即時搜尋、跟隨系統語言、「聽視頻」kap 影片載入解耦、全螢幕佈局編輯器、線程化評論、無登入本地觀看記錄、離線傳統蒙文（`mn-Mong`）kap 子集字型，koh ū 無邊框視窗拖曳。
- **3.10.22–3.10.35** —— 同步 PiliNara 2.2.1 kap PiliPlus（可攜版 `PiliBabelData`、雙指雙擊開關彈幕、SponsorBlock `bsb.prts.cc`、清單篩選、`skip` 鈕）、字幕袂閣卡播放、單一 BV 編號、複製照介面譯文，kap `GlossaryMatcher` 重構（多候選語境消歧、2 字專名句中觸發、清 Ruby／Wiki 標記、搜尋反查 kap 彈幕標題語境）。
- **3.11.0** —— 補強術語表比對（來源側繁轉簡正規化、+64 個日常詞防誤觸、單支影片字幕／彈幕共享語境、字幕帶入影片標題），並完成三輪權威多語術語庫擴充（淨增 +8,818 欄位、五語齊全 +5,685 到 31,014 / 34,663，20 款遊戲、內嵌 34,684 詞條，包含 `ananta`、`genshin`、`wuwa`、`hi3`、`ak`、`ba` 100%、`bd` 100%、`zzz` kap `imas`／`holo`／`niji`）。
- **3.11.1** —— 重構 `GlossaryMatcher` 效能：雙碼元前綴長度位掩碼索引、語境 kap 術語單遍掃描、O(1) BMP 繁轉簡查表 kap 零分配熱路徑（建索引緊 7.6× 到 ~260 ms、精確查表緊 35×、標題／字幕／彈幕掃描緊 102×～660×、500 字長評論緊 763× 到 5.8 ms；結果 100% 一致 koh 保留快取）。
- **3.11.2** —— 修復內置翻譯誠慢 kap 譯 bē 出：新增內置模型檔位（`自動 / 2B / 9B / 35B`）kap 自動熔斷降級（預設即用 `Index-Translate-2B`，後台探測 `35B/9B`，504／超時自動退回）、低優先預熱佇列分離 kap 小窗口分片、`CancelToken` 真取消看門狗（`25s/75s`）、冷卻退避重試（`2s→300s`）、Keep-Alive 連線池 kap 字幕 4 路併發回退（20 條熱波 `1.07s`／平均 `0.49s`、20 行字幕 `3.50s`，保留快取）。
- **3.11.3** —— 修復定時關閉彈窗連出三個 `0分`（佔位符校驗、舊快取自癒 kap 時長模板固定）kap 底部按鈕 hō͘ 截斷（`Wrap` 換行）；強化播放器右下角「音軌」切換按鈕（語音圖示＋標籤、高亮、勾選 kap 保留進度），並 tī「設定 → AI 翻譯」改做預設音軌二選一（跟隨應用語言／原聲音軌，保留快取）。
- **3.11.4** —— 同步上游 PiliNara／PiliPlus：彈幕合併效能重構（倒排索引、列式 IPC、共享 Worker、離線解碼）、應用內畫中畫生命週期 kap 引用計數清理、AI 助手多分 P 上下文 kap 跨 P 時間戳跳轉、自動更新權杖 kap Geetest4 驗證、SponsorBlock AIGC 分類／節點清單／毫秒跳過、可搜尋選擇器、熱門頁節流、直播間 TCP 防護／長按按讚／複製、CDN kap 音量增益修復 kap 桌面端修復（保留快取）。
- **3.11.5** —— 緊急熱修冷啟動白畫面問題：修正 `LoginAccountAdapter` ê Hive 欄位數無合（`writeByte(6)` → `writeByte(5)`），加入無損 `account.hive` 自癒機制 kap 嚴格預發佈更新過濾（保留快取）。
- **3.12.0** —— 重大 Material You（M3 Expressive）氣泡介面 kap 全域動效重構（完整保留既有 Material You 色彩主題 kap 全部功能）：預設開啟懸浮氣泡底欄並加入拋物線「無形牆」回彈收合／鏡像展開、單層統一 1:1 連續變形 kap 鎖定高亮指示器；新增「設定 → 佈局風格 kap 動效」（PiliBabel／PiliPlus 原風格、完整／精簡／關閉、觸覺預覽）kap 首裝低配自動精簡氣泡彈窗；全站譯文版面擴展聯動 `Pref.videoTitleFull` kap 修復截斷溢出、補齊手機／平板／桌面全平台氣泡側欄 kap 響應式適配，並納入 `LoginAccountAdapter` 自癒 kap 首頁搜尋列修復（保留快取）。
- **3.12.1** —— 根因修復更新檢查器問題：API 加 `?per_page=10`（約 26 KB gzip）kap 放寬逾時至 `10s`；移除背景覆查誤關彈窗 kap 加在途去重；`HTTP 403/429` 限流即時止損並改走免配額 `/releases/latest` 重定向回退；回前台節流縮至 `15 分鐘`；補齊預發佈版本比較（保留快取）。
- **3.12.2** — Choân-bīn iu-hòa kài-bīn hoan-e̍k pâi-têng kah thun-thò͘ (P0–P3): kā 700ms bóe-liu hông-tō kái chò `250ms` chin chiat-liû, koh iōng liân-sòa̍h liû-súi-sòaⁿ Worker tî kah sì-kip ū-kài LIFO tūi-lia̍t (piau-tê/UI > sió-miâ > ī-jia̍t siōng-hān 3 lō͘) chhú-tāi chéng-thang só; `auto` si̍t-sî kài-bīn ti̍t-chiap iōng ko-sok `Index-Translate-2B` (`10s` kòe-sî, `4s` oân-chéng kù thàm-oa̍h, tē-it chhò liân-mi `2B` kiù-oān), ka-ji̍p lāi-chhòng bî-phoe JSON (6/8 tiâu) kah chū-tōng hôe-thòe; thui-chiàn/jia̍t-mn̂g liû ka-ji̍p bóe-tōaⁿ kah ē-chi̍t-ia̍h piau-tê ī-e̍k; chôan-chām 201 chhù tōng-thài chhah-ti̍t `uiTx` kái iōng `uiTxP`, koh kái chò `4s` hông-tō kah chhiat pōe-kéng pó-chûn; ka-ji̍p phêng-lūn/tōng-thài hù-bûn-pún ha̍p-tōaⁿ chiàm-ūi-hû hoan-e̍k, to̍k-li̍p `interactive` (12) kah `background` (6) liân-sòaⁿ-tî, `AsyncSemaphore` hān-liû, `txCachedOnly` tân-bō͘ cha-pió, `3s` pō͘-tiông ī-e̍k kah cheng-liōng hun-tōaⁿ ji̍p-e̍k (khoài-chhú pó-liû).
- **3.12.3** — 收尾最佳化並且擴展去二級頁面：共上尾 3 處多行寫法動態插值 `uiTx` 遷去 `uiTxP`（`lib/` 清零）；修正 `_pumpWorkers()` 純預熱分支改用 `_effectivePrecacheBatchSize`；共尾部標題預譯擴展去揣（綜合／影片／專欄）、UP 主投稿、相關推薦佮動態流；共 `RichTextTranslationMerger` 擴展去轉發列表佮專欄／圖文（保留程式碼區塊佮 LaTeX）；同步更新 45 語 README 舊版架構描述（`promptRevision = 11` 保留快取）。
- **3.12.4** — 介面細節翻新、切換動效最佳化佮零白名單雙層 Android 靈動島／即時活動適配：移除「主題與色彩」下跤遺留舊版 `NavigationBar`；修復 `PiliBabel ⇄ PiliPlus` 雙向切換卡頓；共「佈局風格與動效」圖示換做 `Icons.dashboard_customize_outlined`；新增首頁搝落去刷新緊速氣泡彈出佮舊卡下滑動畫（無加等待時間）；重構網路無夠力降畫質彈窗做統一 Material You 懸浮氣泡（毛玻璃／彈性進出／10 秒倒數條）；實作零白名單雙層 Android 即時活動（強化 `MediaSession` 封面／倍速／譯文標題 + Android 16+ 原生 `Notification.ProgressStyle` 顯示下載佮字幕進度並附設定開關；`promptRevision = 11` 保留快取）。
- **3.12.5** — 統一 AI 影片總結入口（方案 A）：共 B 站官方免費 AI 總結佮自訂 OpenAI 相容 AI 對話整合做預設開啟的 `AI` 入口，加入 `BubbleSegmentedControl` 雙模式切換（`官方總結`／`AI 對話`）；無設定自訂 API 時自動顯示免費官方總結，補齊 `summary`／`title`／`content` 多語翻譯、時間戳跳轉、複製／重新整理、登入佮設定引導卡，並合併設定頁入口（`promptRevision = 11` 保留快取）。
- **3.13.0** — 全平台品牌圖示全面換新（`C5-5D`）：用全新純白五層銳鋒新月螺旋巴別塔，保留 `#000000 → #3A6DA2` 黑藍漸層，全面取代舊版塔仔 kap 綠色 `P` 舊圖——涵蓋各平台封面圖示、Android 自適應向量 kap 狀態列／靈動島通知圖示、Android／iOS 啟動頁、Windows `.ico`、macOS／Linux 托盤 kap 安裝包、動態頁倒手頂「全部」頭像、關於頁、分享角標 kap 全部 45 語 README（`promptRevision = 11` 保留快取）。
- **3.13.1** — 首頁推薦流「上次看到這裡，點擊刷新」改成橫向幼細膠囊氣泡分隔條（`RcmdLastSeenDivider`／`SliverMainAxisGroup`），kap 接入即時響應 `uiTx` 翻譯 kap 預熱；同時換新全部 9 張英文／中文／日文示範截圖（`promptRevision = 11` 保留快取）。
- **3.13.2** — 新增光譜「色彩自動輪換」（預設開啟、冷啟動 kap 後台轉來自動換色、1–100 步循環、「永不重複」開關 kap 色塊重按重設起點），並統一 Android 平板、Windows kap Linux 寬螢幕 PiliBabel 新版氣泡介面（頂列倒手爿圓形按鈕組、底部置中動態闊度懸浮氣泡、6 列影片流，kap 桌面滑鼠滾輪拋物線收起／停滾展開；`promptRevision = 11` 保留快取）。
- **3.13.3** — 修正 Android 平板、Windows kap Linux 寬螢幕頂列倒手爿圓形按鈕組位置 kap 消息鐘仔置中；加速平板 kap 桌面冷啟動首頁載入（預取接續、寬螢幕首頁並行、Windows WebView2 延遲初始化）；最佳化「動態取色／色彩自動輪換」切換 kap 全 App 多動畫聯動流暢度（`AppTransitionScheduler`、`RepaintBoundary`）；kap 為字幕 kap 彈幕加入 5 項翻譯提速（`2B` 快車道、8 句微塊、局部 JSON 救援 kap 互動連接池，`promptRevision = 11` 保留快取）。
- **3.13.4** — 修復 UP 主個人頁切換按鈕撞譯（釘住 10 語 `'主页'`／`'动态'`／`'投稿'` 短譯 kap 予 Tab 列 kap `UserInfoCard` 即時刷新）；全面清查並補接過去多版本 17 檔以上未譯文字入 AI 翻譯；新增 Android 手機橫置全量適配（預設開啟 kap 一次性遷移、緊湊 `52px` 懸浮底欄 kap `36px` 頂列、動態頁倒手爿 UP 主欄、我的頁橫置雙欄抬頭）；kap 予全平台（手機直／橫屏、平板、Windows、Linux）頂部操作列 kap 底部氣泡同步拋物線收起／展開（`promptRevision = 11` 保留快取）。
- **3.13.5** — 新增按需下載 ê 拉丁維文（`ug-Latn`，ULY 2008、LTR 非鏡像 kap 標準大小寫），並將傳統蒙文（`mn-Mong` 詞典 kap `Noto Sans Mongolian` 字體，省約 689 KB）改做按需下載包，點選隨跳出流暢進度條直下視窗（多源＋SHA-256 校驗），設定頁尾新增刪除管理區（使用中 bē-tàng 刪）；同步落地毛玻璃 Batch 1–2（`GlassSurface`、三檔強度、OLED 適配 kap `BackdropGroup` 覆蓋首頁、底欄、側欄、動態、我的、搜尋 kap UP 主頁；`promptRevision = 11` 保留快取）。
- **3.13.6** — 完成毛玻璃 Batch 3–5：覆蓋彈層、底表、彈窗、選單、Toast、分段控制項（新增 `GlassAppBar`）、二級 kap 設定頁（`extendBodyBehindAppBar` kap 頂部留白）kap 影音圖集沉浸 HUD（`AppBarAni` 隱藏時零模糊、`QualityDowngradeBubble`、`AudioPage` 封面背景毛玻璃 kap `GalleryViewer` 膠囊指示器；`promptRevision = 11` 保留快取）。
- **3.13.7** — 重構首頁頂欄三段式「搜尋欄縮圓 → 三鈕合併置中 → 做陣縮小收合」動效（展開反向）；大改全站毛玻璃到真正透光（降低不透明度、提高模糊度、透光底欄／Toast／選單／播放器 HUD）；並新增按需下載英文（肖伯納字母 `en-Shaw`）純 Dart 轉寫器 kap `Noto Sans Shavian` 字體（`en_shaw_pack.zip`，SHA-256 校驗，設定頁尾可刪；`promptRevision = 11` 保留快取）。
- **3.13.8** — 緊急修復搜尋頁 `SearchPage` 搜尋框消失、輸入看無 ê 嚴重問題（改用 `GlassAppBar` 約束懸度並明確設定文字樣式）；並徹底重構首頁頂欄收展動畫做滑溜連續編舞（540/580ms、對稱向內縮無折返、頭像無二次頓挫、`RepaintBoundary` kap `Visibility` 常駐防卡頓，寬螢幕即時收合；`promptRevision = 11` 保留快取）。
- **3.13.9** — 將首頁頂欄收合／展開統一做一個連貫同步動作（沿用 `540/580ms` 時間窗口，用圓滑 `easeInOutSine` 一邊縮搜尋欄、一邊 kap 緊貼右側 ê 通知／頭像做陣向左上斜滑縮小上提，展開同步反向）；並修復由首頁入 `SearchPage` 空輸入框游標看無 ê Hero 衝突問題（靜態 `flightShuttleBuilder`＋轉場後延遲聚焦＋顯式游標樣式；`promptRevision = 11` 保留快取）。
- **3.13.10** — 移除首頁已登入頭像外圍白框，並放大到 kap 隔壁通知按鈕完全仝款大（豎屏 `42×42`／平板桌面 `38×38`／手機橫置 `36×36`）；同時加快首頁頂欄收展動效（`280/300ms`、減弱 `150/165ms`），收合 kap 展開攏比下面三個氣泡較早完成（`360/390ms`；`promptRevision = 11` 保留快取）。
- **3.13.11** — 全平台全形態（Windows／Linux／Android 平板／手機直橫屏）首頁頂欄加入 kap 底部氣泡仝款 ê 拋物線引力非對稱收展曲線（`280/300ms`），升級第三代水晶清透毛玻璃（透明度 `0.10–0.22`、閣較透光底欄／Toast／HUD），並確認已登入頭像 kap 通知按鈕面積完全仝款大（`42/38/36`；`promptRevision = 11` 保留快取）。
- **3.13.12** — 完成全站毛玻璃檢查，kā 原本透明 ê 覆層（播放器頂下條 `AppBarAni`、相簿頁碼、音訊控制區 kap 背景、動態頁頂板、我 ê 頁頂板、彈窗遮罩）攏總恢復純透明，kan-ta tī 原本實色 ê 元件保留水晶毛玻璃；同時恢復 Android 手機播放頁 kap 直播間原版橫置自動全螢幕，無閣用平板分欄，kan-ta tī 原本干焦直屏 ê 瀏覽頁保留橫置適配（`promptRevision = 11` 保留快取）。
- **3.13.13** — 修復 Android 手機首頁／動態／我的無法橫置 ê 5 處鎖方向問題，保留影片 kap 直播間原版橫置自動全螢幕；補轉動態頁 kap 我 ê 頁實色頂欄水晶毛玻璃（透明覆層維持純透明），並 kā Release Note 恢復用英文寫（`promptRevision = 11` 保留快取）。
- **3.13.14** — 全平台橫屏／寬螢幕首頁頂欄分頁條隨倒手爿三粒圓鈕收合同步向左移到正中、展開時向右倒轉原位（`layoutWideTopBar`）；同時修復聽視頻換線後進度條bē振動／暫停失效，kap 右下角總時長永久消失 ê Bug（`promptRevision = 11` 保留快取）。
- **3.13.15** — 將圖片縮略圖（`ImageGridView`）ê「長圖」角標對右下角移去右上角，koh 加闊度限制 kap 單行省略，避免翻譯了後 ê 長字（親像日文 `長い画像`）kap 倒手下角 ê 翻譯鈕重疊（`promptRevision = 11` 保留快取）。
- **3.13.16** — 完整合併上游 PiliNara kap PiliPlus 全部 A 類穩定性修復（24 項）：Akamai 分段拉流、UPOS 顯式連接埠、WBI 快取、`csrf` 更新、`onCloseAll`/`exitDesktopPip` 清理、Linux `xdg-open` 分離啟動 kap Wayland 白屏修復、播放器空安全、下載重下、動態分頁防死循環、推薦重試、`replyCast` `memberV2` 等（`promptRevision = 11` 保留快取）。
- **3.13.17** — 合併上游 PiliPlus B1、B2、C1、C2 四批改進（24 項）：`playOwner` 恢復、`isPipMode` 必填、直播表情權限、大圖進度開關、搜尋日期解鎖、番劇分享連結、動態封面防呆、粉絲團鈕、iOS `PingFang SC` 回退、gRPC `UpdateAck`／`GetTotalUnread`、`dimension` 必填、19 檔重載回頂、`dlna_dart 0.1.4`、Linux AppStream、`PlayerBar` 重構 kap 42 檔 `ThemeExt.bold` 字重對齊（`promptRevision = 11` 保留快取）。
- **3.13.18** — 根因修復「聽視頻」雙音頻、播放／暫停無效 kap 強制轉備線：`/audio` 期間完全掛起 `PlPlayerController`、`MediaProxy` 以 `video`/`audio` 隔離連線、`BiliDroid`／`noReferer` 無再誤加 `Referer`、`stream-lavf-o` 改用 `setProperty`、過濾選項噪音、`playOrPause()` 改用明確 `play()`/`pause()`（`promptRevision = 11` 保留快取）。
- **3.13.19** — 修復 GitHub Issue #19（Windows 桌面搜尋頁）：`SimpleScaffold` 約束 `appBar` 高度避免遮住點擊、無邊框視窗補 `24px` 頂距避開 `DragToMoveArea`、搜尋膠囊規粒可點擊聚焦，並加入 `Ctrl+K`（macOS `Cmd+K`）快捷搜尋（`promptRevision = 11` 保留快取）。
- **3.13.20** — 修復影片烏屏氣泡 kap 發送彈幕載入動畫對比度（深色毛玻璃配白字 kap 亮色轉圈），新增「特定術語統一翻譯」設定（預設開啟，統一「IP屬地」），並將 IP 屬地簡化為簡稱（香港、澳門、台灣等，`promptRevision = 11` 保留快取）。
- **3.13.21** — 全 159 語標點全面大修：修復拉丁維文（`ug-Latn`）隔音符 kap 逗號全角顯示問題（改用半角 `'` kap 半角標點，重建 `uey_to_uly_pack.json.gz`），新增覆蓋 159 語 ê `punctuation_normalizer.dart`，原地修復舊快取（`promptRevision = 11` 保留）kap 清除 UI 硬編碼中文標點。
- **3.13.22** — 修復偶發更新彈窗問題：移除說明下底多出來 ê commit 連結文字，修復右下角 `Github` 按鈕點擊無效（統一跳去 Release 頁面），並免配額抓更新說明（`promptRevision = 11` 保留）。
- **3.13.23** — 修復 UP 主個人主頁翻了後頭部予擋著的問題：界面譯文異步到、頭部變較懸了後，pinned 頂欄無重頭量展開的高度，予上尾「充電／大航海」兩行予分頁條遮去一箍；這馬 delegate 重建的時會重頭量展開高度，嘛有訂閱翻譯版本（`promptRevision = 11` 保留）。
- **3.13.24** — 內建蕭伯納字母（`en-Shaw`）轉寫引擎升級對齊 shavian-transliteratar v1.0.0：修正通用美式拼寫（r 化元音合字像 `car` → 𐑒𐑸、LOT 元音 𐑪、`and` 詞符 𐑯），同時支援 ReadLex（預設）佮通用美式兩套標準；佇 AI 翻譯設定頁選著蕭伯納字母的時，應用語言選項下面會用流暢展開／收合的動效顯示 ReadLex／通用美式滑塊（`promptRevision = 11` 保留）。
- **3.13.25** — 修復色彩輪換期間偶發的底色卡住問題：淺色模式下主框架最底層背景偶爾變成某種實色主題色（例如深綠色）佮一直卡到下次換色才會好勢。底層背景改由純色圖層直接畫出，外包隨背景色佮輪換代次換 key 的獨立重繪邊界，每次換色都建全新的圖層；內層用透明 Material 保留 Ink 水波紋效果。
- **3.13.26** — 修復字幕翻譯偶發變成程式碼幻覺抑是無限重複：新增統一退化檢測、串流提早中止 kah `9B` 升級重試，微批 JSON 拒收壞格仔，`verifierVersion` 升到 `3` 自動重驗舊快取（保留 `promptRevision = 11`）。
- **3.13.27** — 新增全站圖片 kah 封面 HDR kah 動態相片相容（統一左上角角標、灰變橙點一下播、Android 14+ 硬體 HDR、上傳保留原圖、外觀設定預設 kan-na 大圖探測省流量），koh 新增毛玻璃未讀氣泡 kah 仿 QQ 拖曳爆破級聯已讀（保留 `promptRevision = 11`）。
- **3.13.28** — 精修 thang 拖 ê 毛玻璃未讀氣泡：改做全態純圓形 kah 精簡邊框質感，修復正頂角定位 bē 閣閘 tio̍h 通知鐘仔、mā bē hōo 圓殼裁掉，升級 1:1 跟手拖曳、彈簧回彈 kah 仿 QQ 靈動破泡效果（保留 `promptRevision = 11`）。
- **3.13.29** — 新增 Android／Windows／Linux 三端官方快取遷移（Android 啟動自動申請 Shizuku、SAF kah 公共目錄匯入、桌面端免權限偵測並跳過 9 byte 檔頭、thang 勾選 ê 預覽清單、線上重建關聯 kah 已下架離線歸檔），並將圓形未讀氣泡收 tī 通知 kah 訊息分類圓圈內底、圖示正頂角（保留 `promptRevision = 11`）。
- **3.13.30** — 快取頁正頂角官方快取匯入改做自動偵測比對流程（照影片／音訊分頁比對、缺失清單預設全選加左上全選／左下取消／右下確定、kan-na 讀取失敗 chiah 彈三種手動方式），並 hōo 全站彈窗加上流暢展開／收合動效 kah 毛玻璃質感（保留 `promptRevision = 11`）。
- **3.13.31** — 修復 Android 端 Shizuku bē-tàng 偵測 ê 問題（補齊 `ShizukuProvider`、加強權限錯誤回報 kah 雙路徑掃描）；移除入快取頁自動偵測 kah 三鈕「不再提示」彈窗；修復刪資料夾內快取影片無即時刷新 ê 問題，並為快取影片／音訊真刪加上流暢縮合消失動畫（本地下載照舊保留紀錄）；重構三點選單做 bē 遮按鈕 ê 真毛玻璃動效選單，並補齊彈窗／選單 AI 翻譯即時刷新（保留 `promptRevision = 11`）。

## 繼承功能清單（來自 PiliNara / PiliPlus）

下跤全部是對 PiliNara 搬過來的（嘛所以是綴 PiliPlus 來的）；PiliBabel 佇頂懸加一層 AI 翻譯。

**介面佮各平台的適應**
- [x] 應用程式照平台改名，予幾个客戶端會使做伙蹛（PiliBabel 會使佮 PiliNara 做伙裝）
- [x] 修好 Flutter 佇小米 HyperOS 的迷你視窗的畫面（[#161086](https://github.com/flutter/flutter/issues/161086)，透過 [venera#467](https://github.com/venera-app/venera/pull/467)）；Android 的預測式轉去動畫
- [x] 「我的」頁卡的順序佮數量會使調；歷史頁卡的預覽佮「看後擺」的區塊
- [x] 側欄會自動開，開的闊度會使設；長揤／右鍵共圖囥落去；MD3E 風格大更新

**字體系統** —— 一个匯入池，照內容的雜湊去重，彈幕字體嘛併入仝一个池，`loadFontFromList` 支援 ttc，閣用雜湊做純 ASCII 的字體族名。

**播放、迷你視窗佮品質** —— 應用程式內面的迷你視窗（拖、改大細、SponsorBlock 跳過、系統 PIP 自動開、直播的救命控制列）、聲同時播、內建的音量到 200%、自訂的影片 CDN 網域佮地區節點揀選（有延遲測試）、半螢幕佮全螢幕有無仝的預設品質、向上滑鎖速度、平板鍵盤控制、直播 SuperChat 的時間標、直播的 heartbeat。

**字幕、AI 佮離線** —— 雙語字幕（第二字幕的樣式家己設）、AI 字幕分析（家己的 OpenAI 相容入口、照時間標跳、模板、存的對話、無字幕的時軟退）、匯出 WEBVTT/SRT、雙檢視的離線快取（有資料夾管理佮 metadata 保存）、下載匯出到 Android 公開的 Download 資料夾。

**彈幕佮封鎖** —— 改良的合併彈幕放大（[Pakku.js](https://github.com/xmcp/pakku.js) 的款式）、清單式的視覺 regex 封鎖（會使匯入匯出）、SponsorBlock 跳過兼入去彼段、用高斯核的「高能量」條。

**推薦／動態／評論的過濾** —— 照標題/作者/頻道的關鍵字、時長、觀看數、點讚比、有追蹤的作者例外、未授權佮付費的過濾、共同的白色名單、商業動態佮未授權動態、家己的佮作者釘頂的評論例外、App+Web 合流模式。

**動態、搜尋佮用戶資訊** —— 作者的家己筆記、佇 13 个所在共名換做筆記、逐層評論家己排序、搜尋的家己關鍵字過濾、b23.tv 短連結跳轉、「干焦付費」的標記、隱藏推薦理由的開關、顯示投幣的經驗。

**直播的改良** —— 粉絲牌的穿戴面板、DLNA 直播（優先 HLS）、SuperChat 的時間、迷你視窗的救命下控制列。

**系統整合佮桌頂** —— Windows SMTC、Linux MPRIS（`audio_service_mpris`）、重寫的音訊焦點處理。
<details>
<summary>PiliNara 原本的功能清單（華語，照原樣保留）</summary>

**feat**
编辑动态 · DLNA 投屏 · 离线缓存/播放 · 点击弹幕悬停(点赞/复制/举报) · 播放音频 · 跳过番剧片头/片尾 · 安卓 `loudnorm` · Win/Mac 极验/短信登录 · 视频截取动图 · AI 原声翻译 · SuperChat · 播放课堂视频 · 发起投票 · 发布动态/评论支持富文本/表情/@用户 · 修改消息/聊天设置 · 展示折叠消息 · 查看用户图文 · 动态话题 · 直播分区 · 分享至消息 · 创建/修改/删除关注分组 · 移除粉丝 · 直播弹幕发送表情 · 收藏夹排序 · 稍后再看分类 · WebDAV 备份/恢复 · 保存评论/动态 · 高级弹幕 · 取消/置顶评论 · 记笔记 · 多账号支持 · 屏蔽带货动态/评论 · 互动视频 · 发评/动态反诈 · 高能进度条 · 滑动跳转预览缩略图 · Live Photo · 复制/移动/排序收藏夹 · 超分辨率 · 会员彩色弹幕 · 播放全部/继续/倒序 · Cookie 登录 · 显示视频分段信息 · 调节字幕/全屏弹幕大小 · 收藏夹多选删除 · 搜索用户动态 · 直播弹幕 · 修改资料 · 创建/编辑/删除收藏夹 · 评论楼中楼对话/定位/排序 · 评论点踩 · 私信发图 · 投币动画 · 取消/追番 · 取消/订阅合集 · SponsorBlock · 显示完整合集 · 三连/番剧三连动画 · 带图评论 · 视频 TAG · 筛选搜索 · 转发动态 · 合集图片 · 私信删除/置顶/撤回 · 举报 · 发布/删除/置顶动态

**opt**
专栏界面 · 私信界面 · 收藏面板 · PIP · 视频封面 · 回复界面 · 系统通知 · 评论显示 · 亮度调节 · 视频播放 · 视频 staff · 防止 bottomsheet 遮挡全屏视频

**fix**
番剧分集点赞/投币/收藏 · bugs

**功能**
推荐视频列表(app 端) · 最热视频 · 热门直播 · 番剧列表 · 黑名单屏蔽 · 无痕模式 · 游客模式；用户(粉丝/关注/拉黑、主页、关注取关、离线缓存、稍后再看、观看记录、我的收藏、站内私信)；动态(全部/投稿/番剧、评论与回复)；播放(双击快进快退、播放暂停、亮度音量、上滑全屏、手势快进、全屏方向、倍速、硬件加速、画质/音质/解码、弹幕、字幕、记忆播放、比例)；搜索(热搜、历史、默认词、投稿/番剧/直播/用户、排序与时长筛选)；视频详情(分 P 切换、点赞投币收藏、相关视频、评论身份、排序与二楼、回复、点赞、笔记图)；设置(画质/音质/解码预设、图片质量、主题、震动、高帧率、自动全屏、横屏适配)

</details>

<br/>

## 免責聲明

PiliBabel 是一个人的、興趣導向的專案，**只供學習佮測試用**；下載了後請佇 **24 小時**內刪除。

- PiliBabel 是**非官方的第三方**客戶端，**佮 bilibili 無任何隸屬、背書抑是贊助關係**。
- 所有 API 攏對官方公開端點收集來；**無提供任何破解、提權抑是繞過付費牆的內容**。
- **AI 翻譯是走第三方的模型端點。**預設是用 bilibili 家己免費公開的 Index-Translate 服務；你若換做家己的 API，彼就是你設定的端點。翻譯品質佮合規由使用者佮所選的模型供應商負責；本專案**無架模型、嘛無 API key**。
- 請尊重著作權佮 bilibili 的服務條款，負責任咧使用。

感謝原始作者佮上游作者對開源的奉獻：
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — PiliBabel 的直接母專案
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — 內建引擎呼叫的開源翻譯模型家族

若有任何內容侵犯你的權利，請聯絡阮落架。

<br/>

## 開源協議

PiliBabel 以 **GNU General Public License v3.0（GPL-3.0）** 授權，佮 PiliNara、PiliPlus、PiliPala 用同一個授權。因為是衍生作品，**PiliBabel 嘛必須用 GPL-3.0 散布**：你會使自由使用、研究、分享佮修改，前提是保留同款的授權、著作權聲明佮這份授權文本。請看 [`LICENSE`](./LICENSE)。

第三方元件（Flutter 套件、[`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect)、[`media-kit`](https://github.com/media-kit/media-kit)、[`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer)、[`dio`](https://pub.dev/packages/dio) 等等）猶原照in家己的授權。

隨附的 **霞鶩文楷（LXGW WenKai）** 字體另外以 **SIL Open Font License 1.1** 授權；授權文本隨 App 附佇 `assets/fonts/LXGWWenKai-OFL.txt`。

<br/>

## 致謝

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — bilibili 的開源翻譯模型家族，嘛是內建引擎後壁彼个免費公開端點
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai)（霞鶩文楷） — 隨 App 附的開源中文字體，以 SIL Open Font License 1.1 授權
- 閣有真濟
- 靈感來自 bilibili 官方的「AI 介面翻譯」。

## 註記

這份 README 是 AI 寫的，用詞佮文法可能會有疏誤。
<br/>

---

> **文件語言說明。** 這份 README 佮伊的譯本攏是佇 AI 翻譯工具的協助下撰寫佮維護；若各語言的講法有出入，以英文版為準。
