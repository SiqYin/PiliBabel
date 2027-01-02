> **Taarifa:** kusambaza vifurushi vya usakinishaji wa PiliBabel bila ruhusa ni ukiukaji wa haki. Tafadhali pakua tu kutoka kwa chaneli rasmi ya [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Taarifa kamili: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <p><sub><i>Nembo: Mnara wa Babeli wa mzingo wa kidhahania na wa kisasa — mwezi mwandamo mitano myeupe yenye ncha kali ikipanda juu kwa mpangilio, ikiashiria lugha mbalimbali kuungana bila mipaka.</i></sub></p>
    <h1>PiliBabel</h1>
    <p><b>Mteja wa Bilibili wa mtu wa tatu, wenye tafsiri inayotumia AI.</b></p>
    <p>Babel — kuvunja kikwazo cha lugha, ili kila mtu aweze kufurahia bilibili kwa lugha yake mwenyewe.</p>
    <p>Inaunganisha orodha rasmi ya lugha 151 za bilibili na lugha 7 nyingine ambazo hazingizi — Kichina cha Jadi, Kiu kilichorahisishwa na cha Jadi, Kihokkien cha bara na cha Taiwan, na Kizhuang, Tâi-gí.</p>
    <p>Tafsiri hufanya kazi mara moja kwenye modeli ya bure ya bilibili yenyewe — hakuna ufunguo wa API unaohitajika.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <b>Kiswahili</b> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_en_home.jpg" width="32%" alt="Nyumbani" />
    <img src="assets/screenshots/readme_en_dynamics.jpg" width="32%" alt="Dinamiki" />
    <img src="assets/screenshots/readme_en_mine.jpg" width="32%" alt="Mimi" />
</div>

<br/>

> **Kanusho.** PiliBabel ni mteja **asiye rasmi, wa chanzo-wazi, wa mtu wa tatu**. **Haihusiani na, haijaungwa mkono na, wala haijasomwa na** bilibili / bilibili Inc. Kila API inakusanywa kutoka kwenye endpoints za umma rasmi; **hakuna maudhui ya malipo yanayofunguliwa wala kuvunjwa**. Tafadhali soma sehemu kamili za [Kanusho](#kanusho) na [Leseni](#leseni).

## PiliBabel ni nini?

PiliBabel ni **fork huru ya mtu wa tatu iliyojengwa juu ya [PiliNara](https://github.com/Starfallan/PiliNara)**, na inarithi kila kitu ambacho PiliNara inarithi:

```
bilibili (official public API)
        ▲
   PiliPala / PiliPalaX        — mradi wa asili
        ▲
   PiliPlus                    — fork hai
        ▲
   PiliNara                    — fork ya PiliPlus (marekebisho ya kibinafsi)
        ▲
   PiliBabel  ← uko hapa        — fork ya PiliNara
```

PiliBabel inahifadhi **kila kipengele cha PiliNara / PiliPlus** (ona [kumbukumbu za vipengele vilivyorithiwa](#kumbukumbu-za-vipengele-vilivyorithiwa-kutoka-pilinara--piliplus) karibu na mwisho) na inaongeza **uwezo mkuu wa mamlaka mbili ambao wateja wa upstream hawana**:

> **Tafsiri ya kiolesura na ya maudhui kwa AI** — programu nzima (lebo za UI, vichwa vya video, majina ya UP, maoni, dinamiki, feed, na hata danmaku za moja kwa moja) huonyeshwa kwa lugha ambayo **wewe** unachagua.

Na kuanzia 1.0 inafanya hivyo **mara moja kutoka kwenye kisanduku**: modeli ya tafsiri **imejengwa ndani**. bilibili iliweka wazi familia yake ya modeli za tafsiri, [Index-Translate](https://github.com/bilibili/Index-Translate), na inatoa huduma yake kupitia endpoint ya umma ya bure. PiliBabel inakuja ikiwa imeelekezwa kwake, hivyo tafsiri hufanya kazi mara tu unaposakinisha programu — hakuna usajili, hakuna ufunguo, hakuna bili. Kama unapendelea kutumia modeli yako mwenyewe, njia ya API yako bado ipo, kwa mguso mmoja tu.

> **Sauti ya headphone inayobaki katika ulinganifu kwa kweli** — kwa headphone za Bluetooth au za waya, sauti haitangulii nyuma ya picha tena. Programu rasmi inafanya hili sahihi; PiliNara na PiliPlus hazifanyi, bila mipangilio ya ziada. PiliBabel sasa inaomba **AudioTrack** kutoka mpv kwanza, ambayo *inapima* ucheleweshaji wa pato la sauti kwa njia ile ile ya mteja rasmi, badala ya **OpenSL ES**, ambayo inau*kadiria* tu.

## Vipengele muhimu

- **Sauti ya headphone sawa.** Kicheza sasa kinatumia backend ya **AudioTrack** ya mpv kwa chaguo-msingi (mpangilio `audiotrack,aaudio,opensles`) badala ya **OpenSL ES**. AudioTrack inaripoti ucheleweshaji wa pato *uliopimwa* — inasoma idadi ya fremu zilizochezwa na alama ya wakati ya kuonyesha ya kifaa — ambayo ni jinsi hasa programu rasmi ya bilibili na `MediaSync` ya Android yenyewe wanavyoshikilia picha na sauti pamoja. OpenSL ES inau*kadiria* tu, hivyo kwenye headphone za Bluetooth saa ya sauti ilitangulia na pichi ilitangazwa mapema. Katika majaribio, ucheleweshaji umekwisha kwa kiasi kikubwa. Unaweza kupanga upya wakati wowote kwenye Mipangilio → Video → Kifaa cha kutolea sauti.

- **Tafsiri ya AI, kila mahali.** Vikaratasi vya kusafirisha, kadi za video, kurasa za maelezo, maoni, dinamiki, na sehemu za Mimi / Vipendwa / Historia / Ujumbe / Utafutaji — uteuzi wa kina wa kimataifa unashughulikia **stringi za UI zaidi ya 1,650+**, pamoja na maudhui yanayobadilika (vichwa, majina ya waandishi, idadi za vitendo).
- **Injini mbili, swichi moja.** *Iliyopachikwa* (chaguo-msingi) hutumia **Index-Translate** ya bure ya bilibili (`Auto / 2B / 9B / 35B`; `Auto` huelekeza UI ya moja kwa moja kwa `Index-Translate-2B` ya haraka pamoja na uokoaji wa haraka wa `2B`). *API Yako* inasaidia `/chat/completions` yoyote inayolingana na OpenAI.
- **Orodha moja ya lugha, injini zote mbili.** Orodha ya lugha lengwa haikugawanywa kulingana na injini — orodha ile ile hutokea kwa injini yoyote utakayochagua. Inaunganisha **lugha 151** za modeli rasmi ya bilibili na **lugha 7 nyingine ambazo hazingizi** — Kichina cha Jadi, Kiu kilichorahisishwa na cha Jadi, Kihokkien cha bara na cha Taiwan, na Kizhuang, Tâi-gí. Tofauti za kanda na za maandishi zinabaki **ingizo tofauti** badala ya kuunganishwa — Kiarabu cha Morocco / Misri / Najdi / Levantine kila kimoja ni chaguo chake chenyewe, na vivyo hivyo Kiserbia cha Kyrillic-dhidi-ya-Kilatini, Kiuzbeki na Kiurdu.
- **Uwazi kuhusu ufunikaji.** Lugha zilizo ndani ya orodha rasmi hufunikwa na modeli ya bilibili. Zile chache zilizo nje yake — Kichina cha Jadi, Kiu kilichorahisishwa na cha Jadi, Kihokkien cha bara na cha Taiwan na Kizhuang, Tâi-gí — bado zinaonekana kwenye orodha, zikiwa zimealama hivyo, ili ujue kwa mtazamo mmoja kwamba matokeo bora yanaweza kuhitaji modeli yako.
- **Tafsiri mara moja, kisha inakaa.** Kila stringi ya chanzo inatafsiriwa **mara moja kamili**; matokeo yanahifadhiwa kwenye kifaa na **hayatafsiriwi tena kamwe** unapofungua upya skrini — kanuni ile ile ya mteja rasmi, kwa tafsiri thabiti na zinazotabirika.
- **Geuzo la Asili ⇄ Tafsiri kwa kila maoni** (ikonu ndogo, si neno la Kichina). `@mentions / [emoji] / #topics# / links` zinahifadhiwa kama tokeni, na **maoni yenye viungo bado yanatafsiriwa huku kiungo kikibaki kinabonyezeka**.
- **Tafsiri ya danmaku (弹幕)** — geuzo la kujitegemea kwenye safu ya vidhibiti ya juu-kulia ya kicheza, **limezimwa kwa chaguo-msingi** na linalindwa na uthibitisho ambao maandishi yake yenyewe yanatafsiriwa. Ukiliwasha, danmaku zilizo mbele ya kiweko cha kucheza zinatafsiriwa mapema **kwa makundi ya sekunde ~15** (kutafuta katikati kushughulikiwa sahihi, si kutoka mwanzo), hivyo tafsiri kwa kawaida iko tayari muda inapoingia kwenye skrini.
- **Geuzo la hali ya kufikiri** (`enable_thinking`) kwa ubora-dhidi-ya-mbio, pamoja na vitufe vya **"jaribio la tafsiri"** na **kufuta cache** kwenye mipangilio.
- **Kubadilisha lugha kwa kasi**: maombi yaliyopangwa kwa makundi yenye ushindani mdogo dhidi ya cache ya kudumu; kubadilisha lugha kunajenga upya skrini ya sasa mara moja kwa lazima, ili usibaki ukitazama maandishi yasiyotafsiriwa. Kuzima tafsiri ya AI kunarejesha UI nzima kwenye maandishi ya asili na hakuna maombi yanayotumwa kabisa.
- **Mwongozo wa kuanza mara ya kwanza.** Mara ya kwanza unapofungua programu, kidirisha cha Kiingereza kinapendekeza kuwasha tafsiri. Kukikubali kunawasha tafsiri, kuchagua modeli iliyojengwa-ndani, kufungua ukurasa wa mipangilio ya AI na mara moja kuuliza ni lugha gani unayotaka — hivyo mtumiaji mpya anasafiri kutoka usakinishaji hadi programu iliyotafsiriwa kwa miguso miwili.
- **Kucheza kunakofanya kazi duniani kote.** PiliBabel inachagua ukingo wa nje ya nchi (**Akamai** ya kimataifa, `mirror*ov`, `cn-hk-eq-bcache`) ambao `playurl` ya bilibili yenye uelekezi-wa-kijiografia tayari inatoa, badala ya kukuweka wazi kwenye node ya bara (Aliyun/Shenzhen) — hivyo watumiaji walioko nje ya China bara hawatishiki tena ("sauti inaendelea kucheza, video inaganda"). Bado unaweza kushikilia CDN kwa mkono kwenye Mipangilio.
- **Ukurasa wa "Mandhari & Rangi" kwa mtindo wa Material You.** Mwanga / giza / fuata-mfumo huchaguliwa kutoka **kadi tatu za maonyesho ya moja kwa moja** — kila moja inaonyesha nakala ndogo ya kiolesura halisi kwa rangi kamili zile hali hiyo ingezitumia (kadi ya "fuata mfumo" imegawanywa kwa mweko, mwanga juu ya giza). Chini yao: **rangi badilifu** (inayochukuliwa kutoka wallpaper ya mfumo pale kifaa kinaungana nayo), **giza la utofautishaji wa juu** (uso wa weusi wa kweli, rahisi kwa macho usiku) na **kicheza giza-daima**. Nusu ya rangi inabaki na paleti kamili ya FlexScheme — **rangi mbegu 19** pamoja na **"mtindo wa paleti"** tofauti unaaoamua jinsi rangi ya kila kontena inapotokana na mbegu, bila kujali mbegu uliyochagua.
- **LXGW WenKai inakuja na programu.** Herufi ya **LXGW WenKai (霞鹜文楷)** **imejumuishwa na imewekwa kwa chaguo-msingi** — herufi ya Kichina ya kirafiki na rahisi kusomeka unayo mara unaposakinisha, badala ya kuikaribisha kwenye kichagua. Inatumika kwa kiolesura chote *na* kwa danmaku. Bado unaweza kurudi kwenye herufi ya mfumo, kuchagua herufi yoyote ya mfumo iliyosakinishwa, au kuingiza yako ya `.ttf` / `.otf` / `.ttc`; herufi uliyochagua wazi hapo awali inahifadhiwa kupitia uboreshaji. Uzito na ukubwa bado vinarekebishika kama awali.

## Kuhifadhi kache ya sauti nje ya mtandao na kupakua kwenye folda ya ndani (maalum kwa PiliBabel)

Uwezo wawili ambao PiliNara / PiliPlus za upstream hawana — wote mbili wenye lengo la kumiliki media yako nje ya mtandao kwa kweli.

### Hifadhi sauti (kache ya sauti-pekee nje ya mtandao)

- **Wimbo, si video.** Kipengele cha *Hifadhi sauti* kipo chini kabisa ya *Hifadhi video* kwenye menyu ya ukurasa wa video, pamoja na kitufe maalum cha kuhifadhi sauti kwenye upau wa juu wa ukurasa wa kusikiliza-video.
- **Chagua kiwango cha ubora.** Hi-Res lossless, Dolby Atmos, 192K, 132K au 64K — orodha ile ile ya awali anayotumia kichagua ubora wa video.
- **Chombo cha asili, hakuna ubadilishaji.** Faili inaandikwa kama CDN inavyoitoa: `m4a`, `mp3`, `flac`, `wav`, `aac` au `ogg`.
- **Moduli yake yenyewe.** Ukurasa wa kache umegawanywa katika *Video zilizohifadhiwa* / *Sauti zilizohifadhiwa* na unakumbuka ulikuwa kwenye moduli gani mara iliyopita.
- Kugusa kipengele cha sauti iliyohifadhiwa kinafungua kicheza sauti moja kwa moja; vipengele vinafutwa moja-moja au kwa wingi.

### Pakua kwenye folda ya ndani

- **Kipengele chake cha menyu.** *Pakua kwenye folda ya ndani* ni kipengele tofauti kwenye menyu ya ukurasa wa video, chini kabisa ya *Hifadhi sauti* — kuhifadhi ndani ya programu na kuhifadhi kwenye folda ni vitendo viwili tofauti.
- **Pakua video au pakua sauti.** Kipengele kwanza kinauliza ni kipi, kisha kinauliza kiwango cha ubora (kichagua ubora wa video / sauti).
- **Folda yako, sheria zako.** Chagua folda yoyote kupitia kidhibiti faili cha mfumo (Mipangilio → *Pakua kwenye folda ya ndani*), na uibadilishe au uiweke wazi unapotaka. Kama hujachagua bado, kichagua folda kinafunguka papo hapo.
- **Faili zinazoweza kucheza moja kwa moja.** Video inachukuliwa kama mkondo mmoja uliounganishwa (`fnval=1`), hivyo kinachofika kwenye diski ni MP4 ya kawaida unayoweza kutoa kwa kicheza yoyote — hakuna michondo ya pembeni ya kuunganisha.
- **Sauti inabaki na muundo wake wa asili** — hakuna ubadilishaji, kama kache ya ndani ya programu.
- Faili hupewa majina ya jina la video na hazifutii kamwe kupakuliwa lililopo.

## Injini mbili za tafsiri

| | Iliyojengwa-ndani (chaguo-msingi) | API Yako |
|---|---|---|
| Muundo | bilibili **Index-Translate** (`Auto / 2B / 9B / 35B`) | chochote kinacholingana na OpenAI |
| Endpoint | `index-translate.bilibili.com/v1` | URL yako ya msingi |
| Ufunguo wa API | **hauhitajiki** | wako |
| Gharama | bure | chochote mtoa-huduma wako anachokulipa |
| Maombi | kundi dogo JSON (6 zinazoonekana / 8 awali) + 4× mbadala | kwa makundi (≤ 16 kwa ombi) |
| Lugha za ziada | — | lugha yoyote modeli yako inayoijua |

**Kundi dogo JSON kwenye injini iliyopachikwa.** PiliBabel hutuma makundi madogo ya JSON (6 zinazoonekana / 8 awali kwa ombi) kupunguza safari za HTTP ~6–8×. Umbizo likiharibika, nafasi mbovu pekee hutafsiriwa tena au hurudi kwenye maombi 4 sambamba ya moja moja.

**Kupandisha kutoka 0.3.x.** Mipangilio yako ya API — URL ya msingi, ufunguo na modeli — **inaachwa kama ulivyoipanga**. Uchaguzi wa injini unarudi kwa chaguo-msingi kwenye modeli iliyojengwa-ndani, hivyo kwenye uzinduzi wa kwanza baada ya kupandisha utakuwa kwenye modeli ya bure ya bilibili; fungua *Mipangilio → AI → Vipengele vya AI → injini ya tafsiri* na rudi *API Yako* ili kurejea kwenye mipangilio yako ya awali mara moja.

## Jinsi tafsiri ya kiolesura ya AI inavyofanya kazi (kiufundi)

Hifadhi hii **ina safu ya rasilimali za i18n / ARB** — stringi za UI zimeandikwa kwa Kichina kwa mkataba. Badala ya kuandika upya kila widget, PiliBabel inaongeza safu nyepesi ya tafsiri juu yake:

1. **Kifungashio cha utafutaji wa kimataifa.** `lib/services/ui_translate/` inatoa `uiTx(String src)` ya kiwango-cha-juu. Maandishi ya widget yaliyokuwa `Text('中文')` yanakuwa `Text(uiTx('中文'))`. **Codemod** iliyoandikwa kwa skripti ilitumia hili kote kwenye mradi (`tool/ui_translate_*.py`) — takriban **faili 223 / stringi ~1,650+** — ikiondoa kiotomatiki neno la `const` lililokuwa batili pale lilipohitajika (ikiwemo generics kama `const X<T>(...)` na majina ya nukta kama `const Positioned.fill(...)`, na kubadilisha tamko la orodha/ramani la `static const` kuwa `static final`).
2. **Kiini cha `GetxService`** (`ui_translate_service.dart`):
   - kache ya kudumu ya **chanzo → tafsiri** (inaungwa mkono na GetStorage), hivyo kila stringi inatafsiriwa mara moja na kutumika tena milele;
   - `tx()` inasoma `RxInt revision` kwanza, kisha inaamua: kama imezimwa → rudisha asili; kama lengo ni **Kichina Kilichorahisishwa (`zh-CN`)**, rudisha asili bila ombi la API (maudhui ya chanzo ya Bilibili kwa kiasi kikubwa ni Kichina Kilichorahisishwa). Lengo lingine lolote — ikiwemo Kichina cha Jadi, Kikantoni, Kiu/Kishanghai, na Kihokkien/Kimin-Nan — linapita kwenye injini iliyosanidiwa; kuwa mwanachama wa familia ya Kichina peke yake hakupuuzi tafsiri. Kisha hudumu kutoka kwenye kache au **iliweke kwenye foleni**;
   - foleni hushughulikiwa na **kundi endelevu la workers** katika foleni 4 za LIFO zilizopimwa (`urgent` ↔ zinazoonekana 96 > majina 96 > awali 300, hadi workers 3) na kizuizi cha `250ms` na hifadhi ya `4s` dirty-flag. Ukubwa: iliyopachikwa **6 / 8**, API yako **≤ 16 (≤ 10 sambamba)**.
3. **Utatuzi wa injini.** `TranslateProvider` (`builtin` / `custom`) inaamua URL, ufunguo na modeli usafiri unazotumia; injini zote mbili kwa upande mwingine zinashiriki njia moja ya msimbo na orodha moja ya lugha, hivyo kubadilisha injini ni mpangilio mmoja na sio seti tofauti ya vipengele.
4. **Usafiri** unatumia upya chaneli ile ile ya **streaming** iliyothibitishwa inayotumika na muhtasari wa video wa AI — `AiChatService.streamChat` → `{base}/chat/completions` ikiwa na `stream: true` (inaungana na langozinazoungwa na streaming pekee) — imepanuliwa ili tafsiri iweze kutumia `apiUrl` / `apiKey` / `model` **zake** na bendera ya `enable_thinking`. Mabadiliko ni **yanayolingana na nyuma**, hivyo muhtasari wa video unaendelea kufanya kazi bila kubadilika.
5. **Sentensi zenye viingizaji** zinatumia `uiTxP(template, args)`: sentensi nzima yenye nafasi za `{0}`/`{1}` inatafsiriwa kama ufunguo thabiti mmoja (prompt inamuomba modeli kushikilia nafasi hizo), kisha thamani zinarudishwa ndani — hivyo stringi za mtindo wa `"共 {0} 条"` zinatafsiriwa bila kuharibu sehemu zinazobadilika.
6. **Jedwali la lugha** (`app_language.dart`): kila `AppLanguage` ina jina la kuonyesha lenye asili, stringi ya prompt ya `toModel` inayosimbisha mikataba ya maandishi/kanda, na bendera ya kama orodha rasmi ya bilibili inaifunika. Sheria za maandishi (Rahisi dhidi ya Jadi, na maagizo ya ulinganifu wa lahaja) hufikia modeli kupitia prompt pekee, na pasi ya kawaida ya uthabiti upande wa mteja inatatua glifu za makosa baadaye.
7. **Maoni** yanapita kwenye `uiTxComment(text, id)`, huku `@ / [emoji] / #topic# / link` zikibaki kama tokeni zisizoguswa; spans tajiri zenye viungo zinatafsiriwa huku kitambuashi cha kiungo kikihifadhiwa, na seti ya id kwa-kila-maoni inaendesha geuzo la Asili ⇄ Tafsiri.
8. **Danmaku** (`danmaku/view.dart`): ikiwashwa, tafsiri ya awali hutembea `[msimamo, +15s]` kwa hatua za `3s` na uchunguzi kamili wa `100ms` kwenye kundi lililotengwa la HTTP (`6` miunganisho, semafor); danmaku ya moja kwa moja husoma `txCachedOnly` pekee.
9. **Ufunguo wa hifadhi**: `uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`. **UI ya mipangilio**: ukurasa mmoja wa ngazi-ya-kwanza "Vipengele vya AI" (`lib/pages/setting/ui_translate/`) wenye vitalu vinavyojitenga vya muhtasari wa video wa AI na tafsiri ya AI.

**CDN ya kimataifa (`VideoUtils.getCdnUrl`).** URL za mkondo zina sahihi ya kidijitali, na kuandika upya jina la mwenyeji wa URL kunaikatalisha kwa 403 — hivyo kucheza hakunaandiki upya mwenyeji kamwe. PiliBabel inarudisha URL ya uelekezi-wa-kijiografia ambayo bilibili inampa IP ya mteja, na orodha ya wagombea ikishatoka na ukingo wa nje ya nchi (`*.akamaized.net`, `mirror(cos|ali|hw)ov`, `cn-hk-eq-bcache`) ile inapendelewa. Upakuaji, ambako kubadilisha mwenyeji ni salama, zaidi unapendelea ukingo wa Akamai wa kimataifa na kuzungusha kwa mgombea mwingine wenye sahihi mstari unaposimama au kunakataa kuendelea. Viungo vya P2P vya `/v/resource` bado vinarejea kwenye relay iliyopo kuepuka 404.

**Mambo ya usanifu / vikwazo vinavyojulikana.** Kwa kuwa stringi zimefungwa mahali zilipo badala ya kutohwa kwenye rasilimali, vigezo vichache vya stringi isiyo `Text` na baadhi ya spans tajiri bado vinajazwa hatua kwa hatua. Stringi zinazotumika pia kama **ufunguo wa mantiki** (zinazolinganishwa kwa `==`, zinazotumika kama majina ya tab kama `简介`, au lebo za enum zinazotumika kwenye switch) kwa makusudi **hazifungwi kwa blanketi**, kuepuza kuvuruga tabia. Tafsiri ya danmaku ni juhudi-bora kwenye kanfasi inayosonga — chini ya danmaku nzito mno unaweza kuona asili kwa muda mfupi kabla tafsiri hajafika. Tafsiri inahitaji mtandao; bila yake, lengo zisizo za Kichina hazitumiki. Endpoint iliyojengwa-ndani ni huduma ya umma ya bure inayoendeshwa na bilibili — ikipunguzwi kasi au ikikosekana, programu inakuambia na unaweza kubadilisha kwenda API yako.

## Kujenga na kuthibitisha

Programu inajengwa kwa Flutter SDK iliyo-rekebishwa pamoja na furushi za `material_ui` / `cupertino_ui` zilizorekebishwa kupitia `lib/scripts/patch.ps1` na `lib/scripts/build.ps1` (kama PiliNara / PiliPlus kabisa). GitHub Actions inatoa **APK ya debug** kwenye kila push (`.github/workflows/ui-translate-debug.yml`), na **kuchapisha tag `v*` hujenga na kutoa Android, Windows na Linux** kiotomatiki (`.github/workflows/release.yml`, `win_x64.yml`, `linux_x64.yml`).

<br/>

## Majukwaa
- [x] Android
- [ ] iOS
- [ ] Pad
- [x] Windows
- [x] Linux

PiliBabel inatoa majengo ya **Android (APK), Windows na Linux** kutoka Releases; iOS/Pad hazijawekwa kwenye furushi za fork hii bado.

<br/>

## Upakuaji

Chukua jengo kutoka **Releases**, au nakili hifadhi na uijenge kwenye kompyuta yako.

### Arch Linux

Shukrani kwa [@nlsdt](https://github.com/nlsdt) kwa ufungashaji furushi (mapishi ya PiliNara yanaendelea kutumika pia kwa PiliBabel).

```bash
sudo pacman -S pilinara      # kupitia hifadhi ya Arch Linux CN
paru -S pilinara-bin         # au kupitia AUR: pilinara-bin (iliyojengwa tayari) / pilinara (chanzo)
```

<br/>

## Kumbukumbu ya mabadiliko: 2.6.x → 3.13.31

Muhtasari wa hatua kuu za matoleo; historia kamili iko kwenye `CHANGELOG.md`.

- **2.6.x–3.8.x** — Kache ya sauti nje ya mtandao na upakuaji wa ndani, msingi wa CDN ya nje na gRPC, uchezaji unaobadilika, kamusi ya michezo/VTuber ya lugha nyingi, manukuu ya AI ya papo hapo, tafsiri ya awali ya danmaku kwa mafungu na uakisi wa RTL.
- **3.9.x–3.10.21** — Ulandanishaji wa PiliNara, utafutaji wa papo hapo wa maandishi rahisi/ya jadi, kufuata lugha ya mfumo, hali ya sauti pekee iliyotenganishwa, kihariri cha mpangilio wa skrini nzima, maoni ya nyuzi, historia ya ndani bila kuingia, Kimongolia cha jadi nje ya mtandao (`mn-Mong`) chenye fonti iliyopunguzwa na kuburuta dirisha lisilo na mpaka.
- **3.10.22–3.10.35** — Ulandanishaji wa PiliNara 2.2.1 na PiliPlus (`PiliBabelData` inayobebeka, gonga mara mbili kwa vidole viwili kwa danmaku, SponsorBlock `bsb.prts.cc`, kichujio cha orodha, kitufe cha `skip`), uchezaji usiosimama manukuu yakichelewa, kitambulisho kimoja cha BV, nakala ya tafsiri na marekebisho ya `GlossaryMatcher` (utofautishaji wa muktadha, majina mafupi, usafi wa Ruby/Wiki, utafutaji wa kinyume na muktadha wa kichwa).
- **3.11.0** — Huboresha ulinganishaji wa kamusi (kurekebisha maandishi ya jadi→rahisi kwenye chanzo, +64 kinga za maneno ya kawaida, muktadha wa pamoja wa video moja kwa manukuu/danmaku na kichwa cha video kwenye manukuu) na kukamilisha upanuzi rasmi wa hatua 3 (+8,818 sehemu, +5,685 maingizo kamili ya lugha 5 hadi 31,014 / 34,663 katika michezo 20; istilahi 34,684 zikiwemo `ananta`, `genshin`, `wuwa`, `hi3`, `ak`, `ba` 100%, `bd` 100%, `zzz` na `imas`/`holo`/`niji`).
- **3.11.1** — Huongeza kasi ya `GlossaryMatcher` kwa fahirisi ya bitmask ya kiambishi cha vitengo 2, uchanganuzi wa mkupuo mmoja wa muktadha na istilahi, jedwali la O(1) BMP jadi→rahisi na njia za haraka bila ugawaji mpya (ujenzi wa fahirisi 7.6× haraka ~260 ms, utafutaji halisi 35×, orodha/EN/manukuu/danmaku 102×–660×, maoni ya herufi 500 763× haraka 5.8 ms; matokeo sawa 100% na kache inahifadhiwa).
- **3.11.2** — Hurekebisha tafsiri ya ndani iliyo polepole na inayoshindwa: kiteuzi cha modeli (`Auto / 2B / 9B / 35B`) chenye mbadala wa kiotomatiki (chaguo-msingi `Index-Translate-2B`, hukagua `35B/9B` chinichini, hurudi ikitokea 504), foleni tofauti ya precache kwa madirisha madogo, kughairi halisi kwa `CancelToken` (`25s/75s`), majaribio tena kwa backoff (`2s→300s`), dimbwi la Keep-Alive na mbadala wa manukuu wa njia 4 (vipengee 20 `1.07s` / wastani `0.49s`, mistari 20 `3.50s`, kache huhifadhiwa).
- **3.11.3** — Hurekebisha kipima muda kuonyesha `0 dak` mara tatu (uhakiki wa vishika nafasi, ukarabati wa kache, violezo thabiti) na vitufe vya chini vilivyokatwa (`Wrap`); inaboresha kitufe cha **Njia ya Sauti** chini kulia mwa kichezaji (ikoni + lebo, mwangaza, alama za uteuzi, kuhifadhi nafasi) na kuweka chaguo 2 katika *Mipangilio → Tafsiri ya AI* (*Lugha ya Programu* / *Sauti Asili*, kache huhifadhiwa).
- **3.11.4** — Usawazishaji wa PiliNara/PiliPlus: kuboresha kasi ya kuunganisha danmaku (fahirisi geuzi, IPC ya safu, Worker ya pamoja, usimbaji nje ya mtandao), usafishaji wa mzunguko wa PiP na refcount, muktadha wa multi-P na kuruka muda wa AI, usasishaji otomatiki wa tokeni na Geetest4, makundi ya AIGC/orodha ya seva/kuruka ms ya SponsorBlock, kichaguzi cha kutafuta, udhibiti wa ukurasa maarufu, ulinzi wa TCP/penda mfululizo/nakili mubashara, marekebisho ya CDN/sauti na kompyuta (kache huhifadhiwa).
- **3.11.5** — Marekebisho ya dharura ya skrini nyeupe wakati wa kuwasha yaliyosababishwa na idadi isiyolingana ya sehemu za Hive katika `LoginAccountAdapter` (`writeByte(6)` → `writeByte(5)`), pamoja na ukarabati wa `account.hive` bila kupoteza data na uchujaji mkali wa matoleo ya awali (kache huhifadhiwa).
- **3.12.0** — Maboresho makubwa ya UI ya viputo vya Material You (M3 Expressive) na mwendo wa programu nzima (rangi za Material You na vipengele vyote vimehifadhiwa): upau wa chini unaoelea ukiwa umewashwa kwa chaguomsingi na mwendo wa "ukuta usioonekana", mabadiliko 1:1 ya tabaka moja na kiashiria cha kichupo kilichofungwa; *Mipangilio → Mtindo wa Mpangilio & Mwendo* (PiliBabel/PiliPlus ya zamani, Kamili/Punguza/Zima, hakikisho) na arifa ya kiputo kwa vifaa vya uwezo mdogo; upanuzi wa maandishi ya tafsiri unaoungana na `Pref.videoTitleFull`, marekebisho ya kukatwa, urekebishaji wa simu/kompyuta kibao/kompyuta, urejeshaji wa `LoginAccountAdapter` na upau wa utafutaji (kache huhifadhiwa).
- **3.12.1** — Marekebisho ya msingi ya kikagua masasisho: `?per_page=10` (~26 KB gzip) na muda wa Dio `10s`, kuzuia jaribio la sekunde 10 kufunga dirisha wazi, kusitisha mara moja kwa `HTTP 403/429` na mbadala wa `/releases/latest`, muda wa `dakika 15` na ulinganisho wa SemVer (kache huhifadhiwa).
- **3.12.2** — Marekebisho makubwa ya mpangaji wa tafsiri ya UI, kasi, usafi wa cache, muunganisho wa maandishi na utenganishaji wa danmaku (P0–P3): `250ms` periodic throttle, kundi endelevu la workers na foleni 4 za LIFO zilizodhibitiwa (vichwa/UI > majina > precache upeo 3), `Index-Translate-2B` ya haraka kwa UI ya moja kwa moja katika `auto` (timeout `10s`, jaribio la sentensi kamili `4s`, uokoaji wa haraka wa `2B`), micro-batch JSON (6/8) na fallback, tafsiri ya awali ya vichwa katika `RcmdController` na `HotController`, uhamishaji wa miito yote 201 ya `uiTx` hadi `uiTxP`, uhifadhi wa `4s` na dirty flag + nyuma, `RichTextTranslationMerger`, HTTP pools zilizotengwa `interactive` (12) na `background` (6), `AsyncSemaphore`, `txCachedOnly`, uangalizi wa `3s` na tafsiri ya awali ya vipande (cache imehifadhiwa).
- **3.12.3** — Marekebisho madogo yaliyobaki na upanuzi wa kurasa za ziada yamekamilika: wito 3 za mwisho za mistari mingi `uiTx` zimehamishiwa `uiTxP` (0 zimebaki `lib/`), `_effectivePrecacheBatchSize` imerekebishwa katika `_pumpWorkers()`, tafsiri ya awali ya vichwa imeongezwa kwenye utafutaji, video za muundaji, zinazohusiana na mlisho wa mienendo, `RichTextTranslationMerger` imepanuliwa kwenye machapisho ya kushiriki tena na opus (msimbo/LaTeX haijaguswa), na README zote 45 zimesasishwa (`promptRevision = 11` imehifadhiwa).
- **3.12.4** — Maboresho ya UI, mipito laini na Android Live Updates ya tabaka mbili bila orodha nyeupe: imeondoa `NavigationBar` ya zamani kwenye Mandhari & Rangi; kubadilisha `PiliBabel ⇄ PiliPlus` sasa ni laini; aikoni ya Mpangilio & Mwendo imebadilishwa kuwa `Icons.dashboard_customize_outlined`; uhuishaji wa haraka wa viputo na kuteleza kwenye usasishaji wa mwanzo (bila kuchelewa); onyo la kushusha ubora limeundwa upya kama kiputo cha Material You; `MediaSession` imeimarishwa na Android 16+ `Notification.ProgressStyle` imeongezwa kwa upakuaji/manukuu (`promptRevision = 11` imehifadhiwa).
- **3.12.5** — Muhtasari wa Video wa AI Uliojumuishwa (Chaguo A): inaunganisha muhtasari rasmi wa bure wa Bilibili na gumzo maalum la AI chini ya kitufe kimoja cha `AI` kilichowashwa kwa chaguo-msingi na `BubbleSegmentedControl`, hufungua muhtasari wa bure bila API, hutafsiri `summary`/`title`/`content` kupitia `uiTx`, huongeza kuruka kwa muda, kunakili/kusasisha, kadi za mwongozo na mipangilio iliyounganishwa (`promptRevision = 11` imehifadhiwa).
- **3.13.0** — Uboreshaji kamili wa nembo kwenye mifumo yote (`C5-5D`): inachukua nafasi ya mnara wa zamani na `P` ya kijani kwa Mnara mpya wa Babeli wa tabaka 5 nyeupe kwenye `#000000 → #3A6DA2` — ikoni za programu, vekta ya Android na ikoni ya arifa/Live Updates, skrini za kuanzia za Android/iOS, Windows `.ico`, ikoni za macOS/Linux, picha ya «Zote» kwenye Dynamics, ukurasa wa Kuhusu, beji ya kuhifadhi na README zote 45 (`promptRevision = 11` imehifadhiwa).
- **3.13.1** — Inabadilisha nafasi ya ukubwa wa kadi “Uliishia hapa mara ya mwisho” kwenye ukurasa wa mwanzo kuwa kitenganishi chembamba cha kiputo cha mlalo (`RcmdLastSeenDivider` kupitia `SliverMainAxisGroup`) chenye tafsiri ya papo kwa papo ya `uiTx`, na inasasisha picha zote 9 za onyesho za EN/ZH/JA (`promptRevision = 11` imehifadhiwa).
- **3.13.2** — Inaongeza mzunguko wa rangi kiotomatiki wa wigo (umewashwa kwa chaguomsingi, ukibadilika unapoanza na kurudi, hatua 1–100, hali ya Kutokurudia na kuweka upya chanzo kwa kugusa rangi tena) na inaunganisha UI ya viputo ya PiliBabel kwenye kompyuta kibao za Android, Windows na Linux (vitufe duara juu kushoto, upau unaoelea wa kati wenye upana unaobadilika, safu wima 6 na kufunga/kufungua kwa gurudumu la kipanya; `promptRevision = 11` imehifadhiwa).
- **3.13.3** — Inarekebisha nafasi ya vitufe duara juu kushoto na kuweka kengele ya arifa katikati kwenye kompyuta kibao za Android, Windows na Linux; inaharakisha upakiaji wa mwanzo wa ukurasa mkuu kwa kutumia tena upakiaji wa awali, upakiaji sambamba na kuchelewesha WebView2; inalainisha uhuishaji mwingi wa pamoja na ubadilishaji wa rangi (`AppTransitionScheduler`, `RepaintBoundary`); na inaharakisha tafsiri ya manukuu na danmaku kwa njia ya haraka `2B`, vipande vidogo vya mistari 8, uokoaji wa JSON kwa sehemu na dimbwi shirikishi (`promptRevision = 11` imehifadhiwa).
- **3.13.4** — Inarekebisha mgongano wa tafsiri za vichupo vya wasifu (tafsiri fupi zilizobandikwa kwa lugha 10 na usasishaji wa papo hapo wa `MemberPage` / `UserInfoCard`); inaunganisha faili 17+ ambazo hazikutafsiriwa kwenye tafsiri ya AI; inaongeza ufaafu kamili wa mlalo kwenye simu za Android (umewashwa kwa chaguomsingi na uhamisho wa mara moja, upau mdogo `52px`); na inasawazisha kufunga/kufungua kwa upau wa juu na kiputo cha chini kwenye majukwaa yote (`promptRevision = 11` imehifadhiwa).
- **3.13.5** — Inaongeza Kiuyghur cha Kilatini cha kupakua inapohitajika (`ug-Latn`, ULY 2008, LTR yenye herufi kubwa sahihi) na kuhamisha Kimongolia cha Jadi (`mn-Mong`, kamusi + `Noto Sans Mongolian`, kuokoa ~689 KB) kuwa kifurushi cha mahitaji chenye maendeleo laini, multi-CDN, SHA-256 na kufuta isipotumika; pia inaleta vioo vya ukungu Hatua 1–2 (`GlassSurface`, viwango 3, OLED, `BackdropGroup`) kwenye mwanzo, vichupo 5, urambazaji, wasifu na utafutaji (`promptRevision = 11` imehifadhiwa).
- **3.13.6** — Inakamilisha vioo vya ukungu Hatua 3–5: matabaka, karatasi, visanduku, menyu, Toast na vigawanyiko (`GlassAppBar`), kurasa za mipangilio (`extendBodyBehindAppBar` + nafasi ya juu) na HUD ya media (`AppBarAni` bila ukungu inapofichwa, `QualityDowngradeBubble` moja, `AudioPage` yenye mandharinyuma yenye ukungu na kiashiria cha kapsuli cha `GalleryViewer`; `promptRevision = 11` imehifadhiwa).
- **3.13.7** — Inaboresha upau wa juu wa mwanzo kuwa mwendo wa hatua 3 (utafutaji unakunjwa kuwa duara → kuungana katikati → kupungua pamoja, kinyume chake wakati wa kufungua), inafanya kioo cha ukungu kupitisha mwanga wazi, na kuongeza Kiingereza cha herufi za Shavian cha kupakua (`en-Shaw`, injini safi ya Dart + fonti ya `Noto Sans Shavian` katika `en_shaw_pack.zip`, SHA-256; `promptRevision = 11` imehifadhiwa).
- **3.13.8** — Inarekebisha hitilafu kubwa ya kisanduku cha utafutaji kupotea kwenye `SearchPage` (`GlassAppBar` yenye urefu uliozuiliwa na mtindo wazi wa maandishi), na inaunda upya mwendo wa upau wa juu wa mwanzo kuwa laini na endelevu (540/580ms, kupungua kwa usawa bila kurudi nyuma, mti thabiti wa wijeti + `RepaintBoundary` + `Visibility`, mwendo wa papo hapo kwenye skrini pana; `promptRevision = 11` imehifadhiwa).
- **3.13.9** — Inaunganisha kufunga/kufungua kwa upau wa juu kuwa mwendo mmoja laini wa pamoja (`540/580ms` kwa `easeInOutSine`: upau wa utafutaji unakunjwa huku kengele na picha zikibaki kulia kwake na kuteleza pamoja juu-kushoto) na inarekebisha kielekezi kisichoonekana kwenye kisanduku tupu cha `SearchPage` (`flightShuttleBuilder` tuli + fokus iliyocheleweshwa; `promptRevision = 11` imehifadhiwa).
- **3.13.10** — Inaondoa duara jeupe la kioo kuzunguka picha ya akaunti iliyoingia ili ilingane kabisa na kitufe cha arifa (`42×42` / `38×38` / `36×36`), na inaharakisha upau wa juu (`280/300ms`, imepunguzwa `150/165ms`) ili kufunga na kufungua vikamilike mapema kuliko kiputo cha chini (`360/390ms`; `promptRevision = 11` imehifadhiwa).
- **3.13.11** — Inaongeza mkunjo wa mvutano wa kimviringo kwenye upau wa juu kwenye mifumo na mielekeo yote (`280/300ms`), inaboresha kioo cha ukungu hadi kioo angavu cha kizazi cha 3 (`0.10–0.22`), na kuthibitisha kipenyo sawa cha picha ya akaunti na kitufe cha arifa (`42/38/36`; `promptRevision = 11` imehifadhiwa).
- **3.13.12** — Ukaguzi wa kioo cha ukungu kote: umerudisha uwazi kwenye vifuniko vyote vilivyokuwa wazi awali (`AppBarAni`, `GalleryViewer`, `AudioPage`, `DynamicsPage`/`MinePage`, ukungu wa nyuma wa dialog) na kubakiza kioo kwenye nyuso ngumu pekee. Pia umerudisha tabia ya asili ya mlalo kwenye simu za Android (skrini nzima otomatiki kwenye video/mubashara; `promptRevision = 11` imehifadhiwa).
- **3.13.13** — Imerekebisha hitilafu 5 za kufunga mwelekeo zilizozuia kurasa za Nyumbani/Mienendo/Mimi kuzunguka mlalo kwenye simu za Android, huku video/mubashara zikiendelea kuwa skrini nzima otomatiki. Imerudisha kioo cha fuwele kwenye vichwa vigumu vya `DynamicsPage`/`MinePage` na Kiingereza kwenye `.github/release-notes.md` (`promptRevision = 11` imehifadhiwa).
- **3.13.14** — Inasogeza upau wa vichupo wa juu katikati kabisa kwa ulaini kwenye skrini ya mlalo/pana vitufe 3 vya juu-kushoto vinapofichwa (`layoutWideTopBar`). Pia imerekebisha hitilafu mbili kuu za AudioPage: kuganda kwa maendeleo/cheza-sitisha kwenye laini mbadala na kutoweka kabisa kwa muda wote (`promptRevision = 11` imehifadhiwa).
- **3.13.15** — Imesogeza beji ya picha ndefu kwenye vijipicha vya `ImageGridView` kutoka chini-kulia hadi juu-kulia ikiwa na kikomo cha upana na ufupisho wa mstari mmoja ili isiingiliane na `CoverTranslateButton` (`promptRevision = 11` imehifadhiwa).
- **3.13.16** — Imejumuisha marekebisho yote 24 ya uthabiti ya kundi A kutoka PiliNara na PiliPlus: Akamai Range (403), bandari za UPOS, akiba ya WBI, sasisho la `csrf`, `onCloseAll`/`exitDesktopPip`, `xdg-open` ya Linux na marekebisho ya Wayland, na `replyCast` `memberV2` (`promptRevision = 11` imehifadhiwa).
- **3.13.17** — Imejumuisha makundi B1, B2, C1 na C2 kutoka PiliPlus (vipengee 24): `playOwner`, `isPipMode`, ruhusa za emote, chaguo la upakiaji picha, tarehe ya utafutaji, viungo vya PGC, `app_logo.png`, paneli ya mashabiki, iOS `PingFang SC`, gRPC `UpdateAck`/`GetTotalUnread`, `dimension`, `CommonReloadMixin` (faili 19), `dlna_dart 0.1.4`, Linux AppStream, `PlayerBar` na `ThemeExt.bold` kwenye faili 42 (`promptRevision = 11` imehifadhiwa).
- **3.13.18** — Marekebisho ya msingi ya hali ya sauti (sauti mbili, cheza/sitisha haifanyi kazi, kuhamia laini ya akiba): sitisha `PlPlayerController` ndani ya `/audio`, tenganisha `MediaProxy` (`video`/`audio`), usiongeze `Referer` kwa `BiliDroid`/`noReferer`, hamisha `stream-lavf-o` kwenda `setProperty`, chuja makosa ya chaguo za mpv na tumia `play()`/`pause()` wazi (`promptRevision = 11` imehifadhiwa).
- **3.13.19** — Imerekebisha Issue #19 (ukurasa wa utafutaji Windows): imepunguza urefu wa `appBar` ndani ya `SimpleScaffold`, imeongeza `24px` juu kwenye dirisha lisilo na fremu kuepuka `DragToMoveArea`, kapsuli yote ya utafutaji inabofya na kuongeza `Ctrl+K` (`Cmd+K`) (`promptRevision = 11` imehifadhiwa).
- **3.13.20** — Imerekebisha utofautishaji wa viputo kwenye skrini nyeusi ya video na kipakiaji cha danmaku (kioo cheusi, maandishi meupe), imeongeza mipangilio ya tafsiri moja kwa istilahi maalum (chaguo-msingi IMEWASHWA), na kufupisha maeneo ya IP (`promptRevision = 11` imehifadhiwa).
- **3.13.21** — Marekebisho makubwa ya alama za uakifishaji kwa lugha zote 159: kurekebisha alama katika Uyghur Kilatini (`ug-Latn`, ASCII `'`), kuongeza `punctuation_normalizer.dart` na kurekebisha akiba (`promptRevision = 11` imehifadhiwa).
- **3.13.22** — Imerekebisha kisanduku cha sasisho: imeondoa kiungo cha ziada cha commit, imerekebisha kitufe cha `Github` kwenye 302 fallback (hufungua ukurasa wa Release kila wakati) (`promptRevision = 11` imehifadhiwa).
- **3.13.23** — Imerekebisha kichwa cha ukurasa wa wasifu kufunikwa sehemu baada ya tafsiri: pale tafsiri zinapofika bila mpangilio na kichwa kinapokuwa ndefu zaidi, upau wa programu uliopini hukuangazwa upya urefu uliopanuliwa, hivyo mistari ya chini (orodha ya mchango na timu ya baharini) ilikatika nyuma ya upau wa vichupo; sasa urefu hupimwa upya kila delegate inapojengwa upya na kusikiliza marekebisho ya tafsiri (`promptRevision = 11` imehifadhiwa).
- **3.13.24** — Injini ya ndani ya uhamishaji wa Shavian (`en-Shaw`) imeboreshwa hadi shavian-transliteratar v1.0.0: imerekebisha tahajia ya Kimarekani (herufi za r kama `car` → 𐑒𐑸, vokali ya LOT 𐑪, alama ya `and` 𐑯) na inasaidia viwango vyote viwili vya ReadLex (chaguo-msingi) na General American; kitelezi cha ReadLex / General American hufunguka na kufungwa kwa upole chini ya chaguo la lugha ya programu tu wakati Kiingereza (Shavian) kimechaguliwa (`promptRevision = 11` imehifadhiwa).
- **3.13.25** — Imerekebishwa hitilafu adimu ambapo usuli wa mwisho wa fremu kuu unaweza kubadilika kuwa rangi maalum (mfano, kijani kikubwa) na kukaa hapo hadi kubadilika rangi inayofuata. Usuli wa mwisho sasa unatengenezwa kama safu ya rangi isiyokuwa na uwazi ndani ya RepaintBoundary maalumu ambayo ufunguo unabadilika na rangi ya usuli na kizazi cha mzunguko, hivyo kila kubadilika rangi inatengeneza safu mpya.
- **3.13.26** — Imerekebisha upotoshaji wa msimbo na marudio yasiyoisha katika tafsiri ya manukuu: ugunduzi mmoja wa uharibifu, kusitisha mtiririko mapema na kujaribu tena kwa `9B`, kukataa nafasi mbovu za JSON, na `verifierVersion = 3` (`promptRevision = 11` imehifadhiwa).
- **3.13.27** — Imeongeza uoanifu wa HDR na Live Photo kwenye picha na majalada yote (beji ndogo juu kushoto, kijivu→machungwa, HDR ya Android 14+) pamoja na viputo vya kioo vya Material You vinavyovutwa na kupasuka kwa mfuatano kutoka juu hadi chini (`promptRevision = 11` imehifadhiwa).
- **3.13.28** — Imeboresha kiputo cha kioo cha Material You: duara kamili (nukta, tarakimu 1–2, `99+`) safi zaidi, nafasi sahihi juu kulia bila kufunika kengele au kukatwa, ufuatiliaji wa 1:1 bila kuchelewa na mpasuko hai wa mtindo wa QQ (`promptRevision = 11` imehifadhiwa).
- **3.13.29** — Imeongeza uhamishaji wa akiba rasmi ya Bilibili kwenye Android, Windows na Linux (ombi la Shizuku kiotomatiki wakati wa kuanza, SAF/folda ya umma, utambuzi wa kompyuta bila ruhusa, orodha ya kuchagua, kuunganisha mtandaoni na kuhifadhi nje ya mtandao) na kuweka beji ya duara ndani ya kitufe cha duara juu kulia kwa ikoni (`promptRevision = 11` imehifadhiwa).
- **3.13.30** — Kitufe cha kuagiza akiba sasa kinasoma na kulinganisha kiotomatiki (video/sauti kando, orodha iliyochaguliwa awali, chaguo la mikono tu ikishindwa) na madirisha yote ya programu yamepata uhuishaji laini wa kufungua/kufunga na kioo chenye ukungu (`promptRevision = 11` imehifadhiwa).
- **3.13.31** — Imerekebisha utambuzi wa Shizuku kwenye Android (`ShizukuProvider`, kueneza makosa, `onResume`, skani mbili). Imeondoa ukaguzi wa kiotomatiki unapofungua ukurasa wa akiba na dirisha la 'Usionyeshe tena'. Imerekebisha orodha kutokujisasisha wakati wa kufuta video ya akiba kwenye folda na kuongeza uhuishaji laini wa kutoweka. Imesasisha menyu ya nukta 3 kuwa kioo chenye ukungu kinachosomeka bila kufunika kitufe (`promptRevision = 11` imehifadhiwa).

## Kumbukumbu za vipengele vilivyorithiwa (kutoka PiliNara / PiliPlus)

Kila kitu hapa chini kimerithiwa kutoka PiliNara (na, kwa urithi, PiliPlus); PiliBabel inaongeza safu ya tafsiri ya AI juu yake.

**UI na urekebishaji wa jukwaa**
- [x] Programu imepewa jina jipya kwa kila jukwaa ili wateja wengi wawelee pamoja (PiliBabel inasakinishwa pamoja na PiliNara)
- [x] Imerekebisha uchoraji wa Flutter chini ya dirisha-ndogo ya Xiaomi HyperOS ([#161086](https://github.com/flutter/flutter/issues/161086), kupitia [venera#467](https://github.com/venera-app/venera/pull/467)); uhuishaji wa nyuma utabiri kwenye Android
- [x] Mpangilio/idadi ya kadi za "Mimi" inayorekebisheka; maonyesho ya kadi-ya-historia na sehemu za "angalia baadaye"
- [x] Kubadilisha upau-kando kiotomatiki kwa upana wa kuchocheza unaosanidiwa; kunakili-picha kutoka kwa kubofya-muda-mrefu / kubofya-kulia; uundaji upya mkubwa wa mtindo wa MD3E

**Mfumo wa herufi** — dimbwi moja ya kuingiza lenye kuondoa nakala kwa hash-ya-maudhui, herufi za danmaku zikiunganishwa kwenye dimbwi ile ile, `loadFontFromList` yenye utao wa ttc, na majina ya familia ya hash ya ASCII-safi.

**Kucheza, dirisha-ndogo na ubora** — dirisha-ndogo ndani ya programu (kuburuta, kubadilisha ukubwa, kuruka SponsorBlock, PIP ya mfumo kiotomatiki, upau wa kujinusuru wa moja kwa moja), kucheza sauti zinazofanana wakati mmoja, sauti ya ndani ya programu hadi 200%, kikoa cha CDN cha video cha kawaida & uteuzi wa node ya kanda na jaribio la ucheleweshaji, ubora wa chaguo-msingi wa nusu/skrini-kamili tofauti, kufunga kasi kwa kupanda kwa mkono, udhibiti wa kibodi ya kompyuta-kibao, alama za wakati za SuperChat za moja kwa moja, mapigo ya moyo ya moja kwa moja ya ukaribu wa mashabiki.

**Manukuu, AI na nje ya mtandao** — manukuu ya lugha mbili yenye mtindo huru wa manukuu ya pili, uchambuzi wa manukuu wa AI (endpoint ya kawaida inayolingana na OpenAI, kuruka kwa alama ya wakati, violezo, mazungumzo yanayohifadhiwa, kurudi nyuma taratibu bila manukuu), usafirishaji wa WEBVTT/SRT, mtazamo-wawili wa kache-nje-ya-mtandao wenye usimamizi wa folda & uhifadhi wa metadata, kusafirisha upakuaji kwenye folda ya Download ya umma (Android).

**Danmaku na kuzuia** — kupanua kwa mchanganyiko-danmaku ulioimarishwa (kwa mtindo wa [Pakku.js](https://github.com/xmcp/pakku.js)), kuzuia kwa regex za kuonekana zenye orodha na kuingiza/kutoa, kuruka-segmentu ya SponsorBlock ya kutafuta-ndani, upau wa maendeleo ya nishati-ya-juu kwa kiini cha Gaussian.

**Uchuuzi wa mapendekezo / dinamiki / maoni** — maneno-msingi ya kichwa/UP/kituo, muda, idadi-ya-kucheza, kiwango-cha-kupendwa, msamaha wa UP-unayemfuata, uchuuzi wa yasiyo-halali/malipo-pekee, orodha-nyeupe inayoshirikiwa, dinamiki za biashara/yasiyo-halali, msamaha wa maoni-ya-UP-mwenyewe na maoni-yaliyopachikwa, hali ya feed-iliyounganishwa ya App+Web.

**Dinamiki, utafutaji na taarifa za mtumiaji** — madokezo ya kawaida kwa UP, dokezo-linalobadilisha-jina-la-utani katika nafasi 13 za majina, upangaji huru wa maoni-ya-ndani-ya-maoni, kichujio cha utafutaji cha maneno-msingi cha kwenye kifaa, kuruka kwa kiungo-chafupi cha b23.tv, beji ya malipo-pekee, geuzo la kuficha-sitabu-ya-pendekezo, onyesho la XP ya sarafu.

**Uboreshaji wa moja kwa moja** — jedwali la kuvaa-medali-ya-shabiki, uchapishaji DLNA unaopendelea HLS, onyesho la wakati la SuperChat, upau wa vidhibiti wa chini wa dirisha-ndogo wa kujinusuru.

**Uunganishaji wa mfumo na dawati** — SMTC ya Windows, MPRIS ya Linux (`audio_service_mpris`), udhibiti wa audio-focus uliojengwa upya.

<details>
<summary>Orodha kamili ya asili ya vipengele/ukaguzi (kwa maneno yake, kutoka PiliNara — bonyeza kupanua)</summary>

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

## Kanusho

PiliBabel ni mradi wa kibinafsi unaotokana na shauku, unaotolewa **kwa kujifunza na kujaribu tu**; tafadhali uifute ndani ya **saa 24** za kupakuwa.

- PiliBabel ni mteja **wa tatu asiye rasmi** na **haihusiani na, haijaungwa mkono na, wala haijasomwa na bilibili**.
- API zote zimekusanywa kutoka kwenye endpoints za umma rasmi; **hakuna maudhui yaliyovunjwa, yenye ruhusa nyingi mno, au yanayopuuza ukuta wa malipo** yanayotolewa.
- **Tafsiri ya AI inaendeshwa kwenye endpoint ya modeli ya mtu wa tatu.** Kwa chaguo-msingi hiyo ni huduma ya umma ya bure ya Index-Translate ya bilibili yenyewe; ukihamia kwenye API yako, ni endpoint uliyoisanidi. Ubora wa tafsiri na ustii ni jukumu la mtumiaji na mtoa modeli aliyeuchaguliwa; mradi huu **hauna modeli wala ufunguo wa API**.
- Heshimu hatimiliki na Masharti ya Huduma ya bilibili. Tumia kwa uwajibikaji.

Kwa heshima kwa waandishi wa asili na wa upstream kwa michango yao ya chanzo-wazi:
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — mradi mzazi wa moja kwa moja wa PiliBabel
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — familia ya modeli ya tafsiri ya chanzo-wazi ambayo injini iliyojengwa-ndani inaiita

Ikiwa maudhui yoyote yanakiuka haki zako, tafadhali wasiliana nasi ili tuyadondoe.

<br/>

## Leseni

PiliBabel inatoa leseni chini ya **GNU General Public License v3.0 (GPL-3.0)** — leseni ile ile ya PiliNara, PiliPlus na PiliPala. Kwa kuwa ni kazi inayotokana, **PiliBabel lazima pia isambazwe chini ya GPL-3.0**: uko huru kuitumia, kuisoma, kuishirikisha na kuirekebisha, kwa sharti uweke leseni ile ile, taarifa za hatimiliki, na maandishi ya leseni hii. Ona [`LICENSE`](./LICENSE).

Vitu vya mtu wa tatu (furushi za Flutter, [`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect), [`media-kit`](https://github.com/media-kit/media-kit), [`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer), [`dio`](https://pub.dev/packages/dio), n.k.) zinabaki chini ya leseni zao.

Herufi ya **LXGW WenKai** iliyojumuishwa ina leseni tofauti chini ya **SIL Open Font License 1.1**; maandishi ya leseni yake yanakuja ndani ya programu kama `assets/fonts/LXGWWenKai-OFL.txt`.

<br/>

## Shukrani

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — familia ya modeli ya tafsiri ya chanzo-wazi ya bilibili, na endpoint ya umma ya bure inayosimama nyuma ya injini iliyojengwa-ndani
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) (霞鹜文楷) — herufi ya Kichina ya chanzo-wazi iliyojumuishwa na programu, chini ya SIL Open Font License 1.1
- na mengineyo
- Imehamasishwa na "tafsiri ya kiolesura ya AI" rasmi ya bilibili.
<br/>

---

> **Dokezo kuhusu lugha ya hati.** README hii na tafsiri zake huandikwa na kutunzwa kwa msaada wa zana za tafsiri za AI; iwapo maneno fulani yanaonekana hayaoani, toleo la Kiingereza ndilo la kumbukumbu.
