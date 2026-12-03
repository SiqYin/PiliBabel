> **Lausunto:** PiliBabel-asennuspakettien levittäminen ilman lupaa on oikeudenloukkaus. Lataa ainoastaan virallisesta lähteestä [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Koko lausunto: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <h1>PiliBabel</h1>
    <p><b>Kolmannen osapuolen bilibili-asiakasohjelma tekoälykäännöksillä.</b></p>
    <p>Babel — purkaa kieliesteet, jotta jokainen voisi nauttia bilibilistä omalla kielellään.</p>
    <p>Yhdistää bilibilin virallisen 151 kielen luettelon 7:een lisäkieleen, joita se ei kata - perinteinen kiina, wu sekä yksinkertaistettuna että perinteisenä, Taiwanin hokkien sekä zhuang, Tâi-gí, ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ.</p>
    <p>Käännös toimii suoraan asennuksesta bilibilin omalla ilmaisella mallilla — API-avainta ei tarvita.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <b>Suomi</b> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_en_home.jpg" width="32%" alt="Koti" />
    <img src="assets/screenshots/readme_en_dynamics.jpg" width="32%" alt="Julkaisut" />
    <img src="assets/screenshots/readme_en_mine.jpg" width="32%" alt="Oma" />
</div>

<br/>

> **Vastuuvapauslauseke.** PiliBabel on **epävirallinen, avoimen lähdekoodin, kolmannen osapuolen** asiakasohjelma. Se **ei ole sidoksissa bilibiliin / bilibili Inc:iin, eikä bilibili ole hyväksynyt tai sponsoroinut sitä**. Jokainen API on koottu virallisista julkisista rajapinnoista; **maksullista sisältöä ei avata eikä murreta**. Lue koko [Vastuuvapauslauseke](#vastuuvapauslauseke) ja [Lisenssi](#lisenssi) -osiot.

## Mikä PiliBabel on?

PiliBabel on **itsenäinen kolmannen osapuolen forkki, joka on rakennettu [PiliNaran](https://github.com/Starfallan/PiliNara) päälle**, ja se perii kaiken, mitä PiliNara perii:

```
bilibili (virallinen julkinen API)
        ▲
   PiliPala / PiliPalaX        — alkuperäinen projekti
        ▲
   PiliPlus                    — aktiivinen forkki
        ▲
   PiliNara                    — PiliPlusen forkki (omia muutoksia)
        ▲
   PiliBabel  ← täällä olet   — PiliNaran forkki
```

PiliBabel säilyttää **jokaisen PiliNaran / PiliPlusen ominaisuuden** (katso [peritty ominaisuuslista](#peritty-ominaisuuslista-pilinaralta--piliplusilta) alempana) ja lisää **kaksi pääominaisuutta, joita ylävirran asiakasohjelmissa ei ole**:

> **Tekoälykäännös käyttöliittymässä ja sisällössä** — koko sovellus (käyttöliittymän tekstit, videon otsikot, UP-käyttäjien nimet, kommentit, julkaisut, syöte ja jopa suoratoiston danmaku (ruudulla vierivät kommentit)) näkyy sillä kielellä, **jonka sinä valitset**.

Ja versiosta 1.0 alkaen se toimii **suoraan asennuksesta**: käännösmalli on **sisäänrakennettu**. bilibili avasi oman käännösmalliperheensä, [Index-Translaten](https://github.com/bilibili/Index-Translate), lähdekoodin ja tarjoaa sitä ilmaisesta julkisesta rajapinnasta. PiliBabel toimitetaan osoittamana siihen, joten käännös toimii heti kun asennat sovelluksen — ei rekisteröitymistä, ei avainta, ei laskua. Jos haluat mieluummin käyttää omaa malliasi, oma-API-polku on yhä olemassa, yhden napautuksen päässä.

> **Kuulokeääni, joka oikeasti pysyy synkronissa** — Bluetooth- tai langollisilla kuulokkeilla ääni ei jää enää kuvasta jälkeen. Virallinen sovellus hoitaa tämän oikein; PiliNara ja PiliPlus eivät, sellaisenaan. PiliBabel pyytää nyt mpv:ltä ensin **AudioTrackia**, joka *mittaa* äänen toistoviiveen samalla tavalla kuin virallinen asiakasohjelma, **OpenSL ES**:n sijaan, joka vain *arvioi* sen.

## Keskeiset ominaisuudet

- **Kuulokeääni synkronissa.** Soitin käyttää nyt oletuksena mpv:n **AudioTrack**-taustajärjestelmää (järjestys `audiotrack,aaudio,opensles`) **OpenSL ES**:n sijaan. AudioTrack ilmoittaa *mitatun* toistoviiveen — se lukee toistettujen kehysten määrän ja laitteen esitysaikaleiman — mikä on täsmälleen se tapa, jolla virallinen bilibili-sovellus ja Androidin oma `MediaSync` pitävät kuvan ja äänen yhdessä. OpenSL ES vain *arvioi* sitä, joten Bluetooth-kuulokkeilla äänikello ajautui ja kuva näytettiin liian aikaisin. Testeissä viive on käytännössä kadonnut. Järjestystä voi muuttaa milloin tahansa kohdasta Asetukset → Video → Äänen toistolaite.

- **Tekoälykäännös kaikkialla.** Navigointivälilehdet, videokortit, tietosivut, kommentit, julkaisut sekä Oma / Suosikit / Historia / Viestit / Haku -näkymät — yleisläpikäynti kattaa **n. 1 650+ käyttöliittymätekstiä** sekä dynaamisen sisällön (otsikot, tekijöiden nimet, toimintamäärät).
- **Kaksi moottoria, yksi kytkin.** *Sisäänrakennettu* (oletus) käyttää bilibilin virallista **Index-Translate-35B-A3B**-ilmaisrajapintaa — mitään ei tarvitse määrittää. *Oma API* säilyttää aiemman toiminnan: osoita se mihin tahansa OpenAI-yhteensopivaan `/chat/completions`-rajapintaan omalla perusosoitteella / avaimella / mallilla. Tekoälyvideotiivistelmä ja tekoälykäännös käyttävät edelleen **täysin erillisiä** rajapintoja ja asetuksia, ja molemmat ovat yhden **»Tekoälyominaisuudet»**-sivun alla.
- **Yksi kieliluettelo, molemmat moottorit.** Kohdekieliluetteloa ei jaeta moottorittain — sama luettelo tarjotaan kumman tahansa moottorin kanssa. Se yhdistää bilibilin virallisen mallin **151 kieltä** **7:een lisäkieleen, joita se ei kata** — perinteinen kiina, wu sekä yksinkertaistettuna että perinteisenä, Taiwanin hokkien sekä zhuang, Tâi-gí, ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ. Alue- ja kirjoitusjärjestelmämuunnelmat pidetään **erillisinä luettelokohteina** yhdistämisen sijaan — marokkolainen / egyptiläinen / najdi / levanttiinarabia ovat kukin oma valintansa, samoin kyrillinen vastaan latinalainen serbia, usbekki ja urdu.
- **Rehellisyys kattavuudesta.** Virallisen luettelon kielet kattaa bilibilin malli. Sen ulkopuoliset muutamat — perinteinen kiina, yksinkertaistettu ja perinteinen wu, Taiwanin hokkien sekä zhuang, Tâi-gí — näkyvät silti luettelossa, sellaisinaan merkittyinä, jotta näet yhdellä silmäyksellä, että parempi tulos voi vaatia oman mallisi.
- **Käännä kerran, sitten se pysyy.** Jokainen lähdeteksti käännetään **täsmälleen kerran**; tulos tallennetaan paikallisesti eikä sitä **koskaan käännetä uudelleen**, kun avaat näytön uudestaan — sama periaate kuin virallisessa asiakasohjelmassa, vakaiden, ennustettavien käännösten vuoksi.
- **Alkuperäinen ⇄ Käännös -vaihto jokaisesta kommentista** (pieni kuvake, ei kiinankielinen sana). `@maininnat / [emoji] / #aiheet# / linkit` säilytetään tokeneina, ja **hyperlinkkejä sisältävät kommentit käännetään linkin pysyessä napsautettavana**.
- **Danmakun (弹幕) käännös** — oma kytkin soittimen oikeassa yläkulmassa olevassa ohjausrivissä, **poissa päältä oletuksena** ja vahvistuksen takana, jonka oma teksti on käännetty. Kun se on käytössä, toistokohtaa edeltävät danmakut käännetään etukäteen **n. 15 sekunnin erissä** (keskelle siirtyminen käsitellään oikein, ei alusta alkaen), joten käännös on yleensä valmiina kun se vierii ruutuun.
- **Ajattelutilan kytkin** (`enable_thinking`) laadun ja nopeuden valintaan, sekä **»testikäännös»**- ja **välimuistin tyhjennys** -painikkeet asetuksissa.
- **Nopea kielen vaihto**: eräpyynnöt rajatulla rinnakkaisuudella pysyvää välimuistia vasten; kielen vaihto pakottaa nykyisen näytön rakennettavaksi uudelleen kerran, joten et jää tuijottamaan kääntämätöntä tekstiä. Tekoälykäännöksen sammuttaminen palauttaa koko käyttöliittymän alkuperäiseen tekstiin eikä lähetä yhtään pyyntöä.
- **Aloitusopas ensimmäisellä käynnistyksellä.** Kun avaat sovelluksen ensimmäisen kerran, englanninkielinen valintaikkuna tarjoaa käännöksen käyttöönottoa. Hyväksyminen ottaa käännöksen käyttöön, valitsee sisäänrakennetun mallin, avaa tekoälyasetussivun ja kysyy heti, mitä kieltä haluat — joten uusi käyttäjä pääsee asennuksesta käännettyyn sovellukseen kahdella napautuksella.
- **Toisto, joka toimii koko maailmassa.** PiliBabel valitsee ulkomaisen reunapalvelimen (globaali **Akamai**, `mirror*ov`, `cn-hk-eq-bcache`), jonka bilibilin maantieteellisesti reititetty `playurl` jo tarjoaa, kiinnittymisen sijaan mantereen solmuun (Aliyun/Shenzhen) — joten Kiinan mantereen ulkopuoliset käyttäjät eivät enää jää jumiin (»ääni jatkaa soittamista, video jäätyy»). Voit silti kiinnittää CDN:n manuaalisesti asetuksista.
- **»Teema ja väri» -sivu Material You -tyyliin.** Vaalea / tumma / seuraa järjestelmää valitaan **kolmesta reaaliaikaisesta esikatselukortista** — jokainen piirtää pienoismallin oikeasta käyttöliittymästä täsmälleen niillä väreillä, jotka tila käyttäisi (»seuraa järjestelmää» -kortti on jaettu vinosti, vaalea tumman päällä). Niiden alla: **dynaaminen väri** (järjestelmän taustakuvasta, kun laite tukee sitä), **korkeakontrastinen tumma** (aidon mustat pinnat, silmäystävällisempi yöllä) ja **aina tumma soitin**. Väripuoli säilyttää täyden FlexScheme-paletin — **19 siemenväriä** plus erillinen **»palettityyli»**, joka päättää, miten jokainen säiliöväri johdetaan siemenestä riippumatta siitä, minkä siemenen valitset.
- **LXGW WenKai tulee sovelluksen mukana.** Fontti **LXGW WenKai (霞鹜文楷)** on **pakattu mukaan ja asetettu oletukseksi** — lämmin, erittäin luettava kiinalainen fontti, joka sinulla on heti asennuksesta, sen sijaan että etsisit sitä valitsimesta. Se koskee koko käyttöliittymää *ja* danmakua. Voit silti vaihtaa takaisin järjestelmäfonttiin, valita minkä tahansa asennetun järjestelmäfontin tai tuoda oman `.ttf` / `.otf` / `.ttc` -tiedostosi; aiemmin erikseen valitsemasi fontti säilyy päivityksen yli. Paino ja koko pysyvät säädettävissä kuten ennenkin.

## Offline-äänivälimuisti ja lataus paikalliseen kansioon (vain PiliBabelissa)

Kaksi kykyä, joita ylävirran PiliNaralla / PiliPlusella ei ole — molemmat tähtäävät siihen, että omistaisit mediasi oikeasti offline-tilassa.

### Tallenna ääni välimuistiin (vain äänen offline-välimuisti)

- **Raita, ei video.** Kohta *Tallenna ääni välimuistiin* on heti kohdan *Tallenna video välimuistiin* alla videosivun valikossa, sekä oma äänivälimuistipainike kuuntelusivun yläpalkissa.
- **Valitse laatutaso.** Hi-Res häviötön, Dolby Atmos, 192K, 132K tai 64K — sama valmis luettelo, jota videolaadun valitsin käyttää.
- **Alkuperäinen kontti, ei uudelleenkoodausta.** Tiedosto kirjoitetaan täsmälleen niin kuin CDN sen toimittaa: `m4a`, `mp3`, `flac`, `wav`, `aac` tai `ogg`.
- **Oma moduulinsa.** Välimuistisivu on jaettu *Välimuistissa oleviin videoihin* / *Välimuistissa olevaan ääneen* ja se muistaa, kummassa moduulissa olit viimeksi.
- Välimuistissa olevan äänikohdan napauttaminen avaa äänisoittimen heti; kohteet voi poistaa yksitellen tai joukkona.

### Lataa paikalliseen kansioon

- **Oma valikkokohtansa.** *Lataa paikalliseen kansioon* on erillinen kohta videosivun valikossa, heti kohdan *Tallenna ääni välimuistiin* alla — välimuistiin tallentaminen sovelluksessa ja kansioon tallentaminen ovat kaksi eri toimintoa.
- **Lataa video tai lataa ääni.** Kohta kysyy ensin kumpaa, sitten laatutasoa (videolaadun / äänilaadun valitsin).
- **Kansiosi, sääntösi.** Valitse mikä tahansa kansio järjestelmän tiedostonhallinnan kautta (Asetukset → *Lataa paikalliseen kansioon*) ja vaihda tai tyhjennä se milloin tahansa. Jos et ole vielä valinnut, kansiovalitsin avautuu heti paikallaan.
- **Suoraan toistettavat tiedostot.** Video noudetaan yhtenä muxattuna virtana (`fnval=1`), joten levylle päättyvä tiedosto on tavallinen MP4, jonka voi antaa mille tahansa soittimelle — ei sivuvirtoja ommeltavaksi yhteen.
- **Ääni säilyttää alkuperäisen muotonsa** — ei uudelleenkoodausta, aivan kuten sovelluksen välimuistissa.
- Tiedostot nimetään videon otsikon mukaan eivätkä ne koskaan ylikirjoita olemassa olevaa latausta.

## Kaksi käännösmoottoria

| | Sisäänrakennettu (oletus) | Oma API |
|---|---|---|
| Malli | bilibilin **Index-Translate-35B-A3B** | mikä tahansa OpenAI-yhteensopiva |
| Rajapinta | `index-translate.bilibili.com/v1` | oma perusosoitteesi |
| API-avain | **ei tarvita** | sinun |
| Kustannus | ilmainen | mitä palveluntarjoajasi veloittaa |
| Pyynnöt | yksi teksti per pyyntö | erissä (≤ 16 per pyyntö) |
| Lisäkielet | — | kaikki kielet, joita mallisi osaa |

**Miksi yksi pyyntö kerrallaan sisäänrakennetulle moottorille.** Index-Translate on käännöksiin *erikoistunut*, ja sen tekijöiden dokumentoima kutsutapa on yhden kohteen malli (»käännä seuraava teksti kielelle X, tulosta vain käännös»). PiliBabel lähettää siksi tällä moottorilla yhden tekstin per pyyntö numeroidun luettelon/JSON-taulukon eräkehotteen sijaan, jota se käyttää oma-API-asetuksissa. Rajapinta on ilmainen, joten erätuloksen uhkapelistä ei ole hyötyä — tämä on tietoinen vaihto muutamaan ylimääräiseen pyyntöön vastineeksi paljon pienemmästä vikamahdollisuudesta.

**Päivitys versiosta 0.3.x.** Omat API-asetuksesi — perusosoite, avain ja malli — **jäävät täsmälleen siten kuin ne määritit**. Moottorin valinta saa vain oletukseksi sisäänrakennetun mallin, joten päivityksen jälkeisellä ensimmäisellä käynnistyksellä olet bilibilin ilmaisella mallilla; avaa *Asetukset → AI → Tekoälyominaisuudet → käännösmoottori* ja vaihda takaisin *Oma API* -valintaan palataksesi heti entisiin asetuksiisi.

## Miten tekoälykäyttöliittymäkäännös toimii (tekninen)

Repossa **ei ole i18n / ARB -resurssikerrosta** — käyttöliittymätekstit ovat kovakoodattua kiinaa. Sen sijaan että jokainen widget kirjoitettaisiin uudelleen, PiliBabel lisää päälle ohuen käännöskerroksen:

1. **Globaali hakuwrapperi.** `lib/services/ui_translate/` paljastaa ylätason `uiTx(String src)`-funktion. Widget-teksti, joka ennen oli `Text('中文')`, tulee muotoon `Text(uiTx('中文'))`. Skriptattu **codemod** lisäsi tämän koko projektiin (`tool/ui_translate_*.py`) — noin **223 tiedostoa / ~1 650+ tekstiä** — pudottaen automaattisesti nyt pätemättömän `const`-avainsanan tarvittaessa (mukaan lukien geneeriset tyypit kuten `const X<T>(...)` ja pisteelliset nimet kuten `const Positioned.fill(...)`, ja muuntaen `static const`-lista/map-esittelyt muotoon `static final`).
2. **`GetxService`-ydin** (`ui_translate_service.dart`):
   - pysyvä **lähde → käännös** -välimuisti (GetStoragen tukemana), joten jokainen teksti käännetään kerran ja käytetään uudelleen ikuisesti;
   - `tx()` lukee ensin `RxInt revision`-arvon ja päättää sitten: jos pois käytöstä → palauta alkuperäinen; jos kohde on **yksinkertaistettu kiina (`zh-CN`)**, palauta alkuperäinen ilman API-pyyntöä (Bilibilin lähdesisältö on lähes kokonaan yksinkertaistettua kiinaa). Jokainen muu kohde — mukaan lukien perinteinen kiina, kantonin kiina, wu/shanghainkiina ja hokkien/min nan — menee määritetyn moottorin läpi; pelkkä kuuluminen kiinalaisperheeseen ei ohita käännöstä. Tämän jälkeen palvellaan välimuistista tai **asetetaan jonoon**;
   - jonotetut tekstit huuhtelee **työläispooli** **paloittain vaiheittain soveltaen** (jokainen palautettu pala kasvattaa `revision`-arvoa, jolloin teksti päivittyy vähitellen), ja tulokset **tallennetaan pysyvästi** (drosselloituna). Eräkoko ja rinnakkaisuus seuraavat moottoria: **1 per pyyntö** sisäänrakennetulla mallilla, **≤ 16 ja ≤ 10 lentossa** omalla API:lla.
3. **Moottorin selvitys.** `TranslateProvider` (`builtin` / `custom`) päättää, mitä URL:ää, avainta ja mallia kuljetus käyttää; muuten molemmat moottorit jakavat yhden koodipolun ja yhden kieliluettelon, joten moottorin vaihtaminen on yksi asetus eikä koskaan eri ominaisuusjoukko.
4. **Kuljetus** käyttää uudelleen samaa varmennettua **striimauskanavaa** kuin tekoälyvideotiivistelmä — `AiChatService.streamChat` → `{base}/chat/completions` arvolla `stream: true` (yhteensopiva sellaisten yhdyskäytävien kanssa, jotka tukevat vain striimausta) — laajennettuna niin, että käännös voi käyttää **omia** `apiUrl` / `apiKey` / `model` -arvojaan ja `enable_thinking`-lippua. Muutos on **taaksepäin yhteensopiva**, joten videotiivistelmä jatkaa muuttumattomana.
5. **Interpoloidut lauseet** käyttävät `uiTxP(template, args)`-funktiota: kokonainen lause `{0}`/`{1}`-paikkamerkeillä käännetään yhtenä vakaana avaimena (kehote pyytää mallia säilyttämään paikkamerkit), minkä jälkeen arvot sijoitetaan takaisin — joten `"共 {0} 条"`-tyyppiset tekstit käännetään ilman dynaamisten osien rikkomista.
6. **Kielitaulukko** (`app_language.dart`): jokainen `AppLanguage` kantaa näytettävän autonyymin, `toModel`-kehotetekstin, joka koodaa kirjoitus- ja aluekäytännöt, ja lipun siitä, kattaako bilibilin virallinen luettelo sen. Kirjoitusjärjestelmäsäännöt (yksinkertaistettu vastaan perinteinen sekä murresääntökehotteet) saavuttavat mallin vain kehotteen kautta, ja deterministinen normalisointikierros asiakasohjelmassa korjaa irralliset merkit jälkeenpäin.
7. **Kommentit** menevät `uiTxComment(text, id)`-funktion läpi pitäen `@ / [emoji] / #aihe# / linkki` ehjinä tokeneina; linkkejä kantavat rikastekstiosat käännetään säilyttäen linkkien tunnistus, ja kommenttikohtainen id-joukko ohjaa Alkuperäinen ⇄ Käännös -vaihtoa.
8. **Danmaku** (`danmaku/view.dart`): kun sen kytkin on päällä, sijaintikuuntelija kävelee välin `[playhead, playhead + 15s]` sekunnin askelin ja esilataa `uiTx()`-funktion jokaisen danmakun sisällöllä, joten kohteet käännetään ennen ruutuun pääsyään; käyttöönotto tyhjentää kangaspinnan ja piirtää sen uudelleen.
9. **Tallennusavaimet**: `uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`. **Asetuskäyttöliittymä**: yksi ensimmäisen tason »Tekoälyominaisuudet»-sivu (`lib/pages/setting/ui_translate/`) erillisillä lohkoilla tekoälyvideotiivistelmälle ja tekoälykäännökselle.

**Maailmanlaajuinen CDN (`VideoUtils.getCdnUrl`).** Striimi-URL:t on allekirjoitettu, ja URL:n isäntänimen uudelleenkirjoitus johtaa 403-hylkäykseen — joten toisto ei koskaan kirjoita isäntiä uudelleen. PiliBabel palauttaa maantieteellisesti reititetyn URL:n, jonka bilibili antaa asiakkaan IP-osoitteelle, ja jos ehdokasluettelossa on jo ulkomainen reuna (`*.akamaized.net`, `mirror(cos|ali|hw)ov`, `cn-hk-eq-bcache`), sitä suositaan. Lataukset, joissa isännän vaihto on turvallista, suosivat lisäksi globaalia Akamai-reunaa ja siirtyvät seuraavaan allekirjoitettuun ehdokkaaseen, kun linja juuttuu tai hylkää jatkon. `/v/resource`-muotoiset raaka P2P-linkit palaavat yhä olemassa olevaan välitykseen 404-virheiden välttämiseksi.

**Suunnittelukompromissit / tunnetut rajoitukset.** Koska tekstit kääritään paikoilleen resursseihin poimimisen sijaan, muutamat `Text`-ulkoiset tekstiparametrit ja osa rikastekstiosista täytetään yhä vaiheittain. Tekstejä, jotka toimivat samalla **logiikka-avaimina** (verrattuna `==`-operaattorilla, käytetty välilehtien niminä kuten `简介`, tai enum-nimiä kytkimissä), **ei** kääretä raa'asti tarkoituksella, jotta toiminta ei rikkoutuisi. Danmakukäännös on parhaan yrityksen toteutus vierivällä kangaspinnalla — erittäin tiheän danmakun alla saatat hetken nähdä alkuperäisen ennen käännöksen saapumista. Kääntäminen vaatii verkon; ilman sitä ei-kiinalaiset kohteet eivät yksinkertaisesti astu voimaan. Sisäänrakennettu rajapinta on bilibilin ylläpitämä ilmainen julkinen palvelu — jos sille asetetaan rajoitus tai se on poissa käytöstä, sovellus kertoo sen, ja voit vaihtaa omaan API:ysi.

## Kääntäminen ja varmentaminen

Sovellus käännetään paikatulla Flutter SDK:lla sekä paikatuilla `material_ui` / `cupertino_ui`-paketeilla `lib/scripts/patch.ps1`- ja `lib/scripts/build.ps1`-skripteillä (täsmälleen kuten PiliNara / PiliPlus). GitHub Actions tuottaa **debug-APK**:n jokaisesta pushista (`.github/workflows/ui-translate-debug.yml`), ja **tunnisteen `v*` julkaisu rakentaa ja julkaisee automaattisesti Android-, Windows- ja Linux**-artefaktit (`.github/workflows/release.yml`, `win_x64.yml`, `linux_x64.yml`).

<br/>

## Alustat
- [x] Android
- [ ] iOS
- [ ] Pad
- [x] Windows
- [x] Linux

PiliBabel toimittaa **Android (APK) -, Windows- ja Linux**-versiot Releases-sivulta; iOS/Pad-versioita ei ole vielä paketoitu tässä forkissa.

<br/>

## Lataus

Nouda versio **Releases**-sivulta tai kloonaa repo ja käännä se paikallisesti.

### Arch Linux

Kiitos [@nlsdt](https://github.com/nlsdt) pakkauksesta (PiliNaran resepti pätee myös PiliBabeliin).

```bash
sudo pacman -S pilinara      # Arch Linux CN -varaston kautta
paru -S pilinara-bin         # tai AUR:sta: pilinara-bin (esirakennettu) / pilinara (lähdekoodi)
```

<br/>

## Muutoshistoria: 2.6.x → 3.10.18

- **2.6.x** — äänen välimuisti (erilliset moduulit videolle ja äänelle, viimeisin valinta muistetaan, sisäänkäynnit videon sivulla, pelkän äänen sivulla ja soittimessa; alkuperäinen muoto säilyy; laatu valittavissa) ja lataus laitteelle (oma valikkokohta: ensin video/ääni, sitten laatu; ilman asetettua kansiota avautuu järjestelmän tiedostovalitsin).

- **3.0.x–3.1.0** — itsensä korjaava verkko ulkomailla: isäntäkohtainen kunto ja vaihto ensisijaisen ja varayhteyden välillä, DNS-selvitys välimuistilla, yhteyksien esilämmitys, jäähdytys riskivalvonnan (412) jälkeen, alueen tunnistus ja manuaalinen valinta, CDN-nopeustesti jaettuna API-kerroksen kanssa; soittimen eteenpäinpuskuri mukautuu videoraidan bittinopeuteen.

- **3.2.0–3.3.3** — virallisen sovelluksen tyylinen verkkoalus: pyynnön sormenjälki (buvid/fp/session_id/env), gRPC-isäntien vikasieto, uudelleenyrityksen sieppaaja, isäntäkohtainen samanaikaisten pyyntöjen raja, ensimmäisen syötteen esilataus kylmäkäynnistyksessä, viralliset syötetapahtuman parametrit, CDN-ehdokkaiden järjestys ulkomaisin varavaihtoehdoin; toisen sivun esilataus, rajoitettu kansikuvien esilatausjono, toistourl-osoitteiden esilataus; sen jälkeen dynamiikan (P3) gRPC-piirto sekä korjaukset: äänisivun puskurin keston käännösvirhe ja kommenttien esilatauksen tyyppivirhe, jonka vuoksi jokainen uusi yritys epäonnistui heti.

- **3.3.4** — dynamiikkakortit maksullisille julkaisuille, minisovelluksille, aihekokoelmille ja tilauksille; kotisivun ensimmäisen näkymän kansikuvien puuttuminen korjattu; PiliNaran muutokset otettu mukaan (tilapalkki, latauksen jatkaminen prosessin sulkemisen jälkeen, media-kit-päivitys, mustan videon kierto Waylandissa, äänenlaadun valinta välimuistiin tallennettaessa); AI-käännösten tarkastus kaikelle 3.0.5:n jälkeen lisätylle käyttöliittymätekstille; tämä historia.

- **3.3.x — pitkä häntä.** Dynaamiset (P3) gRPC-renderöintinä sekä dynaamisuutiskortit latauksille, minisovelluksille, aihekokonaisuuksille ja tilauksille; etusivun ensimmäisen ruudun kansikuvat korjattu; yhdistäminen PiliNaraan (musta tilarivi, latauksen jatkaminen prosessin tapon jälkeen, media-kit-päivitys, Waylandin mustan videon kierto); sitten viimeistelykierros, joka rakensi kuvaohjelmistoputken uudelleen suoraksi yhteydeksi (korjaa sekä ”kannet vaativat vetämisen päivittääkseen” että laajan tietokatkoksen), siirsi tietopyynnöt oletuksena suoriin yhteyksiin, ohjasi äänen ja videon moniyhteyksiseen segmentoituun välityspalvelimeen, rajoitti kelaamisen odotuksen 600 ms:iin ja palautti ”näytä koko otsikko” -asetuksen toiminnan ruutukohtaisesti.

- **3.4.0 — katsaus.** Analyysiohjelma vietiin **0 virheeseen / 0 varoitukseen**, kaikkiin 44 kieliseen README:hen lisättiin huomautus tekoälykäännöksestä ja jäljellä oleva työlista sekä tunnetut erot viralliseen sovellukseen kirjattiin `docs/`-kansioon.

- **3.5.0–3.10.18 — terminologia, käännös, tekstitys, viimeistely ja soittimen korjaukset.** Sanasto kasvoi **19 taulukkoon viidellä kielellä** (12 peliä sekä hololive, NIJISANJI ja THE iDOLM@STER, Silver Palace, Petit Planet Honkai: Nexus Anima, Azur Promilia, yli 20 100 termiä) ja oppi ratkaisemaan lyhyet nimet, moniosaisen nimen jokaisen osan ja lauseen sisäiset termit, taulukkokohtaisella kytkimellä. Lisäksi: virallinen tekoälyääniraita seuraa käyttöliittymän kieltä, hakusivun trendit käännetään ja näytetään kahdella rivillä, päivitysikkuna luetaan tavallisena tekstinä raa’an Markdownin sijaan ja käännetään ensin, joten se ei koskaan avaudu kiinaksi, sanastotaulukoiden automaattinen päivitystarkistus, ja tekoälykäännöksen päällä ollessa esiintynyt takeltelu on poissa. Versiossa 3.6.3 tullut kaatuminen (tekoälykäännös saattoi jättää sivut tyhjiksi ja sulkea sovelluksen) on korjattu versiossa 3.6.4. Versiossa 3.6.5 upotettu termi ei enää estä muun kappaleen kääntämistä, sanastonäkymä seuraa sovelluksen teemaa, taulukot ovat oletuksena päällä ja sovelluksen ilmoittama versio vastaa julkaisutunnistetta. 3.6.6 korjaa sukunimen osien laajenemisen koko nimeksi, palauttaa sanastonäkymän teeman seuraamisen (kytkimet toimivat) ja antaa virallisten nimien ohittaa vanhentuneet välimuistikäännökset; 3.6.7 korjaa laskurin, joka jäi arvoon 14/15 kaikkien kytkimien ollessa päällä, ja kolmen taulukon väärät näytetyt luvut (Reverse: 1999 ei sisältänyt yhtään merkintää). 3.6.8 lisää tekoälyllä tehtävän tekstityskäännöksen: kiinankieliset tekstitykset käännetään kontekstin huomioivina paloina, reaaliaikaisella puskuroinnilla, raitakohtaisella hallinnalla, offline-vietnamilaisella sanakirjalla ja valinnaisella välityspalvelinreitityksellä (lahjoittanut [saukhoai](https://github.com/saukhoai) [PR #2](https://github.com/SiqYin/PiliBabel/pull/2):n kautta). 3.6.9 viimeistelee tekstityspainikkeen koon, lisää ensimmäisen käynnistyksen automaattiset asetukset järjestelmän kielen tunnistuksella, kääntää soittopalkin segmenttitiedot, seuraa ääniraidan valintaa kielen vaihtuessa ja korjaa kääntämättömät toimintailmoitukset. 3.7.0 lisää HiRes-äänimerkin soittopalkkiin, korjaa äänisoittimen kelaus- ja uudelleenavausvirheet, havaitsee ääniraidan katoamisen automaattisesti ja palauttaa sen häviöttömästi sekä korjaa videon edistymispalkin välkkymisen kelauksen aikana. 3.7.1 muuttaa kansikuvan tekstityspainikkeen pelkäksi kuvakkeeksi, joka on samankokoinen kansikuvan käännöspainikkeen kanssa ja sijaitsee sen yläpuolella, selittää molemmat painikkeet kerran ensikäynnistyksellä, aloittaa tekstitysten esikäännöksen heti videon avautuessa eikä enää ilmoita «ei tekstitystä / ei kirjautunut» -tilaa virheenä. 3.7.2 korjaa virheen, jonka takia tekstitysten käännös ei koskaan valmistunut: yksittäisen lähteen kanssa samanlaisen rivin hylkäämisen sijaan tarkistetaan koko lohko (kiinan kieliperhe on vapautettu), eräpyyntö palaa rivikohtaiseen käännökseen virheen sattuessa, vialliset aikaleimat hylätään, jumittunut työ pysähtyy ja kertoo todellisen syyn, ja sekä onnistumisesta että epäonnistumisesta ilmoitetaan; myös «ei kirjautunut» käännetään nyt. 3.7.3 käy läpi koko tekstitysketjun: anime jakaa nyt saman tunnisteen taustatyön ja soittimen välillä, joten valmis käännös todella löytyy ja «poista käännös» todella poistaa; kaksoisnapautus ei voi enää muuttaa onnistumista virheeksi; ladatut raidat kantavat täyden kohdekielikoodin, joten vaihto yksinkertaistetun, perinteisen kiinan, kantonin ja wun välillä ei enää näytä väärää kirjoitusasua; järjestyksestä poikkeavat ajoitukset lajitellaan ennen siivousta, tyhjää raitaa ei enää lasketa onnistuneeksi lataukseksi, japania ja koreaa ei enää tuomita kääntämättömiksi, usean osan tila kootaan eikä ylikirjoiteta, ja kaikki tekstityksen palautteet esiladataan. 3.7.4 korjaa tekstitysten välimuistipainikkeen, joka saattoi pyöriä ikuisesti: eräajot päättyvät aina (osa ilman tekstityksiä ei enää jumita koko joukkoa), sama jakso eri sisäänkäynneiltä avattuna ei käänny kahdesti eikä jää löytymättä, valmis- ja virheilmoitukset tulevat aina perille, vietnaminkieliset raitanimet eivät enää vilahda ensin kiinaksi, tekstitysten lataus kokeilee myös v2-osoitetta, eikä vaurioitunutta käännöstä koskaan kopioida offline-videoihin. 3.7.5 saa danmaku-käännöksen todella toimimaan: kokonaiset segmentit esikäännetään eränä, joten kommentit näkyvät jo käännettyinä; käännösjono ei enää nälännyttiä juuri päivitettyjä otsikoita esilämmitettyjen tekstien taakse; kansipainikkeen edistysrengas muuttuu merkiksi heti täyttyessään ja on luettavampi latauksen aikana; vanhat käännösraidat, joissa on vain kielitunnus, palautetaan uudelleenkääntämisen sijaan; ja release-notes-arkisto on jälleen täydellinen. 3.7.6 yhdistää kansien kahden painikkeen edistymisrenkaat: molemmat käyttävät nyt samaa 17 pikselin määrättyä edistymisrengasta, joka täyttyy myötäpäivään nollasta jatkaen sen sijaan, että se pyörii loputtomiin; lisäksi korjattiin virhe, jossa eräajot (kokoelma/moniosaiset) törmäsivät valitun osan tilarekijän kanssa – nyt kyseinen osa alkaa oikeasti kääntyä ja erä voidaan päättää. 3.7.7 muuttaa kansipainikkeet kolmen painikkeen sarakkeeksi — danmaku, tekstitys ja käännös: jokainen painike on pieni levossa, kasvaa latauksen ajaksi ja palautuu pieneen vihreällä ruksilla, ja sarake siirtyy sulavasti kun toinen kasvaa; kannan rengas näyttää nyt todellisen latauksen edistymisen; danmakun esikääntäminen saa oman painikkeen, joka hakee kaikki osat etukäteen ja kääntää erissä; ja lataajien nimet käyttävät aina sanaluettelon pitkää muotoa kun taas otsikot ja kommentit säilyttävät lyhyen — スターレイル saa myös oman lyhyen muotonsa スタレ. 3.7.8 jatkaa vauhtia: ensimmäisen käynnistyksen intro selittää nyt kaikki kolme kansipainiketta (danmaku, tekstitys ja käännös); videon avaaminen käynnistää danmakun esikäännön automaattisesti tekstityksen rinnalla; danmakun esikääntö siirtyy samaan rinnakkaiseen worker-pooliin kuin tekstitys, yhtä nopeana; ja kannan tunnistuspyynnöt sarjallistetaan klikkausjärjestyksessä automaattisilla uudelleenyrityksillä yhdyskäytävän aikakatkaisuissa — useiden kansien painaminen peräkkäin ei enää riko ensimmäisiä ja 504 parantuu itsestään. 3.7.9 lisää oikealta vasemmalle -peilauksen: kun käyttöliittymän kieli kirjoitetaan oikealta vasemmalle (arabia, heprea, uiguuri ja muut arabian/heprean kirjaimiston variantit), navigaatio, listat, tasaus ja välistykset peilautuvat automaattisesti; kuvia ja videosisältöä ei koskaan käännetä — soittimen aikajana pysyy vasemmalta oikealle. Myös käännöspainikesarake ja merkit vaihtavat puolta lukusuunnan mukaan. 3.7.10 lisää oikealta vasemmalle -peilauksen: kun käyttöliittymän kieli kirjoitetaan oikealta vasemmalle (arabia, heprea, uiguuri ja muut arabian/heprean kirjaimiston variantit), navigaatio, listat, tasaus ja välistykset peilautuvat automaattisesti; kuvia ja videosisältöä ei koskaan käännetä — soittimen aikajana pysyy vasemmalta oikealle. Myös käännöspainikesarake ja merkit vaihtavat puolta lukusuunnan mukaan. 3.7.11 järjestää kolme kansipainiketta vaakasuoraan pystysuoran sijaan — käännös kulmassa ankkuroituna, sitten tekstitys, sitten danmaku — sama kasvu/palautusanimaatio ja työntösovitus nyt rivin suuntaisesti; RTL-peilaus seuraa lukusuuntaa. 3.7.12 lisää peruuta/kumoa kolmelle kansipainikkeelle: painikkeen napautus latauksen aikana pysäyttää työn, tyhjää kaiken välimuistiin tallennetun ja palauttaa painikkeen; valmiin (vihreä ruksin) voi myös peruuttaa ja tyhjentää sen välimuistin — myös onnistunut työ voidaan aina kumota. 3.7.12→3.8.0: danmaku vaihtavat paikallaan käännökseensä — jos käännös ei ollut valmis ilmestyessä, teksti vaihtuu automaattisesti sen saapuessa ilman toiston uudelleenkäynnistystä. Kolme kansipainiketta on nyt vaakarivissä (käännös, tekstitys, danmaku), ensimmäisen käynnistyksen intro kuvaa ne vasemmalta-oikealle, ja canvas_danmaku-renderöijä on otettu repoon paikallista vaihtoa varten. 3.7.12→3.8.1 päättyy 3.7-aikakausi: tekstitys vahvistettu päästä päähän, danmaku esikäännetty paikallisella vaihdolla, kannan tunnistus peruutettavissa, RTL-peilaus sulavalla flip-siirtymällä — ja kaikki kielet löytyvät nyt omalla tai englanninkielisellä nimellä (myös uiguuri). 3.8.2 tekee suunnanvaihdosta turvallisen ja hausta saumattoman: peilauksen flip-siirtymä ei enää mustaa näyttöä — näkymä kääntyy kyljelleen, vaihtaa suunnan paikallaan ja avautuu uudelleen; vanha, navigaattorin kahdesti asentanut toteutus on korvattu. Kielivalitsin poistaa lisäksi näkymättömät ohjausmerkit liitetystä tekstistä, mukauttaa hakukentän suunnan kirjoitettuun ja päivittää tulokset reaaliajassa — ilman Enteriä. 3.8.3 palauttaa brändikuvakkeen sinne missä se oli tyhjentynyt: dynamiikkojen ”kaikki lataajat” -avatar ja tallennuspaneelin logo näyttävät jälleen oikean värikuvakkeen entisen yksivärisen kiekon sijaan, joka jäi jäljelle kun vanha ääriviivakuva korvattiin täydellä liukuvärikuvalla. 3.8.4 yhdistää saukhoain myöntämät vahvistukset: käännösproxyreitin odotus saa nyt aikakatkaisun 60 sekunnissa ja hylätyt jonottajat eivät voi enää varastaa vapautettuja paikkoja; uusi kytkin (oletuksena päällä) määrittää, saako toisto pysähtyä, kun reaaliaikaisten tekstitysten puskuri jää jälkeen, ja toisto jatkuu aina, kun tekstitystehtävä luovuttaa; vielä yksitoista kiinteää UI-tekstiä saivat offline-vietnamankieliset käännökset. 3.8.5 aloittaa tekstityksen kääntämisen siitä hetkestä, josta toisto todella alkaa: pitkän videon jatkaminen ei enää vaadi kaiken sitä edeltävän kääntämistä, ja 0:00:sta aloittaminen säilyy ennallaan. 3.8.6 saa HiRes-merkin soittopalkissa viimein todella näkyviin: se luki aiemmin tavallista kenttää reaktiivisen lohkon sisällä, minkä GetX hylkää suoraan, joten sitä ei ollut koskaan renderöity 3.7.0:n jälkeen; nyt se on segmenttitietojen vasemmalla puolella, piiloutuu kun videolla ei ole HiRes-raitaa, syttyy HiRes-äänen soidessa ja sitä voi napauttaa vaihtaakseen HiResin ja parhaan ei-HiRes-raidan välillä. 3.8.7 — Tâi-gí. 3.8.8 korjaa kielikenttään — lista suodattaa nyt heti kirjoittaessa, Enter-näppäintä ei tarvita — ja lisää kaksi kytkintä, joilla voit hallita automaattista tekstityksen ja danmaku-kääntämistä avatessa videon (molemmat oletuksena päällä). 3.8.9 viimeistelee kaksi automaattisen kääntämisen kytkintä (kun ne suljetaan, kaikki automaattinen tekstitysten ja danmaku-käännökset todella pysähtyvät), erottaa käännösvälimuistit kielittäin ja nopeuttaa danmaku-kääntämistä. (3.8.10, 3.8.11, 3.8.12) (3.8.10, 3.8.11, 3.8.12, 3.8.13) Versioissa 3.8.12 / 3.8.13 / 3.8.14 / 3.9.0 / 3.9.1 siirrettiin PiliNaran ominaisuuksia: `#tag`-haku, sivupalkin tunnisteiden piilotus, rullan äänenvoimakkuus, av-numero, jumpscare-osiot, jatkuva kelaus taakse, videon kierto, SuperChatin läpinäkyvyys, AI-chatin keskeytys ja osiopaneeli. **3.9.2 / 3.9.3** kasvattaa sisäänrakennettua sanastoa 11 742:sta 19 482:een merkintään (Genshin 5 788, Star Rail 2 823, ZZZ 1 815, Wuthering Waves 1 443), lisää pelien nimet kaikkiin 15 tauluun (异环 on japaniksi nyt NTE) ja antaa jokaiselle uudelle taululle pitkän ja lyhyen muodon. 3.9.4 saa äänisoittimen latauskuvakkeen tekemään sen, mitä se lupaa: aiemmin se avasi sovelluksen sisäisen välimuistin, joka kirjoittaa sovelluksen omaan tallennustilaan, josta tiedostoja ei löydy omista kansioista. Nyt ääni tallennetaan valitsemaasi latauskansioon, ja vanha välimuistikohta jää ⋮-valikkoon, molemmissa alaotsikko kertoo mihin tiedosto päätyy. 3.9.5 tekee kaikista hakukentistä yhteensopivia sekä yksinkertaistetun että perinteisen kiinan kanssa: hakusanat haetaan automaattisesti molemmissa kirjoitusmuodoissa ja tulokset yhdistetään (mukaan lukien korvaavat muodot merkeille, joilla on useita vaihtoehtoja, kuten 發/髮 ja 幹/乾). Myös hakukentät, jotka ohittivat AI-käännöksen — suoratoisto, UP-profiili, kommentit, aiheet, @maininnat, latauslista, asetukset, musiikkivideolista — on nyt kytketty samaan putkeen. 3.9.6 tekee kaikista aloitusnäytön ulkopuolisista hakukentistä tulokset jo kirjoittaessa (200 ms vaimennus, ei Enteriä) — historia, suosikit, katsotaan myöhemmin, seurattavat, latauslista, suora lähetys, UP-profiili, kommentit, aiheet ja @maininnat. Videon alla oleva segmenttipalkki rivittää nyt pitkät otsikot enintään 3 riviksi oman segmenttinsa sisällä (jos ei mahdu, näytetään ellipsi); kirjasinkoko on vakio ja palkki mukauttaa korkeutensa pienentämättä tekstiä lukukelvottomaksi. 3.9.7 lisää kielenvalitsimen alle valitsimen «noudata järjestelmän kieltä / lukitse valintani»: oletuksena sovellus seuraa nyt järjestelmän kieltä jokaisella käynnistyksellä — jos ne eroavat, ohjattu animaatio vierittää kentän kohdalle, avaa listan ja vaihtaa automaattisesti (se mitä itse napautat, voittaa); palatessasi «noudata»-valintaan tasaus tehdään heti. «Lukitse»-valinnassa ei enää vaihda automaattisesti. Vain ensiasennuksessa näkynyt vanha ohjattu esittely on poistettu ja yhdistetty tähän kulkuun. 3.9.8 korjaa kaksi @masktaon raportoimaa kirjasinasetuksen vikaa (#5, #6) — kiitos ilmoituksesta! Leveiden ikkunoiden kaksisarakkeisessa asettelussa kirjasinsivulla ei ollut lainkaan nollaus/sovita-painikkeita ja muutokset palautuivat hiljaisesti uudelleenkäynnistyksen jälkeen — sama pari on nyt upotetun sivun alareunassa (ja Sovita ei enää sulje koko asetussivua); asetushaku indeksoi vihdoin myös sivutason kohdat (kirjasin, AI-käännös, teema, WebDAV, Tietoja), jotka olivat kokonaan puuttuneet. 3.9.9 tekee kuuntelusivusta videosta riippumattoman: se hakee oman äänivirran ja aloittaa heti kun ääni on valmis, kun taas videon kesken oleva virtapyyntö, tekstitystehtävät ja jumittunut soitin hylätään sivulle tultaessa — lataamaton video ei siis enää vedä ääntä mukanaan. Jos linja ei vastaa, kokeillaan seuraavaa ehdokasosoitetta ja haetaan virta uudelleen, ja kahden jähmettyneen 00:00:n sijaan näytetään ”Ladataan ääntä”. 3.9.10 suurentaa soittimen aikanäytön kovakoodatusta 10:stä 12:een ja saa sen seuraamaan asetusta ”Asetukset → Fontti → Fonttikoko” (aiemmin sen muuttaminen ei vaikuttanut mihinkään). Se tekee myös otsikkorivittömän ikkunan jälleen vedettäväksi: yläreunan läpinäkyvä kaista siirtää ikkunaa (kaksoisklikkaus suurentaa/palauttaa), ja sovelluksen sisäisessä koko näytössä tai työpöydän PiP-tilassa voit vetää jopa itse kuvaa. Kiitos @masktaolle raportista (#7, #8). 3.10.0 synkronoi runsaasti ominaisuuksia ylävirran PiliPlus 2.2.1 / PiliNara -versiosta: danmaku-suodattimen tila ja taukoilmoitus, välimuistiin tallennettujen videoiden danmaku-tiheys, kommentoijien nimien avainsanasuodatus, käänteiset artikkelilistat, ketjukommentit, offline-äänenvoimakkuuden normalisointi, live-katselun trace sekä fanimerkkien hallintasivu ja automaattinen käyttö. Korjaa myös latausjonon laatuvaihdon jälkeen, anonyymin buvidin haun, tyhjien DASH-virtojen kaatumiset, artikkeli-/dynamiikkanavigoinnin ja puuttuvat äänenvoimakkuustiedot latauskohteissa. 3.10.1 lisää kokoruutusoittimen asettelueditorin (vedä säätimiä ylätunnisteen/toimintojen/alan/reunan välillä, piilota ja palauta asennon mukaan), vedettävän paneelisuhteen videosivulle ”Sivusuhde”-merkinnällä, korjaa pystyeditorin turva-alueen ja esikatselukoon, siirtää macOS-kaksoisklikkauksen kokoruudun vasta vahvistetun kaksoisnapautuksen jälkeen ja synkronoi latauspaneelin UI:n sekä dynamic fold_action-viimeistelyn upstreamista. 3.10.2 korjaa käyttöliittymän käännöksen näkymässä ”Koti → Viestit → Saadut tykkäykset”: Uusimmat/Kaikki, ”tykkäsi danmakustani/kommentistani/videostani”, tykkääjän nimimerkki, kommentti-/danmakusisältöni ja videon otsikko sekä ”Tykkäyksen tiedot” -sivun tekstit käännetään nyt. 3.10.3 viimeistelee upstream-synkronoinnin: täydet ketjukommentit sisennettyinä, taita auki/kiinni ja taitettava kommenttilista, käänteinen artikkelisisältö, uudet proto-kentät (ReplyInfo/HotReplyInfo/HotspotCard/FoldCard), yhtenäinen artikkelinavigointi, main ESC-takaisin maybePopilla, danmaku-suodattimen hallintakortti live-asetuksissa, live-tracen käynnistys/pysäytyspalvelu ja migraatio live_dm_block → live_info_by_user. 3.10.4 jakaa live-huoneen ohjaimen yhteentoista mixin-moduuliin (rakenteellinen refaktorointi ilman toimintamuutoksia, n. 1330→554 riviä) ja ohjaa uudet sovelluksen UI-tekstit AI-käännösputkeen. 3.10.5 lisää 'danmaku-määrä'-säätimen kokoruutusoittimen asetteluun, joka näyttää nykyisen osan danmaku-määrän ylätunnisteessa. 3.10.6 korjaa, ettei toistonopeutta voinut muuttaa kuin kerran, sekä CDN-luettelon, jossa kaikki nopeustestit epäonnistuivat ja valittu CDN jätettiin huomiotta tilausvideon toistossa (pätkiminen). Kiitos @masktao raportista. 3.10.7 rajaa etusivun suosituskorttien otsikon enintään kahteen riviin ja tiivistää asettelua webin tapaan. Kiitos @masktao raportista. 3.10.8 palauttaa liittyvien videoiden sivupalkin yhteen sarakkeeseen ja korjaa 'näytä koko otsikko' -asetuksen (kaksi riviä oletuksena, koko kun käytössä). Kiitos @masktao raportista. 3.10.9 lisää 'sulje ikkuna' -painikkeen vasemman navigointipalkin alaosaan, kun järjestelmän otsikkopalkki on piilotettu. Kiitos @masktao ehdotuksesta. 3.10.10 nimeää asetusten varmuuskopiotiedoston uudelleen pilibabel_settings-nimeksi (ei enää piliplus) ja säilyttää vanhojen varmuuskopioiden palautuksen. Kiitos @masktao raportista. 3.10.11 asettaa 'näytä koko otsikko' -asetuksen oletuksen kohdekielen mukaan: kiina (yksinkertaistettu/perinteinen), kantoninkiina, wu (yksinkertaistettu/perinteinen) ja taiwaninhokkien pois (enintään kaksi riviä), muut kielet (ml. Tâi-gí) päälle; painiketta voi aina muuttaa käsin. Kiitos @masktao raportista. 3.10.12 korjaa, että kääntäminen pysähtyy vaihdettaessa AI-käännöksen kohdekieltä (aiemmin vaati uudelleenkäynnistyksen), ja lisää kolme tyhjää sanastoa: Silver Palace, Petit Planet, Honkai: Nexus Anima. 3.10.13 päivittää kaikki 18 sanastotaulukkoa uusimpiin peliversioihin (Star Rail 4.7, ZZZ 3.3, Arknights 2.7.91, Genshin HoYoWiki-tiedot haettu uudelleen, Wuthering Waves 4.0 asti) — 19 482 → 19 876 merkintää — ja täyttää kolme aiemmin tyhjää taulukkoa: Silver Palace (21), Petit Planet (25) ja Honkai: Nexus Anima (105). 3.10.14 tekee reaaliaikaisten tekstitysten automaattisen tauon jatkamiskynnyksestä säädettävän (5–120 s, oletus 15) liukusäätimellä, numerosyötöllä ja reaaliaikaisella näytöllä; korjaa toistuvat tauot myös 'odota täyttä käännöstä' -asetuksen pois päältä. Kiitos @masktao raportista. 3.10.15 lisää paikallisen katseluhistorian uloskirjautuneena (oletus 200 merkintää, säädettävä raja, suodatus, haku ja jatkaminen) ja korjaa MediaProxy-jumit lopussa porrastetulla liukuvalla ikkunalla ja lopun suojauksella. Kiitos @mklm1525 PR:istä #16 ja #17. 3.10.16 lisää 5-kielisen Azur Promilia -sanastotaulukon (263 merkintää), vasemmalta oikealle vaakasuoran perinteisen mongolin README:n ja sovelluskäännöskohteen (README.mn-Mong.md, mn-Mong) sekä sisällyttää Noto Sans Mongolian -fontin (~328 kt, SIL OFL 1.1). 3.10.17 uudistaa sisäänrakennetun perinteisen mongolian (mn-Mong) käännöksen yhdeksi nopeaksi kyrillisen mongolian (mn) pyynnöksi yhdistettynä paikalliseen offline-muunnokseen Dartilla (@gege-mn/gege-converter, MIT, ~345 kt sanasto, 87 offline-käyttöliittymätekstiä, sininen huomautus ja 3.10.16-välimuistin automaattikorjaus) sekä palauttaa LXGW WenKai- ja mukautetut fontit danmakussa, tekstityksissä ja käyttöliittymässä karsimalla Noto Sans Mongolianin (~328 kt) ja asettamalla enableCustomDanmakuFontin oletuksena päälle. 3.10.18 relaxes realtime-subtitle playback gating: playback resumes as soon as the subtitle chunk at the current position is translated (it no longer waits for the whole video), and the buffer setting now controls how many seconds of subtitles are prefetched ahead. Thanks to @masktao for reporting.

## Peritty ominaisuuslista (PiliNaralta / PiliPluselta)

Alla oleva kaikki on peritty PiliNaralta (ja välillisesti PiliPluselta); PiliBabel lisää päälle tekoälykäännöskerroksen.

**Käyttöliittymä ja alustasovellutus**
- [x] Sovellus nimetty alustakohtaisesti, jotta useita asiakasohjelmia voi olla rinnakkain (PiliBabel asentuu PiliNaran rinnalle)
- [x] Korjattu Flutterin renderöinti Xiaomi HyperOS:n pienikkunaikkunassa ([#161086](https://github.com/flutter/flutter/issues/161086), [venera#467](https://github.com/venera-app/venera/pull/467) kautta); ennakoiva paluu-animaatio Androidissa
- [x] Muokattava »Oma»-korttien järjestys ja määrä; historiaporttien esikatselu ja »katso myöhemmin» -osiot
- [x] Automaattinen sivupalkin vaihto säädettävällä liipaisinleveydellä; kuvan kopiointi pitkällä painalluksella / oikealla napsautuksella; suuri MD3E-tyylin päivitys

**Fonttijärjestelmä** — yhdistetty tuontialtisto sisältöhash-poistolla, danmaku-fontit yhdistetty samaan altistoon, `loadFontFromList` ttc-tuella ja puhtailla ASCII-hash-perhenimillä.

**Toisto, pienikkuna ja laatu** — sovelluksen sisäinen pienoikkuna (raahaus, koon muutos, SponsorBlock-ohitus, automaattinen järjestelmän PIP, selviytymispalkki lähetyksessä), rinnakkainen äänentoisto, sovelluksen äänenvoimakkuus jopa 200 %:iin, mukautettu video-CDN-verkkotunnus ja aluesolmun valinta viiveellä, erillinen puolikoko- ja kokoruutu-oletuslaatu, pyyhkäisyyn lukittu nopeus, näppäimistöohjaus tabletilla, SuperChat-aikaleimat lähetyksessä, live-sydämenlyönti faniläheisyyteen.

**Tekstitykset, tekoäly ja offline** — kaksikieliset tekstitykset itsenäisellä sivutekstityksen tyylillä, tekoälytekstitysanalyysi (mukautettu OpenAI-yhteensopiva rajapinta, aikaleimahyppy, mallipohjat, pysyvät keskustelut, pehmeä vararatkaisu tekstityksen puuttuessa), WEBVTT/SRT-vienti, offline-välimuistin kaksoisnäkymä kansiohallinnalla ja metadatan pysyvyydellä, latausten vienti julkiseen Lataukset-kansioon (Android).

**Danmaku ja estäminen** — parannettu yhdistetyn danmakun skaalaus ([Pakku.js](https://github.com/xmcp/pakku.js)-tyyliin), luettelopohjainen visuaalinen regex-esto tuonnilla/viennillä, SponsorBlock-hyppy segmenttiin siirryttäessä, korkeaenerginen edistymispalkki gaussisella ytimellä.

**Suositus-, julkaisu- ja kommenttisuodatus** — otsikon/UP:n/kanavan avainsanat, kesto, toistomäärä, tykkäysosuus, seurattujen UP:ien vapautus, luvattoman/vain-maksullisen suodatus, jaettu sallittujen luettelo, kaupalliset/luvattomat julkaisut, UP:n omien ja kiinnitettyjen kommenttien vapautukset, App+Web-yhdistetty syötetila.

**Julkaisut, haku ja käyttäjätiedot** — mukautetut muistiinpanot UP:ille, muistiinpano korvaa lempinimen 13 nimipaikassa, itsenäinen sisäkkäisten kommenttien lajittelu, paikallinen avainsanhakusuodatin, b23.tv-lyhytlinkkihyppy, vain-maksullinen-merkki, suosituksen perustelun piilotuskytkin, kolikko-XP-näyttö.

**Live-parannukset** — fanimitalin pukemispaneeli, HLS:ää suosiva DLNA-heijastus, SuperChat-aikanäyttö, pienikkunan alaosan ohjauspalkki selviytymiseen.

**Järjestelmäintegraatio ja työpöytä** — Windows SMTC, Linux MPRIS (`audio_service_mpris`), uudelleenrakennettu äänikeskittymisen käsittely.

<details>
<summary>Täydellinen alkuperäinen ominaisuus-/tarkistusluettelo (sananmukaisesti, PiliNaralta — laajenna napsauttamalla)</summary>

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

## Vastuuvapauslauseke

PiliBabel on henkilökohtainen, kiinnostukseen perustuva projekti, tarjottu **vain oppimiseen ja testaamiseen**; poistathan sen **24 tunnin** kuluessa latauksesta.

- PiliBabel on **epävirallinen kolmannen osapuolen** asiakasohjelma eikä se **kuulu bilibiliin, eikä bilibili hyväksy tai sponsoroi sitä**.
- Kaikki API:t on koottu virallisista julkisista rajapinnoista; **ei tarjota murrettua, liian laajaoikeuksista tai maksumuuria kiertävää sisältöä**.
- **Tekoälykäännös toimii kolmannen osapuolen mallirajapinnassa.** Oletuksena se on bilibilin oma ilmainen julkinen Index-Translate-palvelu; jos vaihdat omaan API:ysi, se on määrittämäsi rajapinta. Käännösten laatu ja vaatimustenmukaisuus ovat käyttäjän ja valitun mallitarjoajan vastuulla; tämä projekti isännöi **ei mallia eikä API-avainta**.
- Kunnioita tekijänoikeuksia ja bilibilin käyttöehtoja. Käytä vastuullisesti.

Kunnioituksella alkuperäisiä ja ylävirran tekijöitä kohtaan heidän avoimen lähdekoodin omistautumisestaan:
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — PiliBabelin suora emoprojekti
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — avoimen lähdekoodin käännösmalliperhe, jota sisäänrakennettu moottori kutsuu

Jos jokin sisältö loukkaa oikeuksiasi, otathan yhteyttä poistoa varten.

<br/>

## Lisenssi

PiliBabel on lisensoitu **GNU General Public License v3.0 (GPL-3.0)** -lisenssillä — samalla lisenssillä kuin PiliNara, PiliPlus ja PiliPala. Koska se on johdettu teos, **PiliBabel on levitettävä myös GPL-3.0:n alaisena**: saat käyttää, tutkia, jakaa ja muokata sitä vapaasti, kunhan säilytät saman lisenssin, tekijänoikeusilmoitukset ja tämän lisenssitekstin. Katso [`LICENSE`](./LICENSE).

Kolmannen osapuolen komponentit (Flutter-paketit, [`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect), [`media-kit`](https://github.com/media-kit/media-kit), [`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer), [`dio`](https://pub.dev/packages/dio) jne.) pysyvät omilla lisenseillään.

Mukana tuleva **LXGW WenKai** -fontti on lisensoitu erikseen **SIL Open Font License 1.1** -lisenssillä; sen lisenssiteksti toimitetaan sovelluksen mukana tiedostona `assets/fonts/LXGWWenKai-OFL.txt`.

<br/>

## Kiitokset

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — bilibilin avoimen lähdekoodin käännösmalliperhe ja sisäänrakennetun moottorin takana oleva ilmainen julkinen rajapinta
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) (霞鹜文楷) — sovelluksen mukana tuleva avoimen lähdekoodin kiinalainen fontti SIL Open Font License 1.1 -lisenssillä
- ja lisää
- Inspiroitunut bilibilin virallisesta »tekoälykäyttöliittymäkäännöksestä».
<br/>

---

> **Huomautus dokumentaation kielestä.** Tämä README ja sen käännökset kirjoitetaan ja ylläpidetään tekoälykäännöstyökalujen avulla; jos jokin muotoilu vaikuttaa epäjohdonmukaiselta, englanninkielinen versio on ratkaiseva.
