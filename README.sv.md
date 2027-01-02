> **Förklaring:** Att sprida PiliBabel-installationspaket utan tillåtelse är ett intrång. Ladda endast ner från den officiella kanalen [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Hela förklaringen: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <p><sub><i>Logotyp: ett abstrakt, avantgardistiskt spiralformat Babelstorn — fem skarpt avsmalnande vita skäror som vrider sig rytmiskt uppåt, en symbol för språk som möts bortom barriärer.</i></sub></p>
    <h1>PiliBabel</h1>
    <p><b>En tredjepartsklient för bilibili med AI-driven översättning.</b></p>
    <p>Babel — river ner språkbarriären, så att alla kan njuta av bilibili på sitt eget språk.</p>
    <p>Förenar bilibilis officiella lista på 151 språk med 7 till som den inte täcker - traditionell kinesiska, förenklad och traditionell wu, hokkien från Taiwan, samt zhuang, Tâi-gí.</p>
    <p>Översättningen fungerar direkt ur lådan på bilibilis egen gratis modell — ingen API-nyckel krävs.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <b>Svenska</b> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_en_home.jpg" width="32%" alt="Hem" />
    <img src="assets/screenshots/readme_en_dynamics.jpg" width="32%" alt="Dynamik" />
    <img src="assets/screenshots/readme_en_mine.jpg" width="32%" alt="Jag" />
</div>

<br/>

> **Ansvarsfriskrivning.** PiliBabel är en **oinofficiell, öppen källkods-, tredjeparts**klient. Den är **inte knuten till, inte godkänd av och inte sponsrad av** bilibili / bilibili Inc. Varje API är insamlat från de officiella publika ändpunkterna; **inget betalt innehåll låses upp eller knäcks**. Läs gärna de fullständiga avsnitten [Ansvarsfriskrivning](#ansvarsfriskrivning) och [Licens](#licens).

## Vad är PiliBabel?

PiliBabel är en **självständig tredjeparts-fork byggd ovanpå [PiliNara](https://github.com/Starfallan/PiliNara)**, och den ärver allt som PiliNara ärver:

```
bilibili (officiellt publikt API)
        ▲
   PiliPala / PiliPalaX        — originalprojektet
        ▲
   PiliPlus                    — aktiv fork
        ▲
   PiliNara                    — fork av PiliPlus (personliga justeringar)
        ▲
   PiliBabel  ← du är här   — fork av PiliNara
```

PiliBabel behåller **varje funktion från PiliNara / PiliPlus** (se [ärvd funktionslogg](#ärvd-funktionslogg-från-pilinara--piliplus) längre ner) och lägger till **två huvudfunktioner som uppströmsklienterna inte har**:

> **AI-översättning av gränssnitt och innehåll** — hela appen (gränssnittsetiketter, videotitlar, UP-namn, kommentarer, dynamik, flöde och till och med danmaku (rullande skärmkommentarer) i live) renderas på det språk **du** väljer.

Och sedan 1.0 gör den det **direkt ur lådan**: översättningsmodellen är **inbyggd**. bilibili har släppt öppen källkod för sin egen familj av översättningsmodeller, [Index-Translate](https://github.com/bilibili/Index-Translate), och serverar den från en gratis publik ändpunkt. PiliBabel levererar pekad mot den, så översättningen fungerar i samma stund du installerar appen — ingen registrering, ingen nyckel, ingen räkning. Om du hellre vill använda din egen modell finns egen-API-vägen fortfarande kvar, ett tryck bort.

> **Ljud i hörlurar som faktiskt håller sig synkroniserat** — med Bluetooth- eller trådbundna hörlurar släpar inte ljudet efter bilden längre. Den officiella appen får det här rätt; PiliNara och PiliPlus gör det inte, direkt ur lådan. PiliBabel ber nu mpv om **AudioTrack** först, vilket *mäter* ljudutgångsfördröjningen på samma sätt som den officiella klienten, i stället för **OpenSL ES**, som bara *uppskattar* den.

## Nyckelfunktioner

- **Synkroniserat ljud i hörlurar.** Spelaren använder nu mpvs **AudioTrack**-backend som standard (ordning `audiotrack,aaudio,opensles`) i stället för **OpenSL ES**. AudioTrack rapporterar en *mätt* utgångsfördröjning — den läser antalet uppspelade bildrutor och enhetens presentationstidsstämpel — vilket är exakt hur den officiella bilibili-appen och Androids egen `MediaSync` håller bild och ljud ihop. OpenSL ES *uppskattar* den bara, så på Bluetooth-hörlurar drev ljudklockan och bilden visades för tidigt. I testning är fördröjningen i princip borta. Ändra ordningen när som helst i Inställningar → Video → Ljudutgångsenhet.

- **AI-översättning, överallt.** Navigeringsflikar, videokort, detaljsidor, kommentarer, dynamik samt vyerna Min / Favoriter / Historik / Meddelanden / Sök — en genomgripande svepning täcker **~1 650+ gränssnittssträngar**, plus dynamiskt innehåll (titlar, författarnamn, åtgärdsantal).
- **Två motorer, en omkopplare.** *Inbyggd* (standard) använder bilibilis kostnadsfria **Index-Translate**-slutpunkt (`Auto / 2B / 9B / 35B`; `Auto` skickar live-UI direkt till snabba `Index-Translate-2B` med kretsbrytare och omedelbar `2B`-räddning). *Eget API* stöder valfri OpenAI-kompatibel `/chat/completions`; sammanfattning och översättning förblir **helt separata**.
- **En språklista, båda motorerna.** Målspråkslistan delas inte upp per motor — samma lista erbjuds oavsett vilken motor du väljer. Den förenar de **151 språken** i bilibilis officiella modell med **7 till som den inte täcker** — traditionell kinesiska, förenklad och traditionell wu, taiwanesisk hokkien samt zhuang, Tâi-gí. Regionala och skriftvarianter behålls som **separata poster** i stället för att slås ihop — marockansk / egyptisk / najdi / levantinsk arabiska är var och ett ett eget val, och samma gäller kyrillisk-mot-latinsk serbiska, uzbekiska och urdu.
- **Ärlig om täckning.** Språk inom den officiella listan täcks av bilibilis modell. De få utanför — traditionell kinesiska, förenklad och traditionell wu, taiwanesisk hokkien samt zhuang, Tâi-gí — visas ändå i listan, markerade som sådana, så att du med en enda blick ser att ett bättre resultat kan kräva din egen modell.
- **Översätt en gång, sedan är det fast.** Varje källsträng översätts **exakt en gång**; resultatet sparas lokalt och **översätts aldrig igen** när du öppnar en skärm igen — samma princip som den officiella klienten, för stabila, förutsägbara översättningar.
- **Växling Original ⇄ Översättning per kommentar** (en liten ikon, inte ett kinesiskt ord). `@omnämningar / [emoji] / #ämnen# / länkar` bevaras som token, och **kommentarer med hyperlänkar översätts fortfarande medan länken förblir klickbar**.
- **Översättning av danmaku (弹幕)** — en egen brytare i spelarens övre högra kontrolrad, **av som standard** och skyddad bakom en bekräftelse vars egen text är översatt. När den är aktiverad föröversätts danmaku framför uppspelningshuvudet i **~15-sekunders omgångar** (att hoppa till mitten hanteras korrekt, inte från början), så översättningen är oftast klar när den rullar in på skärmen.
- **Brytare för tänkläge** (`enable_thinking`) för kvalitet mot hastighet, plus knappar för **”testöversättning”** och **rensning av cachen** i inställningarna.
- **Snabbt språkbyte**: gruppvisa förfrågningar med begränsad samtidighet mot ett beständigt cacheminne; att byta språk tvingar fram en ombyggnad av den aktuella skärmen en gång, så att du inte sitter och stirrar på oöversatt text. Att stänga av AI-översättningen återställer hela gränssnittet till originaltexten och skickar inga förfrågningar alls.
- **Introduktion vid första start.** Första gången du öppnar appen erbjuder en engelsk dialog att slå på översättning. Att acceptera aktiverar översättningen, väljer den inbyggda modellen, öppnar AI-inställningssidan och frågar omedelbart vilket språk du vill ha — så en ny användare går från installation till översatt app med två tryck.
- **Uppspelning som fungerar i hela världen.** PiliBabel väljer utlandskanten (globala **Akamai**, `mirror*ov`, `cn-hk-eq-bcache`) som bilibilis georutade `playurl` redan erbjuder, i stället för att låsa dig vid en fastlandsnod (Aliyun/Shenzhen) — så användare utanför fastlandet Kina fastnar inte längre (”ljudet fortsätter spela, videon fryser”). Du kan fortfarande låsa en CDN manuellt i inställningarna.
- **En sida för ”Tema och färg” i Material You-stil.** Ljust / mörkt / följ systemet väljs från **tre levande förhandsvisningskort** — vart och ett renderar en miniatyr av det riktiga gränssnittet i exakt de färger som läget skulle tillämpa (kortet ”följ systemet” är delat diagonalt, ljust över mörkt). Under dem: **dynamisk färg** (hämtad från systemets bakgrundsbild där enheten stöder det), **mörkt med hög kontrast** (äkta svarta ytor, skonsammare för ögonen på natten) och **alltid mörk spelare**. Färgdelen behåller hela FlexScheme-paletten — **19 fröfärger** plus en egen **”palettstil”** som avgör hur varje behållarfärg härleds från fröfärgen, oberoende av vilken fröfärg du väljer.
- **LXGW WenKai följer med appen.** Typsnittet **LXGW WenKai (霞鹜文楷)** är **medskickat och satt som standard** — ett varmt, mycket läsbart kinesiskt typsnitt du har i samma stund du installerar, i stället för att leta efter ett i en väljare. Det gäller hela gränssnittet *och* danmaku. Du kan fortfarande byta tillbaka till systemtypsnittet, välja vilket installerat systemtypsnitt som helst eller importera ditt eget `.ttf` / `.otf` / `.ttc`; ett typsnitt du tidigare uttryckligen valt behålls genom uppgraderingen. Tjocklek och storlek är fortfarande justerbara som tidigare.

## Offline-cachelagring av ljud och hämtning till lokal mapp (unikt för PiliBabel)

Två förmågor som uppströms PiliNara / PiliPlus inte har — båda riktade mot att faktiskt äga dina media offline.

### Cachelagra ljud (offlinecache endast för ljud)

- **Spåret, inte videon.** Ett val *Cachelagra ljud* ligger direkt under *Cachelagra video* i videonsidans meny, plus en dedikerad knapp för ljudcache i det övre fältet på lyssningssidan.
- **Välj kvalitetsnivå.** Hi-Res förlustfritt, Dolby Atmos, 192K, 132K eller 64K — samma förinställda lista som videokvalitetsväljaren använder.
- **Originalbehållare, ingen omkodning.** Filen skrivs exakt som CDN:n serverar den: `m4a`, `mp3`, `flac`, `wav`, `aac` eller `ogg`.
- **Egen modul.** Cachesidan är uppdelad i *Cachelagrade videor* / *Cachelagrat ljud* och minns vilken modul du var på senast.
- Att trycka på ett cachelagrat ljudobjekt öppnar ljudspelaren direkt; objekt kan tas bort ett i taget eller i bulk.

### Hämta till lokal mapp

- **Egen menypost.** *Hämta till lokal mapp* är en separat post i videonsidans meny, precis under *Cachelagra ljud* — cachelagring i appen och sparande till en mapp är två olika åtgärder.
- **Hämta video eller hämta ljud.** Posten frågar först vilken av dem, sedan efter kvalitetsnivån (väljare för videokvalitet / ljudkvalitet).
- **Din mapp, dina regler.** Välj vilken mapp som helst via systemets filhanterare (Inställningar → *Hämta till lokal mapp*), och ändra eller rensa den när du vill. Om du inte har valt någon än öppnas mappväljaren på fläcken.
- **Direkt spelbara filer.** Video hämtas som en enda muxad ström (`fnval=1`), så det som hamnar på disken är en vanlig MP4 som du kan ge till valfri spelare — inga sidovisningar att sy ihop.
- **Ljud behåller sitt originalformat** — ingen omkodning, precis som cachen i appen.
- Filer namnges efter videotiteln och skriver aldrig över en befintlig hämtning.

## De två översättningsmotorerna

| | Inbyggd (standard) | Egen API |
|---|---|---|
| Modell | bilibili **Index-Translate** (`Auto / 2B / 9B / 35B`) | vad som helst OpenAI-kompatibelt |
| Ändpunkt | `index-translate.bilibili.com/v1` | din bas-URL |
| API-nyckel | **behövs inte** | din |
| Kostnad | gratis | vad din leverantör tar betalt |
| Förfrågningar | mikrobatch-JSON (6 synliga / 8 förladdade) + 4× reserv | i batch (≤ 16 per förfrågan) |
| Extra språk | — | alla språk din modell kan |

**Mikrobatch-JSON på den inbyggda motorn.** PiliBabel skickar små JSON-mikrobatcher (6 synliga / 8 förladdade texter per förfrågan) för att minska HTTP-rundturer ~6–8×. Vid trasigt format översätts bara felaktiga platser om med smidig fallback till 4 parallella enskilda anrop.

**Uppgradering från 0.3.x.** Dina egna API-inställningar — bas-URL, nyckel och modell — **lämnas exakt som du konfigurerade dem**. Motorvalet får helt enkelt standardinställningen inbyggd modell, så vid första start efter uppgraderingen kör du på bilibilis gratis modell; öppna *Inställningar → AI → AI-funktioner → översättningsmotor* och växla tillbaka till *Egen API* för att omedelbart återgå till din tidigare uppsättning.

## Hur AI-gränssnittsöversättningen fungerar (tekniskt)

Förrådet har **inget i18n / ARB-resurslager** — gränssnittssträngar är hårdkodad kinesiska. I stället för att skriva om varje widget lägger PiliBabel ett tunt översättningslager ovanpå:

1. **Ett globalt uppslagsomslag.** `lib/services/ui_translate/` exponerar en `uiTx(String src)` på toppnivå. Widgettext som brukade vara `Text('中文')` blir `Text(uiTx('中文'))`. En skriptad **codemod** tillämpade detta över hela projektet (`tool/ui_translate_*.py`) — cirka **223 filer / ~1 650+ strängar** — och tog automatiskt bort det nu ogiltiga nyckelordet `const` där det krävdes (inklusive generiska typer som `const X<T>(...)` och punktuppbyggda namn som `const Positioned.fill(...)`, samt konverterade `static const`-list-/kartdeklarationer till `static final`).
2. **En `GetxService`-kärna** (`ui_translate_service.dart`):
   - ett beständigt **källa → översättning**-cacheminne (med GetStorage i botten), så att varje sträng översätts en gång och återanvänds för alltid;
   - `tx()` läser först en `RxInt revision` och beslutar sedan: om avstängd → returnera originalet; om målet är **förenklad kinesiska (`zh-CN`)**, returnera originalet utan API-förfrågan (Bilibilis källinnehåll är till övervägande del förenklad kinesiska). Varje annat mål — inklusive traditionell kinesiska, kantonesiska, wu/shanghaienska och hokkien/min nan — går genom den konfigurerade motorn; medlemskap i den kinesiska språkfamiljen ensamt hoppar inte över översättningen. Servera sedan från cachen eller **kölägg**;
   - köade strängar hanteras av en **kontinuerlig workerpool** över 4 begränsade LIFO-köer (`urgent` ↔ synliga 96 > smeknamn 96 > förladdning 300, max 3 workers) med `250ms` periodisk begränsning och `4s` dirty-flag-lagring + bakgrundsflush. Storlekar: inbyggd **6 / 8**, eget API **≤ 16 (≤ 10 parallellt)**.
3. **Motorupplösning.** `TranslateProvider` (`builtin` / `custom`) avgör vilken URL, nyckel och modell transporten använder; i övrigt delar båda motorerna en kodväg och en språklista, så att byta motor är en enda inställning och aldrig en annan funktionsuppsättning.
4. **Transporten** återanvänder samma verifierade **strömningskanal** som AI-videosammanfattningen — `AiChatService.streamChat` → `{base}/chat/completions` med `stream: true` (kompatibel med gateways som bara stöder strömning) — utökad så att översättningen kan använda sina **egna** `apiUrl` / `apiKey` / `model` och en `enable_thinking`-flagga. Ändringen är **bakåtkompatibel**, så videosammanfattningen fortsätter fungera oförändrad.
5. **Interpolerade meningar** använder `uiTxP(template, args)`: en hel mening med `{0}`/`{1}`-platshållare översätts som en enda stabil nyckel (prompten ber modellen behålla platshållarna), och därefter sätts värdena tillbaka — så att strängar av typen `"共 {0} 条"` översätts utan att förstöra de dynamiska delarna.
6. **Språktabell** (`app_language.dart`): varje `AppLanguage` bär ett visningsautonym, en `toModel`-promptsträng som kodar skrift-/regionkonventioner och en flagga för huruvida bilibilis officiella lista täcker den. Skriftregler (förenklad mot traditionell samt instruktionerna om dialektsamstämmighet) når modellen endast via prompten, och ett deterministiskt normaliseringssteg på klienten fixar lösa tecken efteråt.
7. **Kommentarer** går genom `uiTxComment(text, id)` och behåller `@ / [emoji] / #ämne# / länk` som intakta token; rikstextspänn som bär länkar översätts medan länkigenkänningen bevaras, och en id-mängd per kommentar styr växlingen Original ⇄ Översättning.
8. **Danmaku** (`danmaku/view.dart`): när den är på skannar föröversättning `[position, +15s]` i `3s`-steg med fulla `100ms`-hinkar i en isolerad HTTP-bakgrundspool (`6` anslutningar, semafor); live-danmaku läser synkront via `txCachedOnly`.
9. **Lagringsnycklar**: `uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`. **Inställningsgränssnitt**: en enda förstanivåsida ”AI-funktioner” (`lib/pages/setting/ui_translate/`) med oberoende block för AI-videosammanfattning och AI-översättning.

**CDN över hela världen (`VideoUtils.getCdnUrl`).** Ström-URL:er är signerade, och att skriva om en URL:s värdnamn får den avvisad med 403 — så uppspelning skriver aldrig om värdar. PiliBabel returnerar den georutade URL som bilibili ger klientens IP, och när kandidatlistan redan innehåller en utlandskant (`*.akamaized.net`, `mirror(cos|ali|hw)ov`, `cn-hk-eq-bcache`) föredras den. Hämtningar, där ett byte av värd är säkert, föredrar dessutom den globala Akamai-kanten och roterar till nästa signerade kandidat när en linje stannar eller avvisar en återupptagning. Råa `/v/resource` P2P-länkar faller fortfarande tillbaka på det befintliga reläet för att undvika 404.

**Designavvägningar / kända begränsningar.** Eftersom strängar wrappas på plats i stället för att extraheras till resurser fylls några få strängparametrar utanför `Text` och vissa rikstextspänn fortfarande i stegvis. Strängar som dubbelar som **logiknycklar** (jämförda med `==`, använda som fliknamn som `简介`, eller enum-etiketter i brytare) wrappas medvetet **inte** generellt, för att inte bryta beteendet. Danmakuöversättning är en bästa-ansträngning-insats på en rullande duk — under extremt tät danmaku kan du kort se originalet innan översättningen kommer. Översättning kräver nätverk; utan det träder helt enkelt icke-kinesiska mål inte i kraft. Den inbyggda ändpunkten är en gratis offentlig tjänst driven av bilibili — om den någon gång hastighetsbegränsas eller är otillgänglig talar appen om det och du kan byta till din egen API.

## Bygga och verifiera

Appen byggs med ett patchat Flutter SDK plus patchade `material_ui` / `cupertino_ui`-paket via `lib/scripts/patch.ps1` och `lib/scripts/build.ps1` (exakt som PiliNara / PiliPlus). GitHub Actions producerar en **debug-APK** vid varje push (`.github/workflows/ui-translate-debug.yml`), och **att publicera en tagg `v*` bygger och släpper Android-, Windows- och Linux**-artefakter automatiskt (`.github/workflows/release.yml`, `win_x64.yml`, `linux_x64.yml`).

<br/>

## Plattformar
- [x] Android
- [ ] iOS
- [ ] Pad
- [x] Windows
- [x] Linux

PiliBabel levererar **Android (APK) -, Windows- och Linux**-byggen från Releases; iOS/Pad är inte paketerade i den här forken än.

<br/>

## Hämtning

Hämta ett bygge från **Releases**, eller klona förrådet och bygg det lokalt.

### Arch Linux

Tack till [@nlsdt](https://github.com/nlsdt) för paketeringen (PiliNara-receptet överförs till PiliBabel).

```bash
sudo pacman -S pilinara      # via Arch Linux CN-förrådet
paru -S pilinara-bin         # eller via AUR: pilinara-bin (förbyggt) / pilinara (källkod)
```

<br/>

## Ändringslogg: 2.6.x → 3.13.31

Sammanfattning av versionernas milstolpar; fullständig historik finns i `CHANGELOG.md`.

- **2.6.x–3.8.x** — Offline-ljudcache och lokala nedladdningar, internationell CDN- och gRPC-bas, adaptiv uppspelning, flerspråkig spel-/VTuber-ordlista, AI-undertexter i realtid, batch-föröversättning av danmaku och RTL-spegling.
- **3.9.x–3.10.21** — PiliNara-synk, direktsökning på förenklad/traditionell skrift, följ systemspråk, frikopplat ljudläge, layoutredigerare i helskärm, trådade kommentarer, lokal historik utan inloggning, offline traditionell mongoliska (`mn-Mong`) med reducerat typsnitt och ramlös fönsterdragning.
- **3.10.22–3.10.35** — PiliNara 2.2.1- och PiliPlus-synk (portabel `PiliBabelData`, dubbeltryck med två fingrar för danmaku, SponsorBlock `bsb.prts.cc`, listfilter, `skip`-knapp), stabil undertext-reserv, ensamt BV-video-ID, översatt kopiering och `GlossaryMatcher`-ombyggnad (kontextavgränsning, korta egennamn, Ruby/Wiki-städning, omvänd sökning och titelkontext för danmaku).
- **3.11.0** — Förfinar ordlistematchning (traditionell→förenklad källnormalisering, +64 skydd för vardagsord, delad videokontext för undertexter/danmaku och videotitelkontext för undertexter) och slutför 3-stegs officiell utökning (+8 818 fält, +5 685 fullständiga 5-språksposter till 31 014 / 34 663 i 20 spel; 34 684 inbäddade termer inkl. `ananta`, `genshin`, `wuwa`, `hi3`, `ak`, `ba` 100 %, `bd` 100 %, `zzz` och `imas`/`holo`/`niji`).
- **3.11.1** — Snabbar upp `GlossaryMatcher` med ett 2-kodenheters prefixlängds-bitmaskindex, enpasskanning för kontext och termer, O(1) BMP traditionell→förenklad tabell och allokeringsfria snabbvägar (indexbyggnad 7,6× snabbare ~260 ms, exakt sökning 35×, flöde/EN/undertext/danmaku 102×–660×, 500-teckens kommentarer 763× snabbare 5,8 ms; 100 % samma träffar och cachen bevaras).
- **3.11.2** — Åtgärdar långsamma och misslyckade inbyggda översättningar: modellväljare (`Auto / 2B / 9B / 35B`) med automatisk fallback (`Index-Translate-2B` som standard, bakgrundskoll av `35B/9B`, återgång vid 504), separat precache-kö med små fönster, riktig `CancelToken`-watchdog (`25s/75s`), backoff-omförsök (`2s→300s`), Keep-Alive-pool och 4-vägs undertextfallback (20 objekt varm `1.07s` / snitt `0.49s`, 20 rader `3.50s`, cachen bevaras).
- **3.11.3** — Åtgärdar tre `0 min`-rader i sovtimern (platshållarkontroll, cache-självläkning, fasta mallar) och avklippta knappar längst ned (`Wrap`); förbättrar **Ljudspår**-knappen nere till höger i spelaren (ikon + etikett, markering, bockar, behåller position) och ersätter reglaget i *Inställningar → AI-översättning* med 2 val (*Följ appspråk* / *Originalljud*, cachen bevaras).
- **3.11.4** — PiliNara/PiliPlus-synk: snabbare danmaku-sammanslagning (inverterat index, kolumnbaserad IPC, delad Worker, offline-avkodning), rensning av PiP-livscykel & referensräkning, AI-assistent multi-P-kontext & tidshopp, automatisk tokenförnyelse & Geetest4, SponsorBlock AIGC/nodlista/ms-hopp, sökbar väljare, begränsning av populärt, live TCP-skydd/långtryck-gilla/kopiera, CDN-/volym- & skrivbordsfixar (cachen bevaras).
- **3.11.5** — Akut snabbkorrigering av vit skärm vid kallstart orsakad av felaktigt Hive-fältantal i `LoginAccountAdapter` (`writeByte(6)` → `writeByte(5)`), med förlustfri självläkning av `account.hive` och strikt filtrering av förhandsversioner (cachen bevaras).
- **3.12.0** — Stor Material You (M3 Expressive) bubbel-UI- och animationsöversyn (hela Material You-paletten och alla funktioner bevaras): flytande bubbel-underfält som standard med parabolisk "osynlig vägg"-hopfällning/utfällning, enskikts 1:1-morph och låst flikindikator; *Inställningar → Layoutstil & rörelse* (PiliBabel/PiliPlus klassisk, Full/Reducerad/Av, förhandsvisning) samt automatisk bubbeldialog på svagare enheter; utökning av översatta texter kopplad till `Pref.videoTitleFull`, klippningsfixar, mobil/surfplatta/desktop-anpassning, `LoginAccountAdapter`-återställning och sökradsfix (cachen bevaras).
- **3.12.1** — Grundliga fixar av uppdateringskontrollen: `?per_page=10` (~26 KB gzip) och `10s` Dio-timeout, hindrar att 10s-omförsöket stänger en öppen dialog (med deduplicering), omedelbart stopp vid `HTTP 403/429` med `/releases/latest`-omdirigering, `15 min` intervall och SemVer-förhandsversionsjämförelse (cachen bevaras).
- **3.12.2** — Omfattande uppgradering av schemaläggare för UI-översättning, genomströmning, cache, riktextsammanfogning och danmaku-pipeline (P0–P3): `250ms` periodisk throttle, kontinuerlig worker-pool med 4-nivås begränsade LIFO-köer (titlar/UI > smeknamn > precache max 3), snabb `Index-Translate-2B` för live-UI i `auto` (`10s` timeout, `4s` helmingsprobe, omedelbar `2B`-räddning), mikro-batch JSON (6/8) med fallback, föröversättning av titlar i `RcmdController` och `HotController`, migrering av alla 201 dynamiska `uiTx`-anrop till `uiTxP`, `4s` dirty-sparande + bakgrundssparande, `RichTextTranslationMerger`, separata HTTP-pooler `interactive` (12) och `background` (6), `AsyncSemaphore`, `txCachedOnly` danmaku-sökning, `3s`-framåtblick och inkrementell segmentföröversättning (cache behålls).
- **3.12.3** — Slutförde återstående finputs och utökade sekundära vyer: flyttade de sista 3 flerradiga dynamiska `uiTx`-anropen till `uiTxP` (0 kvar i `lib/`), fixade `_effectivePrecacheBatchSize` i `_pumpWorkers()`, lade till titelföröversättning i sök, skapare, relaterade och dynamikflöde, utökade `RichTextTranslationMerger` till reposts och opus-artiklar (kod/LaTeX orörda) och uppdaterade alla 45 README (`promptRevision = 11` bevarad).
- **3.12.4** — UI-puts, mjukare växlingar och tvålagers Android Live Updates utan vitlista: tog bort gamla `NavigationBar` i Tema & färg; gjorde `PiliBabel ⇄ PiliPlus`-växling mjuk (`alwaysAnimate`, fördröjt tema, kortmorfning); bytte ikon för Layout & rörelse till `Icons.dashboard_customize_outlined`; lade till snabb bubbel- och glidanimering vid uppdatering på startsidan (noll fördröjning); byggde om kvalitetsvarningen som Material You-bubbla (valfri oskärpa, fjäder, 10s-stapel); stärkte `MediaSession` (översatta titlar, JPG-omslag, hastighet) och lade till Android 16+ `Notification.ProgressStyle` för nedladdningar/undertexter (`promptRevision = 11` bevarad).
- **3.12.5** — Enhetlig AI-videosammanfattning (Alternativ A): samlar Bilibilis kostnadsfria officiella sammanfattning och anpassad OpenAI-kompatibel AI-chatt under en standardaktiverad `AI`-knapp med `BubbleSegmentedControl`, visar gratis sammanfattning utan eget API, översätter `summary`/`title`/`content` via `uiTx`, lägger till tidshopp, kopiera/uppdatera, hjälpkort och samlade inställningar (`promptRevision = 11` bevarad).
- **3.13.0** — Heltäckande förnyelse av varumärkesikonen på alla plattformar (`C5-5D`): ersätter det gamla tornet och gröna `P` med ett kritvitt 5-lagers spiralformat Babelstorn på `#000000 → #3A6DA2`-gradient — startikoner, adaptiv Android-vektor och aviserings-/Live Updates-ikon, Android-/iOS-startskärmar, Windows `.ico`, macOS-/Linux-fält och paket, «Alla»-avatar i Dynamik, Om-sidan, sparbricka och alla 45 README-filer (`promptRevision = 11` bevarad).
- **3.13.1** — Ersätter det kortstora mellanrummet ”Senast sedd här” i startflödet med en tunn horisontell bubbelavgränsare (`RcmdLastSeenDivider` via `SliverMainAxisGroup`) med reaktiv `uiTx`-översättning och förladdning, och uppdaterar alla 9 demoskärmdumpar för EN/ZH/JA (`promptRevision = 11` bevarad).
- **3.13.2** — Lägger till spektrumbaserad automatisk färgrotation (på som standard, vid start och återgång, 1–100 steg per cykel, läget ”Upprepa aldrig” och återställning genom att trycka igen) samt enar PiliBabel-bubbelgränssnittet på Android-surfplattor, Windows och Linux (runda knappar uppe till vänster, centrerad flytande list med dynamisk bredd, 6 kolumner och parabolisk infällning/utfällning med mushjulet; `promptRevision = 11` bevarad).
- **3.13.3** — Rättar placeringen av de runda knapparna uppe till vänster och centrerar aviseringsklockan på Android-surfplattor, Windows och Linux; snabbar upp kallstart av flödet (återanvändning av förhämtning, parallell widescreen-laddning, fördröjd WebView2-init); gör samtidiga animationer och växling mellan dynamisk färg/rotation mjukare (`AppTransitionScheduler`, `RepaintBoundary`); och snabbar upp översättning av undertexter och danmaku (`2B`-snabbfil, 8-raders mikroblock, partiell JSON-räddning och interaktiv pool; `promptRevision = 11` bevarad).
- **3.13.4** — Åtgärdar översättningskrockar i profilflikar (fästa korta översättningar på 10 språk och reaktiv uppdatering för `MemberPage` / `UserInfoCard`), kopplar 17+ granskade filer till AI-översättning, lägger till fullständig liggande anpassning för Android-telefoner (på som standard med engångsmigrering, kompakt `52px`-list) och synkroniserar parabolisk infällning/utfällning mellan topp- och bottenbalk på alla plattformar (`promptRevision = 11` bevarad).
- **3.13.5** — Lägger till latinsk uiguriska på begäran (`ug-Latn`, ULY 2008, LTR med korrekt versalisering) och gör traditionell mongoliska (`mn-Mong`, lexikon + `Noto Sans Mongolian`, ~689 KB mindre) nedladdningsbar på begäran med mjuk förloppsindikator, multi-CDN, SHA-256 och borttagning när den inte används; inför även frostat glas Batch 1–2 (`GlassSurface`, 3 nivåer, OLED, `BackdropGroup`) på hem, 5 flikar, navigering, dynamik, profil och sök (`promptRevision = 11` bevarad).
- **3.13.6** — Slutför frostat glas Batch 3–5: överlägg, blad, dialoger, menyer, Toasts och segment (`GlassAppBar`), sekundära sidor och inställningar (`extendBodyBehindAppBar` + marginaler) och media-HUD (`AppBarAni` utan oskärpa när dold, enhetlig `QualityDowngradeBubble`, `AudioPage` med suddig bakgrund och kapselindikator i `GalleryViewer`; `promptRevision = 11` bevarad).
- **3.13.7** — Uppgraderar övre fältet med en 3-stegs rörelse (sökfält till cirkel → centrerad sammanslagning → gemensam krympning, exakt omvänt vid öppning), gör frostat glas tydligt genomskinligt (lägre opacitet, starkare oskärpa, ljusa kanter) och lägger till engelska med shawskrift på begäran (`en-Shaw`, ren Dart-motor + dynamiskt `Noto Sans Shavian` i `en_shaw_pack.zip`, SHA-256; `promptRevision = 11` bevarad).
- **3.13.8** — Åtgärdar ett kritiskt fel där sökfältet försvann på `SearchPage` (byte till höjdbegränsad `GlassAppBar` med explicit textstil) och gör om startsidans toppfältsanimering till en helt mjuk, kontinuerlig koreografi (540/580 ms, symmetrisk krympning utan vändning, oföränderligt widgetträd + `RepaintBoundary` + persistent `Visibility`, omedelbar rörelse på bred skärm; `promptRevision = 11` bevarad).
- **3.13.9** — Förenar toppfältets hop-/utfällning till en enda mjuk samtidig rörelse (`540/580 ms` med rund `easeInOutSine`: sökfältet krymper medan klocka och avatar ligger tätt intill höger och glider snett uppåt-vänster tillsammans) och fixar den osynliga markören i tomt fält på `SearchPage` orsakad av Hero-kloning av `TextField` (statisk `flightShuttleBuilder` + fördröjt fokus; `promptRevision = 11` bevarad).
- **3.13.10** — Tar bort den vita glasringen runt inloggad avatar så att den har exakt samma yta som aviseringsknappen (`42×42` / `38×38` / `36×36`), och snabbar upp toppfältet (`280/300 ms`, reducerat `150/165 ms`) så att både hop- och utfällning avslutas före den nedre bubblan (`360/390 ms`; `promptRevision = 11` bevarad).
- **3.13.11** — Lägger till den asymmetriska paraboliska gravitationskurvan i toppfältet på alla plattformar och lägen (`280/300 ms`), uppgraderar frostat glas till ultragenomskinligt kristallglas gen 3 (`0.10–0.22`) och bekräftar lika diametrar för avatar och avisering (`42/38/36`; `promptRevision = 11` bevarad).
- **3.13.12** — Global granskning av frostat glas: återställer alla ursprungligen transparenta överlägg (`AppBarAni`-lister, `GalleryViewer`-indikator, `AudioPage`-kontroller/bakgrund, `DynamicsPage`/`MinePage`-huvuden, dialog-oskärpa) till transparent och behåller kristallglas endast på opaka ytor. Återställer även ursprungligt liggande läge på Android-telefoner (automatisk helskärm för video/live; `promptRevision = 11` bevarad).
- **3.13.13** — Åtgärdar 5 orienteringslås som hindrade liggande läge på Hem, Dynamik och Mig på Android-telefoner med bibehållen automatisk helskärm i video/live. Återställer kristallglas i de opaka rubrikerna på `DynamicsPage`/`MinePage` och återställer `.github/release-notes.md` till engelska (`promptRevision = 11` bevarad).
- **3.13.14** — Förflyttar toppflikraden smidigt till exakt mitt i liggande/bred vy när de 3 knapparna uppe till vänster fälls ihop (`layoutWideTopBar`). Åtgärdar även två allvarliga AudioPage-buggar: fryst förlopp/paus vid linjebyte och permanent försvunnen total längd (`promptRevision = 11` bevarad).
- **3.13.15** — Flyttar märket för lång bild på `ImageGridView`-miniatyrer från nedre högra till övre högra hörnet med breddbegränsning och ellips, så att översatta etiketter inte överlappar `CoverTranslateButton` (`promptRevision = 11` bevarad).
- **3.13.16** — Innehåller alla 24 stabilitetsfixar i kategori A från PiliNara och PiliPlus: begränsad Akamai Range (403), UPOS-portar, WBI-cache, `csrf`-uppdatering, `onCloseAll`/`exitDesktopPip`, frikopplad `xdg-open` och Wayland-fix i Linux, nullkontroller i spelaren, nedladdningsomstart, sidskydd och `replyCast` `memberV2` (`promptRevision = 11` bevarad).
- **3.13.17** — Integrerar PiliPlus-batcherna B1, B2, C1 och C2 (24 punkter): `playOwner`, obligatorisk `isPipMode`, live-emote-rättigheter, bildförlopp, fritt sökdatum, rena PGC-länkar, `app_logo.png`-skydd, fanpanel, iOS `PingFang SC`, tillgänglighet, gRPC `UpdateAck`/`GetTotalUnread`, `dimension`, `CommonReloadMixin` (19 filer), `dlna_dart 0.1.4`, Linux AppStream, `PlayerBar`-refaktor (`skip`-migrering) och `ThemeExt.bold` i 42 filer (`promptRevision = 11` bevarad).
- **3.13.18** — Rotårsaksfix för ljudläge (dubbelt ljud, död play/pause, tvingad reservlinje): pausar `PlPlayerController` i `/audio`, isolerar `MediaProxy` (`video`/`audio`), ingen `Referer` för `BiliDroid`/`noReferer`, `stream-lavf-o` via `setProperty`, filtrerar mpv-alternativfel och explicit `play()`/`pause()` (`promptRevision = 11` bevarad).
- **3.13.19** — Fixar Issue #19 (söksida på Windows): begränsar `appBar`-höjd i `SimpleScaffold`, lägger till `24px` övre marginal på ramlösa fönster mot `DragToMoveArea`-överlapp, gör hela sökkapseln klickbar och lägger till `Ctrl+K` (`Cmd+K` på macOS) (`promptRevision = 11` bevarad).
- **3.13.20** — Förbättrad kontrast på aviseringar över svart videoskärm och danmaku-laddning (mörkt glas, vit text), ny inställning för enhetlig termöversättning (PÅ som standard) och förkortade IP-regioner (`Hongkong`, `Macao`, `Taiwan`, `USA` m.fl.) (`promptRevision = 11` bevarad).
- **3.13.21** — Omfattande skiljeteckenöversyn för alla 159 språk: åtgärdar apostrof och kommatecken i uigurisk latin (`ug-Latn`, ASCII `'`, `uey_to_uly_pack.json.gz` ombyggd), lägger till `punctuation_normalizer.dart` och reparerar cache på plats (`promptRevision = 11` bevarad).
- **3.13.22** — Åtgärdar uppdateringsdialogen: tar bort extra commit-länk under beskrivningen, fixar `Github`-knappen vid 302-fallback (öppnar alltid Release-sidan) och hämtar notes utan REST-kvot (`promptRevision = 11` bevarad).
- **3.13.23** — Åtgärdar att sidhuvudet på profilsidan delvis täcktes efter översättning: när översatta texter anländer asynkront och sidhuvudet blir högre, mätte den fastnålade app-baren inte den utvikt höjden på nytt, så de nedersta raderna (laddningslista och flotta) klipptes bakom fliklisten; höjden mätts nu om vid varje ombyggnad av delegate och lyssnar på översättningsrevisionen (`promptRevision = 11` bevarad).
- **3.13.24** — Uppdaterar den inbyggda Shavian-translitteringsmotorn (`en-Shaw`) till shavian-transliteratar v1.0.0: rättar amerikansk stavning (r-ligaturer som `car` → 𐑒𐑸, LOT-vokal 𐑪, `and`-tecknet 𐑯) och stöder både ReadLex (standard) och General American; en ReadLex / General American-reglage fälls mjukt ut under app-språkvalet endast när engelska (Shavian) är valt (`promptRevision = 11` bevarad).
- **3.13.25** — Åtgärdar ett sällsynt fel där huvudramens nedersta bakgrund i ljust läge kunde bli en enfärgad temafärg (t.ex. mörkgrön) och sitta fast ända till nästa färgbyte vid färgrotation. Den nedersta bakgrunden ritas nu som ett vanligt opakt färglager inuti en separat RepaintBoundary vars nyckel ändras med bakgrundsfärgen och rotationsgenerationen, så att varje färgbyte skapar ett nytt lager; en transparent Material bevarar bläckseffekterna.
- **3.13.26** — Åtgärdar kodhallucinationer och oändliga upprepningsloopar i undertextöversättning: enhetlig degenereringsdetektion, tidig strömavbrytning med `9B`-omförsök, avvisning av felaktiga JSON-platser och `verifierVersion = 3` (`promptRevision = 11` bevarad).
- **3.13.27** — Lägger till HDR- och Live Photo-stöd för bilder och omslag (mikromärken uppe till vänster, grå→orange växling, Android 14+ hårdvaru-HDR, bevarade metadata vid uppladdning) samt frostat glas-oläst-bubblor med elastiskt dra-för-att-spräcka och kaskad uppifrån och ned (`promptRevision = 11` bevarad).
- **3.13.28** — Förfinar Material You-glasbubblan för olästa: perfekt cirkel (prick, 1–2 siffror, `99+`) med renare finish, fixad placering uppe till höger utan att täcka klockan eller klippas, fördröjningsfri 1:1-dragning med fjäderåtergång och livligare QQ-liknande spräckning (`promptRevision = 11` bevarad).
- **3.13.29** — Lägger till migrering av officiell Bilibili-cache på Android, Windows och Linux (automatisk Shizuku-förfrågan vid start, SAF/publik mapp, behörighetsfri skrivbordsskanning, valbar förhandsgranskning, online-omlänkning och offline-arkivering) och placerar runda oläst-märken inuti de runda knapparna uppe till höger om ikonen (`promptRevision = 11` bevarad).
- **3.13.30** — Importknappen läser och jämför nu automatiskt (uppdelat på video/ljud, förvald lista, manuellt val endast vid fel) och alla dialogrutor i appen får mjuka öppnings-/stängningsanimationer samt frostat glas (`promptRevision = 11` bevarad).
- **3.13.31** — Fixar Shizuku-detektering på Android (`ShizukuProvider`, felvidarebefordran, `onResume`, dubbel sökväg). Tar bort autodetektering vid cache-öppning och 'Visa inte igen'-dialogen. Fixar listuppdatering vid borttagning av cachevideo i mappar och lägger till mjuk försvinnandeanimation. Gör om 3-punktsmenyer till läsbart frostat glas utan att täcka knappen (`promptRevision = 11` bevarad).

## Ärvd funktionslogg (från PiliNara / PiliPlus)

Allt nedan ärvs från PiliNara (och, indirekt, PiliPlus); PiliBabel lägger AI-översättningslagret ovanpå.

**Gränssnitt och plattformsanpassning**
- [x] Appen omdöpt per plattform så att flera klienter kan samexistera (PiliBabel installeras bredvid PiliNara)
- [x] Fixad Flutter-rendering under Xiaomi HyperOS-minifönster ([#161086](https://github.com/flutter/flutter/issues/161086), via [venera#467](https://github.com/venera-app/venera/pull/467)); förutsägande tillbaka-animation på Android
- [x] Anpassningsbar ordning/antal för ”Min”-kort; förhandsvisning av historikkort och ”se senare”-avdelningar
- [x] Automatisk sidomenysväxling med konfigurerbar tröskelbredd; kopiera bild från långtryck / högerklick; stor MD3E-stil-uppdatering

**Typsnittssystem** — en enad importpool med deduplicering via innehållshash, danmaku-typsnitt sammanslagna i samma pool, `loadFontFromList` med stöd för ttc samt rena ASCII-hash-familjenamn.

**Uppspelning, minifönster och kvalitet** — minifönster i appen (dra, ändra storlek, SponsorBlock-hopp, automatisk system-PIP, självrädningsrad i live), uppspelning med samtidigt ljud, volym i appen upp till 200 %, anpassad video-CDN-domän och val av regional nod med latensmätning, separata standardkvaliteter för halv/helskärm, hastighetslås vid svep upp, tangentbordsstyrning på surfplatta, SuperChat-tidsstämplar i live, live-hjärtslag för fan-intimitet.

**Undertexter, AI och offline** — tvåspråkiga undertexter med oberoende stil för sekundär undertext, AI-analys av undertexter (anpassad OpenAI-kompatibel ändpunkt, tidsstämpelhopp, mallar, beständiga konversationer, mjuk reservlösning när undertexter saknas), WEBVTT/SRT-export, dubbelvy för offlinecache med mapphantering och beständig metadata, export av hämtningar till den offentliga mappen Hämtningar (Android).

**Danmaku och blockering** — förbättrad skalning av sammanslagen danmaku (i [Pakku.js](https://github.com/xmcp/pakku.js)-stil), listbaserad visuell regex-blockering med import/export, SponsorBlock-hopp vid sökning in i ett segment, högenergiframstegslist med gaussisk kärna.

**Filtrering av rekommendationer / dynamik / kommentarer** — nyckelord för titel/UP/kanal, längd, uppspelningsantal, gilla-frekvens, undantag för följda UP, filtrering av obehörigt/endast-betalt innehåll, delad vitlista, kommersiell/obehörig dynamik, undantag för UP-egna och fästa kommentarer, App+Webb-sammanslaget flödesläge.

**Dynamik, sökning och användarinfo** — egna anteckningar för UP, anteckning-ersätter-smeknamn över 13 namnplatser, oberoende sortering av nästlade kommentarer, lokalt nyckelordssökfilter, b23.tv-kortlänkshopp, endast-betalt-märke, brytare för att dölja rekommendationsorsak, visning av mynt-XP.

**Live-förbättringar** — panel för att bära fanmedaljer, DLNA-casting som föredrar HLS, SuperChat-tidsvisning, nedre kontrollist i minifönstret för självräddning.

**Systemintegration och skrivbord** — Windows SMTC, Linux MPRIS (`audio_service_mpris`), ombyggd hantering av ljudfokus.

<details>
<summary>Fullständig ursprunglig funktions-/checklista (ordagrant, från PiliNara — klicka för att fälla ut)</summary>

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

## Ansvarsfriskrivning

PiliBabel är ett personligt, intressedrivet projekt, tillhandahållet **endast för lärande och testning**; var god radera det inom **24 timmar** från hämtningen.

- PiliBabel är en **oinofficiell tredjeparts**klient och är **inte knuten till, inte godkänd av och inte sponsrad av bilibili**.
- Alla API:er är insamlade från officiella publika ändpunkter; **inget knäckt, överprivilegierat eller betalväggs-kringgående innehåll** tillhandahålls.
- **AI-översättningen körs på en modelländpunkt från tredje part.** Som standard är det bilibilis egen gratis publika Index-Translate-tjänst; om du byter till din egen API är det ändpunkten du konfigurerade. Översättningskvalitet och regelefterlevnad är användarens och den valda modellleverantörens ansvar; det här projektet är värd för **ingen modell och ingen API-nyckel**.
- Respektera upphovsrätt och bilibilis användarvillkor. Använd ansvarsfullt.

Med respekt för de ursprungliga och uppströms sittande upphovsmännen för deras engagemang för öppen källkod:
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — det direkta föräldraprojektet till PiliBabel
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — den öppna familjen av översättningsmodeller som den inbyggda motorn anropar

Om något innehåll kränker dina rättigheter, kontakta oss för borttagning.

<br/>

## Licens

PiliBabel är licensierat under **GNU General Public License v3.0 (GPL-3.0)** — samma licens som PiliNara, PiliPlus och PiliPala. Eftersom det är ett härlett verk **måste PiliBabel också distribueras under GPL-3.0**: du får fritt använda, studera, dela och ändra det, förutsatt att du behåller samma licens, upphovsrättsnoteringar och denna licenstext. Se [`LICENSE`](./LICENSE).

Tredjepartskomponenter (Flutter-paket, [`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect), [`media-kit`](https://github.com/media-kit/media-kit), [`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer), [`dio`](https://pub.dev/packages/dio) etc.) förblir under sina egna licenser.

Det medföljande typsnittet **LXGW WenKai** är separat licensierat under **SIL Open Font License 1.1**; dess licenstext levereras i appen som `assets/fonts/LXGWWenKai-OFL.txt`.

<br/>

## Tack

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — bilibilis öppna familj av översättningsmodeller, och den gratis publika ändpunkten bakom den inbyggda motorn
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) (霞鹜文楷) — det öppna kinesiska typsnitt som medföljer appen, under SIL Open Font License 1.1
- och mer
- Inspirerad av bilibilis officiella ”AI-gränssnittsöversättning”.
<br/>

---

> **Not om dokumentspråket.** Den här README-filen och dess översättningar skrivs och underhålls med hjälp av AI-översättningsverktyg; om en formulering verkar inkonsekvent är den engelska versionen referensen.
