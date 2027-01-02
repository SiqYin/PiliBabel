> **Erklæring:** At distribuere PiliBabel-installationspakker uden tilladelse er en krænkelse. Download kun fra den officielle kanal [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Fuld erklæring: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <p><sub><i>Logo: et abstrakt, avantgardistisk spiralformet Babelstårn — fem skarpt tilspidsede hvide segl, der snor sig rytmisk opad som symbol på sprog, der mødes på tværs af barrierer.</i></sub></p>
    <h1>PiliBabel</h1>
    <p><b>En tredjepartsklient til bilibili med AI-drevet oversættelse.</b></p>
    <p>Babel — river sprogbarrieren ned, så alle kan nyde bilibili på deres eget sprog.</p>
    <p>Forener bilibilis officielle liste på 151 sprog med 7 flere, den ikke dækker - traditionel kinesisk, forenklet og traditionel wu, hokkien fra Taiwan samt zhuang, Tâi-gí.</p>
    <p>Oversættelsen fungerer straks ud af boksen på bilibilis egen gratis model — ingen API-nøgle kræves.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <b>Dansk</b> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_en_home.jpg" width="32%" alt="Hjem" />
    <img src="assets/screenshots/readme_en_dynamics.jpg" width="32%" alt="Dynamik" />
    <img src="assets/screenshots/readme_en_mine.jpg" width="32%" alt="Mig" />
</div>

<br/>

> **Ansvarsfraskrivelse.** PiliBabel er en **uofficiel, open source-, tredjeparts**klient. Den er **ikke tilknyttet, ikke godkendt af og ikke sponsoreret af** bilibili / bilibili Inc. Hver enkelt API er samlet fra de officielle offentlige endpoints; **intet betalt indhold låses op eller knækkes**. Læs venligst de fuldstændige afsnit [Ansvarsfraskrivelse](#ansvarsfraskrivelse) og [Licens](#licens).

## Hvad er PiliBabel?

PiliBabel er en **uafhængig tredjeparts-fork bygget oven på [PiliNara](https://github.com/Starfallan/PiliNara)**, og den arver alt, hvad PiliNara arver:

```
bilibili (officielt offentligt API)
        ▲
   PiliPala / PiliPalaX        — det oprindelige projekt
        ▲
   PiliPlus                    — aktiv fork
        ▲
   PiliNara                    — fork af PiliPlus (personlige tilretninger)
        ▲
   PiliBabel  ← du er her   — fork af PiliNara
```

PiliBabel bevarer **enhver funktion fra PiliNara / PiliPlus** (se [arvet funktionslog](#arvet-funktionslog-fra-pilinara--piliplus) længere nede) og tilføjer **to hovedfunktioner, som upstream-klienterne ikke har**:

> **AI-oversættelse af brugergrænseflade og indhold** — hele appen (brugergrænsefladetekster, videotitler, UP-navne, kommentarer, dynamik, feed og endda danmaku (rullende skærmkommentarer) i live) vises på det sprog, **du** vælger.

Og siden 1.0 gør den det **direkte ud af boksen**: oversættelsesmodellen er **indbygget**. bilibili har open-sourcet sin egen familie af oversættelsesmodeller, [Index-Translate](https://github.com/bilibili/Index-Translate), og betjener den fra et gratis offentligt endpoint. PiliBabel leveres peget på den, så oversættelsen virker i det øjeblik, du installerer appen — ingen tilmelding, ingen nøgle, ingen regning. Hvis du hellere vil bruge din egen model, er egen-API-vejen der stadig, ét tryk væk.

> **Lyd i hovedtelefoner, der faktisk holder sig synkroniseret** — med Bluetooth- eller kablede hovedtelefoner halter lyden ikke længere efter billedet. Den officielle app får det her til at lykkes; PiliNara og PiliPlus gør det ikke, ud af boksen. PiliBabel beder nu mpv om **AudioTrack** først, som *måler* lydudgangsforsinkelsen på samme måde som den officielle klient, i stedet for **OpenSL ES**, som kun *estimerer* den.

## Nøglefunktioner

- **Synkroniseret lyd i hovedtelefoner.** Afspilleren bruger nu mpvs **AudioTrack**-backend som standard (rækkefølge `audiotrack,aaudio,opensles`) i stedet for **OpenSL ES**. AudioTrack rapporterer en *målt* udgangsforsinkelse — den læser antallet af afspillede frames og enhedens præsentationstidsstempel — hvilket er præcis, hvordan den officielle bilibili-app og Androids egen `MediaSync` holder billede og lyd sammen. OpenSL ES *estimerer* den kun, så på Bluetooth-hovedtelefoner drev lydklokken, og billedet blev vist for tidligt. I test er forsinkelsen i praksis væk. Omrokér rækkefølgen når som helst under Indstillinger → Video → Lydudgangsenhed.

- **AI-oversættelse overalt.** Navigationsfaner, videokort, detailsider, kommentarer, dynamik samt Min / Favoritter / Historik / Beskeder / Søg-fladerne — en gennemgribende gennemgang dækker **~1.650+ brugergrænsefladestrenger** plus dynamisk indhold (titler, forfatternavne, handlingsantal).
- **To motorer, én kontakt.** *Indbygget* (standard) bruger bilibilis gratis **Index-Translate**-endpoint (`Auto / 2B / 9B / 35B`; `Auto` sender live-UI direkte til hurtige `Index-Translate-2B` med kredsløbsafbryder og øjeblikkelig `2B`-redning). *Eget API* understøtter enhver OpenAI-kompatibel `/chat/completions`; resumé og oversættelse er **helt uafhængige**.
- **Én sprogliste, begge motorer.** Målsprogslisten opdeles ikke pr. motor — den samme liste tilbydes, uanset hvilken motor du vælger. Den forener de **151 sprog** i bilibilis officielle model med **7 flere, den ikke dækker** — traditionel kinesisk, forenklet og traditionel wu, taiwansk hokkien samt zhuang, Tâi-gí. Regionale og skriftvarianter bevares som **separate poster** i stedet for at blive slået sammen — marokkansk / egyptisk / najdi / levantinsk arabisk er hvert sit valg, og det samme gælder kyrillisk-mod-latinsk serbisk, usbekisk og urdu.
- **Ærlig om dækning.** Sprog inden for den officielle liste dækkes af bilibilis model. De få udenfor — traditionel kinesisk, forenklet og traditionel wu, taiwansk hokkien samt zhuang, Tâi-gí — vises stadig på listen, markeret som sådan, så du med ét blik ved, at et bedre resultat kan kræve din egen model.
- **Oversæt én gang, så er det fast.** Hver kildestreng oversættes **nøjagtigt én gang**; resultatet gemmes lokalt og **oversættes aldrig igen**, når du genåbner en skærm — samme princip som den officielle klient, for stabile, forudsigelige oversættelser.
- **Original ⇄ Oversættelse-kontakt pr. kommentar** (et lille ikon, ikke et kinesisk ord). `@omtaler / [emoji] / #emner# / links` bevares som tokens, og **kommentarer med hyperlinks oversættes stadig, mens linket forbliver klikbart**.
- **Oversættelse af danmaku (弹幕)** — en selvstændig kontakt i afspillerens øverste højre kontrolrække, **slukket som standard** og skjult bag en bekræftelse, hvis egen tekst er oversat. Når den er aktiveret, foroversættes danmaku foran afspilningshovedet i **~15-sekunders batches** (at springe til midten håndteres korrekt, ikke fra starten), så oversættelsen som regel er klar, når den ruller ind på skærmen.
- **Kontakt for tænketilstand** (`enable_thinking`) til kvalitet-mod-hastighed, samt knapper til **»testoversættelse»** og **ryd cache** i indstillingerne.
- **Hurtigt sprogskifte**: batch-forespørgsler med begrænset samtidighed mod et vedvarende cachelager; sprogskift gennemtvinger én genopbygning af den aktuelle skærm, så du ikke sidder og stirrer på uoversat tekst. Slukkes AI-oversættelsen, gendannes hele brugergrænsefladen til originalteksten, og der sendes slet ingen forespørgsler.
- **Introduktion ved første start.** Første gang du åbner appen, tilbyder en engelsk dialog at slå oversættelse til. Accept aktiverer oversættelsen, vælger den indbyggede model, åbner AI-indstillingssiden og spørger straks, hvilket sprog du vil have — så en ny bruger går fra installation til oversat app med to tryk.
- **Afspilning, der fungerer i hele verden.** PiliBabel vælger oversea-kanten (global **Akamai**, `mirror*ov`, `cn-hk-eq-bcache`), som bilibilis georuttede `playurl` allerede tilbyder, i stedet for at låse dig til en fastlandsknude (Aliyun/Shenzhen) — så brugere uden for det kinesiske fastland går ikke længere i stå (»lyden fortsætter, videoen fryser«). Du kan stadig låse et CDN manuelt i indstillingerne.
- **En »Tema og farve«-side i Material You-stil.** Lys / mørk / følg systemet vælges fra **tre levende forhåndsvisningskort** — hvert af dem viser en miniature af den rigtige brugergrænseflade i netop de farver, tilstanden ville anvende (»følg systemet«-kortet er delt diagonalt, lyst over mørkt). Under dem: **dynamisk farve** (hentet fra systemets baggrund, hvor enheden understøtter det), **mørk med høj kontrast** (ægte sorte flader, skånsommere for øjnene om natten) og **altid mørk afspiller**. Farvedelen bevarer hele FlexScheme-paletten — **19 frøfarver** plus en separat **»paletstil«**, der afgør, hvordan hver beholderfarve afledes af frøfarven, uafhængigt af hvilken frøfarve du vælger.
- **LXGW WenKai følger med appen.** Skrifttypen **LXGW WenKai (霞鹜文楷)** er **bundlet med og sat som standard** — en varm, meget læsbar kinesisk skrifttype, du har fra det øjeblik, du installerer, i stedet for at lede efter en i en vælger. Den gælder hele brugergrænsefladen *og* danmaku. Du kan stadig skifte tilbage til systemskrifttypen, vælge enhver installeret systemskrifttype eller importere din egen `.ttf` / `.otf` / `.ttc`; en skrifttype, du tidligere eksplicit havde valgt, bevares gennem opgraderingen. Vægt og størrelse er stadig justerbare som før.

## Offline lydcachelagring og download til lokal mappe (unik for PiliBabel)

To muligheder, som upstream PiliNara / PiliPlus ikke har — begge rettet mod faktisk at eje dine medier offline.

### Cache lyd (offlinecache kun til lyd)

- **Sporet, ikke videoen.** Et punkt *Cache lyd* ligger lige under *Cache video* i videosidens menu, plus en dedikeret cache-lyd-knap i den øverste linje på lyttesiden.
- **Vælg kvalitetsniveau.** Hi-Res tabsfrit, Dolby Atmos, 192K, 132K eller 64K — den samme forudindstillede liste, som videokvalitetsvælgeren bruger.
- **Original beholder, ingen omkodning.** Filen skrives nøjagtigt, som CDN'en leverer den: `m4a`, `mp3`, `flac`, `wav`, `aac` eller `ogg`.
- **Eget modul.** Cachesiden er opdelt i *Cachede videoer* / *Cachet lyd* og husker, hvilket modul du var på sidst.
- Tryk på et cachet lydpunkt åbner straks lydafspilleren; punkter slettes enkeltvis eller i bulk.

### Download til lokal mappe

- **Eget menupunkt.** *Download til lokal mappe* er et separat punkt i videosidens menu, lige under *Cache lyd* — cachelagring inde i appen og gemning til en mappe er to forskellige handlinger.
- **Download video eller download lyd.** Punktet spørger først, hvilken af delene, og derefter til kvalitetsniveauet (vælger til videokvalitet / lydkvalitet).
- **Din mappe, dine regler.** Vælg en hvilken som helst mappe via systemets filhåndtering (Indstillinger → *Download til lokal mappe*), og ændr eller ryd den, når du vil. Hvis du ikke har valgt en endnu, åbnes mappevælgeren med det samme.
- **Direkte afspillelige filer.** Video hentes som én enkelt muxet strøm (`fnval=1`), så det, der lander på disken, er en almindelig MP4, du kan give til enhver afspiller — ingen sidestrømme at sy sammen.
- **Lyd bevarer sit originale format** — ingen omkodning, præcis som cachen i appen.
- Filer navngives efter videotitlen og overskriver aldrig en eksisterende download.

## De to oversættelsesmotorer

| | Indbygget (standard) | Egen API |
|---|---|---|
| Model | bilibili **Index-Translate** (`Auto / 2B / 9B / 35B`) | alt OpenAI-kompatibelt |
| Endpoint | `index-translate.bilibili.com/v1` | din basis-URL |
| API-nøgle | **behøves ikke** | din |
| Omkostning | gratis | hvad din udbyder opkræver |
| Forespørgsler | mikrobatch-JSON (6 synlige / 8 forindlæst) + 4× fallback | i batch (≤ 16 pr. forespørgsel) |
| Ekstra sprog | — | alle sprog, din model kan |

**Mikrobatch-JSON på indbygget motor.** PiliBabel sender små JSON-mikrobatches (6 synlige / 8 forindlæste tekster pr. forespørgsel) for at halvere HTTP-omkostninger ~6–8×. Ved ugyldigt svar genoversættes kun fejlede felter med fallback til 4 parallelle enkeltkald.

**Opgradering fra 0.3.x.** Dine egne API-indstillinger — basis-URL, nøgle og model — **efterlades præcis, som du konfigurerede dem**. Motorvalget får ganske enkelt standarden indbygget model, så ved første start efter opgraderingen kører du på bilibilis gratis model; åbn *Indstillinger → AI → AI-funktioner → oversættelsesmotor* og skift tilbage til *Egen API* for straks at vende tilbage til din tidligere opsætning.

## Sådan fungerer AI-brugergrænsefladeoversættelsen (teknisk)

Repositoriet har **intet i18n / ARB-ressourcelag** — brugergrænsefladestrenger er hårdkodet kinesisk. I stedet for at omskrive enhver widget tilføjer PiliBabel et tyndt oversættelseslag oven på:

1. **En global opslags-wrapper.** `lib/services/ui_translate/` eksponerer en `uiTx(String src)` på topniveau. Widget-tekst, der plejede at være `Text('中文')`, bliver `Text(uiTx('中文'))`. En scriptet **codemod** anvendte dette hele projektet igennem (`tool/ui_translate_*.py`) — ca. **223 filer / ~1.650+ strenger** — og fjernede automatisk det nu ugyldige `const`-nøgleord, hvor det krævedes (herunder generika som `const X<T>(...)` og prikkede navne som `const Positioned.fill(...)`, samt konverterede `static const`-liste-/map-deklarationer til `static final`).
2. **En `GetxService`-kerne** (`ui_translate_service.dart`):
   - et vedvarende **kilde → oversættelse**-cachelager (med GetStorage bag), så hver streng oversættes én gang og genbruges for altid;
   - `tx()` læser først en `RxInt revision` og beslutter derefter: hvis slukket → returnér originalen; hvis målet er **forenklet kinesisk (`zh-CN`)**, returnér originalen uden API-forespørgsel (Bilibilis kildeindhold er overvejende forenklet kinesisk). Hvert andet mål — herunder traditionel kinesisk, kantonesisk, wu/shanghainesisk og hokkien/min nan — går gennem den konfigurerede motor; medlemskab af den kinesiske sprogfamilie alene springer ikke oversættelsen over. Server derefter fra cachen eller **sæt i kø**;
   - strenge i kø håndteres af en **kontinuerlig workerpool** med 4 begrænsede LIFO-køer (`urgent` ↔ synlige 96 > kaldenavne 96 > forindlæsning 300, maks. 3 workers), `250ms` periodisk begrænsning og `4s` dirty-flag-lagring + baggrundsflush. Størrelse: indbygget **6 / 8**, eget API **≤ 16 (≤ 10 samtidigt)**.
3. **Motoropløsning.** `TranslateProvider` (`builtin` / `custom`) afgør, hvilken URL, nøgle og model transporten bruger; i øvrigt deler begge motorer én kodevej og én sprogliste, så det at skifte motor er én enkelt indstilling og aldrig et andet funktionsæt.
4. **Transporten** genbruger den samme verificerede **streaming**kanal som AI-videosammendraget — `AiChatService.streamChat` → `{base}/chat/completions` med `stream: true` (kompatibel med gateways, der kun understøtter streaming) — udvidet, så oversættelsen kan bruge sine **egne** `apiUrl` / `apiKey` / `model` og et `enable_thinking`-flag. Ændringen er **bagudkompatibel**, så videosammendraget fortsætter uændret.
5. **Interpolerede sætninger** bruger `uiTxP(template, args)`: en hel sætning med `{0}`/`{1}`-pladsholdere oversættes som én stabil nøgle (prompten beder modellen om at bevare pladsholderne), hvorefter værdierne sættes tilbage — så strenger af typen `"共 {0} 条"` oversættes uden at ødelægge de dynamiske dele.
6. **Sprogtabel** (`app_language.dart`): hvert `AppLanguage` bærer et visningsautonym, en `toModel`-promptstreng, der koder skrift-/regionskonventioner, og et flag for, om bilibilis officielle liste dækker det. Skriftregler (forenklet mod traditionel samt instruktionerne om dialektsamstemmighed) når kun modellen gennem prompten, og et deterministisk normaliseringstrin på klienten retter løse tegn bagefter.
7. **Kommentarer** går gennem `uiTxComment(text, id)` og bevarer `@ / [emoji] / #emne# / link` som intakte tokens; rich text-spans, der bærer links, oversættes, mens linkgenkenderen bevares, og et id-sæt pr. kommentar styrer Original ⇄ Oversættelse-kontakten.
8. **Danmaku** (`danmaku/view.dart`): når tændt scanner foroversættelse `[position, +15s]` i `3s`-trin med fulde `100ms`-buckets i en isoleret HTTP-baggrundspool (`6` forbindelser, semafor); live-danmaku læser kun synkron `txCachedOnly`.
9. **Lagringsnøgler**: `uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`. **Indstillingsbrugergrænseflade**: én førsteniveaus-side »AI-funktioner« (`lib/pages/setting/ui_translate/`) med uafhængige blokke til AI-videosammendrag og AI-oversættelse.

**CDN i hele verden (`VideoUtils.getCdnUrl`).** Stream-URL'er er signerede, og at omskrive en URL's værtsnavn får den afvist med 403 — så afspilning omskriver aldrig værter. PiliBabel returnerer den georuttede URL, som bilibili giver klientens IP, og når kandidatlisten allerede indeholder en oversea-kant (`*.akamaized.net`, `mirror(cos|ali|hw)ov`, `cn-hk-eq-bcache`), foretrækkes den. Downloads, hvor et værtsskifte er sikkert, foretrækker desuden den globale Akamai-kant og roterer til næste signerede kandidat, når en linje går i stå eller afviser en genoptagelse. Rå `/v/resource` P2P-links falder stadig tilbage til det eksisterende relay for at undgå 404.

**Designafvejninger / kendte begrænsninger.** Fordi strenger wrappes på stedet i stedet for at blive trukket ud i ressourcer, udfyldes nogle få strengparametre uden for `Text` og enkelte rich text-spans stadig trinvist. Strenger, der dobbeltfungerer som **logiknøgler** (sammenlignet med `==`, brugt som fanenavne som `简介`, eller enum-etiketter i switches), wrappes bevidst **ikke** generelt for at undgå at ødelægge adfærden. Danmaku-oversættelse er bedste indsats på et rullende lærred — under ekstremt tæt danmaku kan du kort se originalen, før oversættelsen kommer. Oversættelse kræver netværk; uden det træder ikke-kinesiske mål ganske enkelt ikke i kraft. Det indbyggede endpoint er en gratis offentlig tjeneste drevet af bilibili — hvis den nogensinde bliver rate-limited eller utilgængelig, fortæller appen dig det, og du kan skifte til din egen API.

## Byg og verificér

Appen bygges med et patchet Flutter SDK plus patchede `material_ui` / `cupertino_ui`-pakker via `lib/scripts/patch.ps1` og `lib/scripts/build.ps1` (præcis som PiliNara / PiliPlus). GitHub Actions producerer en **debug-APK** ved hvert push (`.github/workflows/ui-translate-debug.yml`), og **publicering af et tag `v*` bygger og udgiver automatisk Android-, Windows- og Linux**-artefakter (`.github/workflows/release.yml`, `win_x64.yml`, `linux_x64.yml`).

<br/>

## Platforme
- [x] Android
- [ ] iOS
- [ ] Pad
- [x] Windows
- [x] Linux

PiliBabel leverer **Android (APK) -, Windows- og Linux**-builds fra Releases; iOS/Pad er ikke pakket i denne fork endnu.

<br/>

## Download

Hent et build fra **Releases**, eller klon repoet og byg det lokalt.

### Arch Linux

Tak til [@nlsdt](https://github.com/nlsdt) for pakningen (PiliNara-opskriften overføres til PiliBabel).

```bash
sudo pacman -S pilinara      # via Arch Linux CN-repositoriet
paru -S pilinara-bin         # eller via AUR: pilinara-bin (præ-bygget) / pilinara (kildekode)
```

<br/>

## Ændringslog: 2.6.x → 3.13.31

Oversigt over udgivelsesmilepæle; den fulde historik findes i `CHANGELOG.md`.

- **2.6.x–3.8.x** — Offline lydcache og lokale downloads, international CDN- og gRPC-base, adaptiv afspilning, flersproget spil-/VTuber-ordbog, AI-undertekster i realtid, batch-foroversættelse af danmaku og RTL-spejling.
- **3.9.x–3.10.21** — PiliNara-synkronisering, øjeblikkelig søgning på forenklet/traditionel skrift, følg systemsprog, adskilt lydtilstand, fuldskærms layout-editor, trådede kommentarer, lokal historik uden login, offline traditionel mongolsk (`mn-Mong`) med reduceret skrifttype og kantløs vinduestræk.
- **3.10.22–3.10.35** — PiliNara 2.2.1- og PiliPlus-sync (bærbar `PiliBabelData`, dobbelttryk med to fingre for danmaku, SponsorBlock `bsb.prts.cc`, listefilter, `skip`-knap), stabil undertekst-fallback, enkelt BV-video-ID, oversat kopiering og `GlossaryMatcher`-omlægning (kontekstafklaring, korte egennavne, Ruby/Wiki-oprydning, omvendt søgning og titelkontekst til danmaku).
- **3.11.0** — Forfiner ordbogsmatching (traditionel→forenklet kildenormalisering, +64 hverdagsord-filtre, delt videokontekst for undertekster/danmaku og videotitelkontekst til undertekster) og afslutter 3-trins officiel udvidelse (+8.818 felter, +5.685 komplette 5-sprogs poster til 31.014 / 34.663 på tværs af 20 spil; 34.684 indlejrede termer inkl. `ananta`, `genshin`, `wuwa`, `hi3`, `ak`, `ba` 100 %, `bd` 100 %, `zzz` og `imas`/`holo`/`niji`).
- **3.11.1** — Optimerer `GlossaryMatcher` med et 2-kodeenheders præfikslængde-bitmaskeindeks, enkeltgennemløbsscanning af kontekst og termer, O(1) BMP traditionel→forenklet tabel og allokeringsfri hot-paths (indeksopbygning 7,6× hurtigere ~260 ms, nøjagtigt opslag 35×, feed/EN/undertekst/danmaku 102×–660×, 500-tegns kommentarer 763× hurtigere 5,8 ms; fuld paritet og bevaret cache).
- **3.11.2** — Retter langsomme og fejlede indbyggede oversættelser: modelvælger (`Auto / 2B / 9B / 35B`) med automatisk fallback (standard `Index-Translate-2B`, asynkron `35B/9B`-kontrol, skifter tilbage ved 504), adskilt precache-kø med små vinduer, ægte `CancelToken`-watchdog (`25s/75s`), backoff-genforsøg (`2s→300s`), Keep-Alive-forbindelsespool og 4-spors undertekst-fallback (20 emner varm `1.07s` / gns. `0.49s`, 20 linjer `3.50s`, cache bevaret).
- **3.11.3** — Retter tre `0 min`-poster i dvaletimeren (pladsholderkontrol, cache-selvreparation, faste skabeloner) og afskårne knapper nederst (`Wrap`); forbedrer **Lydspor**-knappen nederst til højre (ikon + etiket, fremhævning, flueben, bevarer position) og ændrer indstillingen under *Indstillinger → AI-oversættelse* til 2 valg (*Følg appsprog* / *Originallyd*, cache bevaret).
- **3.11.4** — Upstream-synk PiliNara/PiliPlus: hurtigere danmaku-fletning (omvendt indeks, kolonnebaseret IPC, delt Worker, offline-afkodning), oprydning i PiP-livscyklus & refcount, AI-assistent multi-P-kontekst & tidsspring, automatisk tokenfornyelse & Geetest4, SponsorBlock AIGC/nodeliste/ms-spring, søgbar vælger, drosling af populære, live TCP-beskyttelse/langtryk-like/kopi, CDN-/lydstyrke- & desktoprettelser (cache bevaret).
- **3.11.5** — Nød-hotfix mod hvid opstartsskærm pga. forkert Hive-feltantal i `LoginAccountAdapter` (`writeByte(6)` → `writeByte(5)`), med tabsfri selvreparation af `account.hive` og streng filtrering af pre-releases (cache bevaret).
- **3.12.0** — Stor Material You (M3 Expressive) boble-UI- og animationsopgradering (fuld Material You-farvepalet og alle funktioner bevaret): svævende boble-bundlinje som standard med parabolsk "usynlig væg"-sammenfoldning/udfoldning, enkeltlags 1:1-morph og fastlåst faneindikator; *Indstillinger → Layoutstil & bevægelse* (PiliBabel/PiliPlus klassisk, Fuld/Reduceret/Fra, forhåndsvisning) samt auto-boble på svagere enheder; udvidelse af oversatte tekster koblet til `Pref.videoTitleFull`, beskæringsrettelser, tilpasning til telefon/tablet/desktop, `LoginAccountAdapter`-gendannelse og søgelinjefix (cache bevaret).
- **3.12.1** — Grundlæggende rettelser af opdateringstjekkeren: `?per_page=10` (~26 KB gzip) og `10s` Dio-timeout, forhindrer at 10s-genforsøg lukker en åben dialog (med deduplisering), stopper straks ved `HTTP 403/429` med `/releases/latest`-omdirigering, `15 min.` interval og SemVer-sammenligning (cache bevaret).
- **3.12.2** — Omfattende forbedring af UI-oversættelsesplanlægger, gennemløb, cache, rich-text-fletning og danmaku-pipeline (P0–P3): `250ms` periodisk throttle, kontinuerlig worker-pool med 4-lags begrænsede LIFO-køer (titler/UI > kaldenavne > precache maks. 3), hurtig `Index-Translate-2B` til live UI i `auto` (`10s` timeout, `4s` fuldsætningsprobe, øjeblikkelig `2B`-redning), mikro-batch JSON (6/8) med fallback, forudoversættelse af titler i `RcmdController` og `HotController`, migrering af alle 201 dynamiske `uiTx`-kald til `uiTxP`, `4s` debounced + baggrundslager, `RichTextTranslationMerger` til kommentarer/dynamik, adskilte `interactive` (12) og `background` (6) HTTP-pools, `AsyncSemaphore`, `txCachedOnly` danmaku-opslag, `3s`-lookahead og trinvis segmentforoversættelse (cache bevaret).
- **3.12.3** — Afsluttede resterende finpudsning og udvidede sekundære visninger: flyttede de sidste 3 flerlinjers dynamiske `uiTx`-kald til `uiTxP` (0 tilbage i `lib/`), rettede `_effectivePrecacheBatchSize` i `_pumpWorkers()`, tilføjede titelforoversættelse i søgning, skabervideoer, relaterede og dynamik, udvidede `RichTextTranslationMerger` til reposts og opus-artikler (kode/LaTeX urørt) og opdaterede alle 45 README'er (`promptRevision = 11` bevaret).
- **3.12.4** — UI-finpudsning, glattere skift og tolags Android Live Updates uden hvidliste: fjernede gammel `NavigationBar` i Tema & farve; gjorde `PiliBabel ⇄ PiliPlus`-skift glat (`alwaysAnimate`, udskudt tema, kortmorfing); skiftede ikon for Layout & bevægelse til `Icons.dashboard_customize_outlined`; tilføjede hurtig boble- og glid-animation ved opdatering af forsiden (nul forsinkelse); ombyggede kvalitetsvarslet til en Material You-boble (valgfri sløring, fjeder, 10s-bjælke); styrkede `MediaSession` (oversatte titler, JPG-cover, fart) og tilføjede Android 16+ `Notification.ProgressStyle` til downloads/undertekster (`promptRevision = 11` bevaret).
- **3.12.5** — Samlet AI-videoresumé (Valgmulighed A): samler Bilibilis gratis officielle resumé og brugerdefineret OpenAI-kompatibel AI-chat under én standard aktiv `AI`-knap med `BubbleSegmentedControl`, viser gratis resumé uden eget API, oversætter `summary`/`title`/`content` via `uiTx`, tilføjer tidsspring, kopi/opdater, hjælpekort og samlede indstillinger (`promptRevision = 11` bevaret).
- **3.13.0** — Fuldstændig fornyelse af brandikonet på alle platforme (`C5-5D`): erstatter det gamle tårn og grønne `P` med et kridhvidt 5-lags spiralformet Babelstårn på `#000000 → #3A6DA2`-gradient — launcher-ikoner, adaptiv Android-vektor og notifikations-/Live Updates-ikon, Android-/iOS-startskærme, Windows `.ico`, macOS-/Linux-systembakke og pakker, «Alle»-avatar i Dynamik, Om-siden, gem-mærke og alle 45 README-filer (`promptRevision = 11` bevaret).
- **3.13.1** — Erstatter det kortstore mellemrum ”Sidst set her” i startfeedet med en tynd vandret bobleafskiller (`RcmdLastSeenDivider` via `SliverMainAxisGroup`) med reaktiv `uiTx`-oversættelse og forhåndsindlæsning samt opdaterer alle 9 demoskærmbilleder til EN/ZH/JA (`promptRevision = 11` bevaret).
- **3.13.2** — Tilføjer spektrumbaseret automatisk farverotation (slået til som standard, ved opstart og genoptagelse, 1–100 trin, tilstanden ”Gentag aldrig” og nulstilling af startfarve ved nyt tryk) og ensretter PiliBabel-boble-UI på Android-tablets, Windows og Linux (runde knapper øverst til venstre, centreret svævende bjælke med dynamisk bredde, 6 kolonner og parabolsk skjul/udfold med musehjulet; `promptRevision = 11` bevaret).
- **3.13.3** — Retter placeringen af de runde knapper øverst til venstre og centrerer notifikationsklokken på Android-tablets, Windows og Linux; fremskynder koldstart af feedet (genbrug af prefetch, parallel bredskærmsindlæsning, udskudt WebView2-init); udjævner samtidige animationer og skift mellem dynamisk farve/rotation (`AppTransitionScheduler`, `RepaintBoundary`); og fremskynder oversættelse af undertekster og danmaku (`2B`-hurtigbane, 8-linjers mikroblokke, delvis JSON-redning og interaktiv pool; `promptRevision = 11` bevaret).
- **3.13.4** — Retter oversættelseskonflikter i profilfaner (fastgjorte korte oversættelser på 10 sprog og reaktiv opdatering af `MemberPage` / `UserInfoCard`), kobler 17+ gennemgåede filer til AI-oversættelse, tilføjer fuld liggende tilpasning til Android-telefoner (slået til som standard med engangsmigrering, kompakt `52px`-bjælke) og synkroniserer parabolsk skjul/udfold mellem top- og bundboble på alle platforme (`promptRevision = 11` bevaret).
- **3.13.5** — Tilføjer latinsk uighurisk efter behov (`ug-Latn`, ULY 2008, LTR med korrekt brug af store bogstaver) og flytter traditionel mongolsk (`mn-Mong`, leksikon + `Noto Sans Mongolian`, ~689 KB sparet) til downloadpakker med glidende fremdrift, multi-CDN, SHA-256 og sletning når den ikke er i brug; introducerer også matteret glas trin 1–2 (`GlassSurface`, 3 styrker, OLED, `BackdropGroup`) på hjem, 5 faner, navigation, dynamik, profil og søgning (`promptRevision = 11` bevaret).
- **3.13.6** — Fuldfører matteret glas trin 3–5: overlays, sheets, dialoger, menuer, Toasts og segmenter (`GlassAppBar`), sekundære og indstillingssider (`extendBodyBehindAppBar` + marginer) og medie-HUD (`AppBarAni` uden sløring når skjult, ensartet `QualityDowngradeBubble`, `AudioPage` med sløret baggrund og kapselindikator i `GalleryViewer`; `promptRevision = 11` bevaret).
- **3.13.7** — Opgraderer øverste bjælke med 3-trins bevægelse (søgefelt til cirkel → centreret samling → samlet krympning, omvendt ved åbning), gør matteret glas tydeligt gennemsigtigt (lavere opacitet, kraftigere sløring, lyse kanter) og tilføjer engelsk med shavisk skrift efter behov (`en-Shaw`, ren Dart-motor + dynamisk `Noto Sans Shavian` i `en_shaw_pack.zip`, SHA-256; `promptRevision = 11` bevaret).
- **3.13.8** — Retter en kritisk fejl, hvor søgefeltet forsvandt på `SearchPage` (skift til højdebegrænset `GlassAppBar` med eksplicit tekststil) og omlægger topbjælkens animation til en silkeblød, kontinuerlig koreografi (540/580 ms, symmetrisk sammentrækning uden vending, uændret widget-træ + `RepaintBoundary` + vedvarende `Visibility`, øjeblikkelig bevægelse på bred skærm; `promptRevision = 11` bevaret).
- **3.13.9** — Samler topbjælkens sammen-/udfoldning i én glidende samtidig bevægelse (`540/580 ms` med blød `easeInOutSine`: søgefeltet skrumper mens klokke og avatar følger tæt til højre og glider skråt op-venstre sammen) og retter den usynlige markør i tomt felt på `SearchPage` pga. Hero-kloning af `TextField` (statisk `flightShuttleBuilder` + forsinket fokus; `promptRevision = 11` bevaret).
- **3.13.10** — Fjerner den hvide glasring om logget ind-avataren, så den har nøjagtig samme areal som notifikationsknappen (`42×42` / `38×38` / `36×36`), og gør topbjælken hurtigere (`280/300 ms`, reduceret `150/165 ms`), så både sammen- og udfoldning afsluttes før den nederste boble (`360/390 ms`; `promptRevision = 11` bevaret).
- **3.13.11** — Tilføjer den asymmetriske paraboliske tyngdekraftkurve til topbjælken på alle platforme og retninger (`280/300 ms`), opgraderer matteret glas til ultragennemsigtigt krystalglas gen 3 (`0.10–0.22`) og bekræfter ens diametre for avatar og notifikation (`42/38/36`; `promptRevision = 11` bevaret).
- **3.13.12** — Global gennemgang af matteret glas: gendanner alle oprindeligt gennemsigtige overlays (`AppBarAni`-bjælker, `GalleryViewer`-indikator, `AudioPage`-kontroller/baggrund, `DynamicsPage`/`MinePage`-topbjælker, dialog-sløring) til gennemsigtige og beholder kun glas på uigennemsigtige flader. Gendanner også oprindelig liggende adfærd på Android-telefoner (automatisk fuld skærm i video/live; `promptRevision = 11` bevaret).
- **3.13.13** — Retter 5 orienteringslåse, der forhindrede liggende tilstand på Hjem, Dynamik og Mig på Android-telefoner, mens automatisk fuld skærm i video/live bevares. Gendanner krystalglas på de uigennemsigtige topbjælker på `DynamicsPage`/`MinePage` og gendanner `.github/release-notes.md` på engelsk (`promptRevision = 11` bevaret).
- **3.13.14** — Glider topfanebjælken jævnt ind til midten i liggende/bred visning, når de 3 knapper øverst til venstre skjules (`layoutWideTopBar`). Retter også to alvorlige AudioPage-fejl: frosset fremskridt/pause ved linjeskift og permanent forsvundet totalvarighed (`promptRevision = 11` bevaret).
- **3.13.15** — Flytter mærket for langt billede på `ImageGridView`-miniaturer fra nederste højre til øverste højre hjørne med breddebegrænsning og ellipse, så oversatte labels ikke overlapper `CoverTranslateButton` (`promptRevision = 11` bevaret).
- **3.13.16** — Indeholder alle 24 kategori A-stabilitetsrettelser fra PiliNara og PiliPlus: begrænset Akamai Range (403), UPOS-porte, WBI-cache, `csrf`-opdatering, `onCloseAll`/`exitDesktopPip`, afkoblet `xdg-open` og Wayland-rettelse på Linux, null-tjek i afspiller, download-genstart, pagineringsbeskyttelse og `replyCast` `memberV2` (`promptRevision = 11` bevaret).
- **3.13.17** — Integrerer PiliPlus-batch B1, B2, C1 og C2 (24 punkter): `playOwner`, påkrævet `isPipMode`, live-emote-rettigheder, billedfremgang, fri søgedato, rene PGC-links, `app_logo.png`, fanpanel, iOS `PingFang SC`, tilgængelighed, gRPC `UpdateAck`/`GetTotalUnread`, `dimension`, `CommonReloadMixin` (19 filer), `dlna_dart 0.1.4`, Linux AppStream, `PlayerBar`-refaktor (`skip`-migrering) og `ThemeExt.bold` i 42 filer (`promptRevision = 11` bevaret).
- **3.13.18** — Rodårsagsrettelse for lydtilstand (dobbelt lyd, død play/pause, tvunget backup): suspenderer `PlPlayerController` i `/audio`, isolerer `MediaProxy` (`video`/`audio`), ingen `Referer` ved `BiliDroid`/`noReferer`, `stream-lavf-o` via `setProperty`, filtrerer mpv-fejl og eksplicit `play()`/`pause()` (`promptRevision = 11` bevaret).
- **3.13.19** — Retter Issue #19 (søgeside på Windows): begrænser `appBar`-højde i `SimpleScaffold`, tilføjer `24px` øvre afstand i rammeløse vinduer mod `DragToMoveArea`-overlap, gør hele søgekapslen klikbar og tilføjer `Ctrl+K` (`Cmd+K` på macOS) (`promptRevision = 11` bevaret).
- **3.13.20** — Forbedret kontrast på beskeder over sort videoskærm og danmaku-indlæsning (mørkt glas, hvid tekst), ny indstilling for ensartet termoversættelse (TIL som standard) og forkortede IP-regioner (`Hongkong`, `Macao`, `Taiwan`, `USA` m.fl.) (`promptRevision = 11` bevaret).
- **3.13.21** — Omfattende tegnsætningsrettelse for alle 159 sprog: retter apostrof og komma i uighurisk latin (`ug-Latn`, ASCII `'`, `uey_to_uly_pack.json.gz` genbygget), tilføjer `punctuation_normalizer.dart` og reparerer cache automatisk (`promptRevision = 11` bevaret).
- **3.13.22** — Retter opdateringsdialogen: fjerner ekstra commit-link under beskrivelsen, fixer `Github`-knappen ved 302-fallback (åbner altid Release-siden) og henter noter uden REST-kvote (`promptRevision = 11` bevaret).
- **3.13.23** — Retter at sidehovedet på profilsiden delvist blev dækket efter oversættelse: når oversatte tekster ankommer asynkront og sidehovedet bliver højere, genmålte den fastgjorte app-bar ikke den udvidede højde, så de nederste rækker (opladningsliste og flåde) blev klippet af fanestriben; højden genmåles nu ved genopbygning af delegate og abonnerer på oversættelsesrevisionen (`promptRevision = 11` bevaret).
- **3.13.24** — Opdaterer den indbyggede Shavian-translitereringsmotor (`en-Shaw`) til shavian-transliteratar v1.0.0: retter amerikansk stavning (r-ligaturer som `car` → 𐑒𐑸, LOT-vokal 𐑪, `and`-tegnet 𐑯) og understøtter både ReadLex (standard) og General American; en ReadLex / General American-skyder åbner og lukker blødt under app-sprogvalget, kun når engelsk (Shavian) er valgt (`promptRevision = 11` bevaret).
- **3.13.25** — Retter en sjælden fejl, hvor hovedrammens nederste baggrund i lys tilstand kunne skifte til en ren temafarve (fx mørkegrøn) og blive hængende indtil næste farveskift under farverotation. Den nederste baggrund tegnes nu som et almindeligt ugennemsigtigt farvelag inde i en separat RepaintBoundary, hvis nøgle ændrer sig med baggrundsfarven og rotationsgenerationen, så hvert farveskift bygger et nyt lag; en gennemsigtig Material bevarer blækeffekterne.
- **3.13.26** — Retter kodehallucinationer og uendelige gentagelsesløkker i undertekstoversættelse: ensartet degenereringsdetektion, tidlig stream-afbrydelse med `9B`-genforsøg, afvisning af fejlslagne JSON-pladser og `verifierVersion = 3` (`promptRevision = 11` bevaret).
- **3.13.27** — Tilføjer HDR- og Live Photo-understøttelse til billeder og covers (mikromærker øverst til venstre, grå→orange skift, Android 14+ hardware-HDR, metadata bevaret ved upload) samt frostede glas-ulæst-bobler med elastisk træk-og-spræng og kaskade fra top til bund (`promptRevision = 11` bevaret).
- **3.13.28** — Forfiner Material You-glasboblen for ulæste: perfekt cirkel (prik, 1–2 cifre, `99+`) med renere finish, rettet placering øverst til højre uden at dække klokken eller klippes, 1:1-træk uden forsinkelse med fjederretur og livlig QQ-lignende sprængning (`promptRevision = 11` bevaret).
- **3.13.29** — Tilføjer migrering af officiel Bilibili-cache på Android, Windows og Linux (automatisk Shizuku-anmodning ved start, SAF/offentlig mappe, skrivebordsskanning uden tilladelser, valgbar forhåndsvisning, online-genknytning og offline-arkivering) og placerer runde ulæst-mærker inde i de runde knapper øverst til højre for ikonet (`promptRevision = 11` bevaret).
- **3.13.30** — Importknappen læser og sammenligner nu automatisk (opdelt på video/lyd, forvalgt liste, manuelt valg kun ved fejl), og alle dialoger i appen får bløde åbne-/lukkeanimationer og frostet glas (`promptRevision = 11` bevaret).
- **3.13.31** — Retter Shizuku-registrering på Android (`ShizukuProvider`, fejlpropagering, `onResume`, dobbelt sti). Fjerner autodetektering ved åbning af cache og 'Vis ikke igen'-dialogen. Retter listeopdatering ved sletning af cachevideo i mapper og tilføjer blød forsvindingsanimation. Opgraderer 3-punktsmenuer til læsbart frostet glas uden at dække knappen (`promptRevision = 11` bevaret).

## Arvet funktionslog (fra PiliNara / PiliPlus)

Alt nedenfor er arvet fra PiliNara (og, indirekte, PiliPlus); PiliBabel tilføjer AI-oversættelseslaget oven på.

**Brugergrænseflade og platformstilpasning**
- [x] App omdøbt pr. platform, så flere klienter kan sameksistere (PiliBabel installeres ved siden af PiliNara)
- [x] Rettet Flutter-rendering under Xiaomi HyperOS-minivindue ([#161086](https://github.com/flutter/flutter/issues/161086), via [venera#467](https://github.com/venera-app/venera/pull/467)); forudsigende tilbage-animation på Android
- [x] Tilpasselig rækkefølge/antal for »Min«-kort; forhåndsvisning af historiekort og »se senere«-afsnit
- [x] Automatisk sidepanelskift med konfigurerbar udløserbredde; kopiér billede fra langt tryk / højreklik; stor MD3E-stil-opdatering

**Skrifttypesystem** — en samlet importpool med indholdshash-deduplikering, danmaku-skrifttyper samlet i samme pool, `loadFontFromList` med ttc-understøttelse og rene ASCII-hash-familienavne.

**Afspilning, minivindue og kvalitet** — minivindue i appen (træk, ændr størrelse, SponsorBlock-spring, automatisk system-PIP, selvrædningslinje i live), samtidig lydafspilning, lydstyrke i appen op til 200 %, selvvalgt video-CDN-domæne og valg af regional knude med latensmåling, separate standardkvaliteter til halv/fuld skærm, hastighedslås ved swipe op, tastaturstyring på tablet, SuperChat-tidsstempler i live, live-hjerteslag for fan-intimitet.

**Undertekster, AI og offline** — tosprogede undertekster med selvstændig styling af sekundær undertekst, AI-undertekstanalyse (selvvalgt OpenAI-kompatibelt endpoint, tidsstempel-spring, skabeloner, vedvarende samtaler, blød reserveløsning når undertekster mangler), WEBVTT/SRT-eksport, dobbeltvisning af offlinecache med mappehåndtering og vedvarende metadata, eksport af downloads til den offentlige Download-mappe (Android).

**Danmaku og blokering** — forbedret skalering af sammenlagt danmaku (i [Pakku.js](https://github.com/xmcp/pakku.js)-stil), listebaseret visuel regex-blokering med import/eksport, SponsorBlock-spring ved søgning ind i et segment, højenergi-fremgangslinje med gaussisk kerne.

**Filtrering af anbefalinger / dynamik / kommentarer** — nøgleord for titel/UP/kanal, varighed, afspilningsantal, like-rate, undtagelse for fulgte UP, filtrering af uautoriseret/kun-betalt indhold, delt whitelist, kommerciel/uautoriseret dynamik, undtagelser for UP-egne og fastgjorte kommentarer, App+Web-sammenlagt feed-tilstand.

**Dynamik, søgning og brugerinfo** — egne noter til UP, note-erstatter-kaldenavn på 13 navnepladser, selvstændig sortering af indlejrede kommentarer, lokalt nøgleordssøgefilter, b23.tv-kortlink-hop, kun-betalt-merke, kontakt til at skjule anbefalingsgrundlag, visning af mønt-XP.

**Live-forbedringer** — panel til at bære fanmedaljer, DLNA-casting der foretrækker HLS, SuperChat-tidsvisning, nederste kontrolinje i minivinduet til selvrædning.

**Systemintegration og skrivebord** — Windows SMTC, Linux MPRIS (`audio_service_mpris`), ombygget håndtering af lydfokus.

<details>
<summary>Fuld original funktions-/tjekliste (ordret, fra PiliNara — klik for at udvide)</summary>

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

## Ansvarsfraskrivelse

PiliBabel er et personligt, interesse-drevet projekt, tilbudt **kun til læring og test**; slet det venligst inden for **24 timer** efter download.

- PiliBabel er en **uofficiel tredjeparts**klient og er **ikke tilknyttet, ikke godkendt af og ikke sponsoreret af bilibili**.
- Alle API'er er samlet fra officielle offentlige endpoints; **der tilbydes intet knækket, over-privilegeret eller betalingsmur-omgående indhold**.
- **AI-oversættelsen kører på et model-endpoint hos en tredjepart.** Som standard er det bilibilis egen gratis offentlige Index-Translate-tjeneste; hvis du skifter til din egen API, er det endpointet, du konfigurerede. Oversættelseskvalitet og compliance er brugerens og den valgte modeludbyders ansvar; dette projekt hoster **ingen model og ingen API-nøgle**.
- Respektér ophavsret og bilibilis servicevilkår. Brug ansvarligt.

Med respekt for de oprindelige og upstream-forfattere for deres engagement i open source:
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — det direkte overordnede projekt for PiliBabel
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — den åbne familie af oversættelsesmodeller, som den indbyggede motor kalder

Hvis noget indhold krænker dine rettigheder, så kontakt os vedrørende fjernelse.

<br/>

## Licens

PiliBabel er licenseret under **GNU General Public License v3.0 (GPL-3.0)** — samme licens som PiliNara, PiliPlus og PiliPala. Fordi det er et afledt værk, **skal PiliBabel også distribueres under GPL-3.0**: du er fri til at bruge, studere, dele og ændre det, forudsat at du bevarer samme licens, ophavsretsmeddelelserne og denne licenstekst. Se [`LICENSE`](./LICENSE).

Tredjepartskomponenter (Flutter-pakker, [`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect), [`media-kit`](https://github.com/media-kit/media-kit), [`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer), [`dio`](https://pub.dev/packages/dio) osv.) forbliver under deres egne licenser.

Den medfølgende skrifttype **LXGW WenKai** er licenseret separat under **SIL Open Font License 1.1**; dens licenstekst leveres inde i appen som `assets/fonts/LXGWWenKai-OFL.txt`.

<br/>

## Tak

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — bilibilis åbne familie af oversættelsesmodeller og det gratis offentlige endpoint bag den indbyggede motor
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) (霞鹜文楷) — den åbne kinesiske skrifttype, der er bundlet med appen, under SIL Open Font License 1.1
- og mere
- Inspireret af bilibilis officielle »AI-brugergrænsefladeoversættelse«.
<br/>

---

> **Note om dokumentationssprog.** Denne README og dens oversættelser skrives og vedligeholdes med hjælp fra AI-oversættelsesværktøjer; den engelske version er reference, hvis en formulering virker inkonsistent.
