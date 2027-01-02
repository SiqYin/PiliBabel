> **Verklaring:** het verspreiden van PiliBabel-installatiepakketten zonder toestemming is een inbreuk. Download alleen via het officiële kanaal [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Volledige verklaring: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <p><sub><i>Logo: een abstracte, avant-gardistische spiraaltoren van Babel — vijf scherp toelopende witte sikkels die ritmisch omhoog draaien als symbool voor talen die grenzen overstijgen.</i></sub></p>
    <h1>PiliBabel</h1>
    <p><b>Een Bilibili-client van derden met AI-aangedreven vertaling.</b></p>
    <p>Babel — de taalbarrière afbreken, zodat iedereen van bilibili kan genieten in de eigen taal.</p>
    <p>Voegt de 151 talen van bilibili's officiële inventaris samen met 7 extra talen die die niet dekt - Traditioneel Chinees, Vereenvoudigd en Traditioneel Wu, Hokkien van Taiwan, en Zhuang, Tâi-gí.</p>
    <p>Vertaling werkt direct na installatie op bilibili's eigen gratis model — geen API-sleutel nodig.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <b>Nederlands</b> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_en_home.jpg" width="32%" alt="Startpagina" />
    <img src="assets/screenshots/readme_en_dynamics.jpg" width="32%" alt="Dynamieken" />
    <img src="assets/screenshots/readme_en_mine.jpg" width="32%" alt="Mijn" />
</div>

<br/>

> **Disclaimer.** PiliBabel is een **onofficiële, open-source client van derden**. Het is **niet verbonden met, goedgekeurd door of gesponsord door** bilibili / bilibili Inc. Elke API is verzameld uit de officiële openbare endpoints; **er wordt geen betaalde inhoud ontgrendeld of gekraakt**. Lees a.u.b. de volledige secties [Disclaimer](#disclaimer) en [Licentie](#licentie).

## Wat is PiliBabel?

PiliBabel is een **onafhankelijke fork van derden, gebouwd bovenop [PiliNara](https://github.com/Starfallan/PiliNara)**, en het erft alles over wat PiliNara erft:

```
bilibili (officiële openbare API)
        ▲
   PiliPala / PiliPalaX        — het oorspronkelijke project
        ▲
   PiliPlus                    — actieve fork
        ▲
   PiliNara                    — fork van PiliPlus (persoonlijke aanpassingen)
        ▲
   PiliBabel  ← je bent hier   — fork van PiliNara
```

PiliBabel behoudt **elke functie van PiliNara / PiliPlus** (zie het [log van overgeërfde functies](#log-van-overgeërfde-functies-van-pilinara--piliplus) vlak onderaan) en voegt **twee kopfuncties toe die de upstream-clients niet hebben**:

> **AI-vertaling van interface én inhoud** — de hele app (UI-labels, videotitels, UP-namen, reacties, dynamieken, feed en zelfs live danmaku, de zwevende reacties die over de video heen scrollen) wordt weergegeven in de taal die **jij** kiest.

En sinds 1.0 doet hij dat **zonder enige configuratie**: het vertaalmodel is **ingebouwd**. bilibili heeft zijn eigen vertaalmodelfamilie open-source gemaakt, [Index-Translate](https://github.com/bilibili/Index-Translate), en dient die aan vanaf een gratis openbaar endpoint. PiliBabel wordt geleverd met de aanwijzer daar al op gezet, dus vertaling werkt zodra je de app installeert — geen registratie, geen sleutel, geen rekening. Wil je liever je eigen model gebruiken, dan staat het pad via eigen API er nog steeds, één tik verwijderd.

> **Koptelefoonaudio die echt synchroon blijft** — met Bluetooth- of bedrade koptelefoons blijft het geluid niet langer achter bij het beeld. De officiële app krijgt dit voor elkaar; PiliNara en PiliPlus niet, zo uit de doos. PiliBabel vraagt mpv nu eerst om **AudioTrack**, dat de latency van de audio-uitgang *meet* op dezelfde manier als de officiële client, in plaats van **OpenSL ES**, die die alleen *schat*.

## Belangrijkste functies

- **Koptelefoonaudio in sync.** De speler gebruikt nu standaard mpv's **AudioTrack**-backend (volgorde `audiotrack,aaudio,opensles`) in plaats van **OpenSL ES**. AudioTrack rapporteert een *gemeten* uitgangslatentie — hij leest het aantal afgespeelde frames en de presentatietijdstempel van het apparaat — precies zoals de officiële bilibili-app en Androids eigen `MediaSync` beeld en geluid bij elkaar houden. OpenSL ES *schat* die alleen, waardoor de audioklok bij Bluetooth-koptelefoons driftte en het beeld te vroeg werd getoond. In tests is de vertraging vrijweg weg. Pas de volgorde altijd aan via Instellingen → Video → Audio-uitvoerapparaat.

- **AI-vertaling, overal.** Navigatietabbladen, videokaarten, detailpagina's, reacties, dynamieken en de Mijn / Favorieten / Geschiedenis / Berichten / Zoeken-schermen — één globale sweep dekt **~1.650+ UI-strings**, plus dynamische inhoud (titels, auteursnamen, actietellers).
- **Twee engines, één schakelaar.** *Ingebouwd* (standaard) gebruikt het gratis **Index-Translate**-eindpunt van bilibili (`Auto / 2B / 9B / 35B`; `Auto` leidt live-UI rechtstreeks naar het snelle `Index-Translate-2B` met stroomonderbreker en directe `2B`-redding). *Eigen API* werkt met elk OpenAI-compatibel `/chat/completions`-eindpunt; samenvatting en vertaling blijven **volledig gescheiden**.
- **Eén taallijst voor beide engines.** De lijst doeltalen is niet per engine opgesplitst — dezelfde lijst wordt aangeboden welke engine je ook kiest. Ze verenigt de **151 talen** van bilibili's officiële model met **7 extra die dat niet dekt** — Traditioneel Chinees, Vereenvoudigd en Traditioneel Wu, Hokkien van Taiwan, en Zhuang, Tâi-gí. Regionale en schriftvarianten blijven **aparte vermeldingen** in plaats van samengevoegd — Marokkaans / Egyptisch / Najdi / Levantijns Arabisch zijn elk een eigen keuze, net als Cyrillisch-versus-Latijn Servisch, Oezbeeks en Urdu.
- **Eerlijk over de dekking.** Talen binnen de officiële inventaris worden gedekt door bilibili's model. De handvol erbuiten — Traditioneel Chinees, Vereenvoudigd en Traditioneel Wu, Hokkien van Taiwan en Zhuang, Tâi-gí — staan gewoon in de lijst, als zodanig gemarkeerd, zodat je in één oogopslag weet dat een beter resultaat mogelijk je eigen model vergt.
- **Eén keer vertalen, dan vast.** Elke bronstring wordt **exact één keer** vertaald; het resultaat wordt lokaal bewaard en **nooit opnieuw vertaald** wanneer je een scherm heropent — hetzelfde principe als de officiële client, voor stabiele, voorspelbare vertalingen.
- **Per reactie een Origineel ⇄ Vertaling-schakelaar** (een klein pictogram, geen Chinees woord). `@vermeldingen / [emoji] / #onderwerpen# / links` blijven als tokens behouden, en **reacties met hyperlinks worden nog steeds vertaald terwijl de link klikbaar blijft**.
- **Danmaku-vertaling (弹幕)** — een onafhankelijke schakelaar in de controlerij rechtsboven in de speler, **standaard uit** en achter een bevestiging waarvan de tekst zelf ook vertaald is. Eenmaal ingeschakeld worden danmaku vóór de afspeelpositie vooraf vertaald in **batches van ~15 seconden** (vooruitspoelen naar het midden wordt correct afgehandeld, niet vanaf het begin), zodat de vertaling meestal klaar is tegen de tijd dat ze komen binnenscrollen.
- **Denkmodus-schakelaar** (`enable_thinking`) voor kwaliteit versus snelheid, plus knoppen **"vertaling testen"** en **cache wissen** in de instellingen.
- **Snel van taal wisselen**: gebatchte verzoeken met beperkte gelijktijdigheid op een persistente cache; het wisselen van taal forceert één keer een herbouw van het huidige scherm, zodat je niet naar onvertaalde tekst blijft staren. AI-vertaling uitzetten zet de hele UI terug naar de originele tekst en stuurt helemaal geen verzoeken.
- **Onboarding bij eerste start.** De eerste keer dat je de app opent, biedt een Engels dialoogvenster aan de vertaling in te schakelen. Accepteren schakelt vertaling in, kiest het ingebouwde model, opent de AI-instellingenpagina en vraagt meteen welke taal je wilt — zodat een nieuwe gebruiker van installatie naar vertaalde app gaat in twee tikken.
- **Afspelen dat wereldwijd werkt.** PiliBabel kiest de overzeese edge (globale **Akamai**, `mirror*ov`, `cn-hk-eq-bcache`) die bilibili's geo-gerouteerde `playurl` al aanbiedt, in plaats van je vast te pinnen op een node op het vasteland (Aliyun/Shenzhen) — zodat gebruikers buiten het Chinese vasteland niet meer vastlopen ("audio blijft spelen, video bevriest"). Je kunt nog steeds handmatig een CDN vastzetten in de instellingen.
- **Een "Thema en kleur"-pagina, in Material You-stijl.** Licht / donker / volg-systeem kies je uit **drie live voorbeeldkaarten** — elk rendert een miniatuur van de echte interface in precies de kleuren die die modus zou toepassen (de kaart "volg systeem" is diagonaal gesplitst, licht over donker). Daaronder: **dynamische kleur** (ontleend aan de systeemachtergrond waar het apparaat dat ondersteunt), **hoogcontrast-donker** (echt-zwarte oppervlakken, zachter voor de ogen 's nachts) en **altijd-donker-speler**. Het kleurgedeelte behoudt het volledige FlexScheme-palet — **19 zaadkleuren** plus een aparte **"paletstijl"** die bepaalt hoe elke containerkleur uit het zaad wordt afgeleid, onafhankelijk van welk zaad je kiest.
- **LXGW WenKai wordt meegeleverd.** Het lettertype **LXGW WenKai (霞鹜文楷)** is **ingebouwd en standaard ingesteld** — een warm, zeer leesbaar Chinees lettertype dat je hebt zodra je installeert, in plaats van er in een kiezer naar te zoeken. Het geldt voor de hele interface *en* voor danmaku. Je kunt nog steeds terug naar het systeemlettertype, elk geïnstalleerd systeemlettertype kiezen of je eigen `.ttf` / `.otf` / `.ttc` importeren; een lettertype dat je eerder expliciet had gekozen blijft behouden bij de upgrade. Gewicht en grootte blijven zoals voorheen aanpasbaar.

## Offline audiocache en downloaden naar lokale map (uniek voor PiliBabel)

Twee mogelijkheden die PiliNara / PiliPlus stroomopwaarts niet hebben — beide gericht op je media echt offline bezitten.

### Audio cachen (offline cache, alleen audio)

- **Het nummer, niet de video.** Een vermelding *Audio cachen* staat vlak onder *Video cachen* in het menu van de videopagina, plus een eigen knop voor audiocache in de bovenbalk van de video-luisterpagina.
- **Kies de kwaliteitsklasse.** Hi-Res verliesvrij, Dolby Atmos, 192K, 132K of 64K — dezelfde voorinstellijst als de videokwaliteitskiezer gebruikt.
- **Originele container, geen transcodering.** Het bestand wordt precies zoals de CDN het levert weggeschreven: `m4a`, `mp3`, `flac`, `wav`, `aac` of `ogg`.
- **Eigen module.** De cachepagina is gesplitst in *Gecachete video's* / *Gecachete audio* en onthoudt in welke module je de vorige keer was.
- Op een gecachet audio-item tikken opent meteen de audiospeler; items verwijder je één voor één of in bulk.

### Downloaden naar lokale map

- **Eigen menuvermelding.** *Downloaden naar lokale map* is een afzonderlijke vermelding in het menu van de videopagina, vlak onder *Audio cachen* — cachen binnen de app en naar een map opslaan zijn twee verschillende handelingen.
- **Video of audio downloaden.** De vermelding vraagt eerst welke van de twee, daarna naar de kwaliteitsklasse (video-/audiokwaliteitskiezer).
- **Jouw map, jouw regels.** Kies een willekeurige map via de bestandsbeheerder van het systeem (Instellingen → *Downloaden naar lokale map*) en wijzig of wis die wanneer je maar wilt. Heb je nog geen gekozen, dan opent de mapkiezer ter plekke.
- **Direct afspeelbare bestanden.** De video wordt als één gemuxte stream opgehaald (`fnval=1`), zodat wat op de schijf belandt een gewone MP4 is die je aan elke speler kunt geven — geen losse streams om aan elkaar te naaien.
- **Audio behoudt zijn originele formaat** — geen transcodering, exact zoals de cache in de app.
- Bestanden worden naar de videotitel vernoemd en overschrijven nooit een bestaande download.

## De twee vertaalengines

| | Ingebouwd (standaard) | Eigen API |
|---|---|---|
| Model | bilibili **Index-Translate** (`Auto / 2B / 9B / 35B`) | elk OpenAI-compatibel model |
| Endpoint | `index-translate.bilibili.com/v1` | je basis-URL |
| API-sleutel | **niet nodig** | die van jou |
| Kosten | gratis | wat je provider rekent |
| Verzoeken | micro-batch JSON (6 zichtbaar / 8 vooraf) + 4× fallback | in batches (≤ 16 per verzoek) |
| Extra talen | — | elke taal die je model kent |

**Micro-batch JSON op de ingebouwde engine.** PiliBabel verstuurt kleine JSON-micro-batches (6 zichtbare / 8 voorgeladen teksten per verzoek) om HTTP-verkeer ~6–8× te verlagen. Bij een defect antwoord worden alleen ongeldige plekken hervertaald, met automatische fallback naar 4 gelijktijdige losse aanroepen.

**Upgraden vanaf 0.3.x.** Je eigen API-instellingen — basis-URL, sleutel en model — worden **precies gelaten zoals je ze hebt geconfigureerd**. De enginekeuze valt gewoon terug op het ingebouwde model, dus bij de eerste start na de upgrade zit je op bilibili's gratis model; open *Instellingen → AI → AI-functies → vertaalengine* en schakel terug naar *Eigen API* om direct terug te keren naar je vorige setup.

## Hoe de AI-interfacevertaling werkt (technisch)

De repository heeft **geen i18n-/ARB-resourcelaag** — UI-strings zijn hardgecodeerd Chinees. In plaats van elke widget te herschrijven, legt PiliBabel er een dunne vertaallaag bovenop:

1. **Een globale opzoek-wrapper.** `lib/services/ui_translate/` onthult een `uiTx(String src)` op topniveau. Widgettekst die vroeger `Text('中文')` was, wordt `Text(uiTx('中文'))`. Een gescripte **codemod** paste dit toe in het hele project (`tool/ui_translate_*.py`) — zo'n **223 bestanden / ~1.650+ strings** — waarbij automatisch het nu ongeldige sleutelwoord `const` werd weggehaald waar nodig (inclusief generics zoals `const X<T>(...)` en puntnamen zoals `const Positioned.fill(...)`, en `static const`-lijst/map-declaraties werden omgezet naar `static final`).
2. **Een `GetxService`-kern** (`ui_translate_service.dart`):
   - een persistente **bron → vertaling**-cache (op GetStorage), zodat elke string één keer wordt vertaald en voor altijd hergebruikt;
   - `tx()` leest eerst een `RxInt revision` en beslist dan: indien uitgeschakeld → geef het origineel terug; als het doel **Vereenvoudigd Chinees (`zh-CN`)** is, geef het origineel terug zonder API-verzoek (bilibili's broninhoud is overweldigend Vereenvoudigd Chinees). Elke andere doeltaal — inclusief Traditioneel Chinees, Kantonees, Wu/Shanghainees en Hokkien/Min Nan — gaat door de geconfigureerde engine; alleen tot de Chinese familie behoren slaat de vertaling niet over. Daarna serveren uit de cache of **in de wachtrij zetten**;
   - wachtrijen worden verwerkt door een **continue workerpool** met 4 begrensde LIFO-wachtrijen (`urgent` ↔ zichtbaar max. 96 > bijnamen 96 > vooraf 300, max. 3 workers), `250ms`-throttling en `4s`-dirty-flag-opslag + achtergrond-flush. Groottes: ingebouwd **6 / 8**, eigen API **≤ 16 (≤ 10 tegelijk)**.
3. **Engine-resolutie.** `TranslateProvider` (`builtin` / `custom`) bepaalt welke URL, sleutel en model het transport gebruikt; verder delen beide engines één codepad en één taallijst, zodat engine wisselen één instelling is en nooit een andere functieset.
4. **Het transport** hergebruikt hetzelfde geverifieerde **streaming**-kanaal als de AI-videosamenvatting — `AiChatService.streamChat` → `{base}/chat/completions` met `stream: true` (compatibel met gateways die alleen streaming ondersteunen) — uitgebreid zodat vertaling zijn **eigen** `apiUrl` / `apiKey` / `model` en een `enable_thinking`-flag kan gebruiken. De wijziging is **achterwaarts compatibel**, dus videosamenvatting blijft ongewijzigd werken.
5. **Geïnterpoleerde zinnen** gebruiken `uiTxP(template, args)`: een hele zin met `{0}`/`{1}`-plaatshouders wordt als één stabiele sleutel vertaald (de prompt vraagt het model de plaatshouders te behouden), daarna worden de waarden teruggeplaatst — zodat strings in de trant van `"共 {0} 条"` vertaald worden zonder de dynamische delen te verminken.
6. **Talentabel** (`app_language.dart`): elke `AppLanguage` draagt een weergave-autoniem, een `toModel`-promptstring die schrift-/regioconventies codeert, en een vlag of bilibili's officiële inventaris die taal dekt. Schrifregels (Vereenvoudigd versus Traditioneel, en de dialectconsistentie-instructies) bereiken het model alleen via de prompt, en een deterministische normalisatiepass op de client herstelt daarna verdwaalde glyphs.
7. **Reacties** gaan door `uiTxComment(text, id)`, waarbij `@ / [emoji] / #onderwerp# / link` als intacte tokens blijven; rich-text-spans met links worden vertaald terwijl de linkherkenner behouden blijft, en een per-reactie id-set stuurt de Origineel ⇄ Vertaling-schakelaar aan.
8. **Danmaku** (`danmaku/view.dart`): indien ingeschakeld scant voorvertaling `[positie, +15s]` in stappen van `3s` met volledige `100ms`-buckets via een geïsoleerde achtergrond-HTTP-pool (`6` verbindingen, semafoor); live danmaku leest synchroon via `txCachedOnly`.
9. **Opslagsleutels**: `uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`. **Instellingen-UI**: één pagina op het eerste niveau "AI-functies" (`lib/pages/setting/ui_translate/`) met onafhankelijke blokken voor AI-videosamenvatting en AI-vertaling.

**Wereldwijde CDN (`VideoUtils.getCdnUrl`).** Stream-URL's zijn ondertekend, en de host van een URL herschrijven wordt met 403 afgewezen — dus playback herschrijft nooit hosts. PiliBabel geeft de geo-gerouteerde URL terug die bilibili aan het IP van de client geeft, en wanneer de kandidatenlijst al een overzeese edge bevat (`*.akamaized.net`, `mirror(cos|ali|hw)ov`, `cn-hk-eq-bcache`) wordt die verkozen. Downloads, waar een host-swap veilig is, verkiezen bovendien de globale Akamai-edge en roteren naar de volgende ondertekende kandidaat wanneer een lijn blijft hangen of een hervatting weigert. Kale `/v/resource` P2P-links vallen nog steeds terug op de bestaande relay om 404's te vermijden.

**Ontwerpafwegingen / bekende beperkingen.** Omdat strings op hun plek worden gewrapped in plaats van naar resources te worden geëxtraheerd, worden sommige niet-`Text`-stringparameters en sommige rich-text-spans nog stapsgewijs ingevuld. Strings die dubbel dienen als **logicasleutels** (vergeleken met `==`, gebruikt als tabbladnamen zoals `简介`, of enum-labels gebruikt in switches) worden bewust **niet** allesomvattend gewrapped, om het gedrag niet te breken. Danmaku-vertaling is best-effort op een scrollend canvas — bij extreem dichte danmaku zie je kort het origineel voordat de vertaling er is. Vertaling heeft netwerk nodig; zonder dat treden niet-Chinese doelen gewoon niet in werking. Het ingebouwde endpoint is een gratis openbare dienst van bilibili — als die ooit wordt beperkt of onbereikbaar is, zegt de app dat en kun je op je eigen API overschakelen.

## Bouwen en verifiëren

De app wordt gebouwd met een gepatchte Flutter-SDK plus gepatchte `material_ui`- / `cupertino_ui`-pakketten via `lib/scripts/patch.ps1` en `lib/scripts/build.ps1` (exact zoals PiliNara / PiliPlus). GitHub Actions produceert bij elke push een **debug-APK** (`.github/workflows/ui-translate-debug.yml`), en **een tag `v*` publiceren bouwt en releaset automatisch Android-, Windows- en Linux-artefacten** (`.github/workflows/release.yml`, `win_x64.yml`, `linux_x64.yml`).

<br/>

## Platformen
- [x] Android
- [ ] iOS
- [ ] Pad
- [x] Windows
- [x] Linux

PiliBabel levert **Android (APK)-, Windows- en Linux**-builds via Releases; iOS/Pad wordt in deze fork nog niet verpakt.

<br/>

## Downloaden

Pak een build uit **Releases**, of kloon de repo en bouw lokaal.

### Arch Linux

Dank aan [@nlsdt](https://github.com/nlsdt) voor het pakket (het PiliNara-recept is ook op PiliBabel van toepassing).

```bash
sudo pacman -S pilinara      # via de Arch Linux CN-repository
paru -S pilinara-bin         # of via AUR: pilinara-bin (voorgebouwd) / pilinara (bron)
```

<br/>

## Wijzigingslog: 2.6.x → 3.13.31

Samenvatting per mijlpaal; het gedetailleerde overzicht staat in `CHANGELOG.md`.

- **2.6.x–3.8.x** — Offline audiocache en lokale downloads, internationale CDN- en gRPC-basis, adaptief afspelen, meertalige game-/VTuber-woordenlijst, realtime AI-ondertitels, batch-danmakuvertaling en RTL-spiegeling.
- **3.9.x–3.10.21** — PiliNara-synchronisatie, live zoeken in vereenvoudigd/traditioneel, systeemtaal volgen, losgekoppelde audioweergave, schermvullende indeling-editor, geneste reacties, lokale geschiedenis zonder login, offline traditioneel Mongools (`mn-Mong`) met compact lettertype en randloos slepen.
- **3.10.22–3.10.35** — PiliNara 2.2.1- en PiliPlus-sync (draagbare `PiliBabelData`, dubbeltik met twee vingers voor danmaku, SponsorBlock `bsb.prts.cc`, lijstfilter, `skip`-knop), niet-blokkerende ondertitel-fallback, enkele BV-ID, vertaald kopiëren en `GlossaryMatcher`-herziening (contextdisambiguatie, 2-teken eigennamen, Ruby/Wiki-opschoning, omgekeerd zoeken en videotitel bij danmaku).
- **3.11.0** — Verfijnt woordenlijstkoppeling (traditioneel→vereenvoudigd bronnormalisatie, +64 gewone-woordenfilters, gedeelde videocontext voor ondertitels/danmaku en videotitelcontext voor ondertitels) en rondt de 3-traps officiële uitbreiding af (+8.818 velden, +5.685 volledige 5-talige items naar 31.014 / 34.663 over 20 games; 34.684 ingebedde termen incl. `ananta`, `genshin`, `wuwa`, `hi3`, `ak`, `ba` 100%, `bd` 100%, `zzz` en `imas`/`holo`/`niji`).
- **3.11.1** — Versnelt `GlossaryMatcher` met een 2-code-unit prefix-lengte bitmaskerindex, één-ronde context-/termenscan, O(1) BMP traditioneel→vereenvoudigd tabel en allocatievrije snelle paden (indexopbouw 7,6× sneller op ~260 ms, exacte zoekopdracht 35×, feed-/EN-/ondertitel-/danmakuscan 102×–660×, reacties van 500 tekens 763× sneller op 5,8 ms; gelijke uitkomst en cache behouden).
- **3.11.2** — Verhelpt trage en mislukkende ingebouwde vertalingen: modelkeuze (`Auto / 2B / 9B / 35B`) met automatische fallback (`Index-Translate-2B` standaard, achtergrondcheck `35B/9B`, terugval bij 504), aparte precache-wachtrij met kleine vensters, echte `CancelToken`-watchdog (`25s/75s`), backoff-herpogingen (`2s→300s`), Keep-Alive-verbindingspool en 4-voudige ondertitel-fallback (20 items warm `1.07s` / gem. `0.49s`, 20 regels `3.50s`, cache behouden).
- **3.11.3** — Verhelpt drie `0 min`-items in de slaaptimer (placeholdercontrole, cache-herstel, vaste sjablonen) en afgesneden knoppen onderin (`Wrap`); verbetert de **Audiospoor**-knop rechtsonder in de speler (icoon + label, accent, vinkjes, positiebehoud) en vervangt de schakelaar in *Instellingen → AI-vertaling* door 2 opties (*App-taal volgen* / *Originele audio*, cache behouden).
- **3.11.4** — Upstream-sync PiliNara/PiliPlus: snellere danmaku-samenvoeging (omgekeerde index, kolomgewijs IPC, gedeelde Worker, offline decodering), PiP-levenscyclus & referentietellers opgeschoond, AI-assistent multi-P-context & tijdsprong, automatische tokenvernieuwing & Geetest4, SponsorBlock AIGC/nodelijst/ms-overslaan, doorzoekbare kiezer, populaire paginabeperking, live TCP-controle/lang-drukken-like/kopie, CDN-/volume- & desktopfixes (cache behouden).
- **3.11.5** — Nood-hotfix voor het witte opstartscherm door een verkeerd aantal Hive-velden in `LoginAccountAdapter` (`writeByte(6)` → `writeByte(5)`), met verliesvrij herstel van `account.hive` en strikte filtering van pre-releases (cache behouden).
- **3.12.0** — Grote Material You (M3 Expressive) bubbel-UI- en animatierevisie (volledig Material You-kleurenpalet en functies behouden): standaard zwevende bubbel-onderbalk met parabolisch "onzichtbare muur"-inklap/uitklap-effect, enkelvoudige 1:1-morph en vastgezette actieve tabindicator; *Instellingen → Lay-outstijl & animaties* (PiliBabel/PiliPlus klassiek, Volledig/Beperkt/Uit, voorbeeld) en automatische bubbelmelding op lichtere apparaten; vertaalde tekstuitbreiding gekoppeld aan `Pref.videoTitleFull`, afkappingsfixes, aanpassing voor telefoon/tablet/desktop, `LoginAccountAdapter`-herstel en zoekbalkfix (cache behouden).
- **3.12.1** — Grondige reparatie van de updatecontrole: `?per_page=10` (~26 KB gzip) en `10s` Dio-time-out, voorkomt dat de 10s-herpoging het open dialoog sluit (met deduplicatie), directe stop bij `HTTP 403/429` met `/releases/latest`-redirect-fallback, `15 min`-interval en SemVer-vergelijking voor pre-releases (cache behouden).
- **3.12.2** — Uitgebreide herziening van UI-vertaalplanner, doorvoer, cache-hygiëne, rich-text-samenvoeging en danmaku-pijplijn (P0–P3): `250ms` periodieke throttle, continue worker-pool met 4-laags begrensde LIFO-wachtrijen (titels/UI > bijnamen > precache max. 3), snelle `Index-Translate-2B` voor live UI in `auto` (`10s` time-out, `4s` volledige-zin-probe, directe `2B`-redding), micro-batch JSON (6/8) met fallback, voorvertaling van titels in `RcmdController` en `HotController`, migratie van alle 201 dynamische `uiTx`-aanroepen naar `uiTxP`, dirty-flagged `4s` + achtergrondopslag, `RichTextTranslationMerger` voor reacties/dynamiek, gescheiden HTTP-pools `interactive` (12) en `background` (6), `AsyncSemaphore`, `txCachedOnly` danmaku-opzoek, `3s`-vooruitblik en incrementele segmentvoorvertaling (cache behouden).
- **3.12.3** — Laatste puntjes afgerond en uitgebreid naar secundaire pagina's: de laatste 3 meerregelige dynamische `uiTx`-aanroepen gemigreerd naar `uiTxP` (0 over in `lib/`), `_effectivePrecacheBatchSize` in `_pumpWorkers()` hersteld, titel-voorvertaling toegevoegd aan zoeken, maker-video's, gerelateerde video's en dynamiek, `RichTextTranslationMerger` uitgebreid naar reposts en opus-artikelen (code/LaTeX ongemoeid), en alle 45 README's bijgewerkt (`promptRevision = 11` behouden).
- **3.12.4** — UI-afwerking, vloeiendere overgangen en tweelaagse Android Live Updates zonder whitelist: oude `NavigationBar`-rest in Thema & kleur verwijderd; `PiliBabel ⇄ PiliPlus`-wissel soepel gemaakt (`alwaysAnimate`, uitgestelde thema-toepassing, kaart-morphing); pictogram voor Indeling & beweging vervangen door `Icons.dashboard_customize_outlined`; snelle bubbel-pop en omlaagschuif-animatie bij startscherm vernieuwen (nul vertraging); waarschuwing voor lagere kwaliteit herbouwd als Material You-bubbel (optionele vervaging, veer, 10s-balk); `MediaSession` verbeterd (vertaalde titels, JPG-cover, snelheid) plus Android 16+ `Notification.ProgressStyle` voor downloads en ondertitels met fallback en schakelaar (`promptRevision = 11` behouden).
- **3.12.5** — Verenigde AI-videosamenvatting (Optie A): voegt de gratis officiële Bilibili-samenvatting en aangepaste OpenAI-compatibele AI-chat samen onder één standaard actieve `AI`-knop met `BubbleSegmentedControl`, opent automatisch de gratis samenvatting zonder eigen API, vertaalt `summary`/`title`/`content` via `uiTx`, voegt tijdstempel-sprongen, kopiëren/vernieuwen, hulpkaarten toe en bundelt de instellingen (`promptRevision = 11` behouden).
- **3.13.0** — Volledige vernieuwing van het merkicoon (`C5-5D`): vervangt de oude toren en groene `P` op alle platforms door een spierwitte 5-laagse spiraaltoren van Babel op het `#000000 → #3A6DA2`-verloop — launcher-icons, adaptieve Android-vector en meldings-/Live Updates-icoon, Android-/iOS-splashschermen, Windows `.ico`, macOS-/Linux-tray en pakketten, avatar 'Alle' in Dynamiek, Over-pagina, opslagbadge en alle 45 README's (`promptRevision = 11` behouden).
- **3.13.1** — Vervangt de kaartgrote tussenruimte 'Laatst hier gezien' in de homefeed door een dunne horizontale bubbelscheiding (`RcmdLastSeenDivider` via `SliverMainAxisGroup`) met reactieve `uiTx`-vertaling en vooraf laden, en vernieuwt alle 9 demosschermafbeeldingen voor EN/ZH/JA (`promptRevision = 11` behouden).
- **3.13.2** — Voegt spectrumbaseerde automatische kleurrotatie toe (standaard aan, bij koude start en hervatting, cyclus van 1–100 stappen, optie Nooit herhalen en reset naar startkleur door opnieuw tikken) en verenigt de PiliBabel-bubbel-UI op Android-tablets, Windows en Linux (ronde knoppen linksboven, gecentreerde zwevende balk met dynamische breedte, 6 kolommen en parabolisch inklappen/uitklappen met muiswiel; `promptRevision = 11` behouden).
- **3.13.3** — Corrigeert de uitlijning van de ronde knoppen linksboven en centreert de meldingsbel op Android-tablets, Windows en Linux; versnelt de koude start van de feed (hergebruik van prefetch, parallel laden op breedbeeld, uitgestelde WebView2-init); maakt gelijktijdige animaties en het wisselen tussen dynamische kleur en rotatie vloeiender (`AppTransitionScheduler`, `RepaintBoundary`); en versnelt ondertitels en danmaku met snelle `2B`-route, microblokken van 8 regels, gedeeltelijk JSON-herstel en interactieve pool (`promptRevision = 11` behouden).
- **3.13.4** — Lost vertaalconflicten bij profieltabbladen op (vaste korte vertalingen in 10 talen en reactieve updates voor `MemberPage` / `UserInfoCard`), koppelt ruim 17 gecontroleerde bestanden aan AI-vertaling, voegt volledige liggende modus voor Android-telefoons toe (standaard aan met eenmalige migratie, compacte balk van `52px`) en synchroniseert het parabolisch inklappen/uitklappen van boven- en onderbalk op alle platformen (`promptRevision = 11` behouden).
- **3.13.5** — Voegt Latijn-Oeigoers op aanvraag toe (`ug-Latn`, ULY 2008, LTR met juiste hoofdletters) en maakt Traditioneel Mongools (`mn-Mong`, lexicon + `Noto Sans Mongolian`, ~689 KB bespaard) op aanvraag downloadbaar met vloeiende voortgang, multi-CDN, SHA-256-controle en verwijderbeheer; introduceert ook matglas batch 1–2 (`GlassSurface`, 3 sterktes, OLED, `BackdropGroup`) op home, 5 tabs, navigatie, dynamiek, profiel en zoeken (`promptRevision = 11` behouden).
- **3.13.6** — Rondt matglas batch 3–5 af: overlays, sheets, dialogen, menu's, Toasts en segmenten (`GlassAppBar`), secundaire en instellingenpagina's (`extendBodyBehindAppBar` + marges) en media-immersie (`AppBarAni`-HUD zonder blur wanneer verborgen, uniforme `QualityDowngradeBubble`, `AudioPage` met wazige achtergrond en capsule-indicator in `GalleryViewer`; `promptRevision = 11` behouden).
- **3.13.7** — Vernieuwt de bovenbalk met een 3-staps animatie (zoekbalk naar cirkel → gecentreerd samenvoegen → samen krimpen, exact omgekeerd bij openen), maakt matglas écht doorschijnend (lagere opaciteit, sterkere blur, heldere randen) en voegt Engels in Shaviaans schrift op aanvraag toe (`en-Shaw`, pure Dart-engine + dynamisch `Noto Sans Shavian` lettertype in `en_shaw_pack.zip`, SHA-256, verwijderbeheer; `promptRevision = 11` behouden).
- **3.13.8** — Lost een kritieke bug op waarbij het zoekveld verdween op `SearchPage` (overstap naar `GlassAppBar` met begrensde hoogte en expliciete tekststijl) en vernieuwt de inklap-/uitklapanimatie van de bovenbalk volledig naar een vloeiende continue choreografie (540/580 ms, symmetrisch krimpen zonder terugslag, stabiele widgetboom + `RepaintBoundary` + `Visibility`, directe beweging op breed scherm; `promptRevision = 11` behouden).
- **3.13.9** — Verenigt het in-/uitklappen van de bovenbalk in één vloeiende gelijktijdige beweging (`540/580 ms` met zachte `easeInOutSine`: zoekbalk krimpt terwijl bel en avatar strak rechts aansluiten en samen schuin naar linksboven glijden; exact omgekeerd bij openen) en lost de onzichtbare cursor in een leeg veld op `SearchPage` op door Hero-klonen van `TextField` (statische `flightShuttleBuilder` + uitgestelde focus; `promptRevision = 11` behouden).
- **3.13.10** — Verwijdert de witte glasrand om de ingelogde avatar zodat deze precies even groot is als de meldingsknop (`42×42` / `38×38` / `36×36`), en versnelt de bovenbalk (`280/300 ms`, beperkt `150/165 ms`) zodat in- en uitklappen eerder klaar zijn dan de onderste bubbel (`360/390 ms`; `promptRevision = 11` behouden).
- **3.13.11** — Voegt de asymmetrische parabolische zwaartekrachtcurve toe aan de bovenbalk op alle platformen en standen (`280/300 ms`), tilt matglas naar ultratransparant kristalglas van de 3e generatie (`0.10–0.22`) en bevestigt gelijke diameters voor avatar en melding (`42/38/36`; `promptRevision = 11` behouden).
- **3.13.12** — Globale matglas-audit: zet alle oorspronkelijk transparante overlays (`AppBarAni`-balken, `GalleryViewer`-indicator, `AudioPage`-bediening/achtergrond, `DynamicsPage`/`MinePage`-kopbalken, dialoog-vervaging) terug naar transparant en behoudt kristalglas alleen op ondoorzichtige vlakken. Herstelt ook het oorspronkelijke liggende gedrag op Android-telefoons (automatisch volledig scherm bij video/live; `promptRevision = 11` behouden).
- **3.13.13** — Verhelpt 5 oriëntatieblokkades waardoor Start, Dynamiek en Ik op Android-telefoons niet konden draaien, met behoud van automatisch volledig scherm bij video/live. Herstelt kristalglas op de opake kopbalken van `DynamicsPage`/`MinePage` (transparante overlays blijven transparant) en zet `.github/release-notes.md` terug in het Engels (`promptRevision = 11` behouden).
- **3.13.14** — Schuift de Home-tabbalk in liggende/brede weergave (Android, tablet, Windows, Linux) soepel naar het midden zodra de 3 knoppen linksboven inklappen (`layoutWideTopBar`). Verhelpt ook twee ernstige AudioPage-bugs: bevroren voortgang/pauze bij lijnwissel en blijvend verdwijnende totaalduur (`promptRevision = 11` behouden).
- **3.13.15** — Verplaatst de badge voor lange afbeeldingen in `ImageGridView`-miniaturen van rechtsonder naar rechtsboven met breedtebeperking en enkelregelige ellips, zodat vertaalde labels niet overlappen met `CoverTranslateButton` (`promptRevision = 11` behouden).
- **3.13.16** — Verwerkt alle 24 categorie-A stabiliteitsfixes uit PiliNara en PiliPlus: Akamai begrensde Range (403), UPOS-poorten, WBI-cache, `csrf`-vernieuwing, `onCloseAll`/`exitDesktopPip`, losgekoppelde `xdg-open` en Wayland-fix op Linux, speler-nullcontroles, downloadherstart HTTP 200, paginatiebescherming, start-retry en `replyCast` `memberV2` (`promptRevision = 11` behouden).
- **3.13.17** — Verwerkt PiliPlus-batches B1, B2, C1 en C2 (24 items): `playOwner`-herstel, verplichte `isPipMode`, live-emote-rechten, voortgangsbalk-optie afbeelding, vrije einddatum zoeken, schone PGC-deel-URL's, `app_logo.png`-bescherming, live-fanspaneel, iOS `PingFang SC`-fallback, muntbliksem, toegankelijkheid, `14px`-gebaardrempel, gRPC `UpdateAck`/`GetTotalUnread`, verplichte `dimension`, `CommonReloadMixin` (19 bestanden), `dlna_dart 0.1.4`, Linux AppStream, `PlayerBar`-refactor (`skip`-migratie) en `ThemeExt.bold` in 42 bestanden (`promptRevision = 11` behouden).
- **3.13.18** — Grondoorzaak-fix voor audiomodus (dubbele audio, dode play/pause, geforceerde back-upwissel): `PlPlayerController` gepauzeerd in `/audio`, `MediaProxy` gescheiden per `video`/`audio`, geen `Referer` bij `BiliDroid`/`noReferer`, `stream-lavf-o` via `setProperty`, filter voor mpv-optiefouten en expliciete `play()`/`pause()` (`promptRevision = 11` behouden).
- **3.13.19** — Lost Issue #19 op (Windows-zoekpagina): begrenst `appBar`-hoogte in `SimpleScaffold`, voegt `24px` bovenruimte toe bij randloze vensters tegen `DragToMoveArea`-overlap, maakt de hele zoekpil klikbaar en voegt `Ctrl+K` (`Cmd+K` op macOS) toe (`promptRevision = 11` behouden).
- **3.13.20** — Verbetert het contrast van video-zwartschermmeldingen en de danmaku-laadspinner (donker matglas, witte tekst, heldere indicator), voegt de instelling voor uniforme termvertaling toe (standaard AAN) en kort IP-regio's in (`Hongkong`, `Macau`, `Taiwan`, `VS`, enz.) (`promptRevision = 11` behouden).
- **3.13.21** — Volledige interpunctie-herziening voor alle 159 talen: herstelt apostrof en komma in Oeigoers-Latijn (`ug-Latn`, ASCII `'` en halve breedte, `uey_to_uly_pack.json.gz` opnieuw opgebouwd), voegt `punctuation_normalizer.dart` toe, herstelt bestaande cache (`promptRevision = 11` behouden) en vervangt vaste CJK-interpunctie in de UI.
- **3.13.22** — Herstelt het updatevenster: verwijdert de extra commit-link onder de beschrijving, herstelt de `Github`-knop bij 302-fallback (opent altijd de Release-pagina) en haalt release notes op zonder REST-limiet (`promptRevision = 11` behouden).
- **3.13.23** — Herstelt dat de koptekst van de profielpagina na vertaling gedeeltelijk bedekt raakte: wanneer vertaalde teksten asynchroon binnenkomen en de koptekst hoger wordt, mat de vastgepinde app-bar de uitgeklapte hoogte niet opnieuw, waardoor de onderste rijen (laadlijst en vloot) achter de tabbalk afgekapt werden; de hoogte wordt nu opnieuw gemeten bij elke herbouw van de delegate en er wordt geluisterd naar de vertaalrevisie (`promptRevision = 11` behouden).
- **3.13.24** — De ingebouwde Shavian-transliteratiemotor (`en-Shaw`) is bijgewerkt naar shavian-transliteratar v1.0.0: Amerikaanse spelling gecorrigeerd (r-ligaturen zoals `car` → 𐑒𐑸, LOT-klinker 𐑪, `and`-teken 𐑯) en ondersteuning voor zowel ReadLex (standaard) als General American; een ReadLex / General American-schuiver klapt soepel open onder de app-taaloptie, alleen wanneer Engels (Shavian) is gekozen (`promptRevision = 11` behouden).
- **3.13.25** — Verhelpt een zeldzame bug waarbij de onderste achtergrond van het hoofdkader bij kleurrotatie in lichte modus naar een effen themakleur (bv. donkergroen) veranderde en bleef vastzitten tot de volgende kleurwijziging. De onderste achtergrond wordt nu getekend als een eenvoudige ondoorzichtige kleurlaag in een aparte RepaintBoundary waarvan de sleutel verandert met achtergrondkleur en rotatiegeneratie, zodat elke kleurwissel een nieuwe laag maakt; een transparant Material behoudt de inkt-effecten.
- **3.13.26** — Herstelt code-hallucinaties en eindeloze herhalingslussen bij ondertitelvertaling: uniforme degeneratiedetectie, vroege stream-onderbreking met `9B`-herhaling, weigering van defecte micro-batch JSON-slots en `verifierVersion = 3` voor hercontrole van VTT-caches (`promptRevision = 11` behouden).
- **3.13.27** — Voegt HDR- en Live Photo-compatibiliteit toe voor afbeeldingen en covers (micro-badges linksboven, grijs→oranje schakeling, Android 14+ hardware-HDR, behoud bij upload en weergave-instellingen) plus Material You-matglas-ongelezen-bubbels met elastisch wegvegen en cascade van boven naar beneden (`promptRevision = 11` behouden).
- **3.13.28** — Verfijnt de versleepbare Material You-matglas-ongelezen-bubbel: perfecte cirkel (punt, 1–2 cijfers, `99+`) met strakkere uitstraling, gecorrigeerde positie rechtsboven zonder de bel te bedekken of afknippen, vertragingsvrije 1:1-sleepbeweging met echte veerterugslag en levendige QQ-explosie (flits, dunne rimpel, wolkjes en druppeltjes; `promptRevision = 11` behouden).
- **3.13.29** — Voegt migratie van de officiële Bilibili-cache toe op Android, Windows en Linux (automatisch Shizuku-verzoek bij opstarten, SAF-/map-fallback, rechtenvrije desktopdetectie met 9-byte prefixverwijdering, selecteerbaar voorbeeld, online herkoppeling en offline archivering met danmaku XML→PB) en plaatst ronde ongelezen badges binnenin de ronde knoppen rechtsboven het pictogram (`promptRevision = 11` behouden).
- **3.13.30** — Verandert de importknop in een automatische lees- en vergelijkingsstroom (per video/audio-tabblad, duidelijke meldingen, standaard aangevinkte lijst met Alles selecteren linksboven, Annuleren linksonder en Bevestigen rechtsonder, handmatige keuze alleen bij leesfout) en voegt vloeiende open-/sluitanimaties en matglas toe aan alle dialogen (`promptRevision = 11` behouden).
- **3.13.31** — Herstelt Shizuku-detectie op Android (`ShizukuProvider` in manifest, foutdoorgifte, `onResume`, dubbel scanpad). Verwijdert automatische detectie bij openen van de cache en het 3-knops 'Niet meer tonen'-venster. Lost ontbrekende lijstverversing op bij verwijderen van cachevideo's in mappen en voegt een vloeiende verdwijnanimatie toe voor cachevideo en -audio. Vernieuwt 3-puntmenu's tot niet-bedekkend leesbaar matglas met reactieve AI-vertaling (`promptRevision = 11` behouden).

## Log van overgeërfde functies (van PiliNara / PiliPlus)

Alles hieronder komt over van PiliNara (en, overgedragen, PiliPlus); PiliBabel voegt er de AI-vertaallaag bovenop toe.

**UI- en platformaanpassing**
- [x] App per platform hernoemd zodat meerdere clients naast elkaar kunnen bestaan (PiliBabel installeert naast PiliNara)
- [x] Flutter-rendering onder het Xiaomi HyperOS-mini-venster gefixt ([#161086](https://github.com/flutter/flutter/issues/161086), via [venera#467](https://github.com/venera-app/venera/pull/467)); predictieve terug-animatie op Android
- [x] Aanpasbare volgorde/aantal van "Mijn"-kaarten; voorbeeld op geschiedenis-kaarten en secties "later bekijken"
- [x] Automatische sidebar-omschakeling met configureerbare triggerbreedte; afbeelding kopiëren via lang drukken / rechtermuisklik; grote MD3E-stijlvernieuwing

**Lettertypesysteem** — één verenigde importpool met deduplicatie op inhouds-hash, danmaku-lettertypes samengevoegd in dezelfde pool, `loadFontFromList` met ttc-ondersteuning en familienamen als puur-ASCII-hash.

**Afspelen, mini-venster en kwaliteit** — mini-venster in de app (slepen, vergroten/verkleinen, SponsorBlock-skips, automatische systeem-PIP, zelfreddingsbalk bij lives), audio naast elkaar afspelen, in-app-volume tot 200%, eigen video-CDN-domein en regionale nodekeuze met latentietest, aparte standaardkwaliteit voor half/volscherm, snelheidsvergrendeling bij omhoogswiepen, besturing via toetsenbord op tablets, SuperChat-tijdstempels bij lives, live-heartbeat voor fan-intimiteit.

**Ondertitels, AI en offline** — tweetalige ondertitels met onafhankelijke stijl van de secundaire ondertitel, AI-ondertitelanalyse (eigen OpenAI-compatibel endpoint, tijdstempelsprong, sjablonen, bewaarde gesprekken, zachte fallback zonder ondertitels), WEBVTT/SRT-export, dubbele weergave van de offline cache met mapbeheer en metadata-persistentie, downloads exporteren naar de openbare Download-map (Android).

**Danmaku en blokkering** — verbeterde schaalwijziging van samengevoegde danmaku ([Pakku.js](https://github.com/xmcp/pakku.js)-achtig), lijstgebaseerde visuele regex-blokkering met import/export, SponsorBlock-skip bij seek-in-segment, gaussische hoogenergie-voortgangsbalk.

**Filteren van aanbevelingen / dynamieken / reacties** — trefwoorden voor titel/UP/kanaal, duur, afspeelantal, like-ratio, vrijstelling voor gevolgde UP's, filteren van niet-geautoriseerd/allen-betalend, gedeelde whitelist, commerciële/niet-geautoriseerde dynamieken, vrijstellingen voor UP-eigen reactie en vastgepinde reactie, App+Web-samengevoegde feedmodus.

**Dynamieken, zoeken en gebruikersinfo** — eigen notities voor UP's, notitie-vervangt-bijnaam over 13 naamslots, onafhankelijke sortering van geneste reacties, lokaal trefwoordfilter bij zoeken, sprong via b23.tv-kortlink, badge alleen-betalend, schakelaar voor het verbergen van de aanbevelingsreden, weergave van munten-XP.

**Live-verbeteringen** — paneel voor het dragen van fanmedailles, DLNA-cast met voorkeur voor HLS, SuperChat-tijdweergave, onderste controlerij van het mini-venster voor zelfredding.

**Systeemintegratie en desktop** — Windows SMTC, Linux MPRIS (`audio_service_mpris`), herbouwde audio-focus-afhandeling.

<details>
<summary>Volledige originele functie-/checklist (letterlijk, van PiliNara — klik om uit te klappen)</summary>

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

## Disclaimer

PiliBabel is een persoonlijk, interessegedreven project, uitsluitend **voor leren en testen** bedoeld; verwijder het binnen **24 uur** na download.

- PiliBabel is een **onofficiële client van derden** en is **niet verbonden met, goedgekeurd door of gesponsord door bilibili**.
- Alle API's zijn verzameld uit officiële openbare endpoints; **geen gekraakte, overgeprivilegieerde of betaalmuur-omzeilende inhoud** wordt geleverd.
- **AI-vertaling draait op een model-endpoint van derden.** Standaard is dat bilibili's eigen gratis openbare Index-Translate-dienst; als je overschakelt naar je eigen API, is het de endpoint die jij hebt geconfigureerd. Vertaalkwaliteit en naleving zijn de verantwoordelijkheid van de gebruiker en de gekozen modelprovider; dit project herbergt **geen model en geen API-sleutel**.
- Respecteer auteursrecht en bilibili's gebruiksvoorwaarden. Gebruik verantwoord.

Met respect voor de oorspronkelijke en stroomopwaartse auteurs voor hun open-source-toewijding:
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — het directe ouderproject van PiliBabel
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — de open-source vertaalmodelfamilie die de ingebouwde engine aanroept

Als inhoud jouw rechten schendt, neem dan contact met ons op voor verwijdering.

<br/>

## Licentie

PiliBabel valt onder de **GNU General Public License v3.0 (GPL-3.0)** — dezelfde licentie als PiliNara, PiliPlus en PiliPala. Omdat het een afgeleid werk is, **moet PiliBabel eveneens onder GPL-3.0 worden verspreid**: je mag het vrij gebruiken, bestuderen, delen en aanpassen, mits je dezelfde licentie, de copyrightvermeldingen en deze licentietekst behoudt. Zie [`LICENSE`](./LICENSE).

Componenten van derden (Flutter-pakketten, [`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect), [`media-kit`](https://github.com/media-kit/media-kit), [`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer), [`dio`](https://pub.dev/packages/dio), enz.) blijven onder hun eigen licenties.

Het meegeleverde lettertype **LXGW WenKai** is apart gelicentieerd onder de **SIL Open Font License 1.1**; de licentietekst zit in de app als `assets/fonts/LXGWWenKai-OFL.txt`.

<br/>

## Met dank aan

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — bilibili's open-source vertaalmodelfamilie, en het gratis openbare endpoint achter de ingebouwde engine
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) (霞鹜文楷) — het open-source Chinese lettertype dat met de app wordt meegeleverd, onder de SIL Open Font License 1.1
- en meer
- Geïnspireerd door bilibili's officiële "AI-interfacevertaling".
<br/>

---

> **Opmerking over de documentatietaal.** Deze README en de vertalingen ervan worden geschreven en onderhouden met hulp van AI-vertaalhulpmiddelen; als een formulering onsamenhangend lijkt, is de Engelse versie de referentie.
