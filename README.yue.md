> **聲明**：未經許可分發 PiliBabel 安裝包係侵權行為。請淨係由官方 [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases) 下載。完整聲明見 [STATEMENT.md](STATEMENT.md)。

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <p><sub><i>標誌寓意：以抽象前衛嘅銳鋒刃尖築成五層螺旋向上嘅巴別塔，象徵多元語言盤旋匯聚、打破隔膜。</i></sub></p>
    <h1>PiliBabel</h1>
    <p><b>一個有 AI 翻譯嘅第三方嗶哩嗶哩（Bilibili）客戶端。</b></p>
    <p>巴別塔 —— 拆咗語言嗰道牆，等每個人都可以用自己嘅語言睇 bilibili。</p>
    <p>結合 bilibili 官方支援嘅 151 種語言，再加官方未收錄嘅 7 種 —— 繁體中文、簡體吳語、繁體吳語、臺灣閩南語、壯語同 Tâi-gí —— 整合成一份清單。</p>
    <p>內置 B 站官方免費翻譯模型，裝好就即刻用得，唔使 API Key。</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <b>粵語</b> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_zh_home.jpg" width="32%" alt="主頁" />
    <img src="assets/screenshots/readme_zh_dynamics.jpg" width="32%" alt="動態" />
    <img src="assets/screenshots/readme_zh_mine.jpg" width="32%" alt="我嘅" />
</div>

<br/>

> **免責聲明。** PiliBabel 係一個**非官方、開源、第三方**客戶端，**同 bilibili 官方完全冇隸屬、認可或者贊助嘅關係**。所有接口都係由官方公開接口攞返嚟，**唔會提供任何破解、越權或者繞過付費嘅內容**。請完整睇 [免責聲明](#免責聲明) 同 [開源協議](#開源協議) 兩節。

## PiliBabel 係乜嘢？

PiliBabel 係**建基於 [PiliNara](https://github.com/Starfallan/PiliNara) 嘅獨立第三方分支**，完整繼承咗 PiliNara 所繼承嘅一切：

```
bilibili（官方公開接口）
        ▲
   PiliPala / PiliPalaX        — 最初嘅專案
        ▲
   PiliPlus                    — 活躍分支
        ▲
   PiliNara                    — PiliPlus 嘅分支（個人改動）
        ▲
   PiliBabel  ← 你喺呢度        — PiliNara 嘅分支
```

PiliBabel **保留晒 PiliNara / PiliPlus 嘅全部功能**（睇文末[繼承功能清單](#繼承功能清單來自-pilinara--piliplus)），再加咗上游都冇嘅兩項核心能力：

> **AI 介面同內容翻譯** —— 成個應用（介面文案、影片標題、UP 主個名、評論、動態、資訊流，甚至直播彈幕）都會用**你揀嘅語言**顯示。

而且由 1.0 開始，呢件事**開箱即用**：翻譯模型係**內置**嘅。B 站開源咗自己嘅翻譯模型家族 [Index-Translate](https://github.com/bilibili/Index-Translate)，仲提供免費嘅公網接口；PiliBabel 預設就指住佢，所以**裝好一開就翻譯得** —— 唔使註冊、唔使金鑰、唔使畀錢。如果你想用自己嘅模型，自備 API 嘅入口一直都喺度，㩒一下就得。

> **耳機音畫同步，真係對得返** —— 戴藍牙或者有線耳機睇片，把聲唔會再慢過畫面。官方 APP 本來就做得到，PiliNara 同 PiliPlus 開箱就做唔到。PiliBabel 而家預設同 mpv 要 **AudioTrack**，佢同官方客戶端一樣係**實測**音訊輸出延遲；原本預設嘅 **OpenSL ES** 淨係**估**。

## 主要功能

- **耳機音訊唔再慢半拍。** 播放器預設改用 mpv 嘅 **AudioTrack** 後端（順序係 `audiotrack,aaudio,opensles`），唔再用 **OpenSL ES**。AudioTrack 報嘅係**實測**延遲（讀已播出幀數同裝置呈現時間戳），呢個正正係 B 站官方 APP 同 Android 內置 `MediaSync` 令畫面同把聲對得返嘅做法；OpenSL ES 淨係**估**，藍牙耳機上音訊時鐘會偏，畫面就被提早播出。實測落嚟延遲基本上冇咗。幾時都可以喺 設定 → 影片 → 音訊輸出裝置 調返個次序。

- **翻譯覆蓋成個應用。** 導覽列、影片卡片、詳情頁、評論、動態，仲有「我嘅 / 收藏 / 歷史 / 訊息 / 搜尋」各個介面 —— 全域替換覆蓋 **大約 1650+ 條介面文案**，加埋標題、UP 主個名、播放數據呢類動態內容。
- **兩種引擎，一個開關。** *內建*（預設）行 B 站官方 **Index-Translate** 免費介面（支援 `自動 / 2B / 9B / 35B` 檔位，`自動` 預設直連高速 `Index-Translate-2B`，內建熔斷同即時 `2B` 救援），唔使設定；*自備 API* 保留原有行為，可以駁任何 OpenAI 相容 `/chat/completions`。AI 影片總結同 AI 翻譯**各自獨立**設定。
- **一份語言清單，兩個引擎共用。** 目標語言清單唔會按引擎拆開，你揀邊個引擎都係同一份清單。佢將 B 站官方模型嘅 **151 種語言**同官方清單未收錄嘅 **7 種（繁體中文、簡體吳語、繁體吳語、臺灣閩南語、壯語、Tâi-gí）** 拼埋一齊。地區同字形變體**各自一條、唔會合埋**：摩洛哥 / 埃及 / 納吉迪 / 黎凡特阿拉伯語係分開嘅選項，塞爾維亞語、烏茲別克語、烏爾都語嘅西里爾 / 拉丁字形都一樣。
- **老實咁標明覆蓋範圍。** 官方清單以內嘅語言由 B 站模型負責；清單以外嗰幾隻（繁體中文，同埋 B 站冇收錄嘅上述漢語方言同少數民族語言）一樣會出現喺清單度，但會標明出嚟，等你一眼睇到想要更好嘅效果就可能要自備模型。
- **翻譯一次，之後就固定。** 每條原文**只會翻譯一次**，結果會喺本機持久儲存，再入返個介面**唔會重翻** —— 同官方客戶端同一個原則，譯文穩定、估得到。
- **逐條評論嘅「原文 ⇄ 譯文」切換**（一個細圖示，唔係一個中文字）。`@某人 / [表情] / #話題# / 連結` 會原條保留，**有超連結嘅評論一樣照譯，而條連結仲㩒得**。
- **彈幕翻譯** —— 播放器右上角控制列裏面嘅獨立開關，**預設熄咗**，開之前有一次連確認文字本身都會被翻譯嘅確認。開咗之後，播放位置之前嘅彈幕會按 **大約 15 秒一批**預先翻譯（跳去中間都會由嗰度開始，唔會由頭嚟過），通常彈幕飄到眼前嗰陣譯文已經準備好。
- **思考模式開關**（`enable_thinking`）用嚟喺質素同速度之間揀，設定頁另外有「**測試翻譯**」同**清空快取**兩個掣。
- **轉語言夠快**：分批請求 + 限流併發 + 持久快取；轉語言嗰陣當前介面會強制重建一次，唔會要你對住一堆未翻譯嘅字發呆。熄咗 AI 翻譯就會成個介面還原返原文，而且**完全唔會發任何請求**。
- **首次開機引導。** 第一次開應用嗰陣會彈一個英文對話框，問你開唔開翻譯。撳咗同意之後會：開翻譯、揀內置模型、跳去 AI 設定頁，然後即刻問你想要邊種語言 —— 新用戶㩒兩下就由「啱啱裝好」變到「已經翻譯好」。
- **全世界都播得到。** PiliBabel 會優先揀 B 站按 IP 就近派落嚟嘅海外線路（全球 **Akamai**、`mirror*ov`、`cn-hk-eq-bcache`），而唔係將你釘死喺中國大陸（阿里雲 / 深圳）節點 —— 中國大陸以外嘅用戶唔會再出現「聲仲行、畫面卡死」。當然，你都可以喺設定度自己指定 CDN。
- **Material You 風格嘅「主題同色彩」。** 淺色 / 深色 / 跟系統改用三張**即時預覽卡**嚟揀 —— 每張卡都用嗰個模式實際會套用嘅配色，預先將迷你介面畫畀你睇（「跟系統」嗰張係左上淺色、右下深色嘅對角拼接）。下面係**動態取色**（支援嘅裝置會跟系統桌布取色）、**高對比度深色**（純黑介面，夜間更護眼）同**播放頁固定深色**。色彩嗰半保留完整嘅 FlexScheme 調色板 —— 除咗**19 種色相**，仲多一個獨立嘅「**調色板風格**」，決定同一色相下所有容器色點樣衍生，同你揀邊隻色相無關。
- **內建霞鶩文楷。** App 直接內嵌**霞鶩文楷（LXGW WenKai）**，而且係**預設字體** —— 裝完就有，唔使自己喺字體清單度搵。介面同彈幕都適用。當然仲可以改返系統字體、揀系統上任一已安裝字體，或者匯入自己嘅 `.ttf` / `.otf` / `.ttc`；升級前你若明確揀過其他字體，會原樣保留。字重同字級照樣調得。

## 離線音訊快取同下載到本機（PiliBabel 獨有）

上游 PiliNara / PiliPlus 冇嘅兩個功能，亦都係你想用呢個 fork 嘅主要原因。

### 音訊快取（只快取音軌）

- 影片播放頁右上角選單入面，「音訊快取」就喺「影片快取」下面；聽片頁頂欄喺排序 / 定時關閉 / 更多三個掣左邊都加咗「音訊快取」。
- 音質檔位可以揀：Hi-Res 無損、杜比全景聲、192K、132K、64K，同影片畫質用同一份預設清單。
- 檔案照原本容器寫入（`m4a` / `mp3` / `flac` / `wav` / `aac` / `ogg`），唔轉碼。
- 快取頁分做「已快取影片」/「已快取音訊」兩個模組，仲會記住你上次揀邊個。
- 撳已快取嘅音訊項目直接入音訊播放器，可以單條刪或者一次過刪幾條。

### 下載到本機資料夾

- 「下載到本機」係影片播放頁選單獨立一項，就喺「音訊快取」下面——App 內快取同存落自己資料夾係兩件事。
- 撳開先揀「下載影片」定「下載音訊」，再揀畫質 / 音質。
- 資料夾用系統檔案管理員揀（設定 →「下載到本機位置」），隨時可以換或者清；未設定過就直接彈個選擇器出嚟。
- 影片用單一封裝流（`fnval=1`），落盤就係任何播放器都開得嘅 MP4。
- 音訊保持原本格式，同 App 內快取一樣。
- 檔案用影片標題命名，撞名唔會覆蓋舊嘅下載。

## 兩個翻譯引擎

| | 內置（預設） | 自備 API |
|---|---|---|
| 模型 | B 站 **Index-Translate**（`自動 / 2B / 9B / 35B`） | 任何 OpenAI 相容模型 |
| 接口 | `index-translate.bilibili.com/v1` | 你自己嘅位址 |
| API Key | **唔使** | 你自己嘅 |
| 花費 | 免費 | 睇你嘅服務商 |
| 請求方式 | 微批 JSON（可見 6／預熱 8）＋4 路單條回退 | 批次（每次 ≤ 16 條） |
| 額外語言 | — | 你嘅模型識嘅任何語言 |

**內建引擎嘅微批 JSON 策略。** PiliBabel 喺內建引擎用精簡 JSON 微批（可見 6 條／預熱 8 條／請求），減少約 6–8× 往返開銷。如果回傳格式異常，只會補翻異常槽位或者自動以 4 路併發退回單條請求。

**由 0.3.x 升級上嚟。** 你自己配嘅 API —— 接口位址、金鑰、模型 —— **原封不動保留，唔會被改**。引擎選擇預設會落喺內置模型，所以升級之後第一次開會用 B 站嘅免費模型；去 *設定 → AI → AI 功能 → 翻譯引擎* 轉返「自備 API」，就即刻返到你原本嘅設定。

## AI 介面翻譯係點運作（技術細節）

本倉庫**完全冇 i18n / ARB 資源層** —— 介面文案全部係硬編碼中文。PiliBabel 冇重寫每個 widget，而係加咗一層薄薄嘅翻譯層喺上面：

1. **全域取詞包裝。** `lib/services/ui_translate/` 對外提供頂層函式 `uiTx(String src)`，本來寫 `Text('中文')` 嘅地方變成 `Text(uiTx('中文'))`。呢步由**腳本化 codemod** 喺全專案鋪開（`tool/ui_translate_*.py`）—— 大約 **223 個檔案 / 1650+ 條文案** —— 同時自動抆走因此失效嘅 `const`（包括 `const X<T>(...)` 呢類泛型同 `const Positioned.fill(...)` 呢類點號呼叫），並將 `static const` 嘅列表 / 映射宣告改成 `static final`。
2. **`GetxService` 核心**（`ui_translate_service.dart`）：
   - 一份持久化嘅**原文 → 譯文**快取（放喺 GetStorage），每條只翻一次、之後永久重用；
   - `tx()` 會先讀一次 `RxInt revision`，然後決定：未開 → 回原文；目標語言係**簡體中文（`zh-CN`）** → 直接回原文、**唔發請求**（B 站內容絕大多數本身就係簡體）。其他任何目標 —— 包括繁體中文、粵語、吳語、閩南語 —— 都會行引擎翻譯；**單單睇佢屬唔屬於中文家族並唔足以跳過翻譯**。跟住查快取，唔中就**入隊**；
   - 入隊文案由**連續流水線 Worker 池**同四級有界 LIFO 佇列（`urgent` ↔ 主可見上限 96 > 次可見暱稱上限 96 > 預熱上限 300、最多佔 3 路）消化，配合 `250ms` 週期節流刷新 `revision`，同髒標記 `4s` 防抖加背景強制寫盤。批次：內建**可見 6／預熱 8**，自備 API **≤ 16 條、併發 ≤ 10**。
3. **引擎解析。** `TranslateProvider`（`builtin` / `custom`）決定傳輸層用邊一套位址、金鑰同模型；除此之外兩個引擎共用同一條程式路徑、同一份語言清單 —— 所以轉引擎只係一個設定項，**唔會變成兩套功能**。
4. **傳輸層**沿用同 AI 影片總結一樣、已經驗證過嘅**串流**通道 —— `AiChatService.streamChat` → `{base}/chat/completions`，帶 `stream: true`（同只支援串流嘅閘道都相容）—— 再擴展出翻譯**獨立**嘅 `apiUrl` / `apiKey` / `model` 同 `enable_thinking` 開關。呢個改動**向後相容**，影片總結唔會受影響。
5. **有佔位符嘅整句**行 `uiTxP(template, args)`：將帶 `{0}`/`{1}` 嘅整句當一個穩定 key 送去翻譯（提示詞會要求模型保留佔位符），然後再將參數填返入去 —— `"共 {0} 條"` 呢類句子就唔會譯壞啲動態部分。
6. **語言表**（`app_language.dart`）：每個 `AppLanguage` 帶顯示用嘅自稱、寫住字形 / 地區規範嘅 `toModel` 提示詞串，同一條「B 站官方清單有冇覆蓋」嘅標記。字形硬約束（簡繁）同方言一致性要求**只會經提示詞**傳畀模型，之後客戶端仲會做一次確定性嘅字形正規化執漏。
7. **評論**行 `uiTxComment(text, id)`，將 `@ / [表情] / #話題# / 連結` 當完整 token 保留；帶連結嘅富文字分段一樣照譯，同時保住連結辨識；每條評論嘅 id 集合驅動「原文 ⇄ 譯文」切換。
8. **彈幕**（`danmaku/view.dart`）：開咗之後，預譯會用 `3s` 步長＋`100ms` 桶完整掃描 `[播放頭, +15 秒]`，經隔離嘅後台連線池（`6` 連線＋信號量限流）處理；活體彈幕只係行唯讀同步 `txCachedOnly` 查表，唔會污染主介面佇列。
9. **儲存鍵**：`uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`。**設定介面**：一個統一嘅第一級頁「AI 功能」（`lib/pages/setting/ui_translate/`），影片總結同介面翻譯各自獨立成塊。

**全球 CDN（`VideoUtils.getCdnUrl`）。** 直鏈係簽過名嘅，改主機名會被 403 拒絕 —— 所以**播放側絕對唔會改主機**。PiliBabel 直接用 B 站按客戶端 IP 就近派落嚟嘅位址；如果候選清單本身已經有海外線路（`*.akamaized.net`、`mirror(cos|ali|hw)ov`、`cn-hk-eq-bcache`）就會優先揀佢。下載側因為換主機係安全嘅，會額外優先 Akamai 全球邊緣，並喺某條線卡死或者拒絕續傳嗰陣輪換去下一條已簽名候選。裸 `/v/resource` 嘅 P2P 直鏈照舊會退回既有中轉，避免 404。

**設計取捨 / 已知限制。** 因為係喺原地包裝字串、而唔係抽成資源，少數非 `Text` 嘅字串參數同部分富文字分段仲喺逐步補齊。嗰啲**同時做邏輯鍵**嘅字串（用 `==` 比較、當作 `简介` 呢類標籤名、或者用嚟 switch 嘅列舉標籤）**特登唔做**統一包裝，免得改壞行為。彈幕翻譯係喺滾動畫布上盡做 —— 彈幕好密嗰陣可能會先見到原文、跟住先變譯文。翻譯需要網絡；冇網絡嗰陣非中文目標自然唔會生效。內置接口係 B 站營運嘅免費公共服務，如果被限流或者用唔到，應用會明確話你知，你可以轉去自備 API。

## 建置同驗證

建置方式同 PiliNara / PiliPlus 完全一樣：打咗補丁嘅 Flutter SDK + 打咗補丁嘅 `material_ui` / `cupertino_ui` 套件，經 `lib/scripts/patch.ps1` 同 `lib/scripts/build.ps1` 處理。GitHub Actions 每次推送都會出**除錯版 APK**（`.github/workflows/ui-translate-debug.yml`）；**推送 `v*` 標籤就會自動建置同發佈 Android / Windows / Linux** 三端產物（`.github/workflows/release.yml`、`win_x64.yml`、`linux_x64.yml`）。

<br/>

## 平台支援
- [x] Android
- [ ] iOS
- [ ] 平板
- [x] Windows
- [x] Linux

PiliBabel 喺 Releases 提供 **Android（APK）、Windows 同 Linux** 建置；本分支暫時未打包 iOS / 平板。

<br/>

## 下載

去 **Releases** 攞一個建置，或者複製倉庫喺本機自己建置。

### Arch Linux

多謝 [@nlsdt](https://github.com/nlsdt) 打包（PiliNara 嘅配方一樣啱 PiliBabel 用）。

```bash
sudo pacman -S pilinara      # 由 Arch Linux CN 倉庫
paru -S pilinara-bin         # 或者經 AUR：pilinara-bin（預編譯）/ pilinara（原始碼）
```

<br/>

## 更新紀錄：2.6.x → 3.13.31

各階段更新摘要，逐項完整歷史見 `CHANGELOG.md`。

- **2.6.x–3.8.x** —— 離線音訊快取同本機下載、海外 CDN 同 gRPC 基礎、自適應緩衝播放、多語遊戲／VTuber 術語庫、即時 AI 字幕同彈幕批量預譯，加埋 RTL 介面鏡像。
- **3.9.x–3.10.21** —— 同步上游 PiliNara、簡繁即時搜尋、跟隨系統語言、「聽視頻」同影片載入解耦、全屏佈局編輯器、樓層式評論、未登入本地觀看記錄、離線傳統蒙文（`mn-Mong`）同子集字體，同無邊框視窗拖動。
- **3.10.22–3.10.35** —— 同步 PiliNara 2.2.1 同 PiliPlus（可攜版 `PiliBabelData`、雙指雙擊開關彈幕、SponsorBlock `bsb.prts.cc`、列表篩選、`skip` 按鈕）、字幕唔再卡播放、單一 BV 編號、複製跟返介面譯文，同 `GlossaryMatcher` 重構（多候選語境消歧、2 字專名句中觸發、清理 Ruby／Wiki 標記、搜尋反查同彈幕標題語境）。
- **3.11.0** —— 加強術語表匹配（來源側繁轉簡正規化、+64 個日常詞防誤觸、單片字幕／彈幕共享語境、字幕傳入影片標題），並完成三輪權威多語術語庫擴充（淨增 +8,818 欄位、五語齊全 +5,685 至 31,014 / 34,663，20 款遊戲、內嵌 34,684 詞條，包括 `ananta`、`genshin`、`wuwa`、`hi3`、`ak`、`ba` 100%、`bd` 100%、`zzz` 同 `imas`／`holo`／`niji`）。
- **3.11.1** —— 重構 `GlossaryMatcher` 效能：雙碼元前綴長度位掩碼索引、語境同術語單遍掃描、O(1) BMP 繁轉簡查表同零分配熱路徑（建索引快 7.6× 到 ~260 ms、精確查表快 35×、標題／字幕／彈幕掃描快 102×～660×、500 字長評論快 763× 到 5.8 ms；結果 100% 一致而且保留快取）。
- **3.11.2** —— 修復內置翻譯好慢同譯唔出：加咗內置模型檔位（`自動 / 2B / 9B / 35B`）同自動熔斷降級（預設即用 `Index-Translate-2B`，後台探測 `35B/9B`，504／超時自動退返）、低優先預熱佇列分離同小窗口分片、`CancelToken` 真取消看門狗（`25s/75s`）、冷卻退避重試（`2s→300s`）、Keep-Alive 連線池同字幕 4 路併發回退（20 條熱波 `1.07s`／平均 `0.49s`、20 行字幕 `3.50s`，保留快取）。
- **3.11.3** —— 修復定時關閉彈窗連出三個 `0分`（佔位符校驗、舊快取自癒同時長模板固定）同底部掣被截斷（`Wrap` 換行）；加強播放器右下角「音軌」切換掣（語音圖示＋標籤、高亮、剔號同保留進度），並喺「設定 → AI 翻譯」改做預設音軌二選一（跟隨應用語言／原聲音軌，保留快取）。
- **3.11.4** —— 同步上游 PiliNara／PiliPlus：彈幕合併效能重構（倒排索引、列式 IPC、共享 Worker、離線解碼）、應用內畫中畫生命週期同引用計數清理、AI 助手多分 P 上下文同跨 P 時間戳跳轉、自動刷新權杖同 Geetest4 驗證、SponsorBlock AIGC 分類／節點清單／毫秒跳過、可搜尋選擇器、熱門頁節流、直播間 TCP 防護／長按讚好／複製、CDN 同音量增益修復及桌面端修復（保留快取）。
- **3.11.5** —— 緊急熱修冷啟動白畫面問題：修正 `LoginAccountAdapter` 嘅 Hive 欄位數不符（`writeByte(6)` → `writeByte(5)`），加入無損 `account.hive` 自癒機制同嚴格預發佈更新過濾（保留快取）。
- **3.12.0** —— 重大 Material You（M3 Expressive）氣泡介面同全域動效重構（完整保留既有 Material You 色彩主題同全部功能）：預設開啟懸浮氣泡底欄並加入拋物線「無形牆」回彈收合／鏡像展開、單層統一 1:1 連續變形同鎖定高亮指示器；新增「設定 → 佈局風格同動效」（PiliBabel／PiliPlus 原風格、完整／精簡／關閉、觸覺預覽）同首裝低配自動精簡氣泡彈窗；全站譯文版面擴展聯動 `Pref.videoTitleFull` 同修復截斷溢出、補齊手機／平板／桌面全平台氣泡側欄同響應式適配，並納入 `LoginAccountAdapter` 自癒同首頁搜尋列修復（保留快取）。
- **3.12.1** —— 根因修復更新檢查器問題：API 加 `?per_page=10`（約 26 KB gzip）並放寬逾時至 `10s`；移除背景覆查誤關彈窗同加在途去重；`HTTP 403/429` 限流即時止損並改走免配額 `/releases/latest` 重定向回退；回前台節流縮至 `15 分鐘`；補齊預發佈版本比較（保留快取）。
- **3.12.2** — 全面優化介面翻譯排程同吞吐（P0–P3）：將 700ms 尾隨防抖改成 `250ms` 真節流，並用連續流水線 Worker 池同四級有界 LIFO 佇列（標題／UI > 暱稱 > 預熱上限 3 路）取代整窗鎖；`auto` 實時介面直連高速 `Index-Translate-2B`（`10s` 逾時、`4s` 完整句探活、首錯即時 `2B` 救援），加入內置微批 JSON（可見 6／預熱 8 條）同自動回退；推薦流同熱門流加入尾部同下一頁標題預譯；全站 201 處動態插值 `uiTx` 改用 `uiTxP`，並改成髒標記 `4s` 防抖加切背景落盤；加入評論／動態富文本合段佔位符翻譯、獨立 `interactive`（12）同 `background`（6）連線池、`AsyncSemaphore` 限流、`txCachedOnly` 唯讀彈幕查表、`3s` 步長預譯同增量分段入譯（快取保留）。
- **3.12.3** — 完成收尾最佳化並擴展去二級頁面：遷移最後 3 處多行寫法動態插值 `uiTx` 去 `uiTxP`（`lib/` 清零）；修正 `_pumpWorkers()` 純預熱分支改用 `_effectivePrecacheBatchSize`；將尾部標題預譯擴展去搜尋（綜合／影片／專欄）、UP 主投稿、相關推薦同動態流；將 `RichTextTranslationMerger` 擴展去轉發列表同專欄／圖文（保留程式碼區塊同 LaTeX）；同步更新 45 語 README 舊版架構描述（`promptRevision = 11` 保留快取）。
- **3.12.4** — 介面細節翻新、切換動效最佳化同零白名單雙層 Android 動態島／即時活動適配：移除「主題與色彩」底部遺留舊版 `NavigationBar`；修復 `PiliBabel ⇄ PiliPlus` 雙向切換閃現卡頓；更換「佈局風格與動效」圖示為 `Icons.dashboard_customize_outlined`；新增首頁下拉刷新極速氣泡彈出同舊卡下滑動畫（零額外等待）；重構網速不足降畫質彈窗為統一 Material You 懸浮氣泡（毛玻璃／彈性進出／10 秒倒數條）；實作零白名單雙層 Android 即時活動（強化 `MediaSession` 封面／倍速／譯文標題 + Android 16+ 原生 `Notification.ProgressStyle` 顯示下載同字幕進度並附設定開關；`promptRevision = 11` 保留快取）。
- **3.12.5** — 統一 AI 影片總結入口（方案 A）：整合 B 站官方免費 AI 總結同自訂 OpenAI 相容 AI 對話為預設開啟嘅 `AI` 入口，加入 `BubbleSegmentedControl` 雙模式切換（`官方總結`／`AI 對話`）；未設定自訂 API 時自動顯示免費官方總結，補齊 `summary`／`title`／`content` 多語翻譯、時間戳跳轉、複製／重新整理、登入及設定引導卡，並合併設定頁入口（`promptRevision = 11` 保留快取）。
- **3.13.0** — 全平台品牌圖示全面換新（`C5-5D`）：用全新純白五層銳鋒新月螺旋巴別塔，保留 `#000000 → #3A6DA2` 黑藍漸層，全面替換舊版塔仔同綠色 `P` 舊標——涵蓋各端桌面圖示、Android 自適應矢量同狀態列／靈動島通知圖示、Android／iOS 啟動頁、Windows `.ico`、macOS／Linux 托盤同安裝包、動態頁左上角「全部」頭像、關於頁、分享角標同埋全部 45 語 README（`promptRevision = 11` 保留快取）。
- **3.13.1** — 首頁推薦流「上次看到這裡，點擊刷新」改成橫向幼細膠囊氣泡分隔條（`RcmdLastSeenDivider`／`SliverMainAxisGroup`），並接入即時響應 `uiTx` 翻譯同預熱；同時換新全部 9 張英文／中文／日文示範截圖（`promptRevision = 11` 保留快取）。
- **3.13.2** — 新增光譜「色彩自動輪換」（預設開啟、冷啟動同背景返嚟自動換色、1–100 步循環、「永不重複」開關同色塊重按重設起點），並統一 Android 平板、Windows 同 Linux 寬螢幕 PiliBabel 新版氣泡介面（頂列左邊圓形按鈕組、底部置中動態闊度懸浮氣泡、6 列影片流，以及桌面滑鼠滾輪拋物線收埋／停滾展開；`promptRevision = 11` 保留快取）。
- **3.13.3** — 修正 Android 平板、Windows 同 Linux 寬螢幕左上角圓形按鈕組位置同消息鐘仔置中；加速平板同桌面冷啟動首頁載入（預取接續、寬螢幕首頁並行拉取、Windows WebView2 延遲初始化）；優化「動態取色／色彩自動輪換」切換同全 App 多動畫聯動流暢度（`AppTransitionScheduler`、`RepaintBoundary`）；並為字幕同彈幕加入 5 項翻譯提速（`2B` 快車道、8 句微塊、局部 JSON 救援同互動連接池，`promptRevision = 11` 保留快取）。
- **3.13.4** — 修復 UP 主個人頁切換按鈕撞譯（釘住 10 語 `'主页'`／`'动态'`／`'投稿'` 短譯並令 Tab 列同 `UserInfoCard` 即時刷新）；全面清查並補接過去多版本逾 17 個檔案嘅未譯文字入 AI 翻譯；新增 Android 手機橫置全量適配（預設開啟同一次性遷移、緊湊 `52px` 懸浮底欄同 `36px` 頂列、動態頁左邊 UP 主欄、我的頁橫置雙欄抬頭）；並令全平台（手機直／橫屏、平板、Windows、Linux）頂部操作列同底部氣泡同步拋物線收埋／展開（`promptRevision = 11` 保留快取）。
- **3.13.5** — 新增按需下載嘅拉丁維文（`ug-Latn`，ULY 2008、LTR 非鏡像同標準大小寫）並將傳統蒙文（`mn-Mong` 詞典同 `Noto Sans Mongolian` 字體，省約 689 KB）改成按需下載包，點選即彈出流暢進度條直下視窗（多源＋SHA-256 校驗），設定頁底新增刪除管理區（用緊不可刪）；同時落地毛玻璃 Batch 1–2（`GlassSurface`、三檔強度、OLED 適配與 `BackdropGroup` 覆蓋首頁、底欄、側欄、動態、我的、搜尋同 UP 主頁；`promptRevision = 11` 保留快取）。
- **3.13.6** — 完成毛玻璃 Batch 3–5：覆蓋彈層、底表、彈窗、選單、Toast、分段控制項（新增 `GlassAppBar`）、二級同設定頁（`extendBodyBehindAppBar` 同頂部留白）以及影音圖集沉浸 HUD（`AppBarAni` 隱藏時零模糊、`QualityDowngradeBubble`、`AudioPage` 封面背景毛玻璃同 `GalleryViewer` 膠囊計數器；`promptRevision = 11` 保留快取）。
- **3.13.7** — 重構首頁頂欄三段式「搜尋欄縮圓 → 三鈕合併置中 → 一齊縮小收合」動效（展開反向）；大改全站毛玻璃至真正通透透光（降低不透明度、提高模糊度、透光底欄／Toast／選單／播放器 HUD）；並新增按需下載英文（肖伯納字母 `en-Shaw`）純 Dart 轉寫器同 `Noto Sans Shavian` 字體（`en_shaw_pack.zip`，SHA-256 校驗，底部可刪；`promptRevision = 11` 保留快取）。
- **3.13.8** — 緊急修復搜尋頁 `SearchPage` 搜尋框消失同輸入睇唔到嘅嚴重問題（改用 `GlassAppBar` 約束高度並寫明文字樣式）；並徹底重構首頁頂欄收展動畫為絲滑連續編舞（540/580ms、對稱向內收縮零折返、頭像唔會窒兩次、`RepaintBoundary` 同 `Visibility` 常駐防掉幀，寬螢幕即時收合；`promptRevision = 11` 保留快取）。
- **3.13.9** — 將首頁頂欄收合／展開統一成一個連貫同步動作（沿用 `540/580ms` 時間窗口，用圓滑 `easeInOutSine` 一邊縮搜尋欄、一邊同緊貼右側嘅通知／頭像一齊向左上斜滑縮小上提，展開同步反向）；並修復由首頁入 `SearchPage` 空輸入框首次彈鍵盤時游標唔見嘅 Hero 衝突問題（靜態 `flightShuttleBuilder`＋轉場後延遲聚焦＋顯式游標樣式；`promptRevision = 11` 保留快取）。
- **3.13.10** — 移除首頁已登入頭像外圍白框，並放大到同隔離通知按鈕完全一樣大（豎屏 `42×42`／平板桌面 `38×38`／手機橫置 `36×36`）；同時加快首頁頂欄收展動效（`280/300ms`、減弱 `150/165ms`），收合同展開都快過下面三個氣泡（`360/390ms`；`promptRevision = 11` 保留快取）。
- **3.13.11** — 全平台全形態（Windows／Linux／Android 平板／手機直橫屏）首頁頂欄加入同底部氣泡一致嘅拋物線引力非對稱收展曲線（`280/300ms`），升級第三代水晶清透毛玻璃（透明度 `0.10–0.22`、更透光底欄／Toast／HUD），並確認已登入頭像同通知按鈕面積完全一樣大（`42/38/36`；`promptRevision = 11` 保留快取）。
- **3.13.12** — 完成全站毛玻璃清查，將原本透明嘅覆層（播放器上下條 `AppBarAni`、相簿頁碼、音訊控制區同背景、動態頁頂板、我的頁頂板、彈窗遮罩）全部還原返純透明，只喺原本實色嘅元件保留水晶毛玻璃；同時還原 Android 手機播放頁同直播間原版橫置自動全屏行為，唔再用平板分欄，只喺原本得直屏嘅瀏覽頁保留橫置適配（`promptRevision = 11` 保留快取）。
- **3.13.13** — 修復 Android 手機首頁／動態／我的橫置唔到嘅 5 處鎖方向問題（包括畫中畫感測器誤鎖、離開播放頁即時解鎖），同時保留影片同直播間原版橫置自動全屏；補返動態頁同我的頁實色頂欄毛玻璃（透明覆層維持純透明），並將 Release Note 恢復用英文寫（`promptRevision = 11` 保留快取）。
- **3.13.14** — 全平台橫屏／寬屏首頁頂欄分頁條會隨左上三個圓形按鈕收合同步向左移到正中、展開時向右返原位（`layoutWideTopBar`）；同時修復聽視頻換線後進度條唔郁／暫停鍵失效，同埋右下角總時長永久消失兩大 Bug（`promptRevision = 11` 保留快取）。
- **3.13.15** — 將圖片縮略圖（`ImageGridView`）嘅「長圖」角標由右下角移到右上角，並加咗闊度限制同單行省略，避免翻譯後嘅長字（例如日文 `長い画像`）同左下角翻譯掣重疊（`promptRevision = 11` 保留快取）。
- **3.13.16** — 全面合併上游 PiliNara 同 PiliPlus 全部 A 類穩定性修復（24 項）：Akamai 分段拉流修復、UPOS 顯式連接埠支援、WBI 過期/失敗快取修復、刷新 token 同步更新 `csrf`、`onCloseAll` 同 `exitDesktopPip` 清理優化、Linux `xdg-open` 分離啟動同 Wayland 白屏修復、播放器空安全同遲到播放地址防護、下載 200 無視 Range 重下、動態分頁防無限迴圈、收到的讚同推薦首次失敗重試、`replyCast` 補齊 `memberV2` 等（`promptRevision = 11` 保留快取）。
- **3.13.17** — 合併上游 PiliPlus B1、B2、C1、C2 四批改進（24 項）：彈窗關閉搶回 `playOwner`、`isPipMode` 必填、直播表情權限、大圖載入進度開關、搜尋結束日期解鎖、番劇乾淨分享連結、動態 `app_logo.png` 防呆、直播粉絲團掣、iOS `PingFang SC` 回退、投幣閃電修正、無障礙與手勢優化、gRPC `UpdateAck`／`GetTotalUnread`、`dimension` 必填、19 檔重載回頂、`dlna_dart 0.1.4`、Linux AppStream、`PlayerBar` 重構同 42 檔 `ThemeExt.bold` 字重對齊（`promptRevision = 11` 保留快取）。
- **3.13.18** — 根因修復「聽視頻」雙音頻重疊、播放／暫停無效同強制轉備線：進入 `/audio` 期間完全掛起 `PlPlayerController`、`MediaProxy` 按 `video`/`audio` 分開連線避免互殺、`BiliDroid`／`noReferer` 唔再誤加 `Referer` 致 403、`stream-lavf-o` 改用 `setProperty`（含 Akamai `request_size=4194304`）、過濾選項報錯、`playOrPause()` 改用明確 `play()`/`pause()`（`promptRevision = 11` 保留快取）。
- **3.13.19** — 修復 GitHub Issue #19（Windows 桌面搜尋頁）：`SimpleScaffold` 限制 `appBar` 高度防止鋪滿視窗食點擊、無邊框視窗補 `24px` 頂部安全距離免被 `DragToMoveArea` 遮住、搜尋膠囊成粒可點擊聚焦，並新增桌面 `Ctrl+K`（macOS `Cmd+K`）快捷搜尋（`promptRevision = 11` 保留快取）。
- **3.13.20** — 修復影片黑屏氣泡／降畫質氣泡同發送彈幕轉圈動畫對比度（深色微染毛玻璃配白字與亮色轉圈），新增「特定術語統一翻譯」設定（預設開啟，統一「IP屬地」口徑），並將 IP 屬地簡化為簡稱（香港、澳門、台灣、美國、英國等，`promptRevision = 11` 保留快取）。
- **3.13.21** — 全 159 語標點全面大修：修復拉丁維文（`ug-Latn`）隔音符同逗號全角顯示問題（改用半角 `'` 同半角標點，重建 `uey_to_uly_pack.json.gz`），新增覆蓋 159 語嘅 `punctuation_normalizer.dart`，原地修復舊快取（`promptRevision = 11` 保留）並清除 UI 硬編碼中文標點拼接。
- **3.13.22** — 修復偶發更新彈窗異常：移除說明下方多餘嘅 commit 跳轉文字，修復 302 兜底時右下角 `Github` 按鈕無反應（統一跳去 Release 頁面），並免配額拉取更新說明（`promptRevision = 11` 保留）。
- **3.13.23** — 修復 UP 主個人主頁翻譯後頭部被遮擋：界面譯文異步到達令頭部變高之後，pinned 頂欄冇重新量度展開高度，令最底「充電／大航海」兩行俾分頁條遮走一截；而家 delegate 重建時會重新量度展開高度並訂閱翻譯版本（`promptRevision = 11` 保留）。
- **3.13.24** — 內建蕭伯納字母（`en-Shaw`）轉寫引擎全面升級對齊 shavian-transliteratar v1.0.0：修正通用美式拼寫（r 化元音合字例如 `car` → 𐑒𐑸、LOT 元音 𐑪、`and` 詞符 𐑯），同時支援 ReadLex（預設）同通用美式兩套標準；喺 AI 翻譯設定頁揀咗蕭伯納字母嗰陣，應用語言選項下面會以流暢展開／收合動效顯示 ReadLex／通用美式滑塊（`promptRevision = 11` 保留）。
- **3.13.25** — 修復色彩輪換期間偶發嘅底色卡住問題：淺色模式下主框架最底層背景偶爾變成某種實色主題色（例如深綠色）兼且一直卡到下次換色先恢復。底層背景改由純色圖層直接畫出，兼包喺隨背景色同輪換代次換 key 嘅獨立重繪邊界入面，每次換色都建一層全新圖層；內層用透明 Material 保留 Ink 水波紋效果。
- **3.13.26** — 修復字幕翻譯偶發變成程式碼幻覺或者無限重複：新增統一退化檢測（粘連重複、程式碼幻覺評分、異常長度爆炸）、串流提前中止同 `9B` 升級重試，微批 JSON 拒收壞槽位，`verifierVersion` 升到 `3` 自動重驗舊快取（保留 `promptRevision = 11`）。
- **3.13.27** — 新增全站圖片同封面 HDR 同動態相片相容（統一左上角角標、灰變橙點擊播、Android 14+ 硬體 HDR、上傳保留原圖、外觀設定預設淨係大圖探測省流量），並新增毛玻璃未讀氣泡同仿 QQ 拖曳爆破級聯已讀（保留 `promptRevision = 11`）。
- **3.13.28** — 精修可拖曳毛玻璃未讀氣泡：改為全態純圓形同精簡邊框質感，修復右上角定位唔再遮住通知鐘仔同唔會被圓殼裁剪，升級 1:1 跟手拖曳、彈簧回彈同仿 QQ 靈動破泡效果（保留 `promptRevision = 11`）。
- **3.13.29** — 新增 Android／Windows／Linux 三端官方快取遷移（Android 啟動自動申請 Shizuku、SAF 同公共目錄匯入、桌面端免權限識別並跳過 9 位元組檔頭、可勾選預覽清單、線上重建關聯同已下架離線歸檔），並將圓形未讀氣泡收至通知同訊息分類圓圈入面、圖示右上角（保留 `promptRevision = 11`）。
- **3.13.30** — 快取頁右上角官方快取匯入改為自動偵測比對流程（按影片／音訊分頁比對、缺失清單預設全選加左上角全選／左下取消／右下確定、淨係讀取失敗先至彈三種手動方式），並為全站彈窗加入流暢展開／收合動效同毛玻璃質感（保留 `promptRevision = 11`）。
- **3.13.31** — 修復 Android 端 Shizuku 偵測唔到嘅問題（補齊 `ShizukuProvider`、加強權限錯誤上報同雙路徑掃描）；移除入快取頁自動偵測同三掣「不再提示」彈窗；修復刪資料夾入面快取影片唔即時刷新嘅問題，並為快取影片／音訊真刪加入流暢收合消失動效（本地下載照舊保留紀錄）；重構三點選單為唔遮按鈕嘅真毛玻璃動效選單，並補齊彈窗／選單 AI 翻譯即時刷新（保留 `promptRevision = 11`）。

## 繼承功能清單（來自 PiliNara / PiliPlus）

以下全部繼承自 PiliNara（再向上追溯到 PiliPlus）；PiliBabel 喺上面加咗一層 AI 翻譯。

**介面同平台適配**
- [x] 按平台改套件名，多個客戶端可以共存（PiliBabel 可以同 PiliNara 一齊裝）
- [x] 修好小米 HyperOS 小窗下 Flutter 渲染異常（[#161086](https://github.com/flutter/flutter/issues/161086)，經 [venera#467](https://github.com/venera-app/venera/pull/467)）；Android 預測性返回動畫
- [x] 「我嘅」卡片次序 / 數量可以自訂；歷史卡片預覽同「稍後再看」分區
- [x] 側邊欄自動切換同觸發寬度可調；長㩒 / 右鍵複製圖片；MD3E 風格大改版

**字型系統** —— 統一匯入池 + 內容雜湊去重，彈幕字型併入同一個池，`loadFontFromList` 支援 ttc，純 ASCII 雜湊字族名。

**播放、小窗同畫質** —— 應用內小窗（拖動、縮放、SponsorBlock 跳過、自動系統 PIP、直播自救條），併發音訊播放，應用內音量最高 200%，自訂影片 CDN 網域同地區節點選擇（帶延遲測速），半屏 / 全屏獨立預設畫質，上滑鎖定倍速，平板鍵盤控制，直播 SuperChat 時間戳，直播粉絲親密度心跳。

**字幕、AI 同離線** —— 雙語字幕（副字幕樣式獨立），AI 字幕分析（自訂 OpenAI 相容接口、時間戳跳轉、模板、對話持久化、冇字幕軟回退），WEBVTT/SRT 匯出，離線快取雙視圖（資料夾管理 + 中繼資料持久化），匯出下載去公共 Download 目錄（Android）。

**彈幕同封鎖** —— 合併彈幕增強縮放（[Pakku.js](https://github.com/xmcp/pakku.js) 風格），清單式視覺化正則封鎖（可匯入匯出），SponsorBlock 跳入片段，高斯核高能進度條。

**推薦 / 動態 / 評論過濾** —— 標題 / UP / 分區關鍵詞、時長、播放量、讚好率、已關注 UP 豁免、未授權 / 充電專屬過濾、共享白名單、帶貨 / 未授權動態、UP 自己嘅評論同置頂評論豁免、App+Web 合併資訊流模式。

**動態、搜尋同用戶資訊** —— UP 主備註，備註替換暱稱（覆蓋 13 處名字位），樓中樓獨立排序，本地關鍵詞搜尋過濾，b23.tv 短鏈跳轉，充電專屬徽章，隱藏推薦理由開關，硬幣經驗顯示。

**直播增強** —— 粉絲勳章佩戴面板，DLNA 投放優先 HLS，SuperChat 時間顯示，小窗底部自救控制列。

**系統整合同桌面端** —— Windows SMTC，Linux MPRIS（`audio_service_mpris`），重寫嘅音訊焦點處理。

<details>
<summary>完整原始功能清單（照搬自 PiliNara，㩒開睇）</summary>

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

PiliBabel 係個人興趣專案，**只供學習同測試**；請喺下載之後 **24 小時內**刪咗佢。

- PiliBabel 係**非官方第三方**客戶端，**同 bilibili 冇隸屬、認可或者贊助關係**。
- 所有接口都係由官方公開接口攞返嚟，**唔會提供任何破解、越權或者繞過付費牆嘅內容**。
- **AI 翻譯行喺第三方模型接口上面。** 預設係 B 站自己嘅免費公網 Index-Translate 服務；如果你轉去自備 API，就係你所設定嗰個接口。翻譯質素同合規性由用戶同佢揀嘅模型服務商負責；本專案**唔會託管任何模型、亦都唔會提供任何 API Key**。
- 請尊重版權同 B 站用戶協議，合理使用。

向以下開源專案嘅作者致敬：
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) —— PiliBabel 嘅直接上游
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) —— 內置引擎所呼叫嘅開源翻譯模型家族

如果任何內容侵犯咗你嘅權益，請聯絡我哋刪除。

<br/>

## 開源協議

PiliBabel 採用 **GNU General Public License v3.0（GPL-3.0）** —— 同 PiliNara、PiliPlus、PiliPala 一樣。作為衍生作品，**PiliBabel 都必須以 GPL-3.0 散佈**：你可以自由使用、研究、分享同修改，但一定要保留同樣嘅協議、版權聲明同本協議文本。詳見 [`LICENSE`](./LICENSE)。

第三方組件（各種 Flutter 套件、[`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect)、[`media-kit`](https://github.com/media-kit/media-kit)、[`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer)、[`dio`](https://pub.dev/packages/dio) 等等）照舊跟返各自嘅協議。

內嵌嘅**霞鶩文楷**另行以 **SIL Open Font License 1.1** 授權，其授權文本隨 App 一併分發，喺 `assets/fonts/LXGWWenKai-OFL.txt`。

<br/>

## 致謝

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) —— B 站開源嘅翻譯模型家族，亦係內置引擎背後嗰個免費公網接口
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai)（霞鶩文楷）—— App 內嵌嘅開源中文字體，採 SIL Open Font License 1.1 授權
- 仲有更多
- 靈感嚟自 B 站官方嘅「AI 介面翻譯」。
<br/>

---

> **文件語言說明。** 呢份 README 同佢嘅譯本都係喺 AI 翻譯工具協助下撰寫同維護；如果各語言講法有出入，以英文版為準。
