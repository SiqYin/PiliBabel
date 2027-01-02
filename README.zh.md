> **聲明**：未經許可分發 PiliBabel 安裝包屬侵權行為。請只從官方 [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases) 下載。完整聲明見 [STATEMENT.md](STATEMENT.md)。

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <p><sub><i>標誌寓意：以抽象前衛的銳鋒刃尖構築五層螺旋上升的巴別塔，象徵多元語言如光軌般盤旋匯聚、打破隔閡。</i></sub></p>
    <h1>PiliBabel</h1>
    <p><b>具備 AI 翻譯功能的第三方嗶哩嗶哩（Bilibili）客戶端。</b></p>
    <p>巴別塔 —— 打破語言的高牆，讓每個人都能用屬於自己的語言享受 Bilibili。</p>
    <p>將 bilibili 官方支援的 151 種語言，再加上官方未收錄的 7 種 —— 繁體中文、簡體吳語、繁體吳語、臺灣閩南語、壯語與 Tâi-gí —— 整合成一份清單。</p>
    <p>內建 B 站官方免費翻譯模型，裝好即用，無需 API Key。</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <b>中文</b> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_zh_home.jpg" width="32%" alt="首頁" />
    <img src="assets/screenshots/readme_zh_dynamics.jpg" width="32%" alt="動態" />
    <img src="assets/screenshots/readme_zh_mine.jpg" width="32%" alt="我的" />
</div>

<br/>

> **免責聲明。** PiliBabel 是一個**非官方、開源、第三方**客戶端，**與 bilibili 官方無任何隸屬、認可或贊助關係**。所有介面均取自官方公開介面，**不提供任何破解、越權或繞過付費的內容**。請完整閱讀 [免責聲明](#免責聲明) 與 [開源協議](#開源協議) 兩節。

## PiliBabel 是什麼？

PiliBabel 是**建立在 [PiliNara](https://github.com/Starfallan/PiliNara) 之上的獨立第三方分支**，完整繼承了 PiliNara 所繼承的一切：

```
bilibili（官方公開介面）
        ▲
   PiliPala / PiliPalaX        — 最初的專案
        ▲
   PiliPlus                    — 活躍分支
        ▲
   PiliNara                    — PiliPlus 的分支（個人改動）
        ▲
   PiliBabel  ← 你在這裡        — PiliNara 的分支
```

PiliBabel **保留 PiliNara / PiliPlus 的全部功能**（見文末[繼承功能清單](#繼承功能清單來自-pilinara--piliplus)），並加上了上游都沒有的兩項核心能力：

> **AI 介面與內容翻譯** —— 整個應用（介面文案、影片標題、UP 主名字、評論、動態、資訊流，乃至直播彈幕）都用**你選擇的語言**呈現。

而且從 1.0 起，這件事**開箱即用**：翻譯模型是**內建**的。B 站開源了自己的翻譯模型家族 [Index-Translate](https://github.com/bilibili/Index-Translate)，並提供免費的公網介面；PiliBabel 預設就指向它，所以**裝好打開就能翻譯** —— 不用註冊、不用金鑰、不花錢。如果你更想用自己的模型，自備 API 的入口一直都在，一步之遙。

> **耳機音畫同步，真的對得上** —— 戴藍牙或有線耳機看影片，聲音不會再落後畫面。官方 APP 本來就做得到，PiliNara 與 PiliPlus 開箱卻做不到。PiliBabel 現在預設向 mpv 要 **AudioTrack**，它與官方客戶端一樣是**實測**音訊輸出延遲；而原本預設的 **OpenSL ES** 只是**估算**。

## 主要特性

- **耳機音訊不再延遲。** 播放器預設改用 mpv 的 **AudioTrack** 後端（順序為 `audiotrack,aaudio,opensles`），不再用 **OpenSL ES**。AudioTrack 上報的是**實測**延遲（讀取已播出幀數與裝置呈現時間戳），這正是 B 站官方 APP 與 Android 內建 `MediaSync` 讓畫面與聲音對齊的做法；OpenSL ES 只是**估算**，藍牙耳機上音訊時鐘會偏，畫面就被提前呈現。實測下來延遲基本消失。隨時可在 設定 → 影片 → 音訊輸出裝置 調整順序。

- **翻譯覆蓋全應用。** 導覽列、影片卡片、詳情頁、評論、動態，以及「我的 / 收藏 / 歷史 / 訊息 / 搜尋」各介面 —— 全域替換覆蓋 **約 1650+ 條介面文案**，加上標題、UP 主名字、播放資料這類動態內容。
- **兩種引擎，一個開關。** *內建*（預設）走 B 站官方 **Index-Translate** 免費介面（支援 `自動 / 2B / 9B / 35B` 檔位，`自動` 預設直連高速 `Index-Translate-2B`，內建會話級熔斷與首錯即刻 `2B` 救援），無需任何設定；*自備 API* 保留原有行為，可指向任意 OpenAI 相容的 `/chat/completions` 介面，填自己的位址 / 金鑰 / 模型。AI 影片總結與 AI 翻譯**各自獨立**設定，都收在同一個「**AI 功能**」頁裡。
- **一份語言清單，兩個引擎共用。** 目標語言清單不按引擎拆分，選哪個引擎都是同一份清單。它把 B 站官方模型的 **151 種語言**與官方清單未收錄的 **7 種（繁體中文、簡體吳語、繁體吳語、臺灣閩南語、壯語、Tâi-gí）** 合併在一起。地區與字形變體**各佔一條、不合併** —— 摩洛哥 / 埃及 / 納吉迪 / 黎凡特阿拉伯語是各自獨立的選項，塞爾維亞語、烏茲別克語、烏爾都語的西里爾 / 拉丁字形同理。
- **如實標註覆蓋範圍。** 官方清單內的語言由 B 站模型負責；清單外的少數幾種（繁體中文，以及 B 站未收錄的上述漢語方言與少數民族語言）依然出現在清單裡，但會標註出來，讓你一眼知道想要更好的效果可能需要自備模型。
- **翻譯一次，永久固定。** 每條原文**只翻譯一次**，結果本地持久化，重進介面**不會重翻** —— 與官方客戶端同一原則，譯文穩定、可預期。
- **逐條評論的「原文 ⇄ 譯文」切換**（一個小圖示，不是一個中文詞）。`@某人 / [表情] / #話題# / 連結` 會作為整體保留，**含超連結的評論照樣翻譯，且連結依然可點**。
- **彈幕翻譯** —— 播放器右上角控制列裡的獨立開關，**預設關閉**，開啟前有一次內容本身也會被翻譯的確認。開啟後，播放頭之前的彈幕會按 **約 15 秒一批**提前預熱翻譯（跳到中間也能正確從該處開始，而不是從頭），通常彈幕飄到眼前時譯文已經就緒。
- **思考模式開關**（`enable_thinking`）用於在品質與速度之間取捨，設定頁另有「**測試翻譯**」與**清空快取**兩個按鈕。
- **切換語言夠快**：分批請求 + 限流併發 + 持久快取；切換語言時當前介面強制重建一次，不會讓你對著未翻譯的文字發愣。關閉 AI 翻譯會把整個介面恢復原文，並且**完全不發任何請求**。
- **首次啟動引導。** 第一次打開應用時會彈出一個英文對話框，詢問是否開啟翻譯。同意後會：開啟翻譯、選中內建模型、跳到 AI 設定頁，並立刻問你想要哪種語言 —— 新使用者兩次點擊就能從「剛裝好」到「已經翻譯好」。
- **為你真正在看的遊戲與企劃準備的術語表。** 20 個詞表涵蓋原神、崩壞：星穹鐵道、絕區零、鳴潮、崩壞3、明日方舟、蔚藍檔案、勝利女神：妮姬、賽馬娘、BanG Dream!、重返未來 1999、異環、hololive、NIJISANJI、偶像大師、白銀之城、星布谷地、崩壞：因緣精靈、藍色星原：旅謠、無限大（Ananta） —— 每個五種語言，內嵌 34,600 條以上。短名、多段名字、以及埋在句子中間的術語都會解析成官方譯名；每個詞表都有獨立開關，不看的作品可以直接關掉。
- **官方 AI 原聲翻譯會跟著介面語言走。** 當稿件帶有 B 站自己的 AI 配音聲軌、且其中有與介面語言一致的一軌時會自動選中；沒有就維持原聲。
- **搜尋也會說你的語言。** 「大家都在搜」與「搜尋發現」都接入翻譯，每條熱搜給兩行，譯文不會被截斷。
- **更新彈窗讀得懂了。** 更新說明原本是 GitHub Release 的 Markdown 原文，App 會去掉排版符號，讓你讀到平順的句子，並以最高優先順序翻譯，彈窗不會再以中文開場。
- **全球可播放。** PiliBabel 會優先選用 B 站按 IP 就近下發的海外線路（全球 **Akamai**、`mirror*ov`、`cn-hk-eq-bcache`），而不是把你釘在中國大陸（阿里雲/深圳）節點上 —— 大陸以外的使用者不再出現「聲音在走、畫面卡住」。當然，你也可以在設定裡手動指定 CDN。
- **Material You 風格的「主題與色彩」。** 淺色 / 深色 / 跟隨系統改用三張**即時預覽卡**來挑 —— 每張卡都用該模式實際會套用的配色，先把迷你介面畫給你看（「跟隨系統」那張是左上淺色、右下深色的對角拼接）。下方是**動態取色**（支援的裝置會跟著系統桌布取色）、**高對比度深色**（純黑介面，夜間更護眼）與**播放頁固定深色**。色彩那一半保留完整的 FlexScheme 調色板 —— **19 種色相**之外還多一個獨立的「**調色板風格**」，決定同一色相下所有容器色怎麼衍生，與你挑哪個色相互不干擾。
- **內建霞鶩文楷。** App 直接內嵌**霞鶩文楷（LXGW WenKai）**，而且是**預設字體** —— 裝完就有，不用自己去字體清單裡翻。介面與彈幕都適用。當然還是可以改回系統字體、挑選系統上任何已安裝字體，或匯入自己的 `.ttf` / `.otf` / `.ttc`；升級前你若明確選過別的字體，會原樣保留。字重與字級照樣可調。

## 離線音訊快取與下載到本機（PiliBabel 獨有）

上游 PiliNara / PiliPlus 沒有的兩個能力，也是這個 fork 的主要理由。

### 音訊快取（只快取音軌）

- 影片播放頁右上角選單裡，「音訊快取」就在「影片快取」下面；聽影片頁頂欄在排序 / 定時關閉 / 更多三個按鈕左邊也有一個「音訊快取」按鈕。
- 音質檔位可選：Hi-Res 無損、杜比全景聲、192K、132K、64K，和影片畫質用同一份預設清單。
- 檔案按原始容器寫入（`m4a` / `mp3` / `flac` / `wav` / `aac` / `ogg`），不轉碼。
- 快取頁分成「已快取影片」/「已快取音訊」兩個模組，並記住你上次停在哪個模組。
- 點已快取的音訊項目直接進音訊播放器，支援單筆刪除與批次刪除。

### 下載到本機資料夾

- 「下載到本機」是影片播放頁選單裡的獨立一項，就在「音訊快取」下面——在 App 內快取和存進自己的資料夾是兩個不同動作。
- 點開先選「下載影片」還是「下載音訊」，再選畫質 / 音質。
- 資料夾用系統檔案管理器選（設定 →「下載到本機位置」），隨時可換可清；還沒設定過就直接彈出選擇器。
- 影片走單一封裝流（`fnval=1`），落盤就是任何播放器都開得了的 MP4。
- 音訊保持原始格式，和 App 內快取一致。
- 檔案按影片標題命名，同名不會覆蓋既有下載。

## 兩種翻譯引擎

| | 內建（預設） | 自備 API |
|---|---|---|
| 模型 | B 站 **Index-Translate**（`自動 / 2B / 9B / 35B`） | 任意 OpenAI 相容模型 |
| 介面 | `index-translate.bilibili.com/v1` | 你自己的位址 |
| API Key | **不需要** | 你自己的 |
| 花費 | 免費 | 取決於你的服務商 |
| 請求方式 | 微批 JSON（可見 6／預熱 8）＋4 路單條回退 | 批次（每次 ≤ 16 條） |
| 額外語言 | — | 你的模型會的任何語言 |

**內建引擎的微批 JSON 策略。** Index-Translate 是翻譯**專精**模型，PiliBabel 在此引擎上採用精簡 JSON 微批（可見 6 條／預熱 8 條／請求），大幅降低往返開銷。若回傳格式異常，僅對異常槽位補翻並自動以 4 路併發回退單條模板。`自動` 模式下實時介面直連高速 `Index-Translate-2B`，非 `2B` 檔位首遇瞬時故障即刻切回 `2B` 救援。

**從 0.3.x 升級上來。** 你自己配的 API —— 介面位址、金鑰、模型 —— **原樣保留，不會被改動**。引擎選擇預設落到內建模型，所以升級後第一次打開會使用 B 站的免費模型；到 *設定 → AI → AI 功能 → 翻譯引擎* 切回「自備 API」，即可立刻回到你原來的設定。

## AI 介面翻譯的實作（技術細節）

本倉庫**沒有任何 i18n / ARB 資源層** —— 介面文案全是硬編碼中文。PiliBabel 沒有重寫每個 widget，而是加了一層薄薄的翻譯層：

1. **全域取詞包裝。** `lib/services/ui_translate/` 對外暴露頂層函式 `uiTx(String src)`，原先寫 `Text('中文')` 的地方改成 `Text(uiTx('中文'))`。這步由**腳本化 codemod** 全專案鋪開（`tool/ui_translate_*.py`）—— 約 **223 個檔案 / 1650+ 條文案** —— 並自動去掉因此失效的 `const`（含 `const X<T>(...)` 這類泛型與 `const Positioned.fill(...)` 這類點號呼叫），把 `static const` 的列表/映射宣告改成 `static final`。
2. **`GetxService` 核心**（`ui_translate_service.dart`）：
   - 一份持久化的**原文 → 譯文**快取（落在 GetStorage），每條只翻一次、之後永久複用；
   - `tx()` 先讀一次 `RxInt revision`，再決定：未開啟 → 傳回原文；目標語言是**簡體中文（`zh-CN`）** → 直接傳回原文、**不發請求**（B 站內容絕大多數本就是簡體）。其它任何目標 —— 包括繁體中文、粵語、吳語、閩南語 —— 都會走引擎翻譯；**光看是否屬於中文家族並不足以跳過翻譯**。接著查快取，未命中則**入隊**；
   - 入隊文案由**連續流水線 Worker 池**與四級有界 LIFO 佇列（`urgent` ↔ 主可見上限 96 > 次可見暱稱上限 96 > 預熱上限 300、最多佔 3 路）消化，配合 `250ms` 週期節流刷新 `revision`，並以髒標記 `4s` 防抖與切後台強制落盤。批次與併發跟隨引擎：內建模型**可見 6／預熱 8 條微批**，自備 API **每次 ≤ 16 條、併發 ≤ 10**。
3. **引擎解析。** `TranslateProvider`（`builtin` / `custom`）決定傳輸層用哪一套位址、金鑰與模型；除此之外兩個引擎共用同一條程式路徑、同一份語言清單 —— 所以切換引擎只是一個設定項，**不會變成兩套功能**。
4. **傳輸層**沿用與 AI 影片總結一致的、已驗證可用的**串流**通道 —— `AiChatService.streamChat` → `{base}/chat/completions`，帶 `stream: true`（相容只支援串流的閘道）—— 並擴展出翻譯**獨立**的 `apiUrl` / `apiKey` / `model` 與 `enable_thinking` 開關。該改動**向後相容**，影片總結不受影響。
5. **含佔位符的整句**走 `uiTxP(template, args)`：把帶 `{0}`/`{1}` 的整句作為一個穩定 key 送翻譯（提示詞要求模型保留佔位符），再把參數回填 —— `"共 {0} 條"` 這類句子因此不會把動態部分譯壞。
6. **語言表**（`app_language.dart`）：每個 `AppLanguage` 帶顯示用的自稱、編碼字形/地區規範的 `toModel` 提示詞串，以及一條「B 站官方清單是否覆蓋」的標記。字形硬約束（簡繁）與方言一致性要求**只經提示詞**傳給模型，客戶端之後再做一遍確定性的字形正規化兜底。
7. **評論**走 `uiTxComment(text, id)`，把 `@ / [表情] / #話題# / 連結` 作為完整 token 保留；帶連結的富文字分段照樣翻譯，同時保住連結辨識；每條評論的 id 集合驅動「原文 ⇄ 譯文」切換。
8. **彈幕**（`danmaku/view.dart`）：開關打開後，預譯任務以 `3s` 步長＋`100ms` 桶完整掃描 `[播放頭, 播放頭 + 15 秒]`，並透過物理隔離的後台連線池（`6` 連線＋`AsyncSemaphore` 限流）非同步預譯；活體彈幕渲染與原位換文改走唯讀同步 `txCachedOnly` 查表，絕不污染主介面翻譯佇列。
9. **儲存鍵**：`uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`。**設定介面**：一個統一的第一級頁「AI 功能」（`lib/pages/setting/ui_translate/`），影片總結與介面翻譯各自獨立成塊。

**全球 CDN（`VideoUtils.getCdnUrl`）。** 直鏈是簽過名的，改寫主機名會被 403 拒絕 —— 所以**播放側絕不改寫主機**。PiliBabel 直接採用 B 站按客戶端 IP 就近下發的位址；當候選清單裡本來就有海外線路（`*.akamaized.net`、`mirror(cos|ali|hw)ov`、`cn-hk-eq-bcache`）時優先選它。下載側因為換主機是安全的，會額外優先 Akamai 全球邊緣，並在某條線路卡住或拒絕續傳時輪換到下一條已簽名候選。裸 `/v/resource` 的 P2P 直鏈仍回退到既有中轉，避免 404。

**設計取捨 / 已知限制。** 因為是在原地包裝字串、而不是抽取成資源，少數非 `Text` 的字串參數與部分富文字分段仍在逐步補齊。那些**兼作邏輯鍵**的字串（用 `==` 比較、當作 `簡介` 這類標籤名、或用於 switch 的列舉標籤）**刻意不做**統一包裝，以免改壞行為。彈幕翻譯是在滾動畫布上的盡力而為 —— 彈幕極密時可能先看到原文、隨後才變成譯文。翻譯需要網路；沒有網路時非中文目標自然不生效。內建介面是 B 站營運的免費公共服務，若被限流或不可用，應用會明確提示，你可以切到自備 API。

## 建置與驗證

建置方式與 PiliNara / PiliPlus 完全一致：打補丁的 Flutter SDK + 打補丁的 `material_ui` / `cupertino_ui` 套件，經由 `lib/scripts/patch.ps1` 與 `lib/scripts/build.ps1`。GitHub Actions 在每次推送時產出**除錯版 APK**（`.github/workflows/ui-translate-debug.yml`）；**推送 `v*` 標籤會自動建置並發佈 Android / Windows / Linux** 三端產物（`.github/workflows/release.yml`、`win_x64.yml`、`linux_x64.yml`）。

<br/>

## 平台支援
- [x] Android
- [ ] iOS
- [ ] 平板
- [x] Windows
- [x] Linux

PiliBabel 在 Releases 提供 **Android（APK）、Windows 與 Linux** 建置；本分支暫未打包 iOS / 平板。

<br/>

## 下載

從 **Releases** 取一個建置，或複製倉庫本地建置。

### Arch Linux

感謝 [@nlsdt](https://github.com/nlsdt) 打包（PiliNara 的配方同樣適用於 PiliBabel）。

```bash
sudo pacman -S pilinara      # 來自 Arch Linux CN 倉庫
paru -S pilinara-bin         # 或經 AUR：pilinara-bin（預編譯）/ pilinara（原始碼）
```

<br/>

## 更新記錄：2.6.x → 3.13.31

各階段更新摘要，逐項完整歷史見 `CHANGELOG.md`。

- **2.6.x–3.8.x** —— 離線音訊快取與本機下載、海外 CDN 與 gRPC 底座、自適應緩衝播放、多語遊戲／VTuber 術語庫、即時 AI 字幕與彈幕批量預譯，以及 RTL 介面鏡像。
- **3.9.x–3.10.21** —— 上游 PiliNara 同步、簡繁跨字體即時搜尋、跟隨系統語言、「聽視頻」與影片載入解耦、全屏佈局編輯器、線程化評論、未登入本地觀看記錄、離線傳統蒙文（`mn-Mong`）與純蒙文字體子集，以及無邊框視窗拖拽。
- **3.10.22–3.10.35** —— 同步 PiliNara 2.2.1 與 PiliPlus（真正可攜版 `PiliBabelData`、雙指雙擊開關彈幕、SponsorBlock `bsb.prts.cc`、列表編輯器篩選、`skip` 合併按鈕）、字幕逾時降級不卡播放、BV 優先單一稿件編號、譯文複製口徑一致，以及 `GlossaryMatcher` 重構（多候選語境消歧、2 字專名句中觸發、Ruby／Wiki 髒標記清理、搜尋詞反查與彈幕標題語境）。
- **3.11.0** —— 補強術語表匹配（來源側繁轉簡正規化、+64 個日常詞防誤觸、單片字幕／彈幕共享語境、字幕透傳影片標題），並完成三輪權威多語術語庫擴充（淨增 +8,818 字段、五語全齊 +5,685 至 31,014 / 34,663，覆蓋 20 款遊戲、內嵌 34,684 詞條，含 `ananta`、`genshin`、`wuwa`、`hi3`、`ak`、`ba` 100%、`bd` 100%、`zzz` 與 `imas`／`holo`／`niji`）。
- **3.11.1** —— 重構 `GlossaryMatcher` 效能：雙碼元前綴長度位掩碼索引、語境與術語單遍掃描、O(1) BMP 繁轉簡查找表與零分配熱路徑（建索引快 7.6× 至 ~260 ms、精確查表快 35×、資訊流／中英／字幕／彈幕掃描快 102×～660×、500 字長評論快 763× 至 5.8 ms；匹配結果 100% 一致且保留既有快取）。
- **3.11.2** —— 修復內置翻譯極慢與譯不出問題：新增內置模型檔位切換（`自動 / 2B / 9B / 35B`）與會話級自動熔斷降級（預設秒用 `Index-Translate-2B`，背景探測 `35B/9B`，瞬時 504／逾時自動回退）、低優先級預熱佇列分離與小窗口分片、`CancelToken` 真取消看門狗（`25s/75s`）、冷卻退避重試（`2s→300s`）、Keep-Alive 連線池與字幕 4 路併發回退（20 條熱波 `1.07s`／均值 `0.49s`、20 行字幕 `3.50s`，保留快取）。
- **3.11.3** —— 修復定時關閉彈窗連續顯示三個 `0分`（佔位符校驗、舊快取自癒與時長模板釘住）及底部按鈕截斷（`Wrap` 換行）；強化播放器右下角「音軌」切換按鈕（語音圖示＋標籤、高亮、勾選與切換保留進度），並於「設定 → AI 翻譯」改為預設音軌二選一（跟隨應用語言／原聲音軌，保留快取）。
- **3.11.4** —— 同步上游 PiliNara／PiliPlus：彈幕合併效能重構（倒排索引、列式 IPC、共享 Worker、離線解碼）、應用內畫中畫生命週期與引用計數清理、AI 助手多分 P 上下文與跨 P 時間戳跳轉、自動重新整理權杖與 Geetest4 驗證、SponsorBlock AIGC 分類／節點清單／毫秒跳過、可搜尋選擇器、熱門頁節流、直播間 TCP 防護／長按按讚／複製、CDN 與音量增益修復及桌面端修復（保留快取）。
- **3.11.5** —— 緊急熱修冷啟動白屏問題：修正 `LoginAccountAdapter` 的 Hive 欄位數量不符（`writeByte(6)` → `writeByte(5)`），加入無損 `account.hive` 自癒機制與嚴格預發佈更新過濾（保留快取）。
- **3.12.0** —— 重大 Material You（M3 Expressive）氣泡介面與全域動效重構（完整保留既有 Material You 色彩主題體系與全部功能）：預設開啟懸浮氣泡底欄並導入拋物線「無形牆」回彈收合／鏡像展開、單層統一 1:1 連續變形與像素級鎖定高亮指示器；新增「設定 → 佈局風格與動效」（PiliBabel／PiliPlus 原風格、完整／精簡／關閉、觸覺預覽）與首裝低配自動精簡氣泡彈窗；全站譯文版面擴展聯動 `Pref.videoTitleFull` 並修復截斷溢出、補齊手機／平板／桌面全平台氣泡側欄與響應式適配，並納入 `LoginAccountAdapter` 自癒與首頁搜尋列修復（保留快取）。
- **3.12.1** —— 根因修復更新檢查器多項缺陷：API 加入 `?per_page=10`（體積降至約 26 KB gzip）並放寬逾時至 `10s`；移除背景覆查誤關彈窗並加入在途去重；於 `HTTP 403/429` 限流時立即止損並改走免配額 `/releases/latest` 重定向回退；回前台節流縮至 `15 分鐘`；補齊語意化預發佈版本比較（保留快取）。
- **3.12.2** — 全面最佳化介面翻譯排程與吞吐（P0–P3）：將 700ms 尾隨防抖改為 `250ms` 真節流，並以連續流水線 Worker 池與四級有界 LIFO 佇列（標題／UI > 暱稱 > 預熱上限 3 路）取代整窗鎖；`auto` 實時介面直連高速 `Index-Translate-2B`（`10s` 逾時、`4s` 完整句探活、首錯即刻 `2B` 救援），新增內建微批 JSON（可見 6／預熱 8 條）與自動回退；推薦流與熱門流接入尾部及下一頁標題預譯；全站 201 處動態插值 `uiTx` 遷移至 `uiTxP` 並改為髒標記 `4s` 防抖與切後台落盤；新增評論／動態富文本合段佔位符翻譯、獨立 `interactive`（12）與 `background`（6）連線池、`AsyncSemaphore` 限流、`txCachedOnly` 唯讀彈幕查表、`3s` 步長預譯與增量分段入譯（快取保留）。
- **3.12.3** — 收尾翻譯最佳化並擴展二級頁面覆蓋：遷移最後 3 處跨行寫法的動態插值 `uiTx` 至 `uiTxP`（全站 `lib/` 清零）；修正 `_pumpWorkers()` 純預熱分支改用 `_effectivePrecacheBatchSize`；將低優先級尾部標題預譯擴展至搜尋結果（綜合／影片／專欄）、UP 主投稿、相關推薦與動態資訊流（保留中文搜尋不翻譯守衛與精確快取鍵）；將 `RichTextTranslationMerger` 擴展至動態轉發列表與專欄／圖文正文（保留程式碼區塊與 LaTeX 不翻譯）；同步更新 45 語 README 舊版技術架構段落與校驗腳本（`promptRevision = 11` 保留既有快取）。
- **3.12.4** — 介面細節翻新、切換動效最佳化與零白名單雙層安卓靈動島／即時活動適配：移除「主題與色彩」底部遺留舊版 `NavigationBar`；修復 `PiliBabel ⇄ PiliPlus` 雙向切換閃現卡頓（`BubbleSegmentedControl(alwaysAnimate: true)`＋延遲套用全域主題＋卡片圓角平滑變形）；將「佈局風格與動效」圖示更換為更直觀的 `Icons.dashboard_customize_outlined`（子項改用 `Icons.animation_rounded`）；新增首頁下拉刷新極速氣泡彈出與舊卡片下滑讓位動畫（第 0 幀即掛載不增耗時）；徹底重構網路不佳降畫質彈窗為統一 Material You 懸浮氣泡（可選毛玻璃、彈性進出、膠囊按鈕、10 秒進度條）；實作零白名單雙層安卓即時活動（Layer A 強化 `MediaSession` 譯文標題／`.jpg` 封面相容／倍速同步；Layer B 接入 Android 16+ 原生 `Notification.ProgressStyle` 顯示下載與後台字幕進度，舊版自動回退並於設定頁提供開關；`promptRevision = 11` 保留既有快取）。
- **3.12.5** — 統一 AI 影片總結入口（方案 A）：將 B 站官方免費 AI 總結（`/x/web-interface/view/conclusion/get`）與自訂 OpenAI 相容 AI 對話整合為預設開啟的影片 `AI` 統一入口，提供流暢 `BubbleSegmentedControl` 雙模式切換（`官方總結`／`AI 對話`）；未設定自訂 API 時自動預設顯示免費官方總結，全面補齊 `summary`／`title`／`content` 的 `uiTx` 多語翻譯、安全時間戳跳轉、複製與重新整理、登入及自訂接口引導卡片，並將設定頁合併收斂為單一「AI 影片總結」入口（`promptRevision = 11` 保留既有快取）。
- **3.13.0** — 全平台品牌圖示全面換新（`C5-5D`）：採用全新純白五層銳鋒新月螺旋巴別塔圖示，保留標誌性 `#000000 → #3A6DA2` 黑藍漸層，全面取代舊版橋洞塔與綠色 `P` 舊圖——涵蓋各端桌面封面圖示、Android 自適應向量與狀態列／靈動島通知圖示、Android／iOS 啟動頁、Windows `.ico`、macOS／Linux 托盤與安裝包圖示、動態頁左上角「全部」頭像、關於頁、分享儲存角標及全部 45 語 README（`promptRevision = 11` 保留既有快取）。
- **3.13.1** — 首頁推薦流「上次看到這裡，點擊刷新」改為橫向細膠囊氣泡分隔條（`RcmdLastSeenDivider`／`SliverMainAxisGroup`），並接入響應式 `uiTx` 翻譯與預熱；同步換新全部 9 張英文／中文／日文示範截圖（`promptRevision = 11` 保留快取）。
- **3.13.2** — 新增光譜「色彩自動輪換」（預設開啟、冷啟動與熱返回自動換色、1–100 步循環週期、「永不重複」開關與色塊重按重置起點），並統一 Android 平板、Windows 與 Linux 寬螢幕 PiliBabel 新版氣泡介面（頂列左側圓形按鈕組、底部置中動態寬度懸浮氣泡、6 列影片流，以及桌面滑鼠滾輪拋物線收合／停滾展開；`promptRevision = 11` 保留快取）。
- **3.13.3** — 修正 Android 平板、Windows 與 Linux 寬螢幕左上角圓形按鈕組位置與消息鈴鐺嚴格置中；加速平板與桌面冷啟動首頁載入（預取去重接續、寬螢幕首頁並行拉取、Windows WebView2 延遲初始化）；最佳化「動態取色／色彩自動輪換」互斥切換與全應用多動畫聯動流暢度（`AppTransitionScheduler` 合幀調度、首幀樂觀翻轉、`RepaintBoundary` 隔離）；並為字幕與彈幕導入 5 項翻譯提速（`2B` 快車道、8 句起播微塊、局部 JSON 救援與互動連接池優先，`promptRevision = 11` 保留快取）。
- **3.13.4** — 修復 UP 主個人頁切換按鈕同譯碰撞（`_pinnedTranslations` 釘住 10 語 `'主页'`／`'动态'`／`'投稿'` 短譯並讓 Tab 列與 `UserInfoCard` 響應式刷新）；全面徹查並補接過去多版本逾 17 檔未譯文字至 AI 翻譯；新增 Android 手機橫置全量適配（預設開啟與一次性升級遷移、緊湊 `52px` 懸浮底欄與 `36px` 頂列、動態頁左置 UP 主欄、我的頁橫置雙欄抬頭）；並實現全平台（手機直／橫屏、平板、Windows、Linux）頂部操作列與底部氣泡同步鏡像拋物線收合／展開（`promptRevision = 11` 保留快取）。
- **3.13.5** — 新增按需下載的拉丁維文（`ug-Latn`，ULY 2008 規範、LTR 非鏡像排版與標準大小寫）並將傳統蒙文（`mn-Mong` 詞典與 `Noto Sans Mongolian` 字體，安裝包瘦身約 689 KB）一併改為按需下載包，點選即彈出平滑進度條直下視窗（多源鏡像＋SHA-256 校驗），並於介面翻譯設定頁底部新增刪除管理區（使用中置灰防誤刪，刪除後切回強制重下）；同步落地毛玻璃 Batch 1–2（統一 `GlassSurface`、三檔強度、純黑 OLED 適配、`SimpleScaffold` 層疊延伸及 `BackdropGroup` 覆蓋首頁與 5 分頁、懸浮底欄、回退側欄、動態、我的、搜尋與 UP 主頁；`promptRevision = 11` 保留快取）。
- **3.13.6** — 完成全站毛玻璃 Batch 3–5：覆蓋彈層／底表／彈窗／選單／Toast／分段控制項（新增 `GlassAppBar` 與隨強度縮放的遮罩模糊）、二級與設定頁（`extendBodyBehindAppBar`＋頂部留白，覆蓋全部 7 個子設定頁、外觀、主題、字體、翻譯、關於與收藏）、影音與圖集沉浸 HUD（`AppBarAni` 隱藏時零 GPU 模糊、`QualityDowngradeBubble` 統一材質、`AudioPage` 封面環境光毛玻璃與 `GalleryViewer` 膠囊指示器；`promptRevision = 11` 保留快取）。
- **3.13.7** — 重構首頁頂欄為「搜尋欄極速縮成圓鈕 → 三鈕合併置中 → 一併縮小拋出」三段式收展編舞（展開精準反向）；徹底重調全站毛玻璃通透感（大幅降低不透明度、提升模糊半徑、亮白邊緣與透光底欄／Toast／選單／播放 HUD）；並新增按需下載的英文（肖伯納字母 `en-Shaw`）純 Dart 正向轉寫引擎與動態載入 `Noto Sans Shavian` 字體（`en_shaw_pack.zip`，SHA-256 校驗、底部管理刪除；`promptRevision = 11` 保留快取）。
- **3.13.8** — 緊急修復搜尋頁 `SearchPage` 搜尋框消失、輸入內容不可見的嚴重問題（改用帶最大高度約束的 `GlassAppBar` 並明確設定輸入文字／游標與提示樣式）；並徹底重構首頁頂欄收合／展開動畫為絲滑連續的三段重疊編舞（540/580ms、對稱向內收縮零折返、頭像無二次頓挫、不變樹結構＋`RepaintBoundary`＋`Visibility` 常駐防卡頓，以及寬螢幕零死區即時收合；`promptRevision = 11` 保留快取）。
- **3.13.9** — 將首頁頂欄收合／展開統一為單一連貫的同步動作（沿用 `540/580ms` 完整時間窗口，以圓滑 `easeInOutSine` 邊收窄搜尋欄、邊與緊貼右側的通知／頭像一同向左上斜滑縮小上提，展開精準同步反向）；並修復由首頁點擊進入 `SearchPage` 後空輸入框首次調起鍵盤時游標不可見的 Hero 衝突問題（新增靜態 `flightShuttleBuilder`＋轉場完成後延遲聚焦＋顯式游標樣式；`promptRevision = 11` 保留快取）。
- **3.13.10** — 移除首頁已登入用戶頭像外圍的白色毛玻璃圓框，並放大至與左側通知按鈕完全同面積大小（豎屏 `42×42`／平板桌面 `38×38`／手機橫置 `36×36`）；同時加快首頁頂欄收合／展開動效（`280/300ms`、減弱動效 `150/165ms`），使收合與展開皆比下方三按鈕懸浮氣泡（`360/390ms`）更早完成（`promptRevision = 11` 保留快取）。
- **3.13.11** — 全平台與全形態（Windows／Linux／Android 平板／手機豎橫屏）首頁頂欄全面加入與底部氣泡一致的非對稱拋物線引力收展曲線（`280/300ms`），推出第三代水晶清透毛玻璃質感（透明度 `0.10–0.22`、切面亮邊與更清透的導覽／Toast／分頁／HUD），並實測確認已登入頭像與通知按鈕面積完全相等（`42/38/36`；`promptRevision = 11` 保留快取）。
- **3.13.12** — 完成全站毛玻璃邊界稽核，將所有原本透明／漸層／無框的覆層（影片播放器上下控制列 `AppBarAni`、`GalleryViewer` 頁碼指示器、音訊播放控制區與背景模糊、動態頁頂條底板、我的頁頭部底板及彈窗遮罩模糊）全面恢復為純透明，僅於原本實色不透光的元件保留水晶毛玻璃；同時回滾 Android 手機端強制開啟的 `Pref.horizontalScreen`，讓影片詳情與直播間完全恢復原版手機橫置自動全屏（絕非平板分欄），僅在原版僅支援豎屏的瀏覽頁保留橫置適配（`promptRevision = 11` 保留快取）。
- **3.13.13** — 修復 Android 手機端瀏覽頁（首頁／動態／我的）無法橫置的 5 處方向鎖定連鎖問題（移除 `DeviceUtils.isTablet` 誤鎖、`PlPlayerController` 僅於播放頁或全屏接管感測器、`resetScreenRotation()` 離開播放頁後恢復旋轉、`VideoDetailPageV`／`LiveRoomPage` 即時 `didPop`／`didPushNext`／`didPopNext` 作用域切換與 `MainApp` 強制同步），完整保留影片與直播間原版橫置自動全屏；補回動態頁與我的頁實色頂欄的水晶毛玻璃（透明覆層維持純透明），並將 Release Note 恢復為英文撰寫（`promptRevision = 11` 保留快取）。
- **3.13.14** — 同步實現全平台橫屏／寬螢幕首頁（Android 手機橫版／平板橫版／Windows／Linux）頂欄分頁條隨左上三顆圓形按鈕收合平滑向左居中、展開時平滑向右回位（`layoutWideTopBar`）；同時修復聽視頻兩項嚴重 Bug：換線備用線路後進度條不動與暫停／播放失效（備線重建 `Player`、`open` 超時、移除合成 `playing=true` 誤清看門狗、FFI `pause` 兜底與交接無條件暫停影片）以及右下角總時長穩定永久消失（響應式 `playerReady`＋重入清理舊控制器；`promptRevision = 11` 保留快取）。
- **3.13.15** — 將圖片網格縮略圖（`ImageGridView`）中的「長圖」角標從右下角移至右上角，並加上基於縮略圖寬度的單行省略限制，避免翻譯後的長標籤（例如日文 `長い画像`）與左下角的 `CoverTranslateButton` 重疊（`promptRevision = 11` 保留快取）。
- **3.13.16** — 完整合併上游 PiliNara 與 PiliPlus 全部 A 類穩定性與相容性修復（24 項）：Akamai 有界分段請求（`request_size=4194304`）與 CDN 測速標頭修復、UPOS 鏡像顯式連接埠匹配、WBI 失敗／跨日過期快取修復、刷新權杖同步更新 `csrf`、`confirmRefresh` 帳號上下文修復、`onCloseAll` 清理 PiP／全屏強化、`exitDesktopPip` 先清比例再還原視窗、Linux `xdg-open` 分離啟動與 Wayland 隱顯白屏修復（`flutter#197519`）、播放器空指標守衛、忽略已關閉／被覆蓋頁面遲到播放地址、最後頁面銷毀清理媒體會話、下載無視 Range 回傳 200 自動重下、動態／成員分頁防無限迴圈、通用列表 `try/finally` 防卡死、收到的讚重算 `isEnd`、首頁推薦首次失敗顯示重試、直播屏蔽規則按項目刪除、`replyCast` 補齊 `memberV2`、動態點讚色空值崩潰修復、歷史進度讀後標記過期及登入頁保留虛擬鍵盤（`promptRevision = 11` 保留快取）。
- **3.13.17** — 合併上游 PiliPlus B1、B2、C1、C2 四批改進（24 項落地）：彈窗關閉搶回 `playOwner`（#3836）、`isPipMode` 改為必填、直播表情權限壓灰與解鎖角標、大圖載入進度開關與 `GlobalData` `late`（#3868）、搜尋結束日期解鎖（#3860）、番劇分享連結預設不帶時間（#3862）、動態 `app_logo.png` 封面防呆、直播間粉絲團按鈕、iOS `PingFang SC` 回退（#3886，保護按需字體順序）、投幣閃電定位、分頁與語義無障礙修正、非全屏手勢邊緣門檻降至 `14px`、鎖屏控制列初始守衛（#3917）、gRPC `UpdateAck` 與 `GetTotalUnread`、`toVideoPage` `dimension` 必填、19 檔 `CommonReloadMixin` 重載回頂（#3867）、升級 `dlna_dart: ^0.1.4`、Linux AppStream metainfo（#3834）、非首頁 `TabBar` 高度清理、`PlayerBar` 重構含舊 `skip` 相容遷移（保留 `aiTranslate` 與透明條）及 42 檔 `ThemeExt.bold` 字重對齊（#3805，`promptRevision = 11` 保留快取）。
- **3.13.18** — 根因修復「聽視頻」雙音頻重疊、播放／暫停按鈕無效與強制切換備用線路（6 項根因一併清除）：進入 `/audio` 期間完整掛起 `PlPlayerController`（停看門狗／靜音報錯／阻斷遲到 `setDataSource`／字幕回調與音頻焦點搶回）、`MediaProxy` 以 `video`/`audio` 作用域隔離避免同路徑互殺連線、修正 `BiliDroid` UA 與 `noReferer` 不再誤注入 `Referer` 觸發 403、將含逗號的 `stream-lavf-o` 移至 `setProperty`（含 Akamai `request_size=4194304`）、過濾選項解析類噪音報錯、延後 `_openedAt` 至 `open()` 前，並將 `playOrPause()` 改為顯式 `play()`/`pause()` 消除超時反轉（`promptRevision = 11` 保留快取）。
- **3.13.19** — 修復 GitHub Issue #19（Windows 桌面端搜尋頁與側邊欄問題）：`SimpleScaffold` 依 `PreferredSizeWidget.preferredSize.height + topPadding` 約束 `appBar` 最大高度，徹底防止帶 `flexibleSpace` 的頂欄鋪滿視窗攔截點擊；無邊框桌面視窗自動補足頂部 `24px` `padding`/`viewPadding`，避免 `DragToMoveArea` 遮蔽搜尋頁／子頁頂欄與側邊欄；搜尋欄毛玻璃膠囊整枚可點擊聚焦並顯示文字游標；新增桌面端全局 `Ctrl+K`（macOS `Cmd+K`）快捷搜尋（`promptRevision = 11` 保留快取）。
- **3.13.20** — 修復影片黑屏氣泡／降畫質氣泡與發送彈幕載入轉圈動畫的對比度（改用深色主題微染毛玻璃底色搭配純白文字與高亮度主題色轉圈），新增「特定術語統一翻譯」設定（預設開啟，統一「IP屬地」等高頻術語口徑），並將 IP 屬地國家與地區統一簡化為簡稱（香港、澳門、台灣、美國、英國、阿聯酋等，`promptRevision = 11` 保留快取）。
- **3.13.21** — 全 159 語標點符號全面大修：修復拉丁維文（`ug-Latn`）右上角隔音符與逗號顯示為全角問題（改用 ASCII 半角直撇號 `'` 與半角標點，重建 `uey_to_uly_pack.json.gz`），新增覆蓋全部 159 種語言的 `punctuation_normalizer.dart`（保護 URL／郵箱／佔位符／程式碼片段，依各文字慣例輸出原生標點並清除混入的中文全角標點與 1em 彎引號），原地自動修復既有快取（維持 `promptRevision = 11`），並統一替換 UI 頁面硬編碼中文標點拼接為 `uiListJoin`／`uiColonSep`。
- **3.13.22** — 修復偶發更新彈窗異常：移除版本說明下方多餘的 commit 跳轉文字行，修復 302 兜底（`assets` 為空）時右下角 `Github` 按鈕點擊失效（統一回退跳轉 Release 詳情頁），並在 302 兜底時免 REST 配額拉取對應 tag 更新說明（`promptRevision = 11` 保留快取）。
- **3.13.23** — 修復 UP 主個人主頁翻譯後頭部被遮擋：界面譯文異步到達使頭部變高後，pinned 頂欄未重新測量展開高度，導致最下方「充電／大航海」兩行被分頁條遮住一部分；現於 delegate 重建時重新測量展開高度並訂閱翻譯版本（`promptRevision = 11` 保留）。
- **3.13.24** — 內建蕭伯納字母（`en-Shaw`）轉寫引擎全面升級對齊 shavian-transliteratar v1.0.0：修正通用美式拼寫（r 化元音合字如 `car` → 𐑒𐑸、LOT 元音 𐑪、`and` 詞符 𐑯），同時支援 ReadLex（預設）與通用美式兩套標準；AI 翻譯設定頁選中蕭伯納字母時，應用語言選項下方以流暢展開／收合動效顯示 ReadLex／通用美式滑塊（`promptRevision = 11` 保留）。
- **3.13.25** — 修復色彩輪換期間偶發的底色卡住問題：淺色模式下主框架最底層背景偶爾變成某種具體主題色（例如深綠色）並一直保持到下次換色才恢復。底層背景改由純色圖層直接繪製並包在隨背景色與輪換代次更換鍵值的獨立重繪邊界內，每次換色都建立全新圖層；內層以透明 Material 保留 Ink 水波紋效果。
- **3.13.26** — 修復字幕翻譯偶發塌縮為程式碼幻覺或無限重複循環：新增統一退化檢測（粘連/週期重複、主導長詞復讀、程式碼幻覺評分與異常長度爆炸）、串流提前中止與去上下文 `9B` 升級重試，微批 JSON 單槽位拒收退化項，將 `verifierVersion` 升至 `3` 自動複驗舊快取 VTT 並剔除退化快取條目（保留 `promptRevision = 11`）。
- **3.13.27** — 新增全站圖片與影片封面 HDR 及動態照片相容適配（統一左上角微膠囊角標、灰→橙點擊播放、Android 14+ 原生硬體 HDR 渲染、上傳保留原圖、外觀設定完整探測選項預設僅大圖省流量），並新增接入毛玻璃強度的 Material You 未讀氣泡與仿 QQ 360° 彈性拖曳爆破及訊息頁自上而下級聯已讀（保留 `promptRevision = 11`）。
- **3.13.28** — 精修可拖曳 Material You 毛玻璃未讀提醒氣泡：改為紅點／1 位／2 位／`99+` 全態純圓形並精簡極簡高光質感，修復右上角定位不再遮擋通知鈴鐺中心且避免被圓形氣泡殼裁剪，升級 1:1 跟手拖曳、彈簧回彈與仿 QQ 靈動破泡動效（短閃、細紋漣漪、珍珠粉霜雲霧與飛沫微粒，`promptRevision = 11` 不變）。
- **3.13.29** — 新增 Android／Windows／Linux 三端嗶哩嗶哩官方快取遷移（Android 啟動自動申請 Shizuku 權限、SAF 與公共目錄回退、桌面端免權限偵測並無損跳過 Electron 9 位元組檔頭、支援 UWP 快取、可勾選掃描預覽清單、線上重建關聯與已下架離線歸檔含彈幕 XML→PB 與三重封面兜底）；並將圓形未讀氣泡微調收至通知與訊息分類白圈內部、內嵌圖示右上角（`promptRevision = 11` 不變）。
- **3.13.30** — 快取頁右上角官方快取匯入改為「正在讀取」自動偵測比對流程（依影片／音訊分頁各自比對、忽略 PiliBabel 獨有項、精確顯示未安裝或已全部保存提示、缺失清單預設全選並設左上角全選框／左下角取消／右下角確定、僅在讀取失敗時才顯示三種手動方式）；並為全站彈窗（162 處遷移與更新／匯出彈窗）統一加入流暢展開／收合動效與本體毛玻璃質感（`promptRevision = 11` 不變）。
- **3.13.31** — 修復 Android 端 Shizuku 無法偵測問題：於 `AndroidManifest.xml` 補齊 `rikka.shizuku.ShizukuProvider`，補強 `ShizukuFileService`（`@Keep`、root `/data/media/0` 回退、權限錯誤顯式拋出）、`onResume` 權限偵測、12 秒 UserService 綁定逾時、同時掃描 `/download` 與 `/files/download`，並停止 `listTree` 吞掉 IPC 錯誤。移除進入快取頁時的自動偵測與三按鈕「不再提示」彈窗，改為僅點擊右上角按鈕後偵測。修復刪除所屬資料夾或排序內的快取影片時清單不刷新的問題，並為快取影片與音訊真刪新增流暢的淡出縮合消失動畫（不影響本地下載紀錄保留）。重構三點選單為不遮擋按鈕、高可讀真毛玻璃並具流暢展開／收合動效的新路由，提升彈窗毛玻璃清晰度，並補齊彈窗與選單的 AI 翻譯即時刷新與漏譯文案（`promptRevision = 11` 不變）。

## 繼承功能清單（來自 PiliNara / PiliPlus）

以下全部繼承自 PiliNara（並向上追溯到 PiliPlus）；PiliBabel 在其上加了一層 AI 翻譯。

**介面與平台適配**
- [x] 依平台改套件名，多客戶端可共存（PiliBabel 可與 PiliNara 並存）
- [x] 修復小米 HyperOS 小窗下 Flutter 渲染異常（[#161086](https://github.com/flutter/flutter/issues/161086)，經 [venera#467](https://github.com/venera-app/venera/pull/467)）；Android 預測性返回動畫
- [x] 「我的」卡片順序/數量可自訂；歷史卡片預覽與「稍後再看」分區
- [x] 側邊欄自動切換與觸發寬度可調；長按/右鍵複製圖片；MD3E 風格大改版

**字型系統** —— 統一匯入池 + 內容雜湊去重，彈幕字型併入同一池，`loadFontFromList` 支援 ttc，純 ASCII 雜湊字族名。

**播放、小窗與畫質** —— 應用內小窗（拖動、縮放、SponsorBlock 跳過、自動系統 PIP、直播自救列），併發音訊播放，應用內音量最高 200%，自訂影片 CDN 網域與地區節點選擇（帶延遲測速），半屏/全屏獨立預設畫質，上滑鎖定倍速，平板鍵盤控制，直播 SuperChat 時間戳，直播粉絲親密度心跳。

**字幕、AI 與離線** —— 雙語字幕（副字幕樣式獨立），AI 字幕分析（自訂 OpenAI 相容介面、時間戳跳轉、模板、工作階段持久化、無字幕軟回退），WEBVTT/SRT 匯出，離線快取雙視圖（資料夾管理 + 中繼資料持久化），匯出下載到公共 Download 目錄（Android）。

**彈幕與封鎖** —— 合併彈幕增強縮放（[Pakku.js](https://github.com/xmcp/pakku.js) 風格），清單式視覺化正則封鎖（可匯入匯出），SponsorBlock 跳入片段，高斯核高能進度條。

**推薦 / 動態 / 評論過濾** —— 標題/UP/分區關鍵詞、時長、播放量、按讚率、已關注 UP 豁免、未授權/充電專屬過濾、共享白名單、帶貨/未授權動態、UP 自己的評論與置頂評論豁免、App+Web 合併資訊流模式。

**動態、搜尋與使用者資訊** —— UP 主備註，備註替換暱稱（覆蓋 13 處名字位），樓中樓獨立排序，本地關鍵詞搜尋過濾，b23.tv 短鏈跳轉，充電專屬徽章，隱藏推薦理由開關，硬幣經驗顯示。

**直播增強** —— 粉絲勳章佩戴面板，DLNA 投放優先 HLS，SuperChat 時間顯示，小窗底部自救控制列。

**系統整合與桌面端** —— Windows SMTC，Linux MPRIS（`audio_service_mpris`），重寫的音訊焦點處理。

<details>
<summary>完整原始功能清單（照搬自 PiliNara，點擊展開）</summary>

**feat**
編輯動態 · DLNA 投放 · 離線快取/播放 · 點擊彈幕懸停(按讚/複製/檢舉) · 播放音訊 · 跳過番劇片頭/片尾 · 安卓 `loudnorm` · Win/Mac 極驗/簡訊登入 · 影片截取動圖 · AI 原聲翻譯 · SuperChat · 播放課堂影片 · 發起投票 · 發佈動態/評論支援富文字/表情/@使用者 · 修改訊息/聊天設定 · 顯示摺疊訊息 · 檢視使用者圖文 · 動態話題 · 直播分區 · 分享至訊息 · 建立/修改/刪除關注分組 · 移除粉絲 · 直播彈幕發送表情 · 收藏夾排序 · 稍後再看分類 · WebDAV 備份/還原 · 儲存評論/動態 · 高級彈幕 · 取消/置頂評論 · 記筆記 · 多帳號支援 · 封鎖帶貨動態/評論 · 互動影片 · 發評/動態反詐 · 高能進度條 · 滑動跳轉預覽縮圖 · Live Photo · 複製/移動/排序收藏夾 · 超解析度 · 會員彩色彈幕 · 播放全部/繼續/倒序 · Cookie 登入 · 顯示影片分段資訊 · 調節字幕/全屏彈幕大小 · 收藏夾多選刪除 · 搜尋使用者動態 · 直播彈幕 · 修改資料 · 建立/編輯/刪除收藏夾 · 評論樓中樓對話/定位/排序 · 評論倒讚 · 私訊發圖 · 投幣動畫 · 取消/追番 · 取消/訂閱合集 · SponsorBlock · 顯示完整合集 · 三連/番劇三連動畫 · 帶圖評論 · 影片 TAG · 篩選搜尋 · 轉發動態 · 合集圖片 · 私訊刪除/置頂/撤回 · 檢舉 · 發佈/刪除/置頂動態

**opt**
專欄介面 · 私訊介面 · 收藏面板 · PIP · 影片封面 · 回覆介面 · 系統通知 · 評論顯示 · 亮度調節 · 影片播放 · 影片 staff · 防止 bottomsheet 遮擋全屏影片

**fix**
番劇分集按讚/投幣/收藏 · bugs

**功能**
推薦影片清單(app 端) · 最熱影片 · 熱門直播 · 番劇清單 · 黑名單封鎖 · 無痕模式 · 訪客模式；使用者(粉絲/關注/封鎖、主頁、關注取消、離線快取、稍後再看、觀看記錄、我的收藏、站內私訊)；動態(全部/投稿/番劇、評論與回覆)；播放(雙擊快進快退、播放暫停、亮度音量、上滑全屏、手勢快進、全屏方向、倍速、硬體加速、畫質/音質/解碼、彈幕、字幕、記憶播放、比例)；搜尋(熱搜、歷史、預設詞、投稿/番劇/直播/使用者、排序與時長篩選)；影片詳情(分 P 切換、按讚投幣收藏、相關影片、評論身分、排序與二樓、回覆、按讚、筆記圖)；設定(畫質/音質/解碼預設、圖片品質、主題、震動、高幀率、自動全屏、橫屏適配)

</details>

<br/>

## 免責聲明

PiliBabel 是個人興趣專案，**僅供學習與測試**；請在下載後 **24 小時內**刪除。

- PiliBabel 是**非官方第三方**客戶端，**與 bilibili 無隸屬、認可或贊助關係**。
- 所有介面均取自官方公開介面，**不提供任何破解、越權或繞過付費牆的內容**。
- **AI 翻譯執行在第三方模型介面上。** 預設是 B 站自己的免費公網 Index-Translate 服務；若你切換到自備 API，則是你所設定的那個介面。翻譯品質與合規性由使用者及其所選模型服務商負責；本專案**不託管任何模型、也不提供任何 API Key**。
- 請尊重版權與 B 站使用者協議，合理使用。

向以下開源專案的作者致敬：
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) —— PiliBabel 的直接上游
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) —— 內建引擎所呼叫的開源翻譯模型家族

若任何內容侵犯了你的權益，請聯絡我們刪除。

<br/>

## 開源協議

PiliBabel 採用 **GNU General Public License v3.0（GPL-3.0）** —— 與 PiliNara、PiliPlus、PiliPala 相同。作為衍生作品，**PiliBabel 也必須以 GPL-3.0 散佈**：你可以自由使用、研究、分享與修改，但必須保留同樣的協議、版權聲明與本協議文本。詳見 [`LICENSE`](./LICENSE)。

第三方元件（各類 Flutter 套件、[`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect)、[`media-kit`](https://github.com/media-kit/media-kit)、[`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer)、[`dio`](https://pub.dev/packages/dio) 等）仍遵循各自的協議。

內嵌的 **霞鶩文楷**另行以 **SIL Open Font License 1.1** 授權，其授權文本隨 App 一併分發，位於 `assets/fonts/LXGWWenKai-OFL.txt`。 另隨應用打包的 **Noto Sans Mongolian**（傳統蒙文無襯線黑體）亦採 **SIL Open Font License 1.1**（`assets/fonts/NotoSansMongolian-OFL.txt`）。

<br/>

## 致謝

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) —— B 站開源的翻譯模型家族，也是內建引擎背後的免費公網介面
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai)（霞鶩文楷）—— App 內嵌的開源中文字體，採 SIL Open Font License 1.1 授權
- [Noto Sans Mongolian](https://github.com/notofonts/mongolian) —— 應用內建的傳統蒙文無襯線黑體回退字體（約 328 KB 子集），SIL Open Font License 1.1 授權
- [@gege-mn/gege-converter](https://github.com/gege-mn/gege-converter) —— 離線西里爾蒙文→傳統蒙文詞典與轉寫引擎 Dart 移植（`assets/mongolian/GEGE-LICENSE.txt`，MIT 授權）
- 以及更多
- 靈感來自 B 站官方的「AI 介面翻譯」。

<br/>

---

> **文件語言說明。** 本 README 及其譯文皆在 AI 翻譯工具協助下撰寫與維護；若各語言版本表述不一致，以英文版為準。
