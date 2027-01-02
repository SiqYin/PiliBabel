> **Dichiarazione:** distribuire i pacchetti di installazione di PiliBabel senza autorizzazione costituisce una violazione. Scaricate solo dal canale ufficiale [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Testo completo: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <p><sub><i>Logo: una Torre di Babele a spirale astratta e d’avanguardia — cinque mezzelune bianche affilate che salgono con ritmo, simbolo delle lingue che convergono oltre ogni barriera.</i></sub></p>
    <h1>PiliBabel</h1>
    <p><b>Un client Bilibili di terze parti con traduzione basata su IA.</b></p>
    <p>Babel — abbattere la barriera linguistica, così che chiunque possa godersi bilibili nella propria lingua.</p>
    <p>Unisce l'inventario ufficiale di 151 lingue di bilibili con altre 7 che non copre - cinese tradizionale, wu semplificato e tradizionale, hokkien di Taiwan, e zhuang, Tâi-gí.</p>
    <p>La traduzione funziona subito, così com'è, sul modello gratuito di bilibili stesso — nessuna chiave API richiesta.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <b>Italiano</b> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_en_home.jpg" width="32%" alt="Home" />
    <img src="assets/screenshots/readme_en_dynamics.jpg" width="32%" alt="Dinamiche" />
    <img src="assets/screenshots/readme_en_mine.jpg" width="32%" alt="Il mio profilo" />
</div>

<br/>

> **Avvertenza.** PiliBabel è un client **non ufficiale, open-source, di terze parti**. **Non è affiliato, appoggiato né sponsorizzato** da bilibili / bilibili Inc. Tutte le API sono raccolte dagli endpoint pubblici ufficiali; **nessun contenuto a pagamento viene sbloccato o craccato**. Si prega di leggere per intero le sezioni [Avvertenza](#avvertenza) e [Licenza](#licenza).

## Che cos'è PiliBabel?

PiliBabel è un **fork di terze parti e indipendente, costruito sopra [PiliNara](https://github.com/Starfallan/PiliNara)**, e eredita tutto ciò che PiliNara eredita:

```
bilibili (API pubbliche ufficiali)
        ▲
   PiliPala / PiliPalaX        — il progetto originale
        ▲
   PiliPlus                    — fork attivo
        ▲
   PiliNara                    — fork di PiliPlus (ritocchi personali)
        ▲
   PiliBabel  ← sei qui        — fork di PiliNara
```

PiliBabel conserva **ogni funzionalità di PiliNara / PiliPlus** (vedi il [registro delle funzionalità ereditate](#registro-delle-funzionalità-ereditate-da-pilinara--piliplus) verso il fondo) e aggiunge **due capacità di punta che i client upstream non hanno**:

> **Traduzione IA di interfaccia e contenuti** — l'intera app (etichette dell'interfaccia, titoli dei video, nomi degli UP, commenti, dinamiche, feed e persino i danmaku in diretta, i commenti volanti che scorrono sul video) viene resa nella lingua che **tu** scegli.

E dalla versione 1.0 lo fa **immediatamente, senza configurazione**: il modello di traduzione è **integrato**. bilibili ha reso open-source la propria famiglia di modelli di traduzione, [Index-Translate](https://github.com/bilibili/Index-Translate), e la serve da un endpoint pubblico gratuito. PiliBabel viene distribuito già puntato a esso, quindi la traduzione funziona appena installi l'app — senza registrazione, senza chiave, senza bolletta. Se preferisci usare il tuo modello, la strada della API propria è ancora lì, a un tocco di distanza.

> **L'audio in cuffia che resta davvero sincronizzato** — con cuffie Bluetooth o con filo, il suono non resta più indietro rispetto all'immagine. L'app ufficiale ci riesce; PiliNara e PiliPlus no, così come vengono distribuiti. PiliBabel ora chiede a mpv prima **AudioTrack**, che *misura* la latenza dell'uscita audio nello stesso modo in cui lo fa il client ufficiale, invece di **OpenSL ES**, che la *stima* soltanto.

## Funzionalità principali

- **Audio in cuffia sincronizzato.** Il player ora usa di default il backend **AudioTrack** di mpv (ordine `audiotrack,aaudio,opensles`) invece di **OpenSL ES**. AudioTrack riporta una latenza di uscita *misurata* — legge il conteggio dei frame riprodotti e il timestamp di presentazione del dispositivo — che è esattamente come l'app ufficiale di bilibili e il `MediaSync` di Android stesso tengono insieme immagine e suono. OpenSL ES la *stima* soltanto, quindi con le cuffie Bluetooth l'orologio dell'audio derivava e l'immagine veniva mostrata in anticipo. Nei test, il ritardo è praticamente sparito. Riordinalo quando vuoi in Impostazioni → Video → Dispositivo di uscita audio.

- **Traduzione IA, ovunque.** Schede di navigazione, schede video, pagine di dettaglio, commenti, dinamiche e le superfici Profilo / Preferiti / Cronologia / Messaggi / Ricerca — una passata globale copre **~1.650+ stringhe di interfaccia**, più i contenuti dinamici (titoli, nomi degli autori, conteggi delle azioni).
- **Due motori, un interruttore.** *Integrato* (predefinito) usa l'endpoint gratuito ufficiale **Index-Translate** di bilibili (livelli `Auto / 2B / 9B / 35B`; `Auto` instrada la UI dal vivo verso il rapido `Index-Translate-2B` con interruttore di circuito e recupero `2B` immediato). *API personale* punta a qualsiasi endpoint compatibile OpenAI `/chat/completions`; riepilogo e traduzione restano **indipendenti**.
- **Un'unica lista di lingue per entrambi i motori.** La lista delle lingue di destinazione non è divisa per motore — viene offerta la stessa lista qualunque motore tu scelga. Unisce le **151 lingue** del modello ufficiale di bilibili con **altre 7 che non copre** — cinese tradizionale, wu semplificato e tradizionale, hokkien di Taiwan, e zhuang, Tâi-gí. Le varianti regionali e di scrittura restano **voci separate** invece di essere fuse — l'arabo marocchino / egiziano / najdi / levantino sono scelte ciascuna a sé, così come serbo, uzbeko e urdu cirillico contro latino.
- **Onestà sulla copertura.** Le lingue dentro l'inventario ufficiale sono coperte dal modello di bilibili. Le poche fuori — cinese tradizionale, wu semplificato e tradizionale, hokkien di Taiwan e zhuang, Tâi-gí — restano comunque nella lista, contrassegnate come tali, così sai a colpo d'occhio che un risultato migliore potrebbe richiedere il tuo modello.
- **Tradotto una volta, e resta fisso.** Ogni stringa sorgente viene tradotta **esattamente una volta**; il risultato è persistito localmente e **mai ritradotto** quando riapri una schermata — lo stesso principio del client ufficiale, per traduzioni stabili e prevedibili.
- **Interruttore Originale ⇄ Traduzione per ogni commento** (una piccola icona, non una parola cinese). `@menzioni / [emoji] / #argomenti# / link` vengono preservati come token, e **i commenti contenenti hyperlink si traducono comunque mantenendo il link cliccabile**.
- **Traduzione dei danmaku (弹幕)** — un interruttore indipendente nella riga di controlli in alto a destra del player, **spento di default** e protetto da una conferma il cui testo è esso stesso tradotto. Una volta attivato, i danmaku davanti alla testina di riproduzione vengono pre-tradotti in **blocchi di ~15 secondi** (saltare a metà video è gestito correttamente, non dall'inizio), così la traduzione è di solito pronta quando il commento scorre sullo schermo.
- **Interruttore della modalità di ragionamento** (`enable_thinking`) per qualità contro velocità, più i pulsanti **"prova traduzione"** e **svuota cache** nelle impostazioni.
- **Cambio lingua rapido**: richieste a lotti con concorrenza limitata su una cache persistente; cambiare lingua ricostruisce forzatamente la schermata corrente una volta, così non resti a fissare testo non tradotto. Disattivare la traduzione IA riporta tutta l'interfaccia al testo originale e non emette alcuna richiesta.
- **Onboarding al primo avvio.** La prima volta che apri l'app, una finestra di dialogo in inglese propone di attivare la traduzione. Accettandola si attiva la traduzione, si seleziona il modello integrato, si apre la pagina delle impostazioni IA e viene subito chiesta la lingua che vuoi — così un nuovo utente passa dall'installazione all'app tradotta in due tocchi.
- **Riproduzione che funziona in tutto il mondo.** PiliBabel seleziona il bordo oltreoceano (globale **Akamai**, `mirror*ov`, `cn-hk-eq-bcache`) che il `playurl` instradato geograficamente di bilibili già offre, invece di bloccarti su un nodo della Cina continentale (Aliyun/Shenzhen) — così gli utenti fuori dalla Cina continentale non si bloccano più ("l'audio continua, il video si congela"). Puoi comunque fissare manualmente un CDN nelle Impostazioni.
- **Una pagina "Tema e colore", in stile Material You.** Chiaro / scuro / segui-il-sistema si scelgono tra **tre schede di anteprima dal vivo** — ognuna rende una miniatura della vera interfaccia nei colori esatti che quella modalità applicherebbe (la scheda "segui il sistema" è divisa in diagonale, chiaro sopra scuro). Sotto di esse: **colore dinamico** (preso dallo sfondo di sistema dove il dispositivo lo supporta), **scuro ad alto contrasto** (superfici nero puro, più riposante per gli occhi di notte) e **player sempre scuro**. La metà colore mantiene l'intera tavolozza FlexScheme — **19 colori seme** più uno **"stile di tavolozza"** separato che decide come ogni colore dei contenitori deriva dal seme, indipendentemente dal seme che scegli.
- **LXGW WenKai inclusa nell'app.** Il carattere **LXGW WenKai (霞鹜文楷)** è **incluso e impostato come predefinito** — un carattere cinese caldo e molto leggibile che hai appena installi l'app, invece di cercarlo in un selettore. Si applica a tutta l'interfaccia *e* ai danmaku. Puoi comunque tornare al carattere di sistema, scegliere qualsiasi carattere di sistema installato o importare il tuo `.ttf` / `.otf` / `.ttc`; un carattere che avevi esplicitamente scelto prima viene conservato attraverso l'aggiornamento. Peso e dimensione restano regolabili come prima.

## Cache audio offline e download in cartella locale (esclusivo di PiliBabel)

Due capacità che PiliNara / PiliPlus a monte non hanno — entrambe pensate per possedere davvero i tuoi media offline.

### Cache audio (cache offline solo audio)

- **La traccia, non il video.** Una voce *Cache audio* sta subito sotto *Cache video* nel menu della pagina del video, più un pulsante dedicato per la cache audio nella barra in alto della pagina video in ascolto.
- **Scegli il livello di qualità.** Hi-Res senza perdita, Dolby Atmos, 192K, 132K o 64K — la stessa lista predefinita usata dal selettore qualità video.
- **Contenitore originale, nessuna transcodifica.** Il file viene scritto esattamente come il CDN lo serve: `m4a`, `mp3`, `flac`, `wav`, `aac` o `ogg`.
- **Un modulo suo.** La pagina cache è divisa in *Video in cache* / *Audio in cache* e ricorda in quale modulo eri l'ultima volta.
- Toccare un elemento audio in cache apre subito il player audio; gli elementi si eliminano uno a uno o in blocco.

### Download in cartella locale

- **Una voce di menu sua.** *Download in cartella locale* è una voce separata nel menu della pagina del video, proprio sotto *Cache audio* — fare cache dentro l'app e salvare in una cartella sono due azioni diverse.
- **Scaricare video o scaricare audio.** La voce chiede prima quale dei due, poi chiede il livello di qualità (selettore qualità video / audio).
- **La tua cartella, le tue regole.** Scegli qualsiasi cartella tramite il gestore file di sistema (Impostazioni → *Download in cartella locale*) e cambiala o svuotala quando vuoi. Se non ne hai ancora scelta una, il selettore cartelle si apre al momento.
- **File riproducibili direttamente.** Il video viene scaricato come unico flusso muxato (`fnval=1`), quindi ciò che arriva su disco è un normale MP4 da dare a qualsiasi player — nessun flusso secondario da ricucire.
- **L'audio mantiene il suo formato originale** — nessuna transcodifica, esattamente come la cache in-app.
- I file prendono il nome dal titolo del video e non sovrascrivono mai un download esistente.

## I due motori di traduzione

| | Integrato (predefinito) | API propria |
|---|---|---|
| Modello | bilibili **Index-Translate** (`Auto / 2B / 9B / 35B`) | qualsiasi modello compatibile OpenAI |
| Endpoint | `index-translate.bilibili.com/v1` | il tuo URL base |
| Chiave API | **non necessaria** | la tua |
| Costo | gratuito | ciò che il tuo provider addebita |
| Richieste | micro-batch JSON (6 visibili / 8 precarico) + fallback 4× | in batch (≤ 16 per richiesta) |
| Lingue extra | — | qualsiasi lingua che il tuo modello conosca |

**Micro-batch JSON sul motore integrato.** PiliBabel invia piccoli micro-batch JSON (6 testi visibili / 8 di precarico per richiesta) riducendo di ~6–8× i viaggi HTTP. In caso di risposta malformata, solo gli slot errati vengono ritradotti con fallback automatico a 4 richieste singole parallele.

**Aggiornamento dalla 0.3.x.** Le tue impostazioni della API propria — URL base, chiave e modello — sono **lasciate esattamente come le hai configurate**. La selezione del motore torna semplicemente predefinita sul modello integrato, quindi al primo avvio dopo l'aggiornamento sarai sul modello gratuito di bilibili; apri *Impostazioni → IA → Funzioni IA → motore di traduzione* e torna ad *API propria* per rientrare immediatamente nella configurazione precedente.

## Come funziona la traduzione IA dell'interfaccia (tecnico)

Il repository **non ha un livello di risorse i18n / ARB** — le stringhe dell'interfaccia sono cinese hardcoded. Invece di riscrivere ogni widget, PiliBabel aggiunge sopra un sottile livello di traduzione:

1. **Un wrapper globale di ricerca.** `lib/services/ui_translate/` espone un `uiTx(String src)` di livello superiore. Il testo dei widget che era `Text('中文')` diventa `Text(uiTx('中文'))`. Un **codemod** scriptato l'ha applicato a tutto il progetto (`tool/ui_translate_*.py`) — circa **223 file / ~1.650+ stringhe** — rimuovendo automaticamente la parola chiave `const` ormai non valida dove necessario (inclusi i generici come `const X<T>(...)` e i nomi puntati come `const Positioned.fill(...)`, e convertendo le dichiarazioni lista/mappa `static const` in `static final`).
2. **Un nucleo `GetxService`** (`ui_translate_service.dart`):
   - una cache persistente **sorgente → traduzione** (basata su GetStorage), così ogni stringa è tradotta una volta e riutilizzata per sempre;
   - `tx()` legge prima un `RxInt revision`, poi decide: se disattivato → restituisce l'originale; se la destinazione è il **cinese semplificato (`zh-CN`)**, restituisce l'originale senza richiesta API (i contenuti sorgente di bilibili sono nella stragrande maggioranza cinese semplificato). Ogni altra destinazione — incluso cinese tradizionale, cantonese, wu/shanghaiese e hokkien/min nan — passa dal motore configurato; la sola appartenenza alla famiglia cinese non salta la traduzione. Poi serve dalla cache o **accoda**;
   - le stringhe in coda sono gestite da un **pool continuo di worker** su 4 code LIFO limitate (`urgent` ↔ visibili max 96 > nickname max 96 > precarico max 300, max 3 worker), throttle periodico `250ms` e salvataggio dirty-flag `4s` + flush in background. Dimensioni: integrato **6 / 8**, API personale **≤ 16 (≤ 10 paralleli)**.
3. **Risoluzione del motore.** `TranslateProvider` (`builtin` / `custom`) decide quale URL, chiave e modello usa il trasporto; per il resto i due motori condividono un solo percorso di codice e una sola lista lingue, quindi cambiare motore è una singola impostazione e mai un insieme di funzioni diverso.
4. **Il trasporto** riusa lo stesso canale **streaming** già verificato del riepilogo video IA — `AiChatService.streamChat` → `{base}/chat/completions` con `stream: true` (compatibile con gateway che supportano solo lo streaming) — esteso così che la traduzione possa usare `apiUrl` / `apiKey` / `model` **propri** e un flag `enable_thinking`. La modifica è **retrocompatibile**, quindi il riepilogo video continua a funzionare invariato.
5. **Le frasi interpolate** usano `uiTxP(template, args)`: un'intera frase con segnaposto `{0}`/`{1}` viene tradotta come un'unica chiave stabile (il prompt chiede al modello di conservare i segnaposto), poi i valori vengono ri-sostituiti — così le stringhe in stile `"共 {0} 条"` si traducono senza stravolgere le parti dinamiche.
6. **Tabella lingue** (`app_language.dart`): ogni `AppLanguage` porta un autonimo di visualizzazione, una stringa prompt `toModel` che codifica le convenzioni di scrittura/regione e un flag che dice se l'inventario ufficiale di bilibili la copre. Le regole di scrittura (semplificato contro tradizionale e le istruzioni di coerenza dialettale) raggiungono il modello solo tramite il prompt, e un passaggio di normalizzazione deterministica sul client corregge poi i glifi sfuggiti.
7. **I commenti** passano da `uiTxComment(text, id)`, mantenendo `@ / [emoji] / #argomento# / link` come token intatti; gli span di rich text che portano link vengono tradotti preservando il riconoscitore di link, e un insieme di id per commento pilota l'interruttore Originale ⇄ Traduzione.
8. **Danmaku** (`danmaku/view.dart`): quando attivo, il precaricamento scorre `[cursore, +15s]` a passi di `3s` con scansione completa dei bucket `100ms` su un pool HTTP di background isolato (`6` connessioni, semaforo); i danmaku live leggono solo la cache sincrona `txCachedOnly`.
9. **Chiavi di archiviazione**: `uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`. **Interfaccia impostazioni**: una sola pagina di primo livello "Funzioni IA" (`lib/pages/setting/ui_translate/`) con blocchi indipendenti per riepilogo video IA e traduzione IA.

**CDN mondiale (`VideoUtils.getCdnUrl`).** Gli URL dello stream sono firmati, e riscrivere l'host di un URL lo fa rifiutare con 403 — quindi la riproduzione non riscrive mai gli host. PiliBabel restituisce l'URL instradato geograficamente che bilibili dà all'IP del client, e quando la lista dei candidati contiene già un bordo oltreoceano (`*.akamaized.net`, `mirror(cos|ali|hw)ov`, `cn-hk-eq-bcache`) quello è preferito. I download, dove uno scambio di host è sicuro, preferiscono inoltre il bordo globale Akamai e passano al prossimo candidato firmato quando una linea si blocca o rifiuta un resume. I link P2P `/v/resource` grezzi ricadono ancora nel relay esistente per evitare 404.

**Compromessi di progetto / limiti noti.** Poiché le stringhe sono avvolte sul posto invece che estratte in risorse, alcuni parametri stringa fuori da `Text` e alcuni span di rich text vengono ancora riempiti incrementalmente. Le stringhe che fanno anche da **chiavi logiche** (confrontate con `==`, usate come nomi di scheda come `简介`, o etichette di enum usate negli switch) volutamente **non** vengono avvolte in blocco, per non rompere i comportamenti. La traduzione dei danmaku è best-effort su una tela che scorre — con danmaku estremamente densi puoi vedere brevemente l'originale prima che arrivi la traduzione. La traduzione richiede rete; senza, le destinazioni non cinesi semplicemente non hanno effetto. L'endpoint integrato è un servizio pubblico gratuito gestito da bilibili — se mai fosse limitato o indisponibile, l'app te lo dice e puoi passare alla tua API.

## Compilazione e verifica

L'app è costruita con un SDK Flutter patchato più i pacchetti patchati `material_ui` / `cupertino_ui` tramite `lib/scripts/patch.ps1` e `lib/scripts/build.ps1` (esattamente come PiliNara / PiliPlus). GitHub Actions produce un **APK di debug** a ogni push (`.github/workflows/ui-translate-debug.yml`), e **pubblicare un tag `v*` compila e pubblica automaticamente artefatti Android, Windows e Linux** (`.github/workflows/release.yml`, `win_x64.yml`, `linux_x64.yml`).

<br/>

## Piattaforme
- [x] Android
- [ ] iOS
- [ ] Pad
- [x] Windows
- [x] Linux

PiliBabel distribuisce build **Android (APK), Windows e Linux** dai Releases; iOS/Pad non sono ancora pacchettizzati in questo fork.

<br/>

## Download

Prendi una build dai **Releases**, oppure clona il repository e compila in locale.

### Arch Linux

Grazie a [@nlsdt](https://github.com/nlsdt) per il pacchetto (la ricetta PiliNara vale anche per PiliBabel).

```bash
sudo pacman -S pilinara      # tramite il repository Arch Linux CN
paru -S pilinara-bin         # o tramite AUR: pilinara-bin (precompilato) / pilinara (sorgenti)
```

<br/>

## Cronologia delle modifiche: 2.6.x → 3.13.31

Sintesi delle tappe principali; la cronologia dettagliata è disponibile in `CHANGELOG.md`.

- **2.6.x–3.8.x** — Cache audio offline e download locali, base CDN estera e gRPC, riproduzione adattiva, glossario multilingue giochi/VTuber, sottotitoli IA in tempo reale, pre-traduzione danmaku a lotti e interfaccia speculare RTL.
- **3.9.x–3.10.21** — Sincronizzazione PiliNara, ricerca immediata semplificato/tradizionale, lingua di sistema, audio separato, editor layout a schermo intero, commenti a thread, cronologia locale senza accesso, mongolo tradizionale offline (`mn-Mong`) con font ridotto e trascinamento finestra senza bordi.
- **3.10.22–3.10.35** — Sincronizzazione PiliNara 2.2.1 e PiliPlus (`PiliBabelData` portatile, doppio tocco a due dita per i danmaku, SponsorBlock `bsb.prts.cc`, filtro elenchi, controllo `skip`), sottotitoli senza blocchi, ID video singolo BV, copia del testo tradotto e revisione di `GlossaryMatcher` (disambiguazione contestuale, nomi propri brevi, pulizia Ruby/Wiki, ricerca inversa e titolo video nei danmaku).
- **3.11.0** — Perfeziona il glossario (normalizzazione tradizionale→semplificato in ingresso, +64 filtri di parole comuni, contesto condiviso per singolo video su sottotitoli/danmaku e titolo video nei sottotitoli) e completa l’espansione ufficiale in 3 fasi (+8.818 campi, +5.685 voci complete in 5 lingue fino a 31.014 / 34.663 su 20 giochi; 34.684 termini integrati inclusi `ananta`, `genshin`, `wuwa`, `hi3`, `ak`, `ba` 100%, `bd` 100%, `zzz` e `imas`/`holo`/`niji`).
- **3.11.1** — Velocizza `GlossaryMatcher` con indice a maschera di bit per prefisso di 2 unità, scansione a passaggio singolo di contesto e termini, tabella O(1) BMP tradizionale→semplificato e percorsi critici senza allocazioni (indice 7,6× più rapido a ~260 ms, ricerca esatta 35×, scansione feed/EN/sottotitoli/danmaku 102×–660×, commenti di 500 caratteri 763× più rapidi a 5,8 ms; parità totale e cache preservata).
- **3.11.2** — Risolve rallentamenti e errori della traduzione integrata: selettore modello (`Auto / 2B / 9B / 35B`) con fallback automatico (`Index-Translate-2B` predefinito, controllo `35B/9B` in background, ripiego su 504), coda precache separata a finestre, annullamento reale `CancelToken` (`25s/75s`), tentativi con backoff (`2s→300s`), pool Keep-Alive e fallback sottotitoli a 4 vie (20 voci a caldo `1.07s` / `0.49s` med., 20 righe `3.50s`, cache mantenuta).
- **3.11.3** — Corregge tre voci `0 min` nel timer di spegnimento (verifica segnaposto, autoriparazione cache, modelli fissi) e i pulsanti inferiori tagliati (`Wrap`); migliora il pulsante **Traccia audio** in basso a destra nel lettore (icona + etichetta, evidenziazione, spunte, posizione mantenuta) e sostituisce l'interruttore in *Impostazioni → Traduzione IA* con 2 scelte (*Segui lingua* / *Audio originale*, cache mantenuta).
- **3.11.4** — Sincronizzazione PiliNara/PiliPlus: rifacimento fusione danmaku (indice invertito, IPC colonnare, Worker condiviso, decodifica offline), pulizia ciclo di vita e riferimenti PiP, contesto multi-P e salto timestamp IA, rinnovo automatico token e Geetest4, SponsorBlock AIGC/nodi/salto ms, selettore con ricerca, limitazione popolari, guardia TCP/like continuo/copia live, correzioni CDN/volume e desktop (cache mantenuta).
- **3.11.5** — Hotfix di emergenza per la schermata bianca all'avvio causata dal numero errato di campi Hive in `LoginAccountAdapter` (`writeByte(6)` → `writeByte(5)`), con autoriparazione senza perdita di `account.hive` e filtro rigoroso delle pre-release (cache mantenuta).
- **3.12.0** — Grande rinnovamento UI a bolle Material You (M3 Expressive) e animazioni globali (palette Material You e funzioni preservate): barra inferiore flottante attiva di default con chiusura/apertura parabolica a «muro invisibile», morphing continuo 1:1 su singolo livello e indicatore attivo bloccato su indice normalizzato; *Impostazioni → Stile e animazioni* (PiliBabel/PiliPlus classico, Completo/Ridotto/Disattivato, anteprima) e avviso a bolla automatico su dispositivi modesti; espansione testi tradotti legata a `Pref.videoTitleFull`, correzioni troncamenti, adattamento multipiattaforma telefono/tablet/desktop, ripristino `LoginAccountAdapter` e barra di ricerca (cache mantenuta).
- **3.12.1** — Correzione alla radice del controllo aggiornamenti: `?per_page=10` (~26 KB gzip) e timeout Dio `10s`, impedisce al ritentativo da 10 s di chiudere il dialogo attivo (con deduplica), stop immediato su `HTTP 403/429` con fallback redirect `/releases/latest`, intervallo ridotto a `15 min` e confronto SemVer per le pre-release (cache mantenuta).
- **3.12.2** — Rinnovamento completo di scheduler traduzioni UI, throughput, cache, fusione rich-text e isolamento pipeline danmaku (P0–P3): throttle periodico `250ms`, worker pool continuo con code LIFO limitate a 4 livelli (titoli/UI > nickname > precache max 3), `Index-Translate-2B` rapido per UI live in `auto` (timeout `10s`, sonda frase intera `4s`, fallback immediato `2B`), micro-batch JSON (6/8) con fallback, pretraduzione titoli in `RcmdController` e `HotController`, migrazione di tutte le 201 chiamate dinamiche `uiTx` a `uiTxP`, salvataggio `4s` con dirty flag e flush in background, `RichTextTranslationMerger` per commenti/dinamiche, pool HTTP separati `interactive` (12) e `background` (6), `AsyncSemaphore`, lookup `txCachedOnly` per danmaku, anticipo `3s` e pretraduzione incrementale (cache mantenuta).
- **3.12.3** — Completati gli ultimi ritocchi ed estensione alle schermate secondarie: migrate le ultime 3 chiamate `uiTx` multilinea dinamiche a `uiTxP` (0 rimaste in `lib/`), corretto `_effectivePrecacheBatchSize` in `_pumpWorkers()`, aggiunta la pre-traduzione dei titoli in ricerca, video autore, correlati e feed dinamico, esteso `RichTextTranslationMerger` a repost e articoli opus (codice/LaTeX invariati), e aggiornata l'architettura tecnica in tutti i 45 README (`promptRevision = 11` preservato).
- **3.12.4** — Rifiniture UI, transizioni fluide e Android Live Updates a doppio livello senza whitelist: rimossa la vecchia `NavigationBar` in Tema e colore; passaggio `PiliBabel ⇄ PiliPlus` fluido (`alwaysAnimate`, tema differito, morphing delle schede); icona Layout e animazioni sostituita con `Icons.dashboard_customize_outlined`; aggiunta animazione rapida a bolla e scorrimento schede vecchie al pull-to-refresh home (latenza zero); avviso di riduzione qualità ridisegnato come bolla flottante Material You (sfocatura opzionale, molla, barra 10s); migliorato `MediaSession` (titoli tradotti, copertina JPG, velocità) e `Notification.ProgressStyle` Android 16+ per download e sottotitoli con fallback e interruttore (`promptRevision = 11` preservato).
- **3.12.5** — Riepilogo video IA unificato (Opzione A): unisce il riepilogo ufficiale gratuito di Bilibili e la chat IA compatibile OpenAI in un unico pulsante `AI` attivo di default con selettore `BubbleSegmentedControl`, apre il riepilogo gratuito senza API personalizzata, traduce `summary`/`title`/`content` via `uiTx`, aggiunge salto temporale, copia/aggiorna, schede guida e unifica le impostazioni (`promptRevision = 11` preservato).
- **3.13.0** — Rinnovamento completo dell'icona (`C5-5D`): sostituisce la vecchia torre e la `P` verde su tutte le piattaforme con una nuova Torre di Babele a spirale di 5 mezzelune bianche sul gradiente `#000000 → #3A6DA2` — icone launcher, vettore adattivo Android e icona notifiche/Live Updates, splash screen Android/iOS, `.ico` Windows, icone macOS/Linux, avatar «Tutti» in Dinamiche, pagina Info, badge di salvataggio e tutti i 45 README (`promptRevision = 11` preservato).
- **3.13.1** — Sostituisce lo spazio grande quanto una scheda «Visto qui l'ultima volta» nella home con un sottile divisore a bolla orizzontale (`RcmdLastSeenDivider` via `SliverMainAxisGroup`) con traduzione reattiva `uiTx` e precaricamento, e aggiorna tutti i 9 screenshot dimostrativi EN/ZH/JA (`promptRevision = 11` mantenuto).
- **3.13.2** — Aggiunge la rotazione automatica del colore sullo spettro (attiva per impostazione predefinita, all'avvio e alla ripresa, ciclo di 1–100 passi, modalità Mai ripetere e reset dell'origine toccando di nuovo il colore) e unifica l'UI a bolle PiliBabel su tablet Android, Windows e Linux (pulsanti circolari in alto a sinistra, barra fluttuante centrale a larghezza dinamica, griglia a 6 colonne e chiusura/apertura parabolica con la rotella del mouse; `promptRevision = 11` mantenuto).
- **3.13.3** — Corregge la posizione dei pulsanti circolari in alto a sinistra e centra la campanella delle notifiche su tablet Android, Windows e Linux; velocizza il caricamento iniziale del feed (riuso prefetch, caricamento parallelo su schermo largo, init WebView2 differito); rende fluide le animazioni simultanee e il passaggio tra colore dinamico e rotazione (`AppTransitionScheduler`, `RepaintBoundary`); e accelera sottotitoli e danmaku con corsia rapida `2B`, microblocchi da 8 righe, recupero JSON parziale e pool interattivo (`promptRevision = 11` mantenuto).
- **3.13.4** — Corregge le collisioni di traduzione nelle schede profilo (traduzioni brevi fissate in 10 lingue e aggiornamento reattivo di `MemberPage` / `UserInfoCard`), collega alla traduzione IA oltre 17 file verificati, aggiunge il supporto completo alla modalità orizzontale su smartphone Android (attivo di default con migrazione unica, barra compatta da `52px`, intestazione affiancata) e sincronizza la chiusura/apertura parabolica tra barra superiore e bolla inferiore su tutte le piattaforme (`promptRevision = 11` mantenuto).
- **3.13.5** — Aggiunge uiguro latino su richiesta (`ug-Latn`, ULY 2008, LTR con maiuscole corrette) e converte mongolo tradizionale (`mn-Mong`, lessico + font `Noto Sans Mongolian`, ~689 KB risparmiati) in pacchetti scaricabili con progresso fluido, multi-CDN, verifica SHA-256 e rimozione quando inattivi; introduce inoltre vetro smerigliato Lotti 1–2 (`GlassSurface`, 3 intensità, OLED, `BackdropGroup`) su home, 5 schede, navigazione, dinamiche, profilo e ricerca (`promptRevision = 11` mantenuto).
- **3.13.6** — Completa vetro smerigliato Lotti 3–5: overlay, fogli, dialoghi, menu, Toast e segmenti (`GlassAppBar`), pagine secondarie e impostazioni (`extendBodyBehindAppBar` + margini) e immersione media (HUD `AppBarAni` senza sfocatura quando nascosto, `QualityDowngradeBubble` unificato, `AudioPage` con sfondo sfocato e indicatore a capsula `GalleryViewer`; `promptRevision = 11` mantenuto).
- **3.13.7** — Rinnova la barra superiore home in 3 fasi (ricerca in cerchio → fusione centrale → riduzione congiunta, inverso esatto in apertura), rende il vetro smerigliato davvero traslucido (opacità ridotta, blur aumentato, bordi luminosi) e aggiunge l'inglese shaviano su richiesta (`en-Shaw`, motore Dart puro + font `Noto Sans Shavian` dinamico in `en_shaw_pack.zip`, SHA-256, rimozione se inattivo; `promptRevision = 11` mantenuto).
- **3.13.8** — Corregge un bug critico per cui la casella di ricerca spariva in `SearchPage` (passaggio a `GlassAppBar` con altezza limitata e stile testo esplicito) e rinnova completamente l'animazione della barra superiore home per una fluidità continua (540/580 ms, contrazione simmetrica senza inversione, albero widget invariante + `RepaintBoundary` + `Visibility` persistente, scorrimento immediato su schermo largo; `promptRevision = 11` mantenuto).
- **3.13.9** — Unifica la chiusura/apertura della barra superiore in un unico movimento continuo simultaneo (`540/580 ms` con morbido `easeInOutSine`: la ricerca si contrae mentre campanella e avatar restano aderenti a destra e scorrono insieme verso alto-sinistra; inverso esatto in apertura) e corregge il cursore invisibile a campo vuoto in `SearchPage` dovuto alla clonazione Hero del `TextField` (`flightShuttleBuilder` statico + focus differito; `promptRevision = 11` mantenuto).
- **3.13.10** — Rimuove il bordo bianco esterno dall'avatar connesso per avere esattamente la stessa area del pulsante notifiche (`42×42` / `38×38` / `36×36`) e velocizza la barra superiore (`280/300 ms`, ridotto `150/165 ms`) così chiusura e apertura terminano prima della bolla inferiore (`360/390 ms`; `promptRevision = 11` mantenuto).
- **3.13.11** — Applica la curva parabolica gravitazionale asimmetrica alla barra superiore su tutte le piattaforme e orientamenti (`280/300 ms`), evolve il vetro smerigliato a cristallo ultratrasparente di 3ª generazione (`0.10–0.22`) e conferma diametri identici tra avatar e notifiche (`42/38/36`; `promptRevision = 11` mantenuto).
- **3.13.12** — Audit globale del vetro smerigliato: ripristina la trasparenza su tutte le sovrapposizioni originariamente trasparenti (barre `AppBarAni`, indicatore `GalleryViewer`, controlli/sfondo `AudioPage`, barre di `DynamicsPage`/`MinePage`, sfocatura dello sfondo dialoghi) mantenendo il cristallo solo sulle superfici opache. Ripristina anche il comportamento orizzontale nativo su telefoni Android (schermo intero automatico in video/live; `promptRevision = 11` mantenuto).
- **3.13.13** — Corregge 5 blocchi di orientamento che impedivano la rotazione orizzontale su Home, Dinamiche e Profilo su telefoni Android, mantenendo lo schermo intero automatico in video/live. Ripristina il vetro sulle intestazioni opache di `DynamicsPage`/`MinePage` (i livelli trasparenti restano trasparenti) e ripristina `.github/release-notes.md` in inglese (`promptRevision = 11` mantenuto).
- **3.13.14** — Sposta fluidamente al centro la barra delle schede Home in orizzontale/ampio (Android, tablet, Windows, Linux) quando i 3 pulsanti in alto a sinistra si chiudono (`layoutWideTopBar`). Risolve inoltre due gravi bug in AudioPage: avanzamento/pausa bloccati sul cambio linea e scomparsa permanente della durata totale (`promptRevision = 11` mantenuto).
- **3.13.15** — Sposta il badge di immagine lunga nelle miniature `ImageGridView` da in basso a destra a in alto a destra con larghezza limitata ed ellissi su una riga, evitando sovrapposizioni con `CoverTranslateButton` (`promptRevision = 11` mantenuto).
- **3.13.16** — Integra tutte le 24 correzioni di stabilità categoria A di PiliNara e PiliPlus: Range limitato Akamai (403), porte esplicite UPOS, cache WBI, aggiornamento `csrf`, chiusura `onCloseAll`/`exitDesktopPip`, `xdg-open` scollegato e fix Wayland Linux, controlli null player, riavvio download HTTP 200, protezione paginazione, retry iniziale e `replyCast` `memberV2` (`promptRevision = 11` mantenuto).
- **3.13.17** — Integra i lotti B1, B2, C1 e C2 di PiliPlus (24 elementi): ripristino `playOwner`, `isPipMode` obbligatorio, permessi emote live, opzione avanzamento immagine, date ricerca libere, URL PGC puliti, protezione `app_logo.png`, pannello fan live, fallback `PingFang SC` iOS, posizione fulmine monete, accessibilità, soglia gesti `14px`, gRPC `UpdateAck`/`GetTotalUnread`, `dimension` obbligatorio, `CommonReloadMixin` (19 file), `dlna_dart 0.1.4`, AppStream Linux, refactor `PlayerBar` (migrazione `skip`) e `ThemeExt.bold` su 42 file (`promptRevision = 11` mantenuto).
- **3.13.18** — Correzione profonda della modalità audio (doppio audio, play/pausa inattivo, passaggio forzato al backup): sospende `PlPlayerController` in `/audio`, isola `MediaProxy` per ambito `video`/`audio`, blocca `Referer` per `BiliDroid`/`noReferer`, sposta `stream-lavf-o` su `setProperty`, filtra errori opzioni mpv e usa `play()`/`pause()` espliciti (`promptRevision = 11` mantenuto).
- **3.13.19** — Risolve la Issue #19 (ricerca su Windows): limita l'altezza dell'`appBar` in `SimpleScaffold`, aggiunge `24px` in alto sulle finestre senza bordi evitando sovrapposizioni con `DragToMoveArea`, rende cliccabile l'intera pillola di ricerca e aggiunge `Ctrl+K` (`Cmd+K` su macOS) (`promptRevision = 11` mantenuto).
- **3.13.20** — Corregge il contrasto dei popup su schermo nero e dello spinner di invio danmaku (vetro scuro, testo bianco, indicatore luminoso), aggiunge l'opzione «Traduzione unificata dei termini specifici» (attiva per impostazione predefinita) e abbrevia le regioni IP (`Hong Kong`, `Macao`, `Taiwan`, `USA`, ecc.) (`promptRevision = 11` mantenuto).
- **3.13.21** — Revisione completa della punteggiatura per tutte le 159 lingue: corregge apostrofo e virgola in uiguro latino (`ug-Latn`, ASCII `'` e punteggiatura standard, `uey_to_uly_pack.json.gz` ricreato), aggiunge `punctuation_normalizer.dart`, ripara la cache esistente (`promptRevision = 11` mantenuto) e rimuove punteggiatura CJK fissa nella UI.
- **3.13.22** — Corregge il popup di aggiornamento: rimuove il link commit extra sotto la descrizione, ripara il pulsante `Github` inattivo nel fallback 302 (apre sempre la pagina Release) e recupera le note senza quota REST (`promptRevision = 11` mantenuto).
- **3.13.23** — Corregge la copertura parziale dell'intestazione della pagina utente dopo la traduzione: quando i testi tradotti arrivano in modo asincrono e l'intestazione cresce, la barra superiore fissata non rimisurava l'altezza espansa, così le ultime righe (lista delle ricariche e flotta) venivano tagliate dietro la barra delle schede; ora l'altezza viene rimisurata a ogni ricostruzione del delegate e viene osservata la revisione della traduzione (`promptRevision = 11` mantenuto).
- **3.13.24** — Aggiorna il motore di traslitterazione in shaviano (`en-Shaw`) integrato a shavian-transliteratar v1.0.0: corregge la grafia americana (legature r-coloured come `car` → 𐑒𐑸, vocale LOT 𐑪, segno `and` 𐑯) e supporta entrambi gli standard ReadLex (predefinito) e General American; uno slider ReadLex / General American si espande e si richiude morbidamente sotto la scelta della lingua dell'app solo quando è selezionato l'inglese (Shavian) (`promptRevision = 11` mantenuto).
- **3.13.25** — Risolve un bug raro per cui lo sfondo inferiore del riquadro principale assumeva un colore di tema pieno (ad esempio verde scuro) e restava bloccato fino al cambio colore successivo in modalità chiara. Lo sfondo ora viene disegnato come un semplice strato di colore opaco racchiuso in una RepaintBoundary dedicata la cui chiave cambia con il colore di sfondo e la generazione della rotazione, creando un nuovo strato a ogni cambio colore; un Material trasparente mantiene gli effetti inchiostro.
- **3.13.26** — Corregge allucinazioni di codice e loop infiniti nella traduzione dei sottotitoli: rilevamento unificato di degenerazione, interruzione anticipata dello stream con retry `9B`, rifiuto degli slot non validi nel micro-batch JSON e `verifierVersion = 3` per riverificare le VTT in cache (`promptRevision = 11` mantenuto).
- **3.13.27** — Aggiunge compatibilità HDR e Live Photo per immagini e copertine (micro-badge in alto a sinistra, cambio grigio→arancione, HDR hardware Android 14+, preservazione al caricamento e impostazioni aspetto) oltre a bolle non lette in vetro smerigliato Material You con trascinamento elastico e scoppio a cascata (`promptRevision = 11` mantenuto).
- **3.13.28** — Perfeziona la bolla non letta in vetro smerigliato Material You: cerchio perfetto (punto, 1–2 cifre, `99+`) più essenziale, posizione in alto a destra corretta senza coprire la campanella né ritagli, trascinamento 1:1 senza ritardo con molla reale e scoppio vivace in stile QQ (lampo, onda sottile, nuvolette perlate e goccioline; `promptRevision = 11` mantenuto).
- **3.13.29** — Aggiunge la migrazione della cache ufficiale Bilibili su Android, Windows e Linux (richiesta automatica Shizuku all'avvio, fallback SAF/cartella pubblica, rilevamento desktop senza permessi con rimozione prefisso 9 byte, anteprima selezionabile, ricollegamento online e archiviazione offline con danmaku XML→PB) e posiziona i badge circolari non letti all'interno dei pulsanti rotondi in alto a destra dell'icona (`promptRevision = 11` mantenuto).
- **3.13.30** — Trasforma il pulsante di importazione in un flusso automatico di lettura e confronto (per scheda video/audio, messaggi dedicati, elenco selezionato di default con Seleziona tutto in alto a sinistra, Annulla in basso a sinistra e Conferma in basso a destra, scelta manuale solo in caso di errore) e aggiunge animazioni fluide e vetro smerigliato a tutti i dialoghi (`promptRevision = 11` mantenuto).
- **3.13.31** — Corregge il rilevamento di Shizuku su Android (`ShizukuProvider` nel manifest, propagazione errori, `onResume`, doppia scansione). Rimuove il rilevamento automatico all'ingresso nella cache e il dialogo a 3 pulsanti «Non mostrare più». Corregge l'aggiornamento eliminando video in cache nelle cartelle e aggiunge un'animazione fluida di scomparsa per video e audio in cache. Rinnova i menu a 3 punti in vetro smerigliato leggibile senza coprire il pulsante e abilita la traduzione IA reattiva (`promptRevision = 11` mantenuto).

## Registro delle funzionalità ereditate (da PiliNara / PiliPlus)

Tutto ciò che segue arriva da PiliNara (e, per transitività, PiliPlus); PiliBabel aggiunge sopra il livello di traduzione IA.

**Interfaccia e adattamento alla piattaforma**
- [x] App rinominata per piattaforma così che più client possano coesistere (PiliBabel si installa accanto a PiliNara)
- [x] Corretto il rendering di Flutter sotto la mini-finestra Xiaomi HyperOS ([#161086](https://github.com/flutter/flutter/issues/161086), via [venera#467](https://github.com/venera-app/venera/pull/467)); animazione di back predittivo su Android
- [x] Ordine/numero delle schede "Profilo" personalizzabili; anteprima sulle schede cronologia e sezioni "guarda dopo"
- [x] Cambio automatico sidebar con larghezza di attivazione configurabile; copia immagine da long-press / clic destro; grande rinfrescata dello stile MD3E

**Sistema di caratteri** — un pool di importazione unificato con deduplicazione per hash del contenuto, caratteri danmaku fusi nello stesso pool, `loadFontFromList` con supporto ttc e nomi di famiglia hash in ASCII puro.

**Riproduzione, mini-finestra e qualità** — mini-finestra in-app (trascina, ridimensiona, skip SponsorBlock, PIP di sistema automatico, barra di auto-soccorso nelle live), riproduzione audio simultanea, volume in-app fino al 200%, dominio CDN video personalizzato e selezione nodo regionale con test di latenza, qualità predefinita separata mezzoschermo/schermo intero, blocco velocità con swipe verso l'alto, controllo da tastiera su tablet, timestamp SuperChat in diretta, heartbeat live per l'intimità coi fan.

**Sottotitoli, IA e offline** — sottotitoli bilingue con stile indipendente del sottotitolo secondario, analisi sottotitoli IA (endpoint personalizzato compatibile OpenAI, salto per timestamp, template, conversazioni persistite, fallback morbido senza sottotitoli), export WEBVTT/SRT, vista doppia della cache offline con gestione cartelle e persistenza dei metadati, esportazione download nella cartella Download pubblica (Android).

**Danmaku e blocco** — scalamento migliorato dei danmaku uniti (in stile [Pakku.js](https://github.com/xmcp/pakku.js)), blocco visuale basato su regex a liste con import/export, skip SponsorBlock del seek-dentro-segmento, barra di avanzamento alta energia a kernel gaussiano.

**Filtraggio raccomandati / dinamiche / commenti** — parole chiave titolo/UP/canale, durata, conteggio visualizzazioni, tasso like, esenzione UP seguiti, filtraggio non autorizzati/solo a pagamento, whitelist condivisa, dinamiche commerciali/non autorizzate, esenzioni commento-dell'UP e commento fissato, modalità feed unito App+Web.

**Dinamiche, ricerca e info utente** — note personalizzate per gli UP, nota-sostituisce-nickname su 13 slot nome, ordinamento indipendente dei commenti annidati, filtro locale per parola chiave nella ricerca, salto link brevi b23.tv, badge solo a pagamento, interruttore nascondi-motivo-raccomandazione, visualizzazione XP monete.

**Migliorie alle live** — pannello per indossare le medaglie fan, cast DLNA con preferenza HLS, visualizzazione tempo SuperChat, barra controlli in basso della mini-finestra per l'auto-soccorso.

**Integrazione sistema e desktop** — SMTC su Windows, MPRIS su Linux (`audio_service_mpris`), gestione audio-focus ricostruita.

<details>
<summary>Elenco completo originale di funzioni/checklist (verbatim, da PiliNara — clicca per espandere)</summary>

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

## Avvertenza

PiliBabel è un progetto personale, mosso da interesse, fornito **solo per studio e test**; si prega di eliminarlo entro **24 ore** dal download.

- PiliBabel è un client **di terze parti, non ufficiale** e **non è affiliato, appoggiato né sponsorizzato da bilibili**.
- Tutte le API sono raccolte da endpoint pubblici ufficiali; **nessun contenuto craccato, sovraprivilegiato o che scavalca paywall** viene fornito.
- **La traduzione IA gira su un endpoint modello di terze parti.** Di default si tratta del servizio pubblico gratuito Index-Translate di bilibili stesso; se passi alla tua API, è l'endpoint che hai configurato. Qualità e conformità della traduzione sono responsabilità dell'utente e del provider del modello scelto; questo progetto ospita **nessun modello e nessuna chiave API**.
- Rispetta il diritto d'autore e i Termini di servizio di bilibili. Usa con responsabilità.

Con rispetto verso gli autori originali e a monte per la loro dedizione open-source:
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — il progetto padre diretto di PiliBabel
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — la famiglia di modelli di traduzione open-source che il motore integrato chiama

Se qualsiasi contenuto viola i tuoi diritti, contattaci per la rimozione.

<br/>

## Licenza

PiliBabel è concesso in licenza sotto la **GNU General Public License v3.0 (GPL-3.0)** — la stessa licenza di PiliNara, PiliPlus e PiliPala. Essendo un lavoro derivato, **anche PiliBabel deve essere distribuito sotto GPL-3.0**: sei libero di usarlo, studiarlo, condividerlo e modificarlo, a condizione di mantenere la stessa licenza, gli avvisi di copyright e questo testo di licenza. Vedi [`LICENSE`](./LICENSE).

I componenti di terze parti (pacchetti Flutter, [`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect), [`media-kit`](https://github.com/media-kit/media-kit), [`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer), [`dio`](https://pub.dev/packages/dio), ecc.) rimangono sotto le rispettive licenze.

Il carattere **LXGW WenKai** incluso è concesso separatamente sotto la **SIL Open Font License 1.1**; il testo della licenza è incluso nell'app come `assets/fonts/LXGWWenKai-OFL.txt`.

<br/>

## Ringraziamenti

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — la famiglia di modelli di traduzione open-source di bilibili, e l'endpoint pubblico gratuito dietro il motore integrato
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) (霞鹜文楷) — il carattere cinese open-source incluso nell'app, sotto la SIL Open Font License 1.1
- e altro
- Ispirato alla "traduzione dell'interfaccia tramite IA" ufficiale di bilibili.
<br/>

---

> **Nota sulla lingua della documentazione.** Questo README e le sue traduzioni sono scritti e mantenuti con l’aiuto di strumenti di traduzione AI; se una formulazione appare incoerente, fa fede la versione inglese.
