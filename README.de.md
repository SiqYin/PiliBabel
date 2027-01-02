> **Erklärung:** Das Verbreiten von PiliBabel-Installationspaketen ohne Erlaubnis ist eine Rechtsverletzung. Bitte nur aus der offiziellen Quelle [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases) herunterladen. Vollständige Erklärung: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <p><sub><i>Logo: ein abstrakter, avantgardistischer Spiralturm von Babel — fünf messerscharf verjüngte weiße Sicheln winden sich rhythmisch empor als Symbol für Sprachen, die Grenzen überwinden.</i></sub></p>
    <h1>PiliBabel</h1>
    <p><b>Ein Bilibili-Client von Drittanbietern mit KI-Übersetzung.</b></p>
    <p>Babel — die Sprachbarriere einreißen, damit jede und jeder bilibili in der eigenen Sprache genießen kann.</p>
    <p>Vereint die 151 offiziell von bilibili unterstützten Sprachen mit 7 weiteren, die es nicht abdeckt — traditionelles Chinesisch, vereinfachtes und traditionelles Wu, Taiwan-Hokkien sowie Zhuang, Tâi-gí — in einer Liste.</p>
    <p>Die Übersetzung läuft direkt nach der Installation über bilibilis kostenloses Modell — kein API-Schlüssel nötig.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <b>Deutsch</b> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_en_home.jpg" width="32%" alt="Startseite" />
    <img src="assets/screenshots/readme_en_dynamics.jpg" width="32%" alt="Dynamik" />
    <img src="assets/screenshots/readme_en_mine.jpg" width="32%" alt="Ich" />
</div>

<br/>

> **Haftungsausschluss.** PiliBabel ist ein **inoffizieller, quelloffener Client von Drittanbietern**. Er ist **weder mit bilibili / bilibili Inc. verbunden noch von ihnen unterstützt oder gesponsert**. Sämtliche APIs stammen aus offiziellen öffentlichen Endpunkten; **es werden keine kostenpflichtigen Inhalte freigeschaltet oder geknackt**. Bitte lies die Abschnitte [Haftungsausschluss](#haftungsausschluss) und [Lizenz](#lizenz) vollständig.

## Was ist PiliBabel?

PiliBabel ist ein **unabhängiger Fork von Drittanbietern auf Basis von [PiliNara](https://github.com/Starfallan/PiliNara)** und erbt alles, was PiliNara erbt:

```
bilibili (offizielle öffentliche API)
        ▲
   PiliPala / PiliPalaX        — das ursprüngliche Projekt
        ▲
   PiliPlus                    — aktiv gepflegter Fork
        ▲
   PiliNara                    — Fork von PiliPlus (persönliche Anpassungen)
        ▲
   PiliBabel  ← du bist hier    — Fork von PiliNara
```

PiliBabel behält **alle Funktionen von PiliNara / PiliPlus** (siehe das [Verzeichnis der übernommenen Funktionen](#verzeichnis-der-übernommenen-funktionen-aus-pilinara--piliplus) weiter unten) und fügt **zwei Kernfähigkeiten hinzu, die die vorgelagerten Clients nicht haben**:

> **KI-Übersetzung von Oberfläche und Inhalten** — die gesamte App (Beschriftungen, Videotitel, Namen der UP, Kommentare, Dynamik, Feed und sogar Live-Danmaku) erscheint in der Sprache, **die du** wählst.

Und seit 1.0 funktioniert das **direkt nach der Installation**: Das Übersetzungsmodell ist **eingebaut**. bilibili hat sein eigenes Übersetzungsmodell [Index-Translate](https://github.com/bilibili/Index-Translate) quelloffen veröffentlicht und betreibt es über einen kostenlosen öffentlichen Endpunkt. PiliBabel zeigt standardmäßig darauf — die Übersetzung läuft also, sobald du die App installierst: keine Anmeldung, kein Schlüssel, keine Rechnung. Wenn du lieber dein eigenes Modell nutzt, bleibt der Weg über die eigene API bestehen, einen Tipp entfernt.

> **Kopfhörerton, der wirklich synchron bleibt** — mit Bluetooth- oder kabelgebundenen Kopfhörern läuft der Ton dem Bild nicht mehr hinterher. Die offizielle App bekommt das hin; PiliNara und PiliPlus nicht, jedenfalls nicht ab Werk. PiliBabel verlangt von mpv jetzt zuerst **AudioTrack**: Dieses Backend **misst** die Audio-Ausgabelatenz, genau wie der offizielle Client — während **OpenSL ES** (die bisherige Voreinstellung) sie nur **schätzt**.

## Hauptfunktionen

- **Kopfhörerton ohne Verzögerung.** Der Player nutzt standardmäßig das **AudioTrack**-Backend von mpv (Reihenfolge `audiotrack,aaudio,opensles`) statt **OpenSL ES**. AudioTrack meldet eine **gemessene** Latenz — es liest die bereits ausgegebenen Frames und den Präsentationszeitstempel des Geräts —, genau wie es die offizielle bilibili-App und Androids eigenes `MediaSync` tun, um Bild und Ton zusammenzuhalten. OpenSL ES **schätzt** nur: Bei Bluetooth-Kopfhörern driftete die Audiouhr, und das Bild wurde zu früh gezeigt. Im Test ist die Verzögerung praktisch verschwunden. Die Reihenfolge lässt sich jederzeit unter Einstellungen → Video → Audioausgabegerät ändern.

- **KI-Übersetzung, überall.** Navigationsleisten, Videokarten, Detailseiten, Kommentare, Dynamik sowie die Bereiche Ich / Favoriten / Verlauf / Nachrichten / Suche — ein globaler Durchlauf erfasst **rund 1.650 Oberflächentexte**, dazu dynamische Inhalte (Titel, Autorennamen, Zähler).
- **Zwei Engines, ein Schalter.** *Integriert* (Standard) nutzt den kostenlosen **Index-Translate**-Endpunkt von bilibili (`Auto / 2B / 9B / 35B`; `Auto` leitet Live-UI direkt an das schnelle `Index-Translate-2B` mit Schutzschalter und sofortiger `2B`-Rettung). *Eigene API* unterstützt jeden OpenAI-kompatiblen `/chat/completions`-Endpunkt; Videozusammenfassung und Übersetzung bleiben **vollständig getrennt**.
- **Eine Sprachliste, beide Engines.** Die Liste der Zielsprachen ist nicht nach Engine getrennt — es ist dieselbe Liste, egal welche du wählst. Sie vereint die **151 Sprachen** des offiziellen bilibili-Modells mit **7 weiteren, die es nicht abdeckt** — traditionelles Chinesisch, vereinfachtes und traditionelles Wu, Taiwan-Hokkien sowie Zhuang, Tâi-gí. Regionale und schriftliche Varianten bleiben **eigene Einträge**, statt zusammengelegt zu werden — Marokkanisches / Ägyptisches / Nadschdi- / Levantinisches Arabisch sind je eine eigene Wahl, ebenso Serbisch, Usbekisch und Urdu in kyrillischer bzw. lateinischer Schrift.
- **Ehrlich bei der Abdeckung.** Sprachen innerhalb des offiziellen Verzeichnisses deckt bilibilis Modell ab. Die wenigen außerhalb — traditionelles Chinesisch sowie die oben genannten chinesischen Dialekte und Minderheitensprachen, die bilibili nicht führt — erscheinen trotzdem in der Liste, entsprechend gekennzeichnet, damit du auf einen Blick siehst, dass ein besseres Ergebnis dein eigenes Modell erfordern kann.
- **Einmal übersetzt, dann festgeschrieben.** Jede Ausgangszeichenkette wird **genau einmal** übersetzt; das Ergebnis wird lokal gespeichert und **nie erneut übersetzt**, wenn du einen Bildschirm erneut öffnest — dasselbe Prinzip wie beim offiziellen Client, für stabile, vorhersehbare Übersetzungen.
- **Umschalter Original ⇄ Übersetzung pro Kommentar** (ein kleines Symbol, kein Wort). `@Erwähnungen / [Emojis] / #Themen# / Links` bleiben als Tokens erhalten, und **Kommentare mit Hyperlinks werden übersetzt, wobei der Link anklickbar bleibt**.
- **Danmaku-Übersetzung** — ein eigener Schalter in der oberen rechten Bedienleiste des Players, **standardmäßig aus** und hinter einer Bestätigung, deren Text selbst übersetzt wird. Einmal aktiviert, werden Danmaku vor der Abspielposition in **Paketen von etwa 15 Sekunden** vorübersetzt (ein Sprung in die Mitte wird korrekt behandelt, nicht von vorn), sodass die Übersetzung meist bereitsteht, wenn sie vorbeiziehen.
- **Schalter für den Denkmodus** (`enable_thinking`) für die Abwägung Qualität gegen Geschwindigkeit, plus die Schaltflächen **„Übersetzung testen“** und **Cache leeren** in den Einstellungen.
- **Schneller Sprachwechsel**: Anfragen in Stapeln mit begrenzter Nebenläufigkeit auf einem dauerhaften Cache; ein Sprachwechsel baut den aktuellen Bildschirm einmal neu auf, damit du nicht auf unübersetzten Text starrst. Wer die KI-Übersetzung abschaltet, bekommt die gesamte Oberfläche im Original zurück, und es werden **überhaupt keine Anfragen** gesendet.
- **Einführung beim ersten Start.** Beim ersten Öffnen der App schlägt ein englischer Dialog vor, die Übersetzung einzuschalten. Wer zustimmt, bekommt: Übersetzung aktiviert, eingebautes Modell ausgewählt, die KI-Einstellungen geöffnet und sofort die Frage nach der gewünschten Sprache — neue Nutzer kommen mit zwei Tipps von „gerade installiert“ zu „bereits übersetzt“.
- **Wiedergabe, die weltweit funktioniert.** PiliBabel wählt den ausländischen Endpunkt (globales **Akamai**, `mirror*ov`, `cn-hk-eq-bcache`), den bilibilis geo-geroutetes `playurl` ohnehin anbietet, statt dich auf einen Festlandsknoten (Alibaba Cloud / Shenzhen) festzunageln — Nutzer außerhalb des chinesischen Festlands haben damit keine Hänger mehr nach dem Muster „Ton läuft, Bild steht“. Du kannst den CDN in den Einstellungen weiterhin manuell festlegen.
- **Eine Seite „Design & Farben" im Material-You-Stil.** Hell / dunkel / Systemeinstellung werden über **drei Live-Vorschaukarten** gewählt — jede zeigt eine Miniatur der echten Oberfläche in genau den Farben, die der jeweilige Modus anwenden würde (die Karte „Systemeinstellung" ist diagonal geteilt, hell oben links, dunkel unten rechts). Darunter: **dynamische Farben** (vom System-Hintergrundbild übernommen, sofern das Gerät es unterstützt), **dunkel mit hohem Kontrast** (echt schwarze Flächen, nachts angenehmer) und **Player immer dunkel**. Die Farbhälfte behält die vollständige FlexScheme-Palette — **19 Basisfarben** sowie ein eigenständiger **„Palettenstil"**, der bestimmt, wie alle Containerfarben aus der Basisfarbe abgeleitet werden, unabhängig davon, welche Basisfarbe Sie wählen.
- **LXGW WenKai ist mitgeliefert.** Die Schrift **霞鹜文楷 (LXGW WenKai)** ist **enthalten und als Standard gesetzt** — eine warme, sehr gut lesbare chinesische Schrift, die Sie direkt nach der Installation haben, statt sie in einer Auswahlliste zu suchen. Sie gilt für die gesamte Oberfläche *und* für die Danmaku. Sie können weiterhin zur Systemschrift wechseln, jede installierte Schrift wählen oder eine eigene `.ttf` / `.otf` / `.ttc` importieren; eine zuvor bewusst gewählte Schrift bleibt beim Update erhalten. Schriftschnitt und Größe sind wie bisher einstellbar.

## Offline-Audio-Cache und Download in einen eigenen Ordner (nur PiliBabel)

Zwei Funktionen, die PiliNara / PiliPlus nicht haben – und der Hauptgrund für diesen Fork.

### Audio-Cache (nur die Tonspur)

- Im Menü oben rechts auf der Videoseite steht *Audio-Cache* direkt unter *Video-Cache*; in der oberen Leiste der Hörseite gibt es links neben Sortieren / Sleep-Timer / Mehr ebenfalls einen *Audio-Cache*-Button.
- Qualitätsstufe wählbar: Hi-Res lossless, Dolby Atmos, 192K, 132K oder 64K – dieselbe Voreinstellungsliste wie bei der Videoqualität.
- Die Datei wird im Originalcontainer geschrieben (`m4a` / `mp3` / `flac` / `wav` / `aac` / `ogg`) – ohne Transkodierung.
- Die Cache-Seite ist in *Video-Cache* / *Audio-Cache* geteilt und merkt sich das zuletzt geöffnete Modul.
- Ein Tipp auf einen gecachten Titel öffnet direkt den Audioplayer; Löschen einzeln oder in Stapeln.

### Download in einen lokalen Ordner

- *In einen lokalen Ordner laden* ist ein eigener Menüpunkt auf der Videoseite, direkt unter *Audio-Cache* – In-App-Cache und Speichern in den eigenen Ordner sind zwei getrennte Aktionen.
- Zuerst wird *Video herunterladen* oder *Audio herunterladen* gefragt, danach die Qualitätsstufe (Video- / Audioqualität).
- Den Zielordner wählt man über den System-Dateimanager (Einstellungen → *Download-Ordner*); jederzeit änder- oder löschbar. Ist noch keiner gesetzt, öffnet sich die Ordnerauswahl direkt.
- Videos werden als einzelner gemuxter Stream geholt (`fnval=1`) – auf der Platte landet also eine normale MP4, die jeder Player öffnen kann.
- Audio behält sein Originalformat, genau wie der In-App-Cache.
- Dateien werden nach dem Videotitel benannt und überschreiben nie einen vorhandenen Download.

## Die beiden Übersetzungs-Engines

| | Eingebaut (Standard) | Eigene API |
|---|---|---|
| Modell | bilibili **Index-Translate** (`Auto / 2B / 9B / 35B`) | beliebiges OpenAI-kompatibles Modell |
| Endpunkt | `index-translate.bilibili.com/v1` | deine Basis-URL |
| API-Schlüssel | **nicht nötig** | deiner |
| Kosten | kostenlos | je nach Anbieter |
| Anfragen | Mikro-Batch-JSON (6 sichtbar / 8 Vorlauf) + 4× Fallback | im Batch (≤ 16 pro Anfrage) |
| Zusätzliche Sprachen | — | jede Sprache, die dein Modell kennt |

**Mikro-Batch-JSON für die integrierte Engine.** PiliBabel bündelt kleine JSON-Mikro-Batches (6 sichtbare / 8 vorab geladene Texte pro Anfrage) und senkt den HTTP-Overhead um etwa das 6–8-Fache. Bei fehlerhaftem Format werden nur betroffene Slots nachübersetzt oder nahtlos über 4 parallele Einzelanfragen abgefangen.

**Upgrade von 0.3.x.** Deine eigenen API-Einstellungen — Basis-URL, Schlüssel und Modell — werden **genau so belassen, wie du sie eingerichtet hast**. Die Engine-Auswahl fällt lediglich auf das eingebaute Modell: Beim ersten Start nach dem Upgrade läuft also bilibilis kostenloses Modell. Öffne *Einstellungen → KI → KI-Funktionen → Übersetzungs-Engine* und stelle auf *Eigene API* zurück, um sofort wieder bei deiner Konfiguration zu sein.

## Wie die Oberflächenübersetzung funktioniert (technisch)

Das Repository hat **keine i18n- / ARB-Ressourcenschicht** — Oberflächentexte stehen fest im Code, auf Chinesisch. Statt jedes Widget neu zu schreiben, legt PiliBabel eine dünne Übersetzungsschicht darüber:

1. **Ein globaler Nachschlage-Wrapper.** `lib/services/ui_translate/` stellt die Funktion `uiTx(String src)` auf oberster Ebene bereit. Aus `Text('中文')` wird `Text(uiTx('中文'))`. Ein **geskriptetes Codemod** hat das im ganzen Projekt angewandt (`tool/ui_translate_*.py`) — rund **223 Dateien / 1.650 Zeichenketten** — und dabei das nun ungültige Schlüsselwort `const` automatisch entfernt, wo nötig (auch bei Generika wie `const X<T>(...)` und punktierten Namen wie `const Positioned.fill(...)`), und `static const`-Deklarationen von Listen und Maps in `static final` umgewandelt.
2. **Ein `GetxService`-Kern** (`ui_translate_service.dart`):
   - ein dauerhafter Cache **Ausgangstext → Übersetzung** (über GetStorage), sodass jede Zeichenkette einmal übersetzt und für immer wiederverwendet wird;
   - `tx()` liest zuerst ein `RxInt revision` und entscheidet dann: deaktiviert → Original zurückgeben; ist das Ziel **vereinfachtes Chinesisch (`zh-CN`)** → Original ohne API-Anfrage zurückgeben (bilibilis Inhalte sind überwiegend vereinfachtes Chinesisch). Jedes andere Ziel — auch traditionelles Chinesisch, Kantonesisch, Wu und Minnan — läuft über die konfigurierte Engine; die Zugehörigkeit zur chinesischen Sprachfamilie allein überspringt die Übersetzung nicht. Danach: aus dem Cache bedienen oder **einreihen**;
   - eingereihte Texte werden von einem **kontinuierlichen Worker-Pool** über 4-stufige begrenzte LIFO-Warteschlangen (`urgent` ↔ sichtbar max. 96 > Spitznamen max. 96 > Vorlauf max. 300, max. 3 Worker) verarbeitet, mit `250ms`-Taktung, `4s`-Dirty-Flag-Speicherung und Hintergrund-Flush. Größen: **6 / 8** integriert, **≤ 16 (≤ 10 parallel)** per eigener API.
3. **Engine-Auflösung.** `TranslateProvider` (`builtin` / `custom`) bestimmt, welche URL, welcher Schlüssel und welches Modell in der Transportschicht verwendet werden; abgesehen davon teilen beide Engines einen Codepfad und eine Sprachliste — ein Engine-Wechsel ist also eine einzelne Einstellung und **nie ein anderer Funktionsumfang**.
4. **Die Transportschicht** nutzt denselben bewährten **Streaming**-Kanal wie die KI-Videozusammenfassung — `AiChatService.streamChat` → `{base}/chat/completions` mit `stream: true` (kompatibel mit Gateways, die nur Streaming unterstützen) — erweitert, damit die Übersetzung **eigene** `apiUrl` / `apiKey` / `model` und ein `enable_thinking`-Flag verwenden kann. Die Änderung ist **abwärtskompatibel**, die Videozusammenfassung funktioniert unverändert weiter.
5. **Sätze mit Platzhaltern** laufen über `uiTxP(template, args)`: Ein ganzer Satz mit `{0}`/`{1}` wird als eine stabile Schlüsselgröße übersetzt (der Prompt bittet das Modell, die Platzhalter zu erhalten), anschließend werden die Werte wieder eingesetzt — Zeichenketten wie `"共 {0} 条"` werden also übersetzt, ohne die dynamischen Teile zu verunstalten.
6. **Sprachtabelle** (`app_language.dart`): Jede `AppLanguage` trägt einen Anzeigenamen (Autonym), eine `toModel`-Prompt-Zeichenkette, die Schrift- und Regionskonventionen kodiert, und eine Angabe, ob bilibilis offizielles Verzeichnis sie abdeckt. Schriftregeln (vereinfacht / traditionell) und Vorgaben zur dialektalen Konsistenz erreichen das Modell **nur über den Prompt**; danach korrigiert ein deterministischer Normalisierungslauf auf Clientseite verirrte Zeichen.
7. **Kommentare** laufen über `uiTxComment(text, id)` und behalten `@ / [Emojis] / #Thema# / Link` als unversehrte Tokens; Rich-Text-Abschnitte mit Links werden übersetzt, während die Link-Erkennung erhalten bleibt, und eine Menge von IDs pro Kommentar steuert den Umschalter Original ⇄ Übersetzung.
8. **Danmaku** (`danmaku/view.dart`): Bei aktivierter Option scannt die Vorübersetzung `[Playhead, Playhead + 15s]` in `3s`-Schritten mit vollem `100ms`-Bucket über einen isolierten Hintergrund-HTTP-Pool (`6` Verbindungen, Semaphor); Live-Danmaku liest synchron per `txCachedOnly` aus dem Cache.
9. **Speicherschlüssel**: `uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`. **Einstellungsoberfläche**: eine einzelne Seite erster Ebene „KI-Funktionen“ (`lib/pages/setting/ui_translate/`) mit unabhängigen Blöcken für KI-Videozusammenfassung und Oberflächenübersetzung.

**Weltweites CDN (`VideoUtils.getCdnUrl`).** Stream-URLs sind signiert, und wer den Host einer URL umschreibt, bekommt ein 403 — die Wiedergabe schreibt den Host also nie um. PiliBabel gibt die geo-geroutete URL zurück, die bilibili der IP des Clients aushändigt, und wenn die Kandidatenliste bereits einen ausländischen Endpunkt enthält (`*.akamaized.net`, `mirror(cos|ali|hw)ov`, `cn-hk-eq-bcache`), wird dieser bevorzugt. Downloads, bei denen ein Host-Tausch unbedenklich ist, bevorzugen zusätzlich den globalen Akamai-Endpunkt und wechseln zum nächsten signierten Kandidaten, wenn eine Leitung stockt oder eine Fortsetzung ablehnt. Rohe `/v/resource`-P2P-Links fallen weiterhin auf den bestehenden Relay zurück, um 404 zu vermeiden.

**Design-Kompromisse / bekannte Grenzen.** Weil Zeichenketten an Ort und Stelle umhüllt statt in Ressourcen ausgelagert werden, werden einige Nicht-`Text`-Zeichenkettenparameter und manche Rich-Text-Abschnitte noch schrittweise ergänzt. Zeichenketten, die zugleich **logische Schlüssel** sind (mit `==` verglichen, als Tab-Namen wie `简介` verwendet oder als Enum-Beschriftungen in Schaltern), werden **bewusst nicht** pauschal umhüllt, um das Verhalten nicht zu brechen. Die Danmaku-Übersetzung ist Best-Effort auf einer scrollenden Leinwand — bei extrem dichtem Danmaku siehst du den Originaltext kurz, bevor die Übersetzung eintrifft. Die Übersetzung braucht Netz; ohne Netz greifen nicht-chinesische Ziele schlicht nicht. Der eingebaute Endpunkt ist ein kostenloser öffentlicher Dienst von bilibili — sollte er gedrosselt oder nicht verfügbar sein, sagt dir die App das und du kannst auf deine eigene API wechseln.

## Bauen und prüfen

Die App wird mit einem gepatchten Flutter-SDK sowie gepatchten Paketen `material_ui` / `cupertino_ui` über `lib/scripts/patch.ps1` und `lib/scripts/build.ps1` gebaut (genau wie PiliNara / PiliPlus). GitHub Actions erzeugt bei jedem Push eine **Debug-APK** (`.github/workflows/ui-translate-debug.yml`), und **das Veröffentlichen eines Tags `v*` baut und veröffentlicht automatisch Android-, Windows- und Linux-Artefakte** (`.github/workflows/release.yml`, `win_x64.yml`, `linux_x64.yml`).

<br/>

## Plattformen
- [x] Android
- [ ] iOS
- [ ] Tablet
- [x] Windows
- [x] Linux

PiliBabel liefert in den Releases Builds für **Android (APK), Windows und Linux**; iOS und Tablet sind in diesem Fork noch nicht gepackt.

<br/>

## Download

Hol dir einen Build aus den **Releases**, oder klone das Repository und baue es lokal.

### Arch Linux

Dank an [@nlsdt](https://github.com/nlsdt) fürs Paketieren (das PiliNara-Rezept gilt auch für PiliBabel).

```bash
sudo pacman -S pilinara      # über das Arch-Linux-CN-Repository
paru -S pilinara-bin         # oder über AUR: pilinara-bin (vorgebaut) / pilinara (Quelle)
```

<br/>

## Änderungsverlauf: 2.6.x → 3.13.31

Zusammenfassung der Meilensteine; die vollständige Historie steht in `CHANGELOG.md`.

- **2.6.x–3.8.x** — Offline-Audio-Cache und lokale Downloads, Übersee-CDN- und gRPC-Basis, adaptive Wiedergabe, mehrsprachiges Spiel-/VTuber-Glossar, Echtzeit-KI-Untertitel, Stapel-Vorübersetzung für Danmaku und RTL-Oberflächenspiegelung.
- **3.9.x–3.10.21** — PiliNara-Abgleich, schriftübergreifende Vereinfacht-/Traditionell-Suche, Systemsprache folgen, entkoppelte Audio-Wiedergabe, Vollbild-Layout-Editor, verschachtelte Kommentare, lokaler Verlauf ohne Login, Offline-Traditionell-Mongolisch (`mn-Mong`) samt Teilmengenschrift und rahmenloses Fensterziehen.
- **3.10.22–3.10.35** — PiliNara-2.2.1- und PiliPlus-Sync (portables `PiliBabelData`, Zwei-Finger-Doppeltipp für Danmaku, SponsorBlock `bsb.prts.cc`, Listenfilter, `skip`-Schaltfläche), blockierungsfreie Untertitel-Rückfallebene, einzelne BV-Video-ID, übersetztes Kopieren und `GlossaryMatcher`-Umbau (Kontext-Disambiguierung, 2-Zeichen-Eigennamen, Ruby/Wiki-Bereinigung, umgekehrte Suche, Danmaku-Titelkontext).
- **3.11.0** — Verfeinert den Glossarabgleich (Traditionell→Vereinfacht-Quellnormalisierung, +64 Alltagswort-Filter, gemeinsamer Videokontext für Untertitel/Danmaku, Videotitel-Kontext für Untertitel) und schließt die dreistufige offizielle Glossarerweiterung ab (+8.818 Felder, +5.685 vollständige 5-Sprachen-Einträge auf 31.014 / 34.663 in 20 Spielen; 34.684 eingebettete Begriffe inkl. `ananta`, `genshin`, `wuwa`, `hi3`, `ak`, `ba` 100 %, `bd` 100 %, `zzz` und `imas`/`holo`/`niji`).
- **3.11.1** — Beschleunigt `GlossaryMatcher` durch einen 2-Codeunit-Präfixlängen-Bitmaskenindex, Einpass-Scan für Kontext und Begriffe, O(1)-BMP-Traditionell→Vereinfacht-Tabelle und allokationsfreie Hot-Paths (Indexaufbau 7,6× schneller bei ~260 ms, Exaktsuche 35×, Feed-/EN-/Untertitel-/Danmaku-Scan 102×–660×, 500-Zeichen-Kommentare 763× schneller bei 5,8 ms; 100 % gleiche Treffer, Cache bleibt erhalten).
- **3.11.2** — Behebt langsame und fehlschlagende integrierte Übersetzungen: Modellwahl (`Auto / 2B / 9B / 35B`) mit automatischem Fallback (`Index-Translate-2B` als Standard, asynchrone `35B/9B`-Prüfung, Umschalten bei 504), isolierte Precache-Warteschlange mit kleinen Fenstern, echter `CancelToken`-Watchdog (`25s/75s`), Backoff-Wiederholungen (`2s→300s`), Keep-Alive-Verbindungspool und 4-facher Untertitel-Fallback (20 Einträge warm `1.07s` / Ø `0.49s`, 20 Zeilen `3.50s`, Cache bleibt).
- **3.11.3** — Behebt drei `0 Min`-Einträge im Sleep-Timer (Platzhalterprüfung, Cache-Selbstheilung, feste Zeitvorlagen) und abgeschnittene Buttons unten (`Wrap`); verbessert den **Audiospur**-Schalter unten rechts im Player (Icon + Text, Hervorhebung, Häkchen, Position bleibt erhalten) und ersetzt den Schalter unter *Einstellungen → KI-Übersetzung* durch eine 2-Optionen-Wahl (*App-Sprache folgen* / *Originalton*, Cache bleibt).
- **3.11.4** — Upstream-Sync PiliNara/PiliPlus: Danmaku-Merge-Neubau (invertierter Index, spaltenweises IPC, gemeinsamer Worker, Offline-Decodierung), In-App-PiP-Lebenszyklus & Referenzzähler, KI-Assistent mit Multi-P-Kontext & Zeitstempelsprung, automatische Token-Erneuerung & Geetest4, SponsorBlock-AIGC/Serverliste/ms-Sprung, durchsuchbarer Picker, Hot-Drosselung, Live-TCP-Schutz/Dauer-Like/Kopieren, CDN-/Lautstärke- & Desktop-Fixes (Cache bleibt).
- **3.11.5** — Notfall-Hotfix für den Kaltstart-Weißbildschirm durch falsche Hive-Feldanzahl in `LoginAccountAdapter` (`writeByte(6)` → `writeByte(5)`), inklusive verlustfreier `account.hive`-Selbstheilung und strikter Vorabversionsfilterung (Cache bleibt).
- **3.12.0** — Großes Material-You-(M3 Expressive)-Bubble-UI- und Animations-Update (Farbschema & alle Funktionen bleiben erhalten): standardmäßig aktive schwebende Bubble-Navigationsleiste mit parabolischem „unsichtbare Wand“-Auf-/Zuklappen, einstufigem 1:1-Morph und pixelgenau fixiertem Tab-Indikator; *Einstellungen → Layoutstil & Animationen* (PiliBabel/PiliPlus-Klassik, Voll/Reduziert/Aus, Vorschau) samt automatischem Hinweis-Bubble bei schwächerer Hardware; an `Pref.videoTitleFull` gekoppelte Erweiterung übersetzter Texte, Kürzungsfixes, Multiplattform-Anpassung (Smartphone/Tablet/Desktop-Seitenleiste), `LoginAccountAdapter`-Reparatur & Suchleistenfix (Cache bleibt).
- **3.12.1** — Grundlegende Behebung des Update-Prüfers: `?per_page=10` (~26 KB gzip) und `10s`-Dio-Timeout, kein versehentliches Schließen des Dialogs durch den 10s-Start-Retry mehr (mit Deduplizierung), sofortiger Abbruch bei `HTTP 403/429` samt `/releases/latest`-Weiterleitungs-Fallback, `15 Min.`-Drosselung und SemVer-Vorabversionsvergleich (Cache bleibt).
- **3.12.2** — Umfassende Überarbeitung von UI-Übersetzungsplaner, Durchsatz, Cache-Hygiene, Rich-Text-Zusammenführung und Danmaku-Pipeline (P0–P3): `250ms` periodisches Throttle, kontinuierlicher Worker-Pool mit 4-stufigen begrenzten LIFO-Warteschlangen (Titel/UI > Nicknamen > Precache max. 3), schnelles `Index-Translate-2B` für Live-UI im `auto`-Modus (`10s` Timeout, `4s` Vollsatz-Probe, sofortiger `2B`-Fallback), Mikro-Batch-JSON (6/8) mit Fallback, Vorabübersetzung in `RcmdController` und `HotController`, Migration aller 201 dynamischen `uiTx`-Aufrufe auf `uiTxP`, Dirty-Flag-Speicherung (`4s` + Hintergrund), `RichTextTranslationMerger` für Kommentare/Dynamiken, getrennte HTTP-Pools `interactive` (12) und `background` (6), `AsyncSemaphore`-Limitierung, `txCachedOnly` für Danmaku, `3s`-Vorausschau und inkrementelle Segment-Vorabübersetzung (Cache bleibt erhalten).
- **3.12.3** — Abschluss der Restarbeiten und Erweiterung auf sekundäre Bereiche: die letzten 3 mehrzeiligen dynamischen `uiTx`-Aufrufe auf `uiTxP` umgestellt (0 in `lib/` verbleibend), `_effectivePrecacheBatchSize` in `_pumpWorkers()` korrigiert, Titel-Vorübersetzung für Suche, Creator-Uploads, ähnliche Videos und Dynamik-Feed ergänzt, `RichTextTranslationMerger` auf Reposts und Opus-Artikel (ohne Code/LaTeX) erweitert und alle 45 READMEs aktualisiert (`promptRevision = 11` erhalten).
- **3.12.4** — UI-Feinschliff, flüssigere Wechsel und zweischichtige Android Live Updates ohne Whitelist: alte `NavigationBar`-Reste unter Design & Farbe entfernt; nahtloser `PiliBabel ⇄ PiliPlus`-Wechsel (`alwaysAnimate`, verzögertes Theme-Apply, Karten-Morphing); Icon für Layout & Bewegung auf `Icons.dashboard_customize_outlined` geändert; schnelle Bubble-Pop- und Absenk-Animation beim Pull-to-Refresh auf der Startseite (ohne Mehrverzögerung); Qualitäts-Herabstufungshinweis komplett als einheitliche Material You-Bubble mit optionalem Blur, Federung und 10s-Balken neu gebaut; `MediaSession` verbessert (übersetzte Titel, JPG-Cover, Tempo-Sync) plus Android 16+ `Notification.ProgressStyle` für Downloads und Untertitel mit Fallback & Schalter (`promptRevision = 11` erhalten).
- **3.12.5** — Einheitliche KI-Videozusammenfassung (Option A): vereint Bilibilis kostenlose offizielle KI-Zusammenfassung und den eigenen OpenAI-kompatiblen KI-Chat unter einem standardmäßig aktiven `AI`-Einstieg mit `BubbleSegmentedControl`-Umschalter (`Offizielle Zusammenfassung` / `KI-Chat`), zeigt ohne eigene API automatisch die kostenlose Zusammenfassung, übersetzt `summary`/`title`/`content` per `uiTx`, ergänzt Zeitstempel-Sprünge, Kopieren/Aktualisieren, Anmelde-/Konfigurationskarten und bündelt die Einstellungen (`promptRevision = 11` erhalten).
- **3.13.0** — Vollständige Erneuerung des Markenicons (`C5-5D`): Ersetzt den alten Turm und das grüne `P` plattformübergreifend durch einen reinweißen, 5-stufigen Spiralturm von Babel auf dem `#000000 → #3A6DA2`-Verlauf — inklusive App-Launcher-Icons, adaptivem Android-Vektor und Benachrichtigungs-/Live-Updates-Icon, Android-/iOS-Startbildschirmen, Windows-`.ico`, macOS-/Linux-Tray- und Paketicons, „Alle“-Avatar in Dynamik, Über-Seite, Speicher-Badge und allen 45 READMEs (`promptRevision = 11` bleibt erhalten).
- **3.13.1** — Ersetzt die kartenfüllende „Zuletzt hier gesehen“-Lücke im Startseiten-Feed durch eine schmale horizontale Blasen-Trennlinie (`RcmdLastSeenDivider` via `SliverMainAxisGroup`) mit reaktiver `uiTx`-Übersetzung und Vorab-Cache sowie aktualisiert alle 9 Demo-Screenshots für EN/ZH/JA (`promptRevision = 11` erhalten).
- **3.13.2** — Fügt die spektrumbasierte automatische Farbrotation hinzu (standardmäßig aktiv, bei Kaltstart & Rückkehr, 1–100 Schritte, optional „Nie wiederholen“, Ursprung per erneutem Tippen zurücksetzen) und vereinheitlicht die PiliBabel-Blasenoberfläche auf Android-Tablets, Windows und Linux (runde Aktionsblasen oben links, zentrierte schwebende Leiste mit dynamischer Breite, 6 Spalten, parabolisches Ein-/Ausklappen per Mausrad; `promptRevision = 11` erhalten).
- **3.13.3** — Korrigiert die Position der runden Buttons oben links und zentriert die Benachrichtigungsglocke auf Android-Tablets, Windows und Linux; beschleunigt den Kaltstart-Feed (Prefetch-Wiederverwendung, paralleler Breitbild-Abruf, verzögertes WebView2-Init); glättet gleichzeitige Mehrfach-Animationen und Farbwechsel (`AppTransitionScheduler`, `RepaintBoundary`); und beschleunigt Untertitel- & Danmaku-Übersetzung per `2B`-Fast-Lane, 8-Zeilen-Mikroblöcken, partieller JSON-Rettung und interaktivem Verbindungspool (`promptRevision = 11` erhalten).
- **3.13.4** — Behebt Übersetzungskollisionen bei Profil-Tabs (feste Kurzübersetzungen in 10 Sprachen plus reaktive Aktualisierung von `MemberPage` / `UserInfoCard`), bindet über 17 Dateien mit bisher unübersetzten Texten an die KI-Übersetzung an, ergänzt die vollständige Android-Smartphone-Querformatanpassung (Standard aktiv mit einmaliger Migration, kompakte `52px`-Leiste, kompakter `36px`-Kopf) und synchronisiert das parabolische Ein-/Ausklappen von oberer Leiste und unterer Blase auf allen Plattformen (`promptRevision = 11` erhalten).
- **3.13.5** — Ergänzt Latein-Uigurisch auf Abruf (`ug-Latn`, ULY 2008, LTR ohne Spiegelung samt Großschreibung) und stellt Traditionelles Mongolisch (`mn-Mong`, Lexikon + Schrift `Noto Sans Mongolian`, ~689 KB Ersparnis) auf On-Demand-Pakete mit flüssigem Fortschrittsdialog, Multi-CDN, SHA-256-Prüfung und Löschverwaltung um; führt zudem Milchglas Stufe 1–2 (`GlassSurface`, 3 Stärken, OLED, `BackdropGroup`) auf Startseite, 5 Tabs, Navigation, Dynamik, Profil und Suche ein (`promptRevision = 11` erhalten).
- **3.13.6** — Schließt Milchglas Stufe 3–5 ab: Overlays/Sheets/Dialoge/Menüs/Toasts/Segmente (`GlassAppBar`), Unter- und Einstellungsseiten (`extendBodyBehindAppBar` + Abstände) sowie Medien-HUD (`AppBarAni` ohne Blur im verborgenen Zustand, einheitliche `QualityDowngradeBubble`, `AudioPage` mit Hintergrundunschärfe und Kapselindikator in `GalleryViewer`; `promptRevision = 11` erhalten).
- **3.13.7** — Überarbeitet die Startseiten-Kopfleiste zur 3-stufigen Choreografie (Suchleiste zum Kreis → zentriertes Zusammenführen → gemeinsames Schrumpfen, beim Öffnen exakt umgekehrt), macht das Milchglas deutlich lichtdurchlässiger (geringere Deckkraft, stärkerer Blur, leuchtende Kanten) und ergänzt Englisches Shaw-Alphabet auf Abruf (`en-Shaw`, reiner Dart-Konverter + dynamische Schrift `Noto Sans Shavian` in `en_shaw_pack.zip`, SHA-256, Löschverwaltung ; `promptRevision = 11` erhalten).
- **3.13.8** — Behebt einen kritischen Fehler, bei dem das Suchfeld auf `SearchPage` verschwand (Umstellung auf höhenbegrenztes `GlassAppBar` mit explizitem Text-/Hint-Stil), und überarbeitet die Ein-/Ausklapp-Animation der Startseiten-Kopfleiste vollständig zu einer butterweichen, kontinuierlichen Choreografie (540/580 ms, symmetrisches Schrumpfen ohne Umkehr, unveränderlicher Widget-Baum + `RepaintBoundary` + `Visibility`, sofortiges Gleiten im Querformat; `promptRevision = 11` erhalten).
- **3.13.9** — Vereint das Ein-/Ausklappen der Startseiten-Kopfleiste in eine einzige gleichzeitige, geschmeidige Bewegung (`540/580 ms` mit weichem `easeInOutSine`: Suchleiste schrumpft, während Glocke und Avatar dicht rechts anliegen und gemeinsam nach links oben gleiten; exakt umgekehrt beim Öffnen) und behebt den unsichtbaren Cursor im leeren Suchfeld auf `SearchPage` durch Hero-`TextField`-Klonen (statischer `flightShuttleBuilder` + verzögerter Fokus nach Übergang; `promptRevision = 11` erhalten).
- **3.13.10** — Entfernt den äußeren weißen Glasring um den angemeldeten Avatar, sodass er exakt dieselbe Fläche wie die Benachrichtigungs-Schaltfläche hat (`42×42` / `38×38` / `36×36`), und beschleunigt die Startseiten-Kopfleiste (`280/300 ms`, reduziert `150/165 ms`), damit Ein- und Ausklappen vor der unteren Blase (`360/390 ms`) enden (`promptRevision = 11` erhalten).
- **3.13.11** — Überträgt die asymmetrische parabolische Schwerkraftkurve auf die Startseiten-Kopfleiste auf allen Plattformen und Ausrichtungen (`280/300 ms`), rüstet Milchglas auf ultratransparentes Kristallglas der 3. Generation auf (`0.10–0.22`) und bestätigt identische Durchmesser von Avatar und Benachrichtigung (`42/38/36`; `promptRevision = 11` erhalten).
- **3.13.12** — Globale Milchglas-Prüfung: Stellt alle ursprünglich transparenten Overlays (`AppBarAni`-Playerleisten, `GalleryViewer`-Anzeige, `AudioPage`-Steuerung/Hintergrund, `DynamicsPage`/`MinePage`-Kopfzeilen, Dialog-Hintergrundunschärfe) wieder transparent dar und behält Kristallglas nur auf undurchsichtigen Flächen. Stellt zudem das native Android-Smartphone-Querformat (automatischer Vollbildmodus bei Video/Live statt Tablet-Splitscreen) wieder her (`promptRevision = 11` erhalten).
- **3.13.13** — Behebt 5 Ursachen für die gesperrte Querformat-Drehung auf Android-Smartphones (Startseite, Dynamiken, Profil) bei unverändertem automatischem Vollbild in Video/Live. Stellt Kristallglas in den opaken Kopfzeilen von `DynamicsPage`/`MinePage` wieder her (transparente Overlays bleiben transparent) und schreibt `.github/release-notes.md` wieder auf Englisch (`promptRevision = 11` erhalten).
- **3.13.14** — Zentriert die Startseiten-Tableiste im Quer-/Breitbildmodus (Android, Tablet, Windows, Linux) fließend beim Einklappen der 3 oberen linken Rundtasten (`layoutWideTopBar`). Behebt zudem zwei schwere AudioPage-Fehler: eingefrorener Fortschrittsbalken/Play-Pause nach Leitungswechsel und dauerhaft verschwindende Gesamtdauer (`promptRevision = 11` erhalten).
- **3.13.15** — Verschiebt das Abzeichen für lange Bilder in `ImageGridView`-Vorschaubildern von unten rechts nach oben rechts mit Breitenbegrenzung und einzeiliger Auslassung, damit übersetzte Labels nicht mehr mit `CoverTranslateButton` überlappen (`promptRevision = 11` erhalten).
- **3.13.16** — Übernimmt alle 24 Kategorie-A-Stabilitätsfixes von PiliNara und PiliPlus: Akamai-Range-Streaming (403), UPOS-Ports, WBI-Cache, `csrf`-Aktualisierung, `onCloseAll`/`exitDesktopPip`, entkoppeltes `xdg-open` und Wayland-Fix unter Linux, Player-Null-Checks/späte URLs, Download-Neustart, Paginierungsschutz, Startseiten-Retry und `replyCast` `memberV2` (`promptRevision = 11` erhalten).
- **3.13.17** — Integriert PiliPlus-Batches B1, B2, C1 und C2 (24 Punkte): `playOwner`-Wiederherstellung, Pflicht-`isPipMode`, Live-Emote-Rechte, Bild-Fortschrittsoption, freie Suche-Enddaten, saubere PGC-Share-URLs, `app_logo.png`-Schutz, Live-Fanpanel, iOS-`PingFang SC`-Fallback, Münzblitz-Position, Barrierefreiheit, `14px`-Gestenschwelle, gRPC `UpdateAck`/`GetTotalUnread`, Pflicht-`dimension`, `CommonReloadMixin` (19 Dateien), `dlna_dart 0.1.4`, Linux-AppStream, `PlayerBar`-Refactor (`skip`-Migration) und `ThemeExt.bold` in 42 Dateien (`promptRevision = 11` erhalten).
- **3.13.18** — Grundursachen-Fix für AudioPage (Doppel-Audio, totes Play/Pause, erzwungener Backup-Wechsel): `PlPlayerController` in `/audio` pausiert, `MediaProxy` nach `video`/`audio` getrennt, kein `Referer` bei `BiliDroid`/`noReferer`, `stream-lavf-o` per `setProperty`, Filter für mpv-Optionsfehler und explizites `play()`/`pause()` (`promptRevision = 11` erhalten).
- **3.13.19** — Behebt Issue #19 (Windows-Suchseite): begrenzt die `appBar`-Höhe in `SimpleScaffold`, ergänzt `24px` oberen Abstand bei rahmenlosen Fenstern gegen `DragToMoveArea`-Überlappung, macht die gesamte Suchpille anklickbar und fügt `Strg+K` (`Cmd+K` auf macOS) hinzu (`promptRevision = 11` erhalten).
- **3.13.20** — Behebt den Kontrast von Video-Schwarzbild-Hinweisen und Danmaku-Ladespinner (dunkles Milchglas, weißer Text, heller Indikator), ergänzt die Einstellung „Einheitliche Übersetzung bestimmter Begriffe“ (standardmäßig AN) und kürzt IP-Regionen (`Hongkong`, `Macau`, `Taiwan`, `USA` usw.) (`promptRevision = 11` erhalten).
- **3.13.21** — Umfassende Zeichensetzungs-Überarbeitung für alle 159 Sprachen: behebt Apostroph- und Komma-Darstellung in Uigurisch-Latein (`ug-Latn`, ASCII `'` und halbbreite Zeichen, `uey_to_uly_pack.json.gz` neu gebaut), ergänzt `punctuation_normalizer.dart`, repariert bestehende Caches direkt (`promptRevision = 11` erhalten) und entfernt fest codierte CJK-Satzzeichen.
- **3.13.22** — Behebt den Update-Dialog: entfernt den zusätzlichen Commit-Link unter der Beschreibung, repariert den wirkungslosen `Github`-Button beim 302-Fallback (öffnet immer die Release-Seite) und lädt Release Notes ohne REST-Kontingent (`promptRevision = 11` erhalten).
- **3.13.23** — Behebt das teilweise Verdecken des Profilkopfs nach UI-Übersetzung: Treffen übersetzte Texte asynchron ein und der Kopf wird höher, maß die fixierte Sliver-App-Bar ihre expandierte Höhe nicht neu, sodass die unteren Zeilen (Ladeliste und Flotte) hinter der Tab-Leiste abgeschnitten wurden; die Höhe wird nun bei jedem Delegate-Rebuild neu gemessen und die Übersetzungsrevision abonniert (`promptRevision = 11` erhalten).
- **3.13.24** — Aktualisiert die integrierte Shavian-Transliteration (`en-Shaw`) auf shavian-transliteratar v1.0.0: korrigiert die amerikanische Schreibweise (r-gefärbte Ligaturen wie `car` → 𐑒𐑸, LOT-Vokal 𐑪, `and`-Zeichen 𐑯) und unterstützt beide Standards ReadLex (Standard) und General American; ein ReadLex-/General-American-Regler erscheint nur bei Englisch (Shavian) weich aufgeklappt unter der App-Sprachauswahl (`promptRevision = 11` erhalten).
- **3.13.25** — Behebt einen seltenen Fehler, bei dem der unterste Hintergrund des Hauptfensters im hellen Modus eine Volltonfarbe (z. B. Dunkelgrün) annahm und bis zum nächsten Farbwechsel eingefroren blieb. Der Hintergrund wird nun als einfache, deckende Farbschicht gezeichnet und in eine eigene RepaintBoundary gelegt, deren Schlüssel sich bei jeder Farbe und jedem Rotationsdurchlauf ändert – so entsteht bei jedem Farbwechsel eine neue Ebene. Ein transparentes Material erhält die Ink-Effekte.
- **3.13.26** — Behebt Code-Halluzinationen und Endlosschleifen bei der Untertitelübersetzung: einheitliche Degenerationserkennung, früher Stream-Abbruch mit `9B`-Wiederholung, Verwerfen fehlerhafter Micro-Batch-JSON-Slots und `verifierVersion = 3` zur Neuprüfung gespeicherter VTTs (`promptRevision = 11` erhalten).
- **3.13.27** — Fügt HDR- und Live-Photo-Kompatibilität für alle Bilder und Cover hinzu (Micro-Badges oben links, Grau→Orange-Umschaltung, Android 14+ Hardware-HDR, Metadatenerhalt beim Upload, Erscheinungsbild-Einstellungen) sowie Material-You-Milchglas-Ungelesen-Blasen mit elastischem Wegziehen-Platzen und Kaskade von oben nach unten (`promptRevision = 11` erhalten).
- **3.13.28** — Verfeinert die ziehbare Material-You-Milchglas-Ungelesen-Blase: echte Kreisform (Punkt, 1–2 Ziffern, `99+`) mit schlichterem Glas-Look, korrigierte Position oben rechts ohne Verdecken der Glocke oder Clipping, verzögerungsfreies 1:1-Ziehen mit Feder-Rücksprung und lebendiges QQ-Platzen (Blitz, feine Welle, Nebelwölkchen und Tröpfchen; `promptRevision = 11` erhalten).
- **3.13.29** — Fügt plattformübergreifende Migration des offiziellen Bilibili-Caches auf Android, Windows und Linux hinzu (automatische Shizuku-Anfrage beim Start, SAF-/Ordner-Fallback, berechtigungsfreie Desktop-Erkennung inkl. 9-Byte-Header-Entfernung, auswählbare Vorschau, Online-Neuverknüpfung und Offline-Archivierung inkl. Danmaku XML→PB) und platziert runde Ungelesen-Badges innen in den runden Buttons oben rechts am Symbol (`promptRevision = 11` erhalten).
- **3.13.30** — Verwandelt den Import-Button in einen automatischen Erkennungs- und Vergleichsfluss (getrennt nach Video/Audio, klare Hinweise, vorausgewählte Liste mit Alles auswählen oben links, Abbrechen unten links, Bestätigen unten rechts, manuelle Auswahl nur bei Lesefehler) und ergänzt alle Dialoge der App um flüssige Auf-/Zuklapp-Animationen sowie Milchglas-Karten (`promptRevision = 11` erhalten).
- **3.13.31** — Behebt die Shizuku-Erkennung unter Android (`ShizukuProvider` im Manifest, Fehlerweitergabe, `onResume`, doppelter Scan-Pfad). Entfernt die automatische Erkennung beim Öffnen des Cache-Bereichs und den 3-Button-Hinweis. Behebt die fehlende Listenaktualisierung beim Löschen von Cache-Videos in Ordnern und ergänzt eine flüssige Ausblend-/Schrumpf-Animation für Cache-Videos und -Audio. Baut 3-Punkt-Menüs als nicht überdeckende Milchglas-Menüs mit weicher Animation um und aktiviert reaktive KI-Übersetzung in Dialogen/Menüs (`promptRevision = 11` erhalten).

## Verzeichnis der übernommenen Funktionen (aus PiliNara / PiliPlus)

Alles Folgende stammt aus PiliNara (und mittelbar aus PiliPlus); PiliBabel legt die KI-Übersetzungsschicht darüber.

**Oberfläche und Plattformanpassung**
- [x] App je Plattform umbenannt, damit mehrere Clients koexistieren können (PiliBabel installiert sich neben PiliNara)
- [x] Flutter-Rendering im Xiaomi-HyperOS-Minifenster behoben ([#161086](https://github.com/flutter/flutter/issues/161086), via [venera#467](https://github.com/venera-app/venera/pull/467)); prädiktive Zurück-Animation unter Android
- [x] Reihenfolge und Anzahl der „Ich“-Karten anpassbar; Vorschau der Verlaufskarten und Abschnitt „Später ansehen“
- [x] Automatischer Wechsel der Seitenleiste mit einstellbarer Auslösebreite; Bildkopie per langem Druck / Rechtsklick; große MD3E-Stilüberarbeitung

**Schriftsystem** — ein einheitlicher Importpool mit Deduplizierung über Inhalts-Hashes, Danmaku-Schriften im selben Pool, `loadFontFromList` mit ttc-Unterstützung und reine ASCII-Namen für Schriftfamilien.

**Wiedergabe, Minifenster und Qualität** — Minifenster in der App (ziehen, skalieren, SponsorBlock-Sprung, automatisches System-PIP, Selbstrettungsleiste für Livestreams), gleichzeitige Audiowiedergabe, Lautstärke in der App bis 200 %, eigener Video-CDN-Domain und regionale Knotenauswahl mit Latenzmessung, getrennte Standardqualität für Halb- und Vollbild, Sperren der Geschwindigkeit per Wisch nach oben, Tastatursteuerung auf Tablets, SuperChat-Zeitstempel im Livestream, Herzschlag für die Fan-Intimität im Livestream.

**Untertitel, KI und Offline** — zweisprachige Untertitel mit unabhängigem Stil des Zweituntertitels, KI-Untertitelanalyse (eigener OpenAI-kompatibler Endpunkt, Sprung zum Zeitstempel, Vorlagen, gespeicherte Unterhaltungen, sanfter Rückfall ohne Untertitel), WEBVTT-/SRT-Export, Doppelansicht des Offline-Caches mit Ordnerverwaltung und Metadaten-Persistenz, Export von Downloads in den öffentlichen Download-Ordner (Android).

**Danmaku und Blockierung** — verbesserte Skalierung zusammengeführter Danmaku (im Stil von [Pakku.js](https://github.com/xmcp/pakku.js)), listenbasierte visuelle Regex-Blockierung mit Import und Export, SponsorBlock-Sprung in den Abschnitt, Hochenergie-Fortschrittsbalken mit Gauß-Kern.

**Filterung von Empfehlungen / Dynamik / Kommentaren** — Schlüsselwörter für Titel / UP / Kanal, Dauer, Aufrufzahl, Like-Rate, Ausnahme für gefolgte UPs, Filter für nicht autorisierte / nur für Abonnenten zugängliche Videos, geteilte Whitelist, kommerzielle / nicht autorisierte Dynamik, Ausnahme für eigene und angeheftete Kommentare des UPs, zusammengeführter App-+-Web-Feed.

**Dynamik, Suche und Nutzerinfo** — eigene Notizen zu UPs, Notiz ersetzt den Nicknamen an 13 Stellen, unabhängige Sortierung verschachtelter Antworten, lokaler Stichwortsuchfilter, Sprung über b23.tv-Kurzlinks, Abzeichen „nur für Abonnenten“, Schalter zum Ausblenden des Empfehlungsgrunds, Anzeige der Münz-EP.

**Livestream-Verbesserungen** — Panel zum Anlegen des Fan-Medaillons, DLNA-Casting mit Vorrang für HLS, Anzeige der SuperChat-Zeit, untere Bedienleiste des Minifensters zur Selbstrettung.

**Systemintegration und Desktop** — Windows SMTC, Linux MPRIS (`audio_service_mpris`), neu geschriebene Handhabung des Audiofokus.

<details>
<summary>Vollständige ursprüngliche Funktionsliste (wortgetreu aus PiliNara — zum Aufklappen klicken)</summary>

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

## Haftungsausschluss

PiliBabel ist ein persönliches, aus Interesse betriebenes Projekt und wird **nur zum Lernen und Testen** bereitgestellt; bitte lösche es innerhalb von **24 Stunden** nach dem Download.

- PiliBabel ist ein **inoffizieller Client von Drittanbietern** und **weder mit bilibili verbunden noch von bilibili unterstützt oder gesponsert**.
- Alle APIs stammen aus offiziellen öffentlichen Endpunkten; **es werden keine geknackten, überprivilegierten oder Paywalls umgehenden Inhalte** bereitgestellt.
- **Die KI-Übersetzung läuft auf einem Modell-Endpunkt von Drittanbietern.** Standardmäßig ist das bilibilis eigener kostenloser öffentlicher Index-Translate-Dienst; wechselst du zu deiner eigenen API, ist es der von dir eingerichtete Endpunkt. Qualität und Konformität der Übersetzung liegen beim Nutzer und beim gewählten Modellanbieter; dieses Projekt **hostet kein Modell und stellt keinen API-Schlüssel bereit**.
- Respektiere das Urheberrecht und bilibilis Nutzungsbedingungen. Nutze es verantwortungsvoll.

Mit Respekt für die ursprünglichen und vorgelagerten Autorinnen und Autoren und ihr Engagement für Open Source:
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — das direkte Elternprojekt von PiliBabel
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — die quelloffene Übersetzungsmodell-Familie, die die eingebaute Engine aufruft

Sollte ein Inhalt deine Rechte verletzen, kontaktiere uns bitte zur Entfernung.

<br/>

## Lizenz

PiliBabel steht unter der **GNU General Public License v3.0 (GPL-3.0)** — dieselbe Lizenz wie PiliNara, PiliPlus und PiliPala. Als abgeleitetes Werk **muss PiliBabel ebenfalls unter GPL-3.0 verbreitet werden**: Du darfst es frei nutzen, studieren, teilen und verändern, sofern du dieselbe Lizenz, die Urheberrechtshinweise und diesen Lizenztext beibehältst. Siehe [`LICENSE`](./LICENSE).

Komponenten von Drittanbietern (Flutter-Pakete, [`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect), [`media-kit`](https://github.com/media-kit/media-kit), [`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer), [`dio`](https://pub.dev/packages/dio) usw.) bleiben unter ihren eigenen Lizenzen.

Die mitgelieferte Schrift **霞鹜文楷** steht separat unter der **SIL Open Font License 1.1**; ihr Lizenztext wird der App als `assets/fonts/LXGWWenKai-OFL.txt` beiliegen.

<br/>

## Danksagung

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — bilibilis quelloffene Übersetzungsmodell-Familie und der kostenlose öffentliche Endpunkt hinter der eingebauten Engine
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) (霞鹜文楷) — die quelloffene chinesische Schrift, die der App beiliegt, unter der SIL Open Font License 1.1
- und weitere
- Inspiriert von bilibilis offizieller „KI-Oberflächenübersetzung“.
<br/>

---

> **Hinweis zur Dokumentsprache.** Diese README und ihre Übersetzungen werden mit Hilfe von KI-Übersetzungswerkzeugen erstellt und gepflegt; bei abweichenden Formulierungen ist die englische Fassung maßgeblich.
