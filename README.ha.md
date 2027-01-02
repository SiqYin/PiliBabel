> **Sanarwa:** Rarraba fakitocin shigarwa na PiliBabel ba tare da izini ba keta hakki ne. Da fatan za a sauke shi kawai daga tashar hukuma ta [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Cikakken bayani: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <p><sub><i>Alama: Hasumiyar Babila mai lanƙwasa ta fasahar zamani — fararen jinjirin wata biyar masu kaifi suna hawa sama cikin daidaito, alamar harsuna daban-daban da ke haɗuwa ba tare da shamaki ba.</i></sub></p>
    <h1>PiliBabel</h1>
    <p><b>App ɗin Bilibili na ɓangare na uku mai fassara ta AI.</b></p>
    <p>Babel — rushe ganuwar harshe, domin kowa ya iya jin daɗin bilibili a cikin harshensa.</p>
    <p>Ya haɗa jerin harsuna 151 na hukuma na bilibili da wasu 7 da ba ta rufe su ba - Sinanci na Gargajiya, Wu mai sauƙaƙe da na Gargajiya, Hokkien na Taiwan, da Zhuang, Tâi-gí.</p>
    <p>Fassara tana aiki kai tsaye akan samfurin kyauta na bilibili kanta — babu buƙatar maɓallin API.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <b>Hausa</b> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_en_home.jpg" width="32%" alt="Gida" />
    <img src="assets/screenshots/readme_en_dynamics.jpg" width="32%" alt="Dinamik" />
    <img src="assets/screenshots/readme_en_mine.jpg" width="32%" alt="Ni" />
</div>

<br/>

> **Sanarwa.** PiliBabel app ɗin **mai zaman kanta, na tushen buɗe, na ɓangare na uku** ce. **Ba ta da alaƙa da, ba a amince da ita, kuma ba a tallafa mata ba** daga bilibili / bilibili Inc. Kowane API ana tattara shi daga manyan hanyoyin jama'a na hukuma; **babu abun ciki na biyan kuɗi da ake buɗewa ko warcewa**. Da fatan za ka karanta cikakkun sassan [Sanarwa](#sanarwa) da [Lasisi](#lasisi).

## Menene PiliBabel?

PiliBabel wata **fork ce mai zaman kanta ta ɓangare na uku, wadda aka gina a saman [PiliNara](https://github.com/Starfallan/PiliNara)**, kuma tana gaji da duk abin da PiliNara ke gado da shi:

```
bilibili (official public API)
        ▲
   PiliPala / PiliPalaX        — ainihin aikin
        ▲
   PiliPlus                    — fork mai aiki
        ▲
   PiliNara                    — fork ɗin PiliPlus (gyare-gyaren sirri)
        ▲
   PiliBabel  ← kana nan        — fork ɗin PiliNara
```

PiliBabel tana kiyaye **kowane fasalin PiliNara / PiliPlus** (duba [rahoton fasalolin da aka gada](#rahoton-fasalolin-da-aka-gada-daga-pilinara--piliplus) kusa da ƙasa) kuma tana ƙara **manyu iyawa biyu da app ɗin upstream basu da su**:

> **Fassasar mahada da abun ciki ta AI** — dukkan app ɗin (lakabin UI, taken bidiyo, sunayen UP, tsokaci, dinamik, feed, har da danmaku na kai tsaye) ana nuna shi da harshen da **kai** ka zaɓa.

Kuma tun daga 1.0 tana yin hakan **kai tsaye daga akwati**: samfurin fassara **an haɗa shi cikin app**. bilibili ta buɗe tushen dangin samfuran fassara nata, [Index-Translate](https://github.com/bilibili/Index-Translate), kuma tana hidimarta daga endpoint ɗin jama'a kyauta. PiliBabel na zuwa tana mai da ita manufa, don haka fassara tana aiki da zarar ka shigar da app ɗin — babu rijista, babu maɓalli, babu kudin biyan. Idan kana son amfani da samfurin ka da kanka, hanyar API ɗin ka na nan, tana nesa da dannawa guda.

> **Sautin na kunnuwa wanda zaizai ya daidaita kwarai** — tare da na kunnuwa na Bluetooth ko na waya, sauti ba ya sake bin baya bayan hoton. App ɗin hukuma na daidaita wannan; PiliNara da PiliPlus ba sa yin haka daga farko. PiliBabel yanzu tana nema **AudioTrack** daga mpv da farko, wanda *ke auna* jinkirin fitar da sauti daidai yadda app ɗin hukuma ke yi, maimakon **OpenSL ES**, wanda kawai yake *kimanin* shi.

## Manyan fasaloli

- **Sautin na kunnuwa a daidaito.** Mai kunnawa yanzu yana amfani da baya ɗin **AudioTrack** na mpv a matsayin tsoho (tsari `audiotrack,aaudio,opensles`) maimakon **OpenSL ES**. AudioTrack na ba da rahoton jinkirin fitarwa *da aka auna* — yana karanta ƙididdigar firam da aka riga aka kunna da kuma lokacin gabatar da na'urar — wanda shine daidai yadda app ɗin bilibili na hukuma da `MediaSync` na Android kanta ke riƙe hoto da sauti tare. OpenSL ES kawai yana *kimanta* shi, don haka a kan na kunnuwa na Bluetooth agogon sauti ya kan rabu kuma ana nuna hoton da wuri. A gwaje-gwaje, jinkirin kusan ya ƙare. Za ka iya sake tsarawa a kowane lokaci a Saituna → Bidiyo → Na'urar fitar da sauti.

- **Fassara AI, ko'ina.** Kofofin kewayawa, katunan bidiyo, shafunan cikakken bayani, tsokaci, dinamik, da sauran Allon Nawa / Zaɓaɓɓu / Tarihi / Saƙonni / Bincike — sikwip ɗin duniya ya rufe **kirtani na UI kusan 1,650+**, tare da abun ciki mai canzawa (take, sunayen mawallafa, ƙididdigar ayyuka).
- **Injinai biyu, makulli ɗaya.** *Na ciki* (tsoho) yana amfani da **Index-Translate** kyauta na bilibili (`Auto / 2B / 9B / 35B`; `Auto` yana tura UI kai tsaye zuwa `Index-Translate-2B` mai sauri tare da ceto na `2B` nan take). *API naka* yana karɓar kowane `/chat/completions` mai dacewa da OpenAI.
- **Jerin harsuna guda, injuna biyu.** Jerin harsunan da ake fassara zuwa gare su ba a raba shi da inji ba — ana ba da jeri guda kamar haka duk wani inji da ka zaɓa. Ya haɗa **harsuna 151** na samfurin hukuma na bilibili da **wasu 7 da bai rufe su ba** — Sinanci na Gargajiya, Wu mai sauƙaƙe da na Gargajiya, Hokkien na Taiwan, da Zhuang, Tâi-gí. Ana riƙe da ƙarin yanki da na rubutu a matsayin **shigarori daban** ba a haɗa su ba — Larabcin Morocco / Masar / Najdi / Levantine kowanne zaɓi ne na kansa, haka kuma Serbiya-Cyrillic-da-Latin, Uzbek da Urdu.
- **Gaskiya game da ɗaukar harsuna.** Harsunan da ke cikin jerin hukuma samfurin bilibili na ɗauke da su. Kaɗan daga cikin wadanda ke waje — Sinanci na Gargajiya, Wu mai sauƙaƙe da na Gargajiya, Hokkien na Ƙasar China da Taiwan da Zhuang, Tâi-gí — har yanzu suna fitowa a cikin jerin, an yi musu alama kamar haka, don ka san da hari-gari cewa sakamako mafi kyau na iya buƙatar samfurin ka.
- **Fassara sau ɗaya, to ya daidaita.** Kowane kirtanin tushen ana fassara shi **a daidai sau ɗaya kawai**; ana adana sakamakon a gida kuma **ba a sake fassarawa shi ba** idan ka sake buɗe allo — ka'ida ɗaya da app ɗin hukuma, don fassasori masu kwanciyar hankali da za a iya tsammani.
- **Maɓallin Asali ⇄ Fassara a kowane tsokaci** (aramin alama, ba kalmar Sinawa ce ba). Ana kiyaye `@mentions / [emoji] / #topics# / links` a matsayin tokens, kuma **tsokacin da ke ɗauke da hanyar haɗi har yanzu ana fassara shi tare da riƙe hanyar danne-danne**.
- **Fassara danmaku (弹幕)** — maɓalli mai zaman kansa a layin sarrafawa na sama-dama na mai kunnawa, **an kashe shi a tsoho** kuma a na ɗaure shi da tabbatawa wadda rubutunta da kanta ake fassara. Da zarar an kunna shi, a na fassara danmaku masu gaba da matsayin wasa a gaba **cikin gungu na daƙiƙa 15 kusan** (neman tsakiya a na bi da shi daidai, ba daga farko ba), don haka fassarar ta kan shiri kafin ta shiga allo.
- **Maɓallin yanayin tunani** (`enable_thinking`) don zaɓar inganci-ko-gudu, tare da maɓallan **"gwajin fassara"** da **share cache** a cikin saituna.
- **Saurin sauya harshe**: buƙatun da aka ɗora cikin gungu tare da iyakance yawan a lokaci guda akan cache mai ɗorewa; sauya harshe na tilasta sake gina allo na yanzu sau ɗaya, don ba a bar ka ka yi kallon rubutun da ba a fassara ba. Kashe fassarar AI na mayar da duk UI ɗin zuwa rubutun asali kuma baya aikata buƙatu kwata-kwata.
- **Maraba ta farko-buɗewa.** A karon farko da ka buɗe app ɗin, akwatin tattaunawar Turanci yana ba da shawarar kunna fassara. Karɓar sa yana kunna fassara, yana zaɓar samfurin cikin gini, yana buɗe shafin saitocin AI kuma nan take yana tambayar da wane harshe kake so — don haka sabon mai amfani na tafiya daga shigarwa zuwa app ɗin da aka fassara a dannawa biyu.
- **Kunnawa da ke aiki a duk duniya.** PiliBabel tana zaɓar gefen ƙasashen waje (**Akamai** na duniya, `mirror*ov`, `cn-hk-eq-bcache`) da `playurl` ɗin bilibili mai tsara-yanki ke riga ya bayar, maimakon a ɗaure ka zuwa node ɗin ƙasa (Aliyun/Shenzhen) — don haka masu amfani a wajen ƙasar Sin ba sa sake tsayawa ("sauti yana ci gaba, bidiyo yana daskarewa"). Har yanzu za ka iya ɗaure CDN da hannu a Saituna.
- **Shafin "Jigi & Launi", a salon Material You.** Haske / duhu / bi-tsarin ana zaɓen su daga **katunan gabatarwa masu rai uku** — kowacce tana zana ƙaramin kwatance na arshin na gaske da launuka iri ɗaya waɗanda wannan yanayin zai yi amfani da su (katun "bi tsarin" an raba ta a kwance-tsakuwa, haske a saman duhu). A ƙarƙashinsu: **launi mai canzawa** (daga bangon tsarin inda na'urar ke tallafawa), **duhu mai bambanci-girma** (fassoshin baƙar fata ta gaske, sauƙin idanu da dare) da **mai kunnawa mai-duhu-koyaushe**. Rabin launi yana riƙe da cikakken shirin launi na FlexScheme — **launukan tsaba 19** tare da **"salon shirin launi"** na daban wanda ke yanke hukuncin yadda ake samun launin kowane akwati daga tsaba, ba tare da damuwa da wace tsaba ka zaɓa ba.
- **LXGW WenKai na tare da app ɗin.** Font ɗin **LXGW WenKai (霞鹜文楷)** **an haɗa shi kuma an sa shi tsoho** — font ɗin Sinawa mai dumi kuma mai sauki a karantawa wanda kake da shi nan da ka shigar da, maimakon ka yi ta neman shi a cikin mai zaɓe. Yana shafar dukkan arshin *kuma* danmaku. Har yanzu za ka iya komawa ga font ɗin tsarin, zaɓi kowane font ɗin tsarin da aka shigar, ko ka shigo da `.ttf` / `.otf` / `.ttc` naka; font ɗin da ka riga ka zaɓa a bayyane ana kiyaye shi ta hanyar sabuntawa. Girma da girman har yanzu ana iya daidaita su kamar yadda ake yi.

## Ajiyar sauti ba tare da intanet ba & sauke zuwa babban fayil ɗin gida (na musamman ga PiliBabel)

Iyawa biyu da PiliNara / PiliPlus na upstream basu da su — duka biyu suna nufin ka mallaki kaɗaikinka na gaske ba tare da intanet ba.

### Ajiye sauti (ajiya ba tare da intanet ba, sauti kawai)

- **Waƙar, ba bidiyon ba.** Shigar *Ajiye sauti* na zaune a ƙasa da *Ajiye bidiyo* a cikin menu ɗin shafin bidiyo, tare da maɓallin ajiye-sauti na musamman a layin sama na shafin saurarar-bidiyo.
- **Zaɓi matakin inganci.** Hi-Res lossless, Dolby Atmos, 192K, 132K ko 64K — jerin farko ɗaya mai zaɓin ingancin bidiyo ke amfani da shi.
- **Kwandon asali, babu transcoding.** Ana rubuta fayil ɗin daidai yadda CDN ke ba da shi: `m4a`, `mp3`, `flac`, `wav`, `aac` ko `ogg`.
- **Module ɗinsa na kansa.** An raba shafin cache zuwa *Bidiyoyin da aka ajiye* / *Sautunan da aka ajiye* kuma yana ƙwaƙwalwar wane module ka kasance a karon da ya wuce.
- Dannun abin sautin da aka ajiye na buɗe mai kunna sauti kai tsaye; ana iya goge kaya ɗaya-ɗaya ko cikin gungu.

### Sauke zuwa babban fayil na gida

- **Shigar menu ɗin nasa.** *Sauke zuwa babban fayil na gida* shiga ce ta musamman a cikin menu ɗin shafin bidiyo, kai tsaye ƙarƙashin *Ajiye sauti* — ajiye a cikin app da adana zuwa babban fayil ayyuka biyu ne daban.
- **Sauke bidiyo ko sauke sauti.** Shigar ɗin da farko tana tambayar wane daga cikinsu, sannan tana neman matakin inganci (mai zaɓin ingancin bidiyo / sauti).
- **Babban fayilinka, dokarka.** Zaɓi kowane babban fayil ta hanyar manajan fayilolin tsarin (Saituna → *Sauke zuwa babban fayil na gida*), kuma ka canja shi ko ka share shi yadda kake so a kowane lokaci. Idan ban ka riga ka zaɓa ba, mai zaɓin babban fayil na buɗewa a wuri.
- **Fayilolin da za a iya kunna kai tsaye.** Ana jawo bidiyo a matsayin rafi guda mai muxed (`fnval=1`), don abin da ya sauka a diski MP4 mai tsabta ce za ka iya ba kowane mai kunnawa — babu rafukan gefe da ake ɗinurewa.
- **Sauti yana riƙe da tsarinsa na asali** — babu transcoding, daidai kamar cache ɗin cikin app.
- Ana kiran fayiloli da sunan taken bidiyo kuma ba sa taɓa maye gurbin saukewar da ta riga ta kasance.

## Injin fassara biyu

| | Na cikin gini (tsoho) | API ɗinka |
|---|---|---|
| Samfuri | bilibili **Index-Translate** (`Auto / 2B / 9B / 35B`) | duk mai dacewa da OpenAI |
| Endpoint | `index-translate.bilibili.com/v1` | tushen URL ɗinka |
| Maɓallin API | **ba a buƙata ba** | naka |
| Kudi | kyauta | duk abin da mai ba da sabis ɗinka ke cajinka |
| Buƙatu | ƙananan rukuni JSON (6 masu gani / 8 na gaba) + madadin 4× | a rukuni (≤ 16 kowace buƙata) |
| Ƙarin harsuna | — | kowane harshe da samfurinka ya sani |

**Ƙananan rukuni JSON akan injin na ciki.** PiliBabel yana aika ƙananan rukuni na JSON (6 masu gani / 8 na gaba a kowace buƙata) don rage zirga-zirgar HTTP ~6–8×. Idan tsari ya lalace, waɗanda suka gaza kawai ake sake fassarawa ko komawa buƙatu 4 masu aiki tare.

**Sabuntawa daga 0.3.x.** Saitunan API ɗinka — tushen URL, maɓalli da samfuri — **ana barin su daidai yadda ka sa su**. Zaɓin inji kawai na sa tsoho zuwa samfurin cikin gini, don haka a farkon buɗewa bayan sabuntawa zaka kasance akan samfurin kyauta na bilibili; buɗe *Saituna → AI → Fasalolin AI → injin fassara* ka koma *API ɗinka* don ka koma saiton ka na da kai tsaye.

## Yadda fassasar mahadar AI ke aiki (na fasaha)

Ma'ajiyar lamba ba ta da **tsarin albarkatun i18n / ARB** — ana rubuta kirtanin UI da Sinanci kai tsaye. Maimakon a sake rubuta kowane widget, PiliBabel ta ƙara wani ɓangaren fassara mai laushi a saman:

1. **Mai nema na duniya.** `lib/services/ui_translate/` na fallasa `uiTx(String src)` na matakin-sama. Rubutun widget ɗin da ya kasance `Text('中文')` yana zama `Text(uiTx('中文'))`. Wata **codemod** mai rubutu (script) ta yi wannan a duk fadin aikin (`tool/ui_translate_*.py`) — kimanin **fayiloli 223 / kirtani ~1,650+** — tana sauke kalmar `const` da ta zama mara inganci inda ake buƙata (ciki har da generic kamar `const X<T>(...)` da sunayen dabara kamar `const Positioned.fill(...)`, da kuma mayar da sanarwar list/map na `static const` zuwa `static final`).
2. **Cikakin `GetxService`** (`ui_translate_service.dart`):
   - cache na **tushen → fassara** mai ɗorewa (GetStorage ne ke bayansa), don kowane kirtani a fassara sau ɗaya a sake amfani da shi har abada;
   - `tx()` na karanta `RxInt revision` da farko, sannan ya yanke shawara: idan an kashe shi → mayar da asali; idan manufa ita ce **Sinanci Mai sauƙi (`zh-CN`)**, mayar da asali ba tare da buƙatar API ba (abun cikin tushen Bilibili Sinanci Mai sauƙi ne mafi yawa). Kowane wata manufa — ciki har da Sinanci na Gargajiya, Cantonese, Wu/Shanghainese, da Hokkien/Min Nan — tana wucewa ta injin da aka daidaita; kasancewa memba na dangin Sinawa kadai baya tsallake fassara. Sannan a yi hidima daga cache ko **a shigar da layi**;
   - **rumbun workers mai ci gaba** ne ke sarrafa layuka 4 na LIFO masu iyaka (`urgent` ↔ masu gani 96 > sunayen barkwanci 96 > na gaba 300, iyakar workers 3) tare da iyakar `250ms` da ajiyar `4s` dirty-flag + zubarwa a baya. Girma: na ciki **6 / 8**, API naka **≤ 16 (≤ 10 tare)**.
3. **Warware inji.** `TranslateProvider` (`builtin` / `custom`) yanke shawarar wane URL, maɓalli da samfuri sufuri ɗin ke amfani da su; injin biyu sai dai suna raba hanya guda ɗaya ta lamba da jerin harsuna guda, don sauya inji saitace guda ba saitin fasaloli daban ba.
4. **Sufuri ɗin** yana amfani da tashar **streaming** mai tabbatarwa ɗaya kamar taƙaitaccen bidiyo na AI — `AiChatService.streamChat` → `{base}/chat/completions` tare da `stream: true` (mai dacewa da kofofin da streaming kadai suke tallafawa) — an faɗaɗa shi don fassara za ta iya amfani da `apiUrl` / `apiKey` / `model` **nata** da tuta na `enable_thinking`. Canjin na **daidaitattun baya** ne, don taƙaitaccen bidiyo ya ci gaba da aiki ba canzawa ba.
5. **Jimlolin da aka shigar da cikin su** suna amfani da `uiTxP(template, args)`: jimla ɗaya mai masu wuri `{0}`/`{1}` ana fassara ta a matsayin maɓalli mai kwanciyar hankali (prompt ɗin na neman samfurin ya riƙe masu wuri), sannan a mayar da ƙimomi — don kirtani kamar `"共 {0} 条"` su fassara ba tare da lalata sauran canzawa ba.
6. **Teburin harsuna** (`app_language.dart`): kowane `AppLanguage` yana ɗauke da suna-mai-nuna, kirtanin prompt na `toModel` da ke ɗauke da ka'odin rubutu/yanki, da tuta ko jerin hukuma na bilibili ya ɗauke ta. Ka'odin rubutu (Mai sauƙi da Gargajiya, da kuma umarnin daidaiton yare) suna kai samfurin ne kawai ta prompt, kuma wani matakin tsabtacewa mai tabbatarwa a gefen mai amfani yana gyara haruffa masu ɓacewa bayan haka.
7. **Tsokaci** suna wucewa ta `uiTxComment(text, id)`, suna riƙe da `@ / [emoji] / #topic# / link` a matsayin tokens masu kwanciyar hankali; spans masu arziki waɗanda ke ɗauke da hanyoyi ana fassara su tare da riƙe mai gane hanyar, kuma saitin id na-kowane-tsokaci ne ke sarrafa maɓallin Asali ⇄ Fassara.
8. **Danmaku** (`danmaku/view.dart`): idan an kunna, fassarar gaba tana bi `[matsayi, +15s]` a matakai na `3s` tare da duba `100ms` gaba ɗaya akan rumbun HTTP na baya daban (`6` haɗi, semaphore); danmaku mai gudana yana karanta `txCachedOnly` kawai.
9. **Maɓallan ajiya**: `uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`. **UI na Saituna**: shafi guda na matakin-farko "Fasalolin AI" (`lib/pages/setting/ui_translate/`) mai ɗauke da tubbai masu zaman kansu na taƙaitaccen bidiyo na AI da fassarar AI.

**CDN na duniya (`VideoUtils.getCdnUrl`).** Ana sa hannu kan URL ɗin rafi, kuma sake rubuta sunan mai wadata (host) na URL yana sa a ƙi shi da 403 — don haka kunnawa baya taɓa sake rubuta hosts. PiliBabel tana mayar da URL ɗin geo-routed da bilibili ke ba IP ɗin mai amfani, kuma idan jerin masu neman sun riga sun ƙunshi gefen ƙasashen waje (`*.akamaized.net`, `mirror(cos|ali|hw)ov`, `cn-hk-eq-bcache`) ana fi son wannan. Saukewa, inda canza host ya zama lafiya, ƙari na fi son gefen Akamai na duniya kuma na juya zuwa wani mai nema mai sa-hanni idan layi ya tsaya ko ya ƙi ci gaba. Hanyoyin P2P na `/v/resource` har yanzu suna komawa ga relay ɗin da ake da shi don guje wa 404.

**Zaɓuɓɓukan ƙira / iyakokin da ake sani.** Domin ana sa kirtani a wurinsu maimakon a fitar da su cikin albarkatu, wasu paramitoci waɗanda ba na `Text` ba da wasu spans masu arziki har yanzu ana cika su a hankali. Kirtanin da suke maɓallan mantikawa (ana kwatanta su da `==`, ana amfani da su a matsayin sunayen kamar `简介`, ko lakabin enum da ake amfani da su a switches) da gangan **ba a sa musu sutura ba**, don guje wa lalata hali. Fassarar danmaku mafi kyau-a-ƙo'ina ce akan canvas mai gudu — a ƙarƙashin danmaku mai yawa sosai zaka iya ganin asali kaɗan kafin fassarar ta iso. Fassara na buƙatar hanyar sadarwa; idan babu, manufofin da ba Sinawa ba kawai basa aiki. Endpoint ɗin cikin gini sabis ɗin jama'a kyauta ne da bilibili ke gudanarwa — idan an taƙaita shi ko bai kasance ba, app ɗin na gaya maka kuma zaka iya komawa API ɗinka.

## Gini & tabbatarwa

Ana gina app ɗin da Flutter SDK mai patch da kuma kunshin `material_ui` / `cupertino_ui` mai patch ta `lib/scripts/patch.ps1` da `lib/scripts/build.ps1` (daidai kamar PiliNara / PiliPlus). GitHub Actions na samar da **APK na debug** a kowane push (`.github/workflows/ui-translate-debug.yml`), kuma **wallafa tag `v*` na ginawa da sakin Android, Windows da Linux** kai tsaye (`.github/workflows/release.yml`, `win_x64.yml`, `linux_x64.yml`).

<br/>

## Dandamali
- [x] Android
- [ ] iOS
- [ ] Pad
- [x] Windows
- [x] Linux

PiliBabel tana raba ginin **Android (APK), Windows da Linux** daga Releases; iOS/Pad ba a tattara su cikin wannan fork ba tukuna.

<br/>

## Saukewa

Ka ɗauki gini daga **Releases**, ko ka clone ma'ajiyar ka gina shi a gida.

### Arch Linux

Godiya ga [@nlsdt](https://github.com/nlsdt) game da kunshin (girke-girken PiliNara na wucewa zuwa PiliBabel).

```bash
sudo pacman -S pilinara      # ta hanyar ma'ajiyar Arch Linux CN
paru -S pilinara-bin         # ko ta hanyar AUR: pilinara-bin (wanda aka riga aka gina) / pilinara (tushen)
```

<br/>

## Tarihin canje-canje: 2.6.x → 3.13.31

Takaitaccen bayani kan matakan cigaba; cikakken tarihi yana cikin `CHANGELOG.md`.

- **2.6.x–3.8.x** — Ajiyar sauti ta wajen intanet da sauke fayilolin gida, tushen CDN na ƙasashen waje da gRPC, kunnawa mai daidaitawa, ƙamus ɗin wasanni/VTuber na harsuna da yawa, fassarar rubutun AI kai tsaye, fassarar danmaku a rukuni da madubin RTL.
- **3.9.x–3.10.21** — Daidaitawar PiliNara, bincike nan take a rubutu mai sauƙi/na gargajiya, bin harshen na'ura, ware yanayin sauti kaɗai, editan tsarin cikakken allo, sharhi masu zaren, tarihin gida ba tare da shiga ba, Mongolian na gargajiya ba tare da intanet ba (`mn-Mong`) tare da ƙaramin rubutu da jawo taga mara iyaka.
- **3.10.22–3.10.35** — Daidaitawar PiliNara 2.2.1 da PiliPlus (`PiliBabelData` mai ɗauka, taɓa sau biyu da yatsu biyu don danmaku, SponsorBlock `bsb.prts.cc`, tace jeri, maɓallin `skip`), ci gaba da kunnawa idan fassarar rubutu ta jinkirta, lambar BV ɗaya, kwafin rubutun da aka fassara da sabunta `GlossaryMatcher` (warware mahallin kalma, sunaye masu haruffa 2, tsaftace Ruby/Wiki, bincike na baya da mahallin take).
- **3.11.0** — An inganta daidaitawar ƙamus (daidaita rubutun gargajiya→mai sauƙi a tushe, +64 garkuwar kalmomin yau da kullum, mahallin bidiyo ɗaya na gamayya ga rubutu/danmaku da take a rubutun fassara) kuma an kammala faɗaɗa ƙamus na hukuma mai mataki 3 (+8,818 filaye, +5,685 cikakkun shigarwar harsuna 5 zuwa 31,014 / 34,663 a wasanni 20; kalmomi 34,684 har da `ananta`, `genshin`, `wuwa`, `hi3`, `ak`, `ba` 100%, `bd` 100%, `zzz` da `imas`/`holo`/`niji`).
- **3.11.1** — An ƙara saurin `GlossaryMatcher` ta hanyar fihirisar bitmask ta prefix mai raka'o'i 2, bincike zagaye ɗaya na mahalli da kalmomi, teburin O(1) BMP gargajiya→mai sauƙi da hanyoyin sauri marasa ƙarin ƙwaƙwalwa (gina fihirisa 7.6× da sauri ~260 ms, bincike daidai 35×, jeri/EN/rubutu/danmaku 102×–660×, sharhin haruffa 500 763× da sauri 5.8 ms; sakamako 100% iri ɗaya kuma an kiyaye cache).
- **3.11.2** — An gyara jinkiri da kuskuren fassara ta ciki: zaɓin samfuri (`Auto / 2B / 9B / 35B`) da juyawa ta atomatik (na asali `Index-Translate-2B`, gwajin `35B/9B` a bango, komawa kan 504), keɓaɓɓen layin precache mai ƙaramin taga, soke gaskiya da `CancelToken` (`25s/75s`), sake gwadawa da jinkiri (`2s→300s`), tafkin haɗin Keep-Alive da madadin fassarar rubutu 4-hanya (abubuwa 20 `1.07s` / matsakaici `0.49s`, layi 20 `3.50s`, an kiyaye cache).
- **3.11.3** — An gyara mai ƙidayar barci mai nuna `0 min` sau uku (tabbatar da placeholder, gyaran cache ta atomatik, samfura masu tsayi) da maɓallan ƙasa da suka yanke (`Wrap`); an inganta maɓallin **Hanyar Sauti** a ƙasan dama na player (gumaki + lakabi, haskakawa, alamar zaɓi, kiyaye matsayi) tare da zaɓuɓɓuka 2 a *Saituna → Fassarar AI* (*Harshen App* / *Sautin Asali*, cache yana nan).
- **3.11.4** — Daidaita PiliNara/PiliPlus: gyaran saurin haɗa danmaku (fihirisar baya, IPC na ginshiƙi, Worker na gama gari, warwarewa ba tare da intanet ba), tsaftace PiP da refcount, mahallin multi-P da tsallaken lokaci na AI, sabunta token ta atomatik da Geetest4, rukunin AIGC/jerin uwar garke/tsallaken ms na SponsorBlock, mai zaɓi mai bincike, iyakar shafin shahararru, kariyar TCP/danna mai tsawo/kwafi a kai tsaye, gyaran CDN/ƙara ƙara da tebur (cache yana nan).
- **3.11.5** — Gyaran gaggawa na farin allo lokacin buɗe manhaja saboda rashin daidaituwar adadin filayen Hive a `LoginAccountAdapter` (`writeByte(6)` → `writeByte(5)`), tare da gyaran `account.hive` ba tare da asarar bayanai ba da matakin tace sabuntawar gwaji mai tsauri (cache yana nan).
- **3.12.0** — Babban gyaran UI na kumfa na Material You (M3 Expressive) da motsi a duk manhaja (tsarin launin Material You da duk fasaloli suna nan): sandar ƙasa mai yawo a buɗe ta tsoho tare da matsewa/faɗaɗawa mai siffar "bango marar ganuwa", sauyi 1:1 mai Layer ɗaya da mai nuna shafi mai kulle; *Saituna → Salon Tsari & Motsi* (PiliBabel/PiliPlus na gargajiya, Cikakke/Rage/Kashe, samfoti) da saƙon kumfa na atomatik a ƙananan na'urori; faɗaɗa fassarar rubutu da ke alaƙa da `Pref.videoTitleFull`, gyaran yankewar rubutu, daidaiton waya/allon kwamfuta/tebur, farfaɗo da `LoginAccountAdapter` da gyaran sandar bincike (cache yana nan).
- **3.12.1** — Gyaran tushen mai duba sabuntawa: ƙara `?per_page=10` (~26 KB gzip) da `10s` Dio timeout, hana gwajin 10s rufe tagar da ke buɗe, dakatarwa nan take akan `HTTP 403/429` tare da `/releases/latest` redirect, tazarar `15 min` da kwatancen SemVer (cache yana nan).
- **3.12.2** — Cikakken gyara na tsarin fassarar UI, gudu, cache, haɗa rubutu mai wadata, da raba bututun danmaku (P0–P3): `250ms` periodic throttle, continuous worker pool mai layukan LIFO guda 4 (taken/UI > sunaye > precache iyaka 3), saurin `Index-Translate-2B` ga live UI a `auto` (timeout `10s`, gwajin cikakkiyar jumla `4s`, ceto na gaggawa zuwa `2B`), micro-batch JSON (6/8) tare da madadin, rigakafin fassarar take a `RcmdController` da `HotController`, mayar da kiran `uiTx` masu canzawa 201 zuwa `uiTxP`, ajiye na `4s` tare da dirty flag da background flush, `RichTextTranslationMerger`, raba HTTP pools `interactive` (12) da `background` (6), `AsyncSemaphore`, `txCachedOnly`, `3s`-stride lookahead da ƙarin fassarar sashi (an kiyaye cache).
- **3.12.3** — An kammala ƙananan gyare-gyare da faɗaɗa shafukan sakandare: an mayar da kira 3 na ƙarshe masu layuka da yawa na `uiTx` zuwa `uiTxP` (0 sun rage a `lib/`), an gyara `_effectivePrecacheBatchSize` a `_pumpWorkers()`, an ƙara fassarar take a bincike, bidiyon mahalicci, masu alaƙa da dynamic feed, an faɗaɗa `RichTextTranslationMerger` zuwa repost da opus (lambar/LaTeX ba a taɓa ba), kuma an sabunta dukkan README 45 (`promptRevision = 11` yana nan).
- **3.12.4** — Inganta UI, sauyi mai laushi da Android Live Updates mai matakai biyu ba tare da whitelist ba: an cire tsohon `NavigationBar` a Jigo da Launi; sauyin `PiliBabel ⇄ PiliPlus` ya yi laushi; gunkin Tsari da Motsi ya koma `Icons.dashboard_customize_outlined`; an ƙara animasyon kumfa mai sauri a sabunta shafin gida (ba jinkiri); an sake gina sanarwar rage inganci a matsayin kumfa Material You; an ƙarfafa `MediaSession` kuma an ƙara Android 16+ `Notification.ProgressStyle` don saukewa da subtitles (`promptRevision = 11` yana nan).
- **3.12.5** — Haɗaɗɗen Taƙaitaccen Bidiyon AI (Zaɓi A): ya haɗa taƙaitaccen Bilibili na kyauta da tattaunawar AI ta musamman a maɓallin `AI` guda ɗaya mai aiki da `BubbleSegmentedControl`, yana buɗe taƙaitaccen kyauta ba tare da API ba, yana fassara `summary`/`title`/`content` ta `uiTx`, ya ƙara tsalle da lokaci, kwafi/sabuntawa, katunan jagora da haɗaɗɗen saituna (`promptRevision = 11` yana nan).
- **3.13.0** — Sabunta alamar tambari gaba ɗaya a kowane dandamali (`C5-5D`): an maye gurbin tsohon hasumiya da koren `P` da sabuwar hasumiyar Babila mai lanƙwasa 5 fari ƙal kan `#000000 → #3A6DA2` — alamomin launcher, Android adaptive vector da alamar sanarwa/Live Updates, allon farawa na Android/iOS, Windows `.ico`, tray da fakitin macOS/Linux, hoton «Duka» a Dynamics, shafin Game da, alamar ajiyewa da duka README 45 (`promptRevision = 11` an kiyaye).
- **3.13.1** — Ya maye gurbin sararin katin “An daina gani a nan” a shafin farko da ɗan siririn layin raba kumfa a kwance (`RcmdLastSeenDivider` ta `SliverMainAxisGroup`) mai fassarar `uiTx` kai-tsaye da shirye-shirye, kuma ya sabunta hotunan nuni guda 9 na EN/ZH/JA (`promptRevision = 11` an kiyaye).
- **3.13.2** — An ƙara juyawar launi ta atomatik bisa bakan launi (a kunne tun farko, lokacin buɗewa da dawowa, matakai 1–100, yanayin Rashin Maimaitawa da sake saita asali ta sake danna launi) kuma an haɗa tsarin UI kumfa na PiliBabel a allunan Android, Windows da Linux (maɓallan zagaye a saman hagu, mashigin kumfa na tsakiya mai faɗi mai daidaitawa, ginshiƙai 6 da naɗewa/buɗewa da wheel ɗin linzamin kwamfuta; `promptRevision = 11` an kiyaye).
- **3.13.3** — An gyara wurin maɓallan zagaye a saman hagu da tsakiyar ƙararrawar sanarwa a allunan Android, Windows da Linux; an hanzarta buɗe shafin gida ta sake amfani da prefetch, loda shafi a layi daya da jinkirta WebView2; an sanya motsi masu yawa da sauyin launi su zama masu santsi (`AppTransitionScheduler`, `RepaintBoundary`); kuma an hanzarta fassarar subtitle da danmaku da layin sauri `2B`, ƙananan gungu na layi 8, ceton JSON na ɓangare da tafkin haɗi mai sauri (`promptRevision = 11` an kiyaye).
- **3.13.4** — An gyara karo da fassarar shafukan bayanan martaba (gajerun fassarori a harsuna 10 da sabunta `MemberPage` / `UserInfoCard` kai tsaye); an haɗa fayiloli 17+ zuwa fassarar AI; an ƙara cikakken goyon bayan yanayin kwance a wayoyin Android (a kunne tun farko da ƙaura sau ɗaya, ƙaramin sanda `52px`); kuma an daidaita motsin rufewa/buɗewa tsakanin saman sanda da kumfar ƙasa a dukkan dandali (`promptRevision = 11` an kiyaye).
- **3.13.5** — An ƙara Uyghur na Latin mai saukewa idan an buƙata (`ug-Latn`, ULY 2008, LTR da daidaitaccen babban harafi) kuma an mayar da Mongolian na gargajiya (`mn-Mong`, ƙamus + `Noto Sans Mongolian`, an rage ~689 KB) zuwa fakitin saukewa mai santsin ci gaba, multi-CDN, SHA-256 da gogewa idan ba a amfani; haka kuma an kunna gilashin hazo Kashi 1–2 (`GlassSurface`, matakai 3, OLED, `BackdropGroup`) a gida, shafuka 5, kewayawa, bayanin martaba da bincike (`promptRevision = 11` an kiyaye).
- **3.13.6** — An kammala gilashin hazo Kashi 3–5: murfi, shafukan ƙasa, tagogi, menu, Toast da sassa (`GlassAppBar`), shafukan saituna (`extendBodyBehindAppBar` + sararin sama) da HUD na kafofin watsa labarai (`AppBarAni` ba tare da hazo idan ya ɓoye ba, `QualityDowngradeBubble` guda ɗaya, `AudioPage` mai bango mai hazo da alamar `GalleryViewer`; `promptRevision = 11` an kiyaye).
- **3.13.7** — An sabunta sandar saman shafin gida zuwa motsi na matakai 3 (bincike ya dunkule zuwa da'ira → haɗewa a tsakiya → ragewa tare, akasin haka lokacin buɗewa), an sanya gilashin hazo ya zama mai bayyana launi sarai, kuma an ƙara Turanci na haruffan Shavian mai saukewa (`en-Shaw`, injin Dart zalla + `Noto Sans Shavian` a `en_shaw_pack.zip`, SHA-256; `promptRevision = 11` an kiyaye).
- **3.13.8** — An gyara babbar matsalar ɓacewar akwatin bincike a `SearchPage` (`GlassAppBar` mai iyakataccen tsayi da bayyanannen salon rubutu), kuma an sake tsara motsin sandar saman shafin gida ya zama mai santsi sosai (540/580ms, daidaitaccen ƙanƙancewa ba tare da dawowa baya ba, `RepaintBoundary` + `Visibility` mai ɗorewa, motsi nan take a babban allo; `promptRevision = 11` an kiyaye).
- **3.13.9** — An haɗe rufe/buɗe sandar saman shafin gida zuwa motsi ɗaya mai santsi lokaci guda (`540/580ms` da `easeInOutSine`: sandar bincike tana raguwa yayin da kararrawa da hoto ke manne a damanta suna zamewa sama-hagu tare) kuma an gyara ɓacewar siginan rubutu a akwati fanko na `SearchPage` (`flightShuttleBuilder` + jinkirta mai da hankali; `promptRevision = 11` an kiyaye).
- **3.13.10** — An cire zoben gilashi fari a wajen hoton mai amfani don ya yi daidai da maɓallin sanarwa (`42×42` / `38×38` / `36×36`), kuma an hanzarta motsin sandar sama (`280/300ms`, ragewa `150/165ms`) don duka biyun su ƙare kafin kumfar ƙasa (`360/390ms`; `promptRevision = 11` an kiyaye).
- **3.13.11** — An ƙara lanƙwan nauyi na parabola ga sandar sama a duk dandamali da juyawa (`280/300ms`), an ɗaga gilashin hazo zuwa ƙarni na 3 mai haske sosai (`0.10–0.22`), kuma an tabbatar da daidaiton girman hoto da maɓallin sanarwa (`42/38/36`; `promptRevision = 11` an kiyaye).
- **3.13.12** — Binciken gilashin hazo na gaba ɗaya: an mayar da duk rufin da suka kasance masu gaskiya (`AppBarAni`, `GalleryViewer`, `AudioPage`, `DynamicsPage`/`MinePage`, duhun baya na dialog) zuwa masu gaskiya kuma an bar gilashi kawai a saman abubuwa masu kauri. Haka kuma an dawo da halayen juyawa na asali na wayar Android (cikakken allo kai tsaye a bidiyo/live; `promptRevision = 11` an kiyaye).
- **3.13.13** — An gyara kurakuran kulle juyawa guda 5 da suka hana shafukan Gida/Dynamics/Ni juyawa a kwance a wayar Android, yayin da bidiyo/live ke ci gaba da cikakken allo kai tsaye. An mayar da gilashin kristal kan `DynamicsPage`/`MinePage` da Turanci a `.github/release-notes.md` (`promptRevision = 11` an kiyaye).
- **3.13.14** — Yana zame sandar shafuka ta sama zuwa tsakiya da sauƙi a yanayin kwance/faɗi idan maɓallan sama-hagu 3 suka ɓoye (`layoutWideTopBar`). Haka kuma an gyara manyan kurakuran AudioPage guda biyu: tsayawar ci gaba/dakatarwa a layin madadin da ɓacewar jimillar lokaci (`promptRevision = 11` an kiyaye).
- **3.13.15** — An matsar da alamar dogon hoto a ƙananan hotunan `ImageGridView` daga ƙasa-dama zuwa sama-dama tare da iyakar faɗi da gajartawa layi ɗaya don kada ta yi karo da `CoverTranslateButton` (`promptRevision = 11` an kiyaye).
- **3.13.16** — Ya haɗa dukkan gyare-gyaren kwanciyar hankali na rukuni A guda 24 daga PiliNara da PiliPlus: Akamai Range (403), tashoshin UPOS, cache WBI, sabunta `csrf`, `onCloseAll`/`exitDesktopPip`, Linux `xdg-open` da Wayland fix, da `replyCast` `memberV2` (`promptRevision = 11` an kiyaye).
- **3.13.17** — Ya haɗa rukunonin B1, B2, C1 da C2 daga PiliPlus (abubuwa 24): `playOwner`, `isPipMode`, izinin emote, ci gaban hoto, ranar bincike, hanyoyin PGC, `app_logo.png`, allon magoya baya, iOS `PingFang SC`, gRPC `UpdateAck`/`GetTotalUnread`, `dimension`, `CommonReloadMixin` (fayiloli 19), `dlna_dart 0.1.4`, Linux AppStream, `PlayerBar` da `ThemeExt.bold` a fayiloli 42 (`promptRevision = 11` an kiyaye).
- **3.13.18** — Gyaran tushen yanayin sauti (sauti biyu, play/pause mara aiki, tilasta layin ajiya): dakatar da `PlPlayerController` a `/audio`, raba `MediaProxy` (`video`/`audio`), daina sanya `Referer` ga `BiliDroid`/`noReferer`, motsa `stream-lavf-o` zuwa `setProperty`, tace kurakuran zaɓin mpv da bayyanannen `play()`/`pause()` (`promptRevision = 11` an kiyaye).
- **3.13.19** — An gyara Issue #19 (shafin bincike na Windows): an iyakance tsayin `appBar` a `SimpleScaffold`, an ƙara `24px` saman taga mara iyaka don hana `DragToMoveArea` rufe wuri, duka kwayar bincike tana dannuwa kuma an ƙara `Ctrl+K` (`Cmd+K`) (`promptRevision = 11` an kiyaye).
- **3.13.20** — An gyara bambancin launi na kumfan bidiyo mai baƙin allo da juyin aika danmaku (gilashi mai duhu, rubutu fari), an ƙara saitin daidaita fassarar kalmomi na musamman (tsoho KUNNE), kuma an taƙaita yankunan IP (`promptRevision = 11` an kiyaye).
- **3.13.21** — Babban gyaran alamomin rubutu na dukkan harsuna 159: an gyara apostrophe da waƙafi a Uyghur Latin (`ug-Latn`, ASCII `'`), an ƙara `punctuation_normalizer.dart` kuma an gyara cache ta atomatik (`promptRevision = 11` an kiyaye).
- **3.13.22** — An gyara tagar sabuntawa: an cire ƙarin hanyar haɗin commit, an gyara maɓallin `Github` a 302 fallback (yana buɗe shafin Release koyaushe) (`promptRevision = 11` an kiyaye).
- **3.13.23** — An gyara rufaffiyar sashin kan shafi bayan fassara: idan fassarori suka iso a hanci ba zato ba tsammani kuma kan shafi ya yi tsayi, mashigin app ɗin da aka pin baya sake auna tsayin faɗaɗadden sashi, don haka layukan ƙasa (jerin caji da balagar jiragen ruwa) sun yanke bayan mashigin shafukan; yanzu ana sake auna tsayin duk lokacin da aka sake gina delegate kuma ana bi sai da nau'in fassara (`promptRevision = 11` an kiyaye).
- **3.13.24** — An inganta injin rubutu zuwa Shavian (`en-Shaw`) da aka gina a ciki zuwa shavian-transliteratar v1.0.0: an gyara rubutun Amurka (haɗaɗɗun r kamar `car` → 𐑒𐑸, wasalin LOT 𐑪, alamar `and` 𐑯) kuma ana goyon bayan ka'idojin ReadLex (tsoho) da General American; slider na ReadLex / General American yana buɗewa da rufewa a hankali ƙasa da zaɓin harshen app kawai idan an zaɓi Turanci (Shavian) (`promptRevision = 11` an kiyaye).
- **3.13.25** — An gyara matsala da ke faruwa lokacin juyawan launi: a yanayin haske, background na ƙasa na babban shafin na iya canza zuwa launi guda (kamar kore mai duhu) ya kuma tsaya a turke har sai launin gaba. A yanzu background na ƙasa yana da shafi ɗaya na solid color a cikin RepaintBoundary da a ke canza key dinsa tare da launin background da generation na juyawa, don haka kowace canje canza launi na gina shafi na sabo.
- **3.13.26** — An gyara kuskuren lamba da maimaitawa marar iyaka a fassarar subtitle: gano lalacewa na bai daya, dakatar da stream da wuri da sake gwadawa da `9B`, kin karbar gurbatattun JSON slot, da `verifierVersion = 3` (`promptRevision = 11` an kiyaye).
- **3.13.27** — An ƙara dacewar HDR da Live Photo a dukkan hotuna (alamomi a saman hagu, toka→lemu, HDR na Android 14+) tare da kumfan saƙonnin da ba a karanta ba na gilashin Material You da za a iya jawo su su fashe daga sama zuwa ƙasa (`promptRevision = 11` an kiyaye).
- **3.13.28** — An inganta kumfan saƙonnin Material You: siffar da'ira cikakke (digo, lamba 1–2, `99+`), gyara wurin sama-dama ba tare da rufe kararrawa ba, bin yatsa 1:1 ba tare da jinkiri ba da fashewa mai rai irin ta QQ (`promptRevision = 11` an kiyaye).
- **3.13.29** — An ƙara ƙaura da cache na Bilibili na hukuma a Android, Windows da Linux (nemar izinin Shizuku ta atomatik, SAF/babban fayil, gano kwamfuta ba tare da izini ba, jerin duba da za a zaɓa, sake haɗawa kan layi da adanawa ba tare da intanet ba) da sanya lambar zagaye a cikin maɓallin zagaye (`promptRevision = 11` an kiyaye).
- **3.13.30** — An mayar da maɓallin shigar da cache zuwa dubawa da kwatantawa ta atomatik (bidiyo/sauti daban, jerin zaɓe na asali, zaɓin hannu sai idan ya gaza) kuma an ƙara santsin motsi da gilashin hazo ga dukkan tagogin app (`promptRevision = 11` an kiyaye).
- **3.13.31** — An gyara gano Shizuku akan Android (`ShizukuProvider`, tura kuskure, `onResume`, bincike biyu). An cire bincike ta atomatik yayin buɗe cache da tagar 'Kada a sake nunawa'. An gyara lissafi da ba ya sabuntawa yayin goge bidiyon cache a babban fayil tare da santsin ɓacewa. An sabunta menu na ɗigo 3 zuwa gilashin hazo bayyananne ba tare da rufe maɓallin ba (`promptRevision = 11` an kiyaye).

## Rahoton fasalolin da aka gada (daga PiliNara / PiliPlus)

Abin da ke ƙasa duk ana ɗauke shi daga PiliNara (kuma, ta hanyar, PiliPlus); PiliBabel ta ƙara layin fassara na AI a saman.

**UI & daidaitawar dandamali**
- [x] An sake sunan app bisa dandamali don app da yawa su iya zama tare (PiliBabel na shiga tare da PiliNara)
- [x] An gyara rander Flutter a ƙarƙashin ɗakin-ƙarami na Xiaomi HyperOS ([#161086](https://github.com/flutter/flutter/issues/161086), ta [venera#467](https://github.com/venera-app/venera/pull/467)); motsin baya-mai-hasashen akan Android
- [x] Ana iya daidaita tsari/ƙidaya na katunan "Nawa"; gabatar da katunan-tarihi da sashin "kalla daga baya"
- [x] Sauya sidebar ta atomatik mai faɗin haɓakawa da za a iya daidaitawa; kwafi-hotuna daga dogon-danne / danna-dama; babban sabuntawa na salon MD3E

**Tsarin font** — tarin shigo-da-haɗaɗɗe mai jan gefe da content-hash, an haɗa fontunan danmaku cikin tarin guda, `loadFontFromList` tare da tallafin ttc, da sunayen dangi na hash-ASCII-mai-tsabta.

**Kunnawa, ɗakin-ƙarami & inganci** — ɗakin-ƙarami na cikin app (ja, gyara girma, tsalle SponsorBlock, PIP na tsarin atomatik, mashin ceto-kai na kai tsaye), kunnawar sauti-a-lokaci-guda, ƙara sauti a cikin app har zuwa 200%, yankin CDN na bidiyo na musamman da zaɓin node na yanki tare da gwajin jinkiri, ingancin tsoho na rabi/cikakken-allon daban, kullen gudu na hannu-sama, sarrafa madannin allo, lokutan SuperChat na kai tsaye, bugun zuciya na kai tsaye don kusancin magoya baya.

**Rubutun allo, AI & offline** — rubutun allo biyu-harshe da salo na biyu mai zaman kanta, nazarin rubutun allo na AI (endpoint na musamman mai dacewa da OpenAI, tsalle lokaci, samfuran, tattaunawar da aka adana, maida lafiya idan babu rubutu), fitar da WEBVTT/SRT, kallon cache-offline biyu tare da sarrafa babban fayil & adana metadata, fitar da saukewa zuwa babban fayil ɗin Download na jama'a (Android).

**Danmaku & toshe** — sikeli mai ƙarfi na danmaku-merge ([Pakku.js](https://github.com/xmcp/pakku.js)-salon), toshe regex na gani bisa-jeri tare da shigo/kaya fitar, tsalle-segment na SponsorBlock, mashin ci-gaba mai ƙarfin Gaussian-kernel.

**Tacewar Shawara / dinamik / tsokaci** — kalmomin take/UP/tasha, tsawon lokaci, ƙidayar-wasa, ƙimar-kauna, keɓancewar UP-da-ka-biyu, tacewar marar-izini/kuɗi-kawai, fararen jeri na rabawa, dinamik kasuwanci/marar-izini, keɓancewar tsokacin-UP-da-kanta da tsokacin-da-a-ɗaure, yanayin feed-merge na App+Web.

**Dinamik, bincike & bayanan mai amfani** — bayanan kanka na UP, mai-maye-suna-mai-bayanai a faɗin sarari 13 na suna, tsarin tsokaci-nested mai zaman kanta, tace kalmar maɓalli ta gida, tsalle gajeriyar-hanya b23.tv, badge kuɗi-kawai, maɓallin ɓoye-mai-fasa-shawara, nuni na XP na tsabar kudi.

**Inganta kai tsaye (Live)** — kwamandan sa tafiya-da-medal, DLNA cast mai son HLS, nuni lokaci SuperChat, layin sarrafawa na ƙasa na ɗakin-ƙarami don ceto-kai.

**Haɗin tsarin & kwamfuta** — SMTC na Windows, MPRIS na Linux (`audio_service_mpris`), sake ginin maganin audio-focus.

<details>
<summary>Cikakken fasalin/lissafin gwani na asali (kalmi-da-kalmi, daga PiliNara — danna don faɗaɗa)</summary>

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

## Sanarwa

PiliBabel aiki ne na sirri, mai sha'awa, ana bayar da shi **don koyo da gwadawa kawai**; da fatan za ka goge shi cikin **sa'o'i 24** na saukewa.

- PiliBabel app ce **ta ɓangare na uku mai zaman kanta kuma ba ta da hukuma** kuma **ba ta da alaƙa da, ba a amince da ita, kuma ba a tallafa mata ba daga bilibili**.
- An tattara dukkan API ɗin daga manyan hanyoyin jama'a na hukuma; **ba a samar da abun ciki na ɗan-karya, mai izini-fiye-da-kima, ko wucewar-biyan kuɗi ba**.
- **Fassarar AI na tafi a kan endpoint ɗin samfurin ɓangare na uku.** A tsoho, shi ne sabis ɗin Index-Translate na jama'a kyauta na bilibili; idan ka sauya zuwa API ɗinka, shi ne endpoint ɗin da ka daidaita. Ingancin fassara da biyayya alhakin mai amfani ne da mai ba da samfurin da aka zaɓa; wannan aikin **bai ɗauki samfuri ko maɓallin API ba**.
- Ka girmama haƙƙin mallaka da Sharuɗɗan Sabis ɗin bilibili. Ka yi amfani da hankali.

Da girmamawa ga marubutan asali da na upstream bisa gudunmawarsu ta tushen-buɗe:
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — aikin iyaye na kai tsaye na PiliBabel
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — dangin samfurin fassara na tushen-buɗe da injin cikin gini ke kira

Idan wani abun ciki ya keta hakinka, da fatan za ka tuntuɓe mu don a cire shi.

<br/>

## Lasisi

PiliBabel na ƙarƙashin **GNU General Public License v3.0 (GPL-3.0)** — lasisi ɗaya da PiliNara, PiliPlus da PiliPala. Domin aiki ne mai tasowa, **PiliBabel dole ne a rarraba ta ƙarƙashin GPL-3.0**: ana iya amfani da ita, karatunta, rabawa da gyarawa, in ka riƙe lasisi ɗaya, sanarwar haƙƙin mallaka, da rubutun lasisin nan. Duba [`LICENSE`](./LICENSE).

Sassan ɓangare na uku (kunshin Flutter, [`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect), [`media-kit`](https://github.com/media-kit/media-kit), [`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer), [`dio`](https://pub.dev/packages/dio), da sauransu) suna ƙarƙashin lasisoshin nasu.

Font ɗin **LXGW WenKai** da aka haɗa yana da lasisi na daban ƙarƙashin **SIL Open Font License 1.1**; rubutun lasisinsa na cikin app a matsayin `assets/fonts/LXGWWenKai-OFL.txt`.

<br/>

## Godiya

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — dangin samfurin fassara na tushen-buɗe na bilibili, da endpoint ɗin jama'a kyauta mai bayan injin cikin gini
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) (霞鹜文楷) — font ɗin Sinawa na tushen-buɗe da aka haɗa da app, ƙarƙashin SIL Open Font License 1.1
- da sauransu
- An yi wahayi daga "fassasar mahada ta AI" ta hukuma ta bilibili.
<br/>

---

> **Bayanin harshen takardu.** An rubuta wannan README da fassarorinsa kuma ana kula da su da taimakon kayan aikin fassara na AI; idan wata jimla ta yi kamar ba daidai ba, sigar Turanci ce mizanin.
