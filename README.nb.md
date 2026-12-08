> **Erklæring:** Å distribuere PiliBabel-installasjonspakker uten tillatelse er en krenkelse. Last ned kun fra den offisielle kanalen [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Full erklæring: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <h1>PiliBabel</h1>
    <p><b>En tredjepartsklient for bilibili med AI-drevet oversettelse.</b></p>
    <p>Babel — river ned språkbarrieren, så alle kan nyte bilibili på sitt eget språk.</p>
    <p>Forener bilibilis offisielle liste på 151 språk med 7 til som den ikke dekker - tradisjonell kinesisk, forenklet og tradisjonell wu, hokkien fra Taiwan, samt zhuang, Tâi-gí.</p>
    <p>Oversettelsen fungerer rett ut av boksen på bilibilis egen gratis modell — ingen API-nøkkel kreves.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <b>Norsk</b> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_en_home.jpg" width="32%" alt="Hjem" />
    <img src="assets/screenshots/readme_en_dynamics.jpg" width="32%" alt="Dynamikk" />
    <img src="assets/screenshots/readme_en_mine.jpg" width="32%" alt="Meg" />
</div>

<br/>

> **Ansvarsfraskrivelse.** PiliBabel er en **uoffisiell, åpen kildekode-, tredjeparts**klient. Den er **ikke tilknyttet, ikke godkjent av og ikke sponset av** bilibili / bilibili Inc. Hver enkelt API er samlet inn fra de offisielle offentlige endepunktene; **betalt innhold låses verken opp eller knekkes**. Vennligst les de fullstendige avsnittene [Ansvarsfraskrivelse](#ansvarsfraskrivelse) og [Lisens](#lisens).

## Hva er PiliBabel?

PiliBabel er en **uavhengig tredjeparts-fork bygget oppå [PiliNara](https://github.com/Starfallan/PiliNara)**, og den arver alt det PiliNara arver:

```
bilibili (offisielt offentlig API)
        ▲
   PiliPala / PiliPalaX        — det opprinnelige prosjektet
        ▲
   PiliPlus                    — aktiv fork
        ▲
   PiliNara                    — fork av PiliPlus (personlige justeringer)
        ▲
   PiliBabel  ← du er her   — fork av PiliNara
```

PiliBabel beholder **alle funksjonene til PiliNara / PiliPlus** (se [arvet funksjonslogg](#arvet-funksjonslogg-fra-pilinara--piliplus) nederst) og legger til **to hovedfunksjoner som oppstrømsklientene ikke har**:

> **AI-oversettelse av grensesnitt og innhold** — hele appen (grensesnittetiketter, videotitler, UP-navn, kommentarer, dynamikk, strøm og til og med danmaku (rullende skjermkommentarer) i direktesending) vises på språket **du** velger.

Og siden 1.0 gjør den det **rett ut av boksen**: oversettelsesmodellen er **innebygd**. bilibili åpnet kildekoden til sin egen familie av oversettelsesmodeller, [Index-Translate](https://github.com/bilibili/Index-Translate), og betjener den fra et gratis offentlig endepunkt. PiliBabel leveres pekt mot det, så oversettelsen fungerer i det øyeblikket du installerer appen — ingen registrering, ingen nøkkel, ingen regning. Hvis du heller vil bruke din egen modell, er egen-API-veien fortsatt der, ett trykk unna.

> **Lyd i hodetelefoner som faktisk holder seg synkronisert** — med Bluetooth- eller kablede hodetelefoner henger ikke lyden lenger etter bildet. Den offisielle appen får dette til; PiliNara og PiliPlus gjør det ikke, rett ut av boksen. PiliBabel ber nå mpv om **AudioTrack** først, som *måler* lydutgangsforsinkelsen på samme måte som den offisielle klienten, i stedet for **OpenSL ES**, som bare *anslår* den.

## Nøkkelfunksjoner

- **Synkronisert lyd i hodetelefoner.** Spilleren bruker nå mpvs **AudioTrack**-backend som standard (rekkefølge `audiotrack,aaudio,opensles`) i stedet for **OpenSL ES**. AudioTrack rapporterer en *målt* utgangsforsinkelse — den leser antall avspilte rammer og enhetens presentasjonstidsstempel — som er nøyaktig hvordan den offisielle bilibili-appen og Androids egen `MediaSync` holder bilde og lyd sammen. OpenSL ES *anslår* den bare, så på Bluetooth-hodetelefoner drev lydklokken, og bildet ble vist for tidlig. I testing er forsinkelsen i praksis borte. Endre rekkefølgen når som helst i Innstillinger → Video → Lydutgangsenhet.

- **AI-oversettelse overalt.** Navigasjonsfaner, videokort, detaljsider, kommentarer, dynamikk og Mine / Favoritter / Historikk / Meldinger / Søk-flatene — en gjennomgripende gjennomgang dekker **~1 650+ grensesnittstrenger**, i tillegg til dynamisk innhold (titler, forfatternavn, handlingsantall).
- **To motorer, én bryter.** *Innebygd* (standard) bruker bilibilis offisielle gratis **Index-Translate-35B-A3B**-endepunkt — ingenting å konfigurere. *Egen API* beholder den tidligere oppførselen: pek den mot et hvilket som helst OpenAI-kompatibelt `/chat/completions`-endepunkt med din egen basis-URL / nøkkel / modell. AI-videosammendraget og AI-oversettelsen har fortsatt **helt uavhengige** endepunkter og innstillinger, begge samlet på én **«AI-funksjoner»**-side.
- **Én språkliste, begge motorer.** Målspråklisten er ikke delt etter motor — den samme listen tilbys uansett hvilken motor du velger. Den forener de **151 språkene** i bilibilis offisielle modell med **7 til som den ikke dekker** — tradisjonell kinesisk, forenklet og tradisjonell wu, taiwansk hokkien, samt zhuang, Tâi-gí. Regionale og skriftvarianter beholdes som **egne oppføringer** i stedet for å slås sammen — marokkansk / egyptisk / najdi / levantinsk arabisk er hvert sitt valg, og det samme er kyrillisk-mot-latinsk serbisk, usbekisk og urdu.
- **Ærlig om dekningsgrad.** Språk innenfor den offisielle listen dekkes av bilibilis modell. De få utenfor — tradisjonell kinesisk, forenklet og tradisjonell wu, taiwansk hokkien og zhuang, Tâi-gí — vises likevel i listen, merket som sådan, så du ser med én gang at et bedre resultat kan kreve din egen modell.
- **Oversett én gang, så er det fast.** Hver kildestreng oversettes **nøyaktig én gang**; resultatet lagres lokalt og **oversettes aldri på nytt** når du åpner en skjerm igjen — samme prinsipp som den offisielle klienten, for stabile, forutsigbare oversettelser.
- **Original ⇄ Oversettelse-veksling per kommentar** (et lite ikon, ikke et kinesisk ord). `@omtaler / [emoji] / #emner# / lenker` bevares som token, og **kommentarer med hyperlenker oversettes fortsatt mens lenken forblir klikkbar**.
- **Oversettelse av danmaku (弹幕)** — en egen bryter i spillerens øverste høyre kontrollrad, **av som standard** og skjult bak en bekreftelse hvis egen tekst er oversatt. Når den er aktivert, forhåndsoversettes danmaku foran avspillingshodet i **~15-sekunders bunker** (å søke til midten håndteres riktig, ikke fra starten), så oversettelsen er vanligvis klar når den ruller inn på skjermen.
- **Bryter for tenkemodus** (`enable_thinking`) for kvalitet mot hastighet, i tillegg til knapper for **«testoversettelse»** og **tømming av hurtigbufferen** i innstillingene.
- **Raskt språkbytte**: forespørsler i bunker med begrenset samtidighet mot en vedvarende buffer; å bytte språk tvinger gjennoppbygging av den gjeldende skjermen én gang, så du sitter ikke og stirrer på uoversatt tekst. Å slå av AI-oversettelsen gjenoppretter hele grensesnittet til originalteksten og sender ingen forespørsler i det hele tatt.
- **Introduksjon ved første oppstart.** Første gang du åpner appen, tilbyr en engelsk dialog å slå på oversettelse. Å godta aktiverer oversettelsen, velger den innebygde modellen, åpner AI-innstillingssiden og spør umiddelbart hvilket språk du vil ha — så en ny bruker går fra installasjon til oversatt app i to trykk.
- **Avspilling som fungerer i hele verden.** PiliBabel velger den utenlandske edge-noden (global **Akamai**, `mirror*ov`, `cn-hk-eq-bcache`) som bilibilis georutete `playurl` allerede tilbyr, i stedet for å låse deg til en fastlandsknode (Aliyun/Shenzhen) — så brukere utenfor fastlands-Kina går ikke lenger i stå («lyden fortsetter å spille, videoen fryser»). Du kan fortsatt låse en CDN manuelt i innstillingene.
- **En «Tema og farge»-side i Material You-stil.** Lys / mørk / følg systemet velges fra **tre levende forhåndsvisningskort** — hvert av dem viser en miniatyr av det ekte grensesnittet i nøyaktig de fargene modusen ville brukt («følg systemet»-kortet er delt diagonalt, lyst over mørkt). Under dem: **dynamisk farge** (hentet fra systembakgrunnen der enheten støtter det), **mørk med høy kontrast** (ekte svarte flater, skånsommere for øynene om natten) og **alltid mørk spiller**. Fargedelen beholder hele FlexScheme-paletten — **19 frøfarger** i tillegg til en egen **«palettstil»** som avgjør hvordan hver beholderfarge avledes fra frøfargen, uavhengig av hvilken frøfarge du velger.
- **LXGW WenKai følger med appen.** Skrifttypen **LXGW WenKai (霞鹜文楷)** er **pakket med og satt som standard** — en varm, svært lesbar kinesisk skrifttype du har fra det øyeblikket du installerer, i stedet for å lete etter en i en velger. Den gjelder hele grensesnittet *og* danmaku. Du kan fortsatt bytte tilbake til systemskriften, velge hvilken som helst installert systemskrifttype eller importere din egen `.ttf` / `.otf` / `.ttc`; en skrifttype du tidligere hadde valgt eksplisitt, beholdes gjennom oppgraderingen. Vekt og størrelse er fortsatt justerbare som før.

## Frakoblet lydbufring og nedlasting til lokal mappe (unikt for PiliBabel)

To muligheter oppstrøms PiliNara / PiliPlus ikke har — begge rettet mot å faktisk eie mediene dine frakoblet.

### Bufre lyd (frakoblet buffer kun for lyd)

- **Sporet, ikke videoen.** En oppføring *Bufre lyd* ligger rett under *Bufre video* i videomensyen, i tillegg til en egen bufre-lyd-knapp i den øverste linjen på lyttesiden.
- **Velg kvalitetsnivå.** Hi-Res tapsfritt, Dolby Atmos, 192K, 132K eller 64K — den samme forhåndsinnstilte listen som videokvalitetsvelgeren bruker.
- **Original beholder, ingen omkoding.** Filen skrives nøyaktig slik CDN-en leverer den: `m4a`, `mp3`, `flac`, `wav`, `aac` eller `ogg`.
- **Egen modul.** Buffersiden er delt opp i *Bufrede videoer* / *Bufret lyd* og husker hvilken modul du var på sist.
- Å trykke på et bufret lydelement åpner lydspilleren umiddelbart; elementer slettes enkeltvis eller i bulk.

### Last ned til lokal mappe

- **Egen menyoppføring.** *Last ned til lokal mappe* er en egen oppføring i videomensyen, rett under *Bufre lyd* — bufring inne i appen og lagring til en mappe er to forskjellige handlinger.
- **Last ned video eller last ned lyd.** Oppføringen spør først hvilken av delene, og deretter etter kvalitetsnivået (velger for videokvalitet / lydkvalitet).
- **Din mappe, dine regler.** Velg hvilken som helst mappe gjennom systemets filbehandler (Innstillinger → *Last ned til lokal mappe*), og endre eller fjern den når du vil. Hvis du ikke har valgt en ennå, åpnes mappevelgeren på stedet.
- **Filer som kan spilles direkte.** Video hentes som én enkelt multiplekset strøm (`fnval=1`), så det som havner på disken er en vanlig MP4 du kan gi til hvilken som helst spiller — ingen sidestrømmer å sy sammen.
- **Lyd beholder det originale formatet** — ingen omkoding, akkurat som bufferen i appen.
- Filer navngis etter videotittelen og overskriver aldri en eksisterende nedlasting.

## De to oversettelsesmotorerne

| | Innebygd (standard) | Egen API |
|---|---|---|
| Modell | **Index-Translate-35B-A3B** fra bilibili | hva som helst som er OpenAI-kompatibelt |
| Endepunkt | `index-translate.bilibili.com/v1` | din basis-URL |
| API-nøkkel | **trengs ikke** | din |
| Kostnad | gratis | det din leverandør tar betalt for |
| Forespørsler | én streng per forespørsel | i bunker (≤ 16 per forespørsel) |
| Ekstra språk | — | alle språk modellen din kan |

**Hvorfor én forespørsel av gangen for den innebygde motoren.** Index-Translate er en *spesialist* i oversettelse, og kallkonvensjonen forfatterne dokumenterer, er en mal for ett enkelt element («oversett følgende tekst til X, skriv ut bare oversettelsen»). PiliBabel sender derfor én streng per forespørsel på denne motoren i stedet for nummerert-liste/JSON-array-bunkeprompten den bruker for egen-API-oppsett. Endepunktet er gratis, så det er ingenting å hente på å satse på bunkeutdata — dette er en bevisst avveining av noen flere forespørsler mot langt færre måter å feile på.

**Oppgradering fra 0.3.x.** Dine egne API-innstillinger — basis-URL, nøkkel og modell — **lates akkurat slik du konfigurerte dem**. Motorvalget får ganske enkelt standarden innebygd modell, så ved første oppstart etter oppgraderingen kjører du på bilibilis gratis modell; åpne *Innstillinger → AI → AI-funksjoner → oversettelsesmotor* og bytt tilbake til *Egen API* for å gå umiddelbart tilbake til det tidligere oppsettet.

## Slik fungerer AI-grensesnittoversettelsen (teknisk)

Repoet har **ingen i18n / ARB-ressurslag** — grensesnittstrenger er hardkodet kinesisk. I stedet for å skrive om hver eneste widget legger PiliBabel et tynt oversettelseslag på toppen:

1. **En global oppslagsinnpakning.** `lib/services/ui_translate/` eksponerer en `uiTx(String src)` på toppnivå. Widgettekst som tidligere var `Text('中文')` blir `Text(uiTx('中文'))`. En skriptet **codemod** brukte dette over hele prosjektet (`tool/ui_translate_*.py`) — omtrent **223 filer / ~1 650+ strenger** — og fjernet automatisk det nå ugyldige `const`-nøkkelordet der det trengtes (inkludert generiske typer som `const X<T>(...)` og prikkede navn som `const Positioned.fill(...)`, og konverterte `static const`-liste-/kartdeklarasjoner til `static final`).
2. **En `GetxService`-kjerne** (`ui_translate_service.dart`):
   - et vedvarende **kilde → oversettelse**-hurtigminne (med GetStorage bak), slik at hver streng oversettes én gang og gjenbrukes for alltid;
   - `tx()` leser en `RxInt revision` først og avgjør deretter: hvis av → returner originalen; hvis målet er **forenklet kinesisk (`zh-CN`)**, returner originalen uten API-forespørsel (Bilibilis kildeinnhold er overveldende forenklet kinesisk). Hvert annet mål — inkludert tradisjonell kinesisk, kantonesisk, wu/shanghainesisk og hokkien/min nan — går gjennom den konfigurerte motoren; medlemskap i den kinesiske språkfamilien alene hopper ikke over oversettelsen. Server deretter fra hurtigminnet eller **legg i kø**;
   - strenger i kø tømmes av en **arbeiderpool** med **trinnvis anvendelse per bit** (hver returnerte bit øker `revision`, slik at teksten oppdateres gradvis), og resultatene **lagres vedvarende** (strupet). Bunkestørrelse og samtidighet følger motoren: **1 per forespørsel** på den innebygde modellen, **≤ 16 med ≤ 10 i luften** på din egen API.
3. **Motoroppløsning.** `TranslateProvider` (`builtin` / `custom`) avgjør hvilken URL, nøkkel og modell transporten bruker; begge motorene deler ellers én kodebane og én språkliste, så å bytte motor er én enkelt innstilling og aldri et annet funksjonssett.
4. **Transporten** gjenbruker samme verifiserte **strømmingskanal** som AI-videosammendraget — `AiChatService.streamChat` → `{base}/chat/completions` med `stream: true` (kompatibel med gatewayer som bare støtter strømming) — utvidet slik at oversettelsen kan bruke sine **egne** `apiUrl` / `apiKey` / `model` og et `enable_thinking`-flagg. Endringen er **bakoverkompatibel**, så videosammendraget fortsetter å fungere uendret.
5. **Interpolerte setninger** bruker `uiTxP(template, args)`: en hel setning med `{0}`/`{1}`-plassholdere oversettes som én stabil nøkkel (prompten ber modellen beholde plassholderne), og deretter settes verdiene inn igjen — slik at strenger av typen `"共 {0} 条"` oversettes uten å ødelegge de dynamiske delene.
6. **Språktabell** (`app_language.dart`): hver `AppLanguage` bærer et visningsautonym, en `toModel`-promptstreng som koder skrift-/regionkonvensjoner, og et flagg for om bilibilis offisielle lager dekker den. Skriftregler (forenklet mot tradisjonell, og instruksjonene om dialektsamsvar) når modellen bare gjennom prompten, og et deterministisk normaliseringsslag på klienten retter løse tegn etterpå.
7. **Kommentarer** går gjennom `uiTxComment(text, id)` og beholder `@ / [emoji] / #emne# / lenke` som intakte token; riktekstspenn som bærer lenker, oversettes mens lenkegjenkjenneren bevares, og et id-sett per kommentar styrer Original ⇄ Oversettelse-vekslingen.
8. **Danmaku** (`danmaku/view.dart`): når bryteren er på, går en posisjonslytter gjennom `[playhead, playhead + 15s]` ett sekund av gangen og forvarmer `uiTx()` på hvert danmaku-element sitt innhold, slik at elementene er forhåndsoversatt før de når skjermen; å aktivere den tømmer lerretet og tegner det på nytt.
9. **Lagringsnøkler**: `uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`. **Innstillingsgrensesnitt**: én førstenivåside «AI-funksjoner» (`lib/pages/setting/ui_translate/`) med uavhengige blokker for AI-videosammendrag og AI-oversettelse.

**CDN over hele verden (`VideoUtils.getCdnUrl`).** Strøm-URL-er er signerte, og å omskrive verten til en URL får den avvist med 403 — så avspilling omskriver aldri verter. PiliBabel returnerer den georutete URL-en bilibili gir klientens IP, og når kandidatlisten allerede inneholder en utenlandsk edge-node (`*.akamaized.net`, `mirror(cos|ali|hw)ov`, `cn-hk-eq-bcache`), foretrekkes den. Nedlastinger, der et vertsskifte er trygt, foretrekker i tillegg den globale Akamai-kanten og roterer til neste signerte kandidat når en linje stanser eller avviser en gjenopptakelse. Rå `/v/resource` P2P-lenker faller fortsatt tilbake på det eksisterende reléet for å unngå 404.

**Designavveininger / kjente begrensninger.** Fordi strenger pakkes inn på stedet i stedet for å hentes ut i ressurser, fylles noen få strengparametere utenom `Text` og enkelte riktekstspenn fortsatt inn trinnvis. Strenger som dobbeltfungerer som **logisknøkler** (sammenlignet med `==`, brukt som fanenavn som `简介`, eller enum-etiketter brukt i brytere) pakkes bevisst **ikke** inn generelt, for å unngå å ødelegge oppførselen. Danmakuoversettelse er best mulig innsats på et rullende lerret — under ekstremt tett danmaku kan du kort se originalen før oversettelsen kommer. Oversettelse trenger nettverk; uten det trer rett og slett ikke ikke-kinesiske mål i kraft. Det innebygde endepunktet er en gratis offentlig tjeneste drevet av bilibili — hvis den noen gang blir hastighetsbegrenset eller utilgjengelig, forteller appen deg det, og du kan bytte til din egen API.

## Bygge og verifisere

Appen bygges med et patchet Flutter SDK i tillegg til patchede `material_ui` / `cupertino_ui`-pakker via `lib/scripts/patch.ps1` og `lib/scripts/build.ps1` (akkurat som PiliNara / PiliPlus). GitHub Actions produserer en **feilsøkings-APK** ved hvert push (`.github/workflows/ui-translate-debug.yml`), og **å publisere en tagg `v*` bygger og utgir Android-, Windows- og Linux**-artefakter automatisk (`.github/workflows/release.yml`, `win_x64.yml`, `linux_x64.yml`).

<br/>

## Plattformer
- [x] Android
- [ ] iOS
- [ ] Pad
- [x] Windows
- [x] Linux

PiliBabel leverer **Android (APK) -, Windows- og Linux**-bygg fra Releases; iOS/Pad er ikke pakket i denne forgreningen ennå.

<br/>

## Nedlasting

Hent et bygg fra **Releases**, eller klon repoet og bygg det lokalt.

### Arch Linux

Takk til [@nlsdt](https://github.com/nlsdt) for pakkingen (PiliNara-oppskriften gjelder også for PiliBabel).

```bash
sudo pacman -S pilinara      # via Arch Linux CN-depotet
paru -S pilinara-bin         # eller via AUR: pilinara-bin (forhåndsbygd) / pilinara (kildekode)
```

<br/>

## Endringslogg: 2.6.x → 3.10.21

- **2.6.x** — lydcache (egne moduler for video og lyd, husker siste valg, innganger på videosiden, lydsiden og i spilleren; originalformatet beholdes; kvalitet kan velges) og nedlasting til enheten (eget menypunkt: først video/lyd, deretter kvalitet; uten valgt mappe åpnes systemets filvelger).

- **3.0.x–3.1.0** — selvhelbredende nettverk i utlandet: tilstand per vert med bytte mellom primær og reserve, DNS-oppslag med cache, forvarming av tilkoblinger, avkjøling etter risikokontroll (412), regionsgjenkjenning med manuelt valg, CDN-hastighetstest delt med API-laget; spillerens fremoverbuffer følger nå bitraten til videosporet.

- **3.2.0–3.3.3** — nettverksgrunnlag i den offisielle appens stil: forespørselsavtrykk (buvid/fp/session_id/env), failover for gRPC-verter, retry-interceptor, grense for samtidige forespørsler per vert, forhåndslasting av første feed ved kaldstart, offisielle feed-hendelsesparametere, rekkefølge for CDN-kandidater med utenlandske reserver; forhåndslasting av andre side, begrenset kø for forhåndslasting av omslag, forhåndslasting av avspillings-URL-er; deretter gjengivelse av dynamics (P3) via gRPC og rettelser: kompileringsfeil i buffertiden på lydsiden og typefeil i forhåndslastingen av kommentarer, som gjorde at hvert nytt forsøk feilet umiddelbart.

- **3.3.4** — dynamikkort for betalte innlegg, mini-apper, emnesamlinger og abonnementer; feilen der hjemskjermens første side mistet alle omslag er rettet; endringer fra PiliNara er hentet inn (statuslinje, gjenoppta nedlasting etter at prosessen lukkes, oppdatering av media-kit, omgå svart video i Wayland, valg av lydkvalitet ved cache); revisjon av AI-oversettelse for all grensesnitttekst lagt til siden 3.0.5; denne loggen.

- **3.3.x — den lange halen.** Dynamikk (P3) via gRPC og dynamikkort for påfyll, miniapper, emnesamlinger og abonnementer; forsiden mister ikke lenger omslagene sine på første skjerm; en synkronisering med PiliNara (svart statuslinje, nedlasting gjenopptas etter at prosessen er drept, media-kit-oppdatering, workaround for svart video på Wayland); deretter en avsluttende runde som la bildepipelinen om til direkte tilkobling (løser både «omslag krever dra-for-å-oppdatere» og et bredt datautfall), satte dataforespørsler til direkte tilkobling som standard, sendte lyd og video gjennom en segmentert proxy med flere tilkoblinger, begrenset seek-ventetiden til 600 ms og gjenopprettet «vis full tittel» per skjerm.

- **3.4.0 — revisjonen.** Analysatoren er nede på **0 feil / 0 advarsler**, alle 44 språklige README-er fikk et notat om AI-oversettelse, og resten av oppgavelisten samt kjente atferdsforskjeller mot den offisielle appen er skrevet ned i `docs/`.

- **3.5.0–3.10.21 — terminologi, oversettelse, undertekster, finpuss og spillerkorreksjoner.** Ordlisten vokste til **19 tabeller på fem språk** (12 spill pluss hololive, NIJISANJI og THE iDOLM@STER, Silver Palace, Petit Planet Honkai: Nexus Anima, Azur Promilia, over 20 100 termer) og lærte å løse opp korte navn, hver del av et flerleddet navn og termer inne i en setning, med en bryter per tabell. I tillegg: det offisielle AI-stemmesporet følger grensesnittspråket, trendord i søk oversettes og får to linjer, oppdateringsdialogen leses som ren tekst i stedet for rå Markdown og oversettes først, så den aldri åpnes på kinesisk, automatisk oppdateringssjekk av ordlistetabellene, og hakkingen som kom med AI-oversettelse på er borte. Krasjet fra 3.6.3 (AI-oversettelse på kunne etterlate tomme sider og deretter lukke appen) er rettet i 3.6.4. I 3.6.5 stopper ikke lenger en innebygd term resten av avsnittet fra å bli oversatt, ordlisteskjermen følger appens tema, tabellene er på som standard, og versjonen appen oppgir om seg selv samsvarer med utgivelsestaggen. 3.6.6 retter at deler av et etternavn ble utvidet til fullt navn, lar ordlisteskjermen følge temaet igjen (bryterne virker) og lar offisielle navn overstyre utdaterte hurtiglagrede oversettelser; 3.6.7 retter telleren som sto fast på 14/15 med alle brytere på, og tallene som ble vist feil i tre tabeller (Reverse: 1999 hadde ingenting innebygd). 3.6.8 legger til AI-undertekstoversettelse: kinesiske undertekster oversettes i kontekstbevisste blokker, med bufring i sanntid, styring per spor, en frakoblet vietnamesisk ordbok og valgfri proxy-ruting (bidrag fra [saukhoai](https://github.com/saukhoai) via [PR #2](https://github.com/SiqYin/PiliBabel/pull/2)). 3.6.9 justerer størrelsen på undertekstknappen, legger til automatisk oppsett ved første start med gjenkjenning av systemspråket, oversetter segmentinformasjonen i spillerlinjen, lar lydsporvalget følge språkbyttet og retter uoversatte handlingsmeldinger. 3.7.0 legger til et HiRes-lydmerke i spillerlinjen, retter feil ved spoling og gjeninngang i lydspilleren, oppdager automatisk tapt lydspor og gjenoppretter det uten tap, og retter flimringen i videofremdriftslinjen under spoling. 3.7.1 gjør undertekstknappen på omslaget til et rent ikon på samme størrelse som omslagsoversettelsen og plasserer det rett over den, forklarer begge knappene én gang ved første oppstart, begynner å forhåndsoversette undertekster så snart en video åpnes, og melder ikke lenger «ingen undertekster / ikke innlogget» som en feil. 3.7.2 retter feilen som gjorde at undertekstoversettelsen aldri ble ferdig: i stedet for å avvise hver linje som er lik originalen, kontrolleres nå hele blokken (kinesiske språk er unntatt), et mislykket samlekall faller tilbake til linjevis oversettelse, ødelagte tidskoder forkastes, en fastlåst jobb avsluttes med den faktiske årsaken, og både fullføring og feil varsles; «ikke innlogget» blir også oversatt. 3.7.3 går gjennom hele undertekstkjeden: anime deler nå én identitetsnøkkel mellom bakgrunnsjobben og spilleren, slik at en ferdig oversettelse faktisk blir funnet og «slett oversettelse» virkelig sletter; et dobbeltklikk kan ikke lenger gjøre en suksess om til en feil; nedlastede spor bærer den fullstendige målkoden, så bytte mellom forenklet, tradisjonell kinesisk, kantonesisk og wu ikke lenger viser feil skrift; usorterte tidskoder sorteres før opprydding, et tomt spor telles ikke som vellykket nedlasting, japansk og koreansk dømmes ikke lenger som uoversatt, statusen for flere deler slås sammen i stedet for å overskrives, og alle undertekstmeldinger er forvarmet. 3.7.4 retter knappen for mellomlagring av undertekster som kunne snurre for alltid: batchjobber avsluttes nå alltid (en del uten undertekster blokkerer ikke lenger hele settet), samme episode åpnet fra ulike innganger oversettes ikke to ganger eller overses, avslutnings- og feilmeldinger når alltid frem, vietnamesiske sportnavn viser ikke lenger kinesisk først, undertekstnedlastinger prøver også v2-adressen, og en skadet oversettelse kopieres aldri til offlinevideoer. 3.7.5 får danmaku-oversettelse til virkelig å fungere: hele segmenter forhåndsoversettes i batch, slik at kommentarer allerede er oversatt når de vises; oversettelseskøen lar ikke nylig oppdaterte titler sulte bak forvarmede tekster; fremdriftsringen på omslagsknappen blir til et kryss så snart den fylles og er lettere å lese under lasting; gamle oversettelsesspor med bare språktag gjenopprettes i stedet for å oversettes på nytt; og release-notes-arkivet er komplett igjen. 3.7.6 forenerer fremdriftsringene på de to omslagsknappene: begge bruker nå den samme 17-pikselringen med bestemt fremdrift, som fylles med klokken fra null i stedet for å roe uendelig; i tillegg er feilen rettet der batchoppgaver (samling/flere deler) kolliderte med den valgte delens statusnøkkel – delen oversettes nå faktisk, og batchen kan fullføres. 3.7.7 gjør omslagsknappene til en kolonne på tre — danmaku, undertekster og coveroversettelse: hver knapp hviler liten, vokser ved innlasting og går tilbake til liten med en grønn hake når ferdig, og kolonnen glir mykt til side når en vokser; cover-ringen viser nå ekte nedlastingsfremdrift; danmaku-foroversettelse får en egen knapp som henter alle segmenter på forhånd og oversetter i bunker; og opplasternavn bruker alltid full ordboksform mens titler og kommentarer beholder kortformen — スターレイル får også sin egen kortform スタレ. 3.7.8 fortsetter: intro-popupen ved første start forklarer nå alle tre omslagsknappene (danmaku, undertekster og oversettelse); å åpne en video starter danmaku-foroversettelse automatisk sammen med undertekstene; danmaku-foroversettelsen bruker samme samtidige worker-pool som undertekstene, like kjapp; og cover-gjenkjenningsforespørsler serieføres i klikkrekkefølge med automatiske forsøk ved gateway-tidsavbrudd — å trykke flere omslag på rad ødelegger ikke lenger de første, og 504 heler seg selv. 3.7.9 legger til høyre-til-venstre-speiling: når grensesnittspråket skrives høyre-til-venstre (arabisk, hebraisk, uigurisk og andre arabiske/hebraiske skriftvarianter), speiles navigasjon, lister, justering og marger automatisk; bilder og videoinnhold speiles aldri — spillerens tidslinje forblir venstre-til-høyre. Også oversettelses-knappekolonnen og merker på omslag bytter side etter leseregning. 3.7.10 legger til høyre-til-venstre-speiling: når grensesnittspråket skrives høyre-til-venstre (arabisk, hebraisk, uigurisk og andre arabiske/hebraiske skriftvarianter), speiles navigasjon, lister, justering og marger automatisk; bilder og videoinnhold speiles aldri — spillerens tidslinje forblir venstre-til-høyre. Også oversettelses-knappekolonnen og merker på omslag bytter side etter leseregning. 3.7.11 legger de tre omslagsknappene horisontalt i stedet for vertikalt — coveroversettelse forankret i hjørnet, deretter undertekster, deretter danmaku — med samme vekst/tilbakestillingsanimasjon og skyve-tilpasning nå langs rekken; RTL-speiling følger leseregning. 3.7.12 legger til avbryt/angre for de tre omslagsknappene: å trykke på en knapp mens den laster stopper jobben, sletter alt den har cachet og nullstiller den; en ferdig (grønn hake) kan også trekkes tilbake og få cachen sin tømt — selv et vellykket arbeid kan alltid angres. 3.7.12→3.8.0: danmaku bytter på stedet til sin oversettelse — var oversettelsen ikke klar ved visning, bytter teksten automatisk når den ankommer, uten å starte avspillingen på nytt. De tre omslagsknappene ligger nå i horisontal rekke (cover, undertekster, danmaku), første-start-introen beskriver dem venstre-til-høyre, og canvas_danmaku-rendereren er tatt inn i repoet for utskifting på stedet. 3.7.12→3.8.1 avslutter 3.7-æraen: undertekster herdet ende-til-ende, danmaku foroversatt med bytte på stedet, cover-gjenkjenning med avbryt/angre, RTL-speiling med myk flip-overgang — og alle språk er nå søkbare via eget navn eller engelsk navn (uigurisk inkludert). 3.8.2 gjør retningsbytte trygt og søking sømløs: flip-overgangen ved speilbytte gjør ikke lenger skjermen svart — visningen roterer til kanten, bytter retning på stedet og folder seg ut igjen; den gamle løsningen som monterte navigatoren dobbelt, er byttet ut. Språkvelgeren fjerner i tillegg usynlige kontrolltegn fra limt inn tekst, tilpasser søkefeltets retning etter det du skriver og oppdaterer resultater i sanntid — uten Enter. 3.8.3 henter merkeikonet tilbake der det var blitt tomt: avataren for "alle opplastere" i dynamikken og logoen i lagre-panelet viser igjen det ekte fargede logoet, i stedet for den ensfargede skiven som ble igjen da den gamle konturgrafikken ble byttet ut med den fulle gradientgrafikken. 3.8.4 innarbeider forsterkning bidratt av saukhoai: venting på en oversettelsesproxyrute får nå tidsavbrudd etter 60 sekunder, og oppgitte ventere kan ikke lenger stjele frigjorte plasser; en ny bryter (på som standard) avgjør om avspilling kan holde pause når sanntidstekstbuffering henger etter, og avspillingen gjenopptas alltid når en tekstjobb gir opp; ytterligere elleve faste UI-tekster fikk offline-vietnamesiske oversettelser. 3.8.5 starter undertekstoversettelsen fra tidspunktet der avspillingen faktisk begynner: å gjenoppta en lang video krever ikke lenger at alt først oversettes, og start fra 0:00 er uendret. 3.8.6 får HiRes-merket i spillerlinjen til endelig å dukke ordentlig opp: det leste tidligere et vanlig felt inne i en reaktiv blokk, noe GetX blankt avviser, så det var aldri blitt rendret siden 3.7.0; nå sitter det til venstre for segmentinformasjonen, skjuler seg når videoen ikke har HiRes-spor, lyser mens HiRes-lyd spilles og kan trykkes for å veksle mellom HiRes og det beste ikke-HiRes-sporet. 3.8.7 — Tâi-gí. 3.8.8 retter språkfeltet — listen filtrerer nå mens du skriver, uten at du trenger å trykke Enter — og legger til to brytere for automatisk oversettelse av undertekster og danmaku når du åpner en video (begge er på som standard). 3.8.9 fullfører de to bryterne for automatisk oversettelse (slår du dem av, stopper virkelig alle automatiske undertekst- og danmaku-oversettelser), deler oversettelsesbuffrene per språk og gjør danmaku-oversettelsen raskere. (3.8.10, 3.8.11, 3.8.12) (3.8.10, 3.8.11, 3.8.12, 3.8.13) I 3.8.12 / 3.8.13 / 3.8.14 / 3.9.0 / 3.9.1 er PiliNara-funksjoner portert: `#tag`-søk, skjulte etiketter i sidepanelet, rullehjulvolum, av-nummer, jumpscare-segmenter, kontinuerlig tilbakespoling, videorotasjon, SuperChat-gjennomsiktighet, avbryt AI-chat og seksjonspanel. **3.9.2 / 3.9.3** utvider den innebygde ordlisten fra 11 742 til 19 482 oppføringer (Genshin 5 788, Star Rail 2 823, ZZZ 1 815, Wuthering Waves 1 443), legger til spillnavn i alle 15 tabeller (异环 heter nå NTE på japansk) og gir hver ny tabell en lang og en kort form. 3.9.4 lar nedlastingsikonet i lydspilleren gjøre det det lover: før åpnet det appens interne hurtiglager, som skriver i appens eget lager, der ingenting dukker opp i dine mapper. Nå lagres lyden i nedlastingsmappen du valgte, og den gamle hurtiglagerposten blir værende i ⋮-menyen, begge med en undertekst om hvor filen havner. 3.9.5 gjør alle søkefelt kompatible med både forenklet og tradisjonell kinesisk: søkeord søkes automatisk i begge skriftformene, og resultatene slås sammen (inkludert erstatningsformer for tegn med flere kandidater, som 發/髮 og 幹/乾). Søkefeltene som fortsatt hoppet over AI-oversettelsen av søkeord — direktesending, UP-profil, kommentarer, emner, @nevninger, nedlastingslisten, innstillinger, musikkvideolisten — er nå koblet til samme flyt. 3.9.6 gjør at alle søkefelt utenfor startskjermen viser resultater mens du skriver (200 ms debouncing, uten Enter) — historikk, favoritter, se senere, følgere, nedlastingslisten, direktesending, UP-profil, kommentarer, emner og @nevninger. Segmentlinjen under videoen bryter nå lange titler opp til maksimalt 3 linjer innenfor sitt eget segment (med ellipse hvis det ikke passer); skriftstørrelsen er fast, og linjen tilpasser høyden i stedet for å krympe teksten uleselig. 3.9.7 legger til en bryter under språkvelgeren: «følg systemspråket / lås mitt valg». Som standard følger appen nå systemspråket ved hver oppstart — er det ulikt, ruller en veiledende animasjon til feltet, åpner listen og bytter automatisk (det du selv trykker i det vinduet vinner); tilbake til «følg» justeres det med én gang. Med «lås» skjer ingen automatisk bytting. Den gamle introen som bare viste seg ved første installasjon er fjernet og samlet i dette flytet. 3.9.8 retter de to skriftinnstillingsfeilene @masktao rapporterte (#5, #6) — takk for rapporten! I brede vinduers tokolonneoppsett manglet skriftsiden helt nullstill/bruk-knapper og endringer falt stille tilbake etter omstart — samme par står nå i den innebygde sidens sidefot (og Bruk lukker ikke lenger hele innstillingssiden); innstillingssøket indekserer endelig også sidenivåpostene (skrift, AI-oversettelse, tema, WebDAV, Om) som helt manglet. 3.9.9 gjør lytt-siden uavhengig av videoen: den henter sin egen lydstrøm og starter så snart lyden er klar, mens videoens pågående strømforespørsel, undertekstjobber og fastlåste spiller forkastes når du går inn — en video som ikke lastes drar altså ikke lenger lyden med seg. Svarer en linje ikke, prøves neste kandidatadresse og deretter hentes strømmen på nytt, med «Laster inn lyd» i stedet for to frosne 00:00. 3.9.10 forstørrer spillerens tidsvisning fra fast 10 til 12 og lar den følge innstillingen «Innstillinger → Skrift → Skriftstørrelse» (tidligere hadde endringer der ingen effekt). Det gjør også et vindu uten tittellinje drabart igjen: en gjennomsiktig stripe øverst flytter vinduet (dobbeltklikk maksimerer/gjenoppretter), og i app-intern fullskjerm eller desktop-pip kan du til og med dra selve bildet. Takk til @masktao for rapporten (#7, #8). 3.10.0 synkroniserer mange funksjoner fra upstream PiliPlus 2.2.1 / PiliNara: danmaku-filter av/på med pausemelding, danmaku-tetthet for hurtiglagrede videoer, nøkkelordfilter for kommentarernes navn, omvendte artikellister, trådede kommentarer, offline-volumnormalisering, live-trace og en side for behandling av fanmedaljer med automatisk bruk. Retter også nedlastingskøen etter kvalitetsendring, anonym buvid-henting, krasj ved tomme DASH-strømmer, artikkel-/dynamikknavigering og manglende volumedata i nedlastingselementer. 3.10.1 legger til en layoutredigerer for fullskjermspilleren (dra kontroller mellom topp/actions/bunn/venstre/høyre, skjul dem og gjenopprett per orientering), et drabart panelforhold på videosiden med «Sideforhold», retter trygt område og forhåndsvisningsstørrelse i stående redigerer, utsetter macOS dobbeltklikk-fullskjerm til dobbeltklikket er bekreftet og synker nedlastingspanel-UI og dynamic fold_action-avslutning fra upstream. 3.10.2 retter UI-oversettelsen på «Hjem → Meldinger → Mottatte likerklikk»: Nyeste/Alle, «likte danmakuen/kommentaren/videoen min», likerens kallenavn, innholdet i kommentaren/danmakuen min og videotittelen, samt tekstene på «Like-detaljer», oversettes nå. 3.10.3 fullfører upstream-synkroniseringen: komplette trådkommentarer med innrykk, fold inn/ut og en sammenleggbar kommentarliste, omvendt artikkelinnhold, nye proto-felt (ReplyInfo/HotReplyInfo/HotspotCard/FoldCard), enhetlig artikkelnavigasjon, main ESC tilbake via maybePop, danmaku-filterstyringskort i live-innstillinger, live-trace start/stopp-tjeneste og migrering live_dm_block → live_info_by_user. 3.10.4 deler live-rom-kontrolleren opp i elleve mixin-moduler (strukturell refaktorering uten atferdsendring, ca. 1330→554 linjer) og sender de nye in-app UI-tekstene gjennom AI-oversettelsespipelinen. 3.10.5 legger til en «danmaku-antall»-kontroll i oppsettet for fullskjermspilleren som viser antall danmaku for gjeldende del i toppteksten. 3.10.6 fikser at avspillingshastigheten ikke kunne endres mer enn én gang, samt CDN-listen der alle hastighetstester feilet og valgt CDN ble ignorert ved on-demand-avspilling (hakking). Takk til @masktao for rapporten. 3.10.7 begrenser tittelen på anbefalingskort på startsiden til maks to linjer og gjør layouten strammere, som på nettet. Takk til @masktao for rapporten. 3.10.8 gjenoppretter sidepanelet for relaterte videoer til én kolonne og fikser alternativet «vis full tittel» (to linjer som standard, full når aktivert). Takk til @masktao for rapporten. 3.10.9 legger til en «lukk vindu»-knapp nederst i venstre navigasjonsfelt når systemets tittellinje er skjult. Takk til @masktao for forslaget. 3.10.10 gir sikkerhetskopifilen for innstillinger nytt navn til pilibabel_settings (ikke lenger piliplus) og beholder gjenoppretting av gamle sikkerhetskopier. Takk til @masktao for rapporten. 3.10.11 setter standarden for «vis full tittel» etter målspråk: kinesisk (forenklet/tradisjonell), kantonesisk, wu (forenklet/tradisjonell) og taiwansk hokkien av (maks. to linjer), andre språk (inkl. Tâi-gí) på; knappen kan alltid endres manuelt. Takk til @masktao for rapporten. 3.10.12 fikser at oversettelsen stopper etter bytte av målspråk for AI-oversettelse (før krevde det omstart), og legger til tre tomme ordlister: Silver Palace, Petit Planet, Honkai: Nexus Anima. 3.10.13 oppdaterer alle 18 ordlister til de nyeste spillversjonene (Star Rail 4.7, ZZZ 3.3, Arknights 2.7.91, Genshin med HoYoWiki-data hentet på nytt, Wuthering Waves til 4.0) — 19 482 → 19 876 oppføringer — og fyller de tre listene som var tomme: Silver Palace (21), Petit Planet (25) og Honkai: Nexus Anima (105). 3.10.14 gjør gjenopptaksterskelen for automatisk pause ved utilstrekkelige sanntidsundertekster justerbar (5–120 s, standard 15) med glidebryter, tallinndata og sanntidsvisning; fikser gjentatte pauser selv etter at 'vent til fullstendig oversatt' er slått av. Takk til @masktao for rapporten. 3.10.15 legger til lokal visningshistorikk uten innlogging (standard 200 oppføringer, justerbar grense, filtre, søk og gjenopptakelse) og fikser MediaProxy-stopp mot slutten med trinnvis skyvevindu og sluttbeskyttelse. Takk til @mklm1525 for PR #16 og PR #17. 3.10.16 legger til en 5-språklig Azur Promilia-ordliste (263 oppføringer), en vannrett venstre-til-høyre README og oversettelsesmål på tradisjonell mongolsk (README.mn-Mong.md, mn-Mong), og bygger inn Noto Sans Mongolian (~328 KB, SIL OFL 1.1). 3.10.17 bygger om innebygd oversettelse for tradisjonell mongolsk (mn-Mong) til én rask forespørsel i kyrillisk mongolsk (mn) med lokal frakoblet Dart-transliterasjon fra @gege-mn/gege-converter (MIT, ~345 KB leksikon, 87 frakoblede UI-strenger, blå merknad i språkvelgeren og automatisk reparasjon av 3.10.16-cache), og gjenoppretter LXGW WenKai og valgte skrifter i danmaku, undertekster og UI ved å kutte Noto Sans Mongolian (~328 KB) og sette enableCustomDanmakuFont til true. 3.10.18 relaxes realtime-subtitle playback gating: playback resumes as soon as the subtitle chunk at the current position is translated (it no longer waits for the whole video), and the buffer setting now controls how many seconds of subtitles are prefetched ahead. Thanks to @masktao for reporting. 3.10.19 fixes Traditional Mongolian (mn-Mong) layout and numerals: reduced line height so 4-line titles and multi-line buttons are no longer clipped or overflowing, and transliterates Arabic digits and Western punctuation in translations to Traditional Mongolian script digits/punctuation. Thanks to @masktao for reporting. 3.10.18~3.10.19 added the Traditional Mongolian option. 3.10.20 saves video covers at their original resolution by stripping Bilibili's @resize/format suffix, so a saved cover is always the full-quality original image. 3.10.21 fixes the fallback when opening external links: if the matching app is missing (e.g. Google Maps), it now opens the web page in the browser with a clear message instead of dumping the raw exception.

## Arvet funksjonslogg (fra PiliNara / PiliPlus)

Alt nedenfor er arvet fra PiliNara (og, indirekte, PiliPlus); PiliBabel legger AI-oversettelseslaget på toppen.

**Grensesnitt og plattformtilpasning**
- [x] App omdøpt per plattform slik at flere klienter kan sameksistere (PiliBabel installeres ved siden av PiliNara)
- [x] Fikset Flutter-rendering under mini-vindu i Xiaomi HyperOS ([#161086](https://github.com/flutter/flutter/issues/161086), via [venera#467](https://github.com/venera-app/venera/pull/467)); forutsigende tilbakeanimasjon på Android
- [x] Valgfri rekkefølge/antall «Mine»-kort; forhåndsvisning av historiekort og «se senere»-bolker
- [x] Automatisk sidefeltbytte med konfigurerbar utløserbredde; kopier bilde fra langt trykk / høyreklikk; stor MD3E-stil-oppfriskning

**Skrifttypesystem** — én samlet importpool med deduplisering via innholdshash, danmaku-skrifttyper slått sammen i samme pool, `loadFontFromList` med ttc-støtte, og rene ASCII-hash-familienavn.

**Avspilling, minivindu og kvalitet** — minivindu i appen (dra, endre størrelse, SponsorBlock-hopp, automatisk system-PIP, selvredningslinje i direktesending), avspilling av samtidig lyd, volum i appen opptil 200 %, egendefinert video-CDN-domene og valg av regional node med latensmåling, separate standardkvaliteter for halv/fullskjerm, hastighetslås ved sveip opp, tastaturstyring på nettbrett, SuperChat-tidsstempler i direktesending, hjerteslag i direktesending for fan-intimitet.

**Undertekster, AI og frakoblet** — tospråklige undertekster med uavhengig styling av sekundær undertekst, AI-analyse av undertekster (egendefinert OpenAI-kompatibelt endepunkt, tidsstempelhopp, maler, vedvarende samtaler, myk reserveløsning når undertekster mangler), WEBVTT/SRT-eksport, dobbeltvisning av frakoblet buffer med mappehåndtering og vedvarende metadata, eksport av nedlastinger til den offentlige nedlastingsmappen (Android).

**Danmaku og blokkering** — forbedret skalering av sammenslått danmaku (i [Pakku.js](https://github.com/xmcp/pakku.js)-stil), liste­basert visuell regex-blokkering med import/eksport, SponsorBlock-hopp ved søk inn i et segment, høyenergi-fremdriftslinje med gaussisk kjerne.

**Filtrering av anbefalinger / dynamikk / kommentarer** — nøkkelord i tittel/UP/kanal, varighet, avspillingsantall, likerandel, unntak for fulgte UP, filtrering av uautorisert/kun-betalt innhold, delt hvitliste, kommersiell/uautorisert dynamikk, unntak for UP-egne og festede kommentarer, App+Nett-sammenslått strømmodus.

**Dynamikk, søk og brukerinfo** — egendefinerte notater for UP, notat-erstatter-kallenavn over 13 navneplasser, uavhengig sortering av nestede kommentarer, lokalt nøkkelordssøkfilter, b23.tv-kortlenkehopp, kun-betalt-merke, bryter for å skjule anbefalingsgrunnlag, visning av mynt-XP.

**Forbedringer i direktesending** — panel for å bære fanmedaljer, DLNA-casting som foretrekker HLS, SuperChat-tidsvisning, nederste kontrollinje i minivinduet for selvredning.

**Systemintegrasjon og skrivebord** — Windows SMTC, Linux MPRIS (`audio_service_mpris`), gjenoppbygd håndtering av lydfokus.

<details>
<summary>Fullstendig original funksjons-/sjekkliste (ordrett, fra PiliNara — klikk for å utvide)</summary>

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

PiliBabel er et personlig prosjekt drevet av interesse, gitt ut **kun for læring og testing**; vennligst slett det innen **24 timer** etter nedlasting.

- PiliBabel er en **uoffisiell tredjeparts**klient og er **ikke tilknyttet, ikke godkjent av og ikke sponset av bilibili**.
- Alle API-er er samlet inn fra offisielle offentlige endepunkter; **det tilbys ikke noe knekket, overprivilegert eller betalingsmur-omgående innhold**.
- **AI-oversettelsen kjører på et modellendepunkt hos tredjepart.** Som standard er det bilibilis egen gratis offentlige Index-Translate-tjeneste; hvis du bytter til din egen API, er det endepunktet du konfigurerte. Oversettelseskvalitet og regelefterlevelse er brukerens og den valgte modelltilbyderens ansvar; dette prosjektet er vert for **ingen modell og ingen API-nøkkel**.
- Respekter opphavsrett og bilibilis brukervilkår. Bruk med ansvar.

Med respekt for de opprinnelige og oppstrøms forfatterne for deres innsats for åpen kildekode:
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — det direkte overordnede prosjektet til PiliBabel
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — den åpne familien av oversettelsesmodeller som den innebygde motoren kaller på

Hvis noe innhold krenker rettighetene dine, vennligst kontakt oss for fjerning.

<br/>

## Lisens

PiliBabel er lisensiert under **GNU General Public License v3.0 (GPL-3.0)** — samme lisens som PiliNara, PiliPlus og PiliPala. Fordi det er et avledet verk, **må PiliBabel også distribueres under GPL-3.0**: du kan fritt bruke, studere, dele og endre det, forutsatt at du beholder samme lisens, opphavsrettsnotisene og denne lisensteksten. Se [`LICENSE`](./LICENSE).

Tredjepartskomponenter (Flutter-pakker, [`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect), [`media-kit`](https://github.com/media-kit/media-kit), [`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer), [`dio`](https://pub.dev/packages/dio) osv.) forblir under sine egne lisenser.

Den medfølgende skrifttypen **LXGW WenKai** er lisensiert separat under **SIL Open Font License 1.1**; dens lisenstekst følger med i appen som `assets/fonts/LXGWWenKai-OFL.txt`.

<br/>

## Takk til

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — bilibilis åpne familie av oversettelsesmodeller, og det gratis offentlige endepunktet bak den innebygde motoren
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) (霞鹜文楷) — den åpne kinesiske skrifttypen som er pakket med appen, under SIL Open Font License 1.1
- og mer
- Inspirert av bilibilis offisielle «AI-grensesnittoversettelse».
<br/>

---

> **Merknad om dokumentspråk.** Denne README-en og oversettelsene av den skrives og vedlikeholdes med hjelp fra AI-oversettelsesverktøy; den engelske versjonen er referansen hvis en formulering virker inkonsekvent.
