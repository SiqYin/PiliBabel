> **Oświadczenie:** rozpowszechnianie pakietów instalacyjnych PiliBabel bez zgody stanowi naruszenie praw. Pobieraj wyłącznie z oficjalnego kanału [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Pełne oświadczenie: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <p><sub><i>Logo: abstrakcyjna, awangardowa spiralna Wieża Babel — pięć ostro zakończonych białych półksiężyców wznoszących się rytmicznie jako symbol języków przekraczających bariery.</i></sub></p>
    <h1>PiliBabel</h1>
    <p><b>Klient Bilibili osób trzecich z tłumaczeniem napędzanym przez AI.</b></p>
    <p>Babel — zburzenie bariery językowej, aby każdy mógł korzystać z bilibili we własnym języku.</p>
    <p>Łączy oficjalny spis 151 języków bilibili z 7 kolejnymi, których nie obejmuje - chiński tradycyjny, wu uproszczony i tradycyjny, hokkien tajwański oraz zhuang, Tâi-gí.</p>
    <p>Tłumaczenie działa od razu na darmowym modelu samej bilibili — bez potrzeby klucza API.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <b>Polski</b> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_en_home.jpg" width="32%" alt="Strona główna" />
    <img src="assets/screenshots/readme_en_dynamics.jpg" width="32%" alt="Dynamika" />
    <img src="assets/screenshots/readme_en_mine.jpg" width="32%" alt="Moje" />
</div>

<br/>

> **Zastrzeżenia.** PiliBabel jest **nieoficjalnym, otwartoźródłowym klientem osób trzecich**. **Nie jest powiązany, popierany ani sponsorowany** przez bilibili / bilibili Inc. Wszystkie API pochodzą z oficjalnych publicznych punktów końcowych; **żadne treści płatne nie są odblokowywane ani łamane**. Prosimy przeczytać pełne sekcje [Zastrzeżenia](#zastrzeżenia) i [Licencja](#licencja).

## Czym jest PiliBabel?

PiliBabel to **niezależny fork osób trzecich zbudowany na bazie [PiliNara](https://github.com/Starfallan/PiliNara)** i dziedziczy wszystko, co dziedziczy PiliNara:

```
bilibili (oficjalne publiczne API)
        ▲
   PiliPala / PiliPalaX        — oryginalny projekt
        ▲
   PiliPlus                    — aktywny fork
        ▲
   PiliNara                    — fork PiliPlus (osobiste poprawki)
        ▲
   PiliBabel  ← jesteś tutaj   — fork PiliNara
```

PiliBabel zachowuje **wszystkie funkcje PiliNara / PiliPlus** (zobacz [dziennik odziedziczonych funkcji](#dziennik-odziedziczonych-funkcji-z-pilinara--piliplus) bliżej końca) i dodaje **dwie główne możliwości, których nie mają nadrzędne klienty**:

> **Tłumaczenie interfejsu i treści przez AI** — cała aplikacja (etykiety interfejsu, tytuły filmów, nazwy UP, komentarze, dynamiki, feed, a nawet danmaku na żywo, czyli przewijające się po ekranie komentarze) jest wyświetlana w języku, który **wybierzesz**.

A od wersji 1.0 robi to **od razu, bez konfiguracji**: model tłumaczeniowy jest **wbudowany**. bilibili udostępniła na licencji open source własną rodzinę modeli tłumaczeniowych, [Index-Translate](https://github.com/bilibili/Index-Translate), i serwuje ją z darmowego publicznego punktu końcowego. PiliBabel jest dostarczany z ustawionym wskaźnikiem właśnie na nią, więc tłumaczenie działa od momentu instalacji aplikacji — bez rejestracji, bez klucza, bez rachunków. Jeśli wolisz użyć własnego modelu, ścieżka własnego API wciąż jest dostępna, jedno dotknięcie dalej.

> **Dźwięk w słuchawkach, który naprawdę pozostaje zsynchronizowany** — ze słuchawkami Bluetooth lub przewodowymi dźwięk nie zostaje już w tle za obrazem. Oficjalna aplikacja robi to dobrze; PiliNara i PiliPlus — nie, tuż po instalacji. PiliBabel prosi teraz mpv najpierw o **AudioTrack**, który *mierzy* opóźnienie wyjścia audio tak samo jak oficjalny klient, zamiast **OpenSL ES**, które jedynie je *szacuje*.

## Najważniejsze funkcje

- **Audio w słuchawkach w synchronizacji.** Odtwarzacz domyślnie używa teraz backendu **AudioTrack** mpv (kolejność `audiotrack,aaudio,opensles`) zamiast **OpenSL ES**. AudioTrack zgłasza *zmierzone* opóźnienie wyjścia — odczytuje liczbę odtworzonych ramek i znacznik czasu prezentacji urządzenia — i dokładnie w ten sposób oficjalna aplikacja bilibili oraz systemowy `MediaSync` Androida utrzymują obraz i dźwięk w zgodzie. OpenSL ES tylko je *szacuje*, więc na słuchawkach Bluetooth zegar audio dryfował, a obraz był pokazywany zbyt wcześnie. W testach opóźnienie praktycznie zniknęło. Kolejność można zmienić w dowolnym momencie w Ustawienia → Wideo → Urządzenie wyjścia audio.

- **Tłumaczenie przez AI wszędzie.** Zakładki nawigacji, karty wideo, strony szczegółów, komentarze, dynamiki oraz ekrany Moje / Ulubione / Historia / Wiadomości / Wyszukiwanie — globalne przemiatanie obejmuje **~1650+ ciągów interfejsu**, do tego treści dynamiczne (tytuły, nazwy autorów, liczby akcji).
- **Dwa silniki, jeden przełącznik.** *Wbudowany* (domyślnie) korzysta z darmowego **Index-Translate** bilibili (poziomy `Auto / 2B / 9B / 35B`; `Auto` kieruje żywy interfejs do szybkiego `Index-Translate-2B` z wyłącznikiem awaryjnym i natychmiastowym ratunkiem `2B`). *Własne API* obsługuje dowolny endpoint zgodny z OpenAI `/chat/completions`; podsumowania i tłumaczenia są **niezależne**.
- **Jedna lista języków dla obu silników.** Lista języków docelowych nie jest dzielona według silnika — ta sama lista jest oferowana niezależnie od wybranego silnika. Łączy ona **151 języków** oficjalnego modelu bilibili z **7 kolejnymi, których nie obejmuje** — chiński tradycyjny, wu uproszczony i tradycyjny, hokkien tajwański oraz zhuang, Tâi-gí. Warianty regionalne i pismowe są utrzymywane jako **osobne wpisy**, a nie łączone — arabski marokański / egipski / nadżdyjski / lewantyński to osobne wybory, podobnie jak serbski, uzbecki i urdu w wersji cyrylica kontra łacina.
- **Szczerość co do pokrycia.** Języki wewnątrz oficjalnego spisu są obsługiwane przez model bilibili. Te nieliczne poza nim — chiński tradycyjny, wu uproszczony i tradycyjny, hokkien tajwański oraz zhuang, Tâi-gí — nadal widnieją na liście, oznaczone jako takie, więc od razu wiesz, że lepszy wynik może wymagać własnego modelu.
- **Tłumaczenie raz, i już zostaje.** Każdy ciąg źródłowy jest tłumaczony **dokładnie raz**; wynik jest zapisywany lokalnie i **nigdy nie jest tłumaczony ponownie** po ponownym otwarciu ekranu — ta sama zasada co w oficjalnym kliencie, dla stabilnych, przewidywalnych tłumaczeń.
- **Przełącznik Oryginał ⇄ Tłumaczenie dla każdego komentarza** (mała ikona, nie chińskie słowo). `@wzmianki / [emoji] / #tematy# / linki` są zachowywane jako tokeny, a **komentarze zawierające hiperłącza nadal są tłumaczone, przy czym link pozostaje klikalny**.
- **Tłumaczenie danmaku (弹幕)** — niezależny przełącznik w rzędzie sterowania w prawym górnym rogu odtwarzacza, **domyślnie wyłączony** i chroniony potwierdzeniem, którego własny tekst jest tłumaczony. Po włączeniu danmaku przed punktem odtwarzania są wstępnie tłumaczone w **paczkach po ~15 sekund** (przeskok do środka jest obsłużony poprawnie, nie od początku), więc tłumaczenie jest zwykle gotowe, nim komentarz wpłynie na ekran.
- **Przełącznik trybu rozumowania** (`enable_thinking`) dla jakości kontra szybkość, plus przyciski **„przetestuj tłumaczenie”** i **wyczyść pamięć podręczną** w ustawieniach.
- **Szybka zmiana języka**: żądania paczkami z ograniczoną współbieżnością na trwałej pamięci podręcznej; zmiana języka raz wymusza przebudowę bieżącego ekranu, więc nie zostajesz wpatrzony w nieprzetłumaczony tekst. Wyłączenie tłumaczenia AI przywraca całemu interfejsowi oryginalny tekst i nie wysyła żadnych żądań.
- **Poradnik przy pierwszym uruchomieniu.** Przy pierwszym otwarciu aplikacji angielskie okno dialogowe proponuje włączenie tłumaczenia. Zaakceptowanie włącza tłumaczenie, wybiera wbudowany model, otwiera stronę ustawień AI i natychmiast pyta, jakiego języka chcesz — więc nowy użytkownik przechodzi od instalacji do przetłumaczonej aplikacji w dwóch dotknięciach.
- **Odtwarzanie działające na całym świecie.** PiliBabel wybiera zagraniczny węzeł brzegowy (globalny **Akamai**, `mirror*ov`, `cn-hk-eq-bcache`), który `playurl` bilibili z routingu geograficznego już oferuje, zamiast przypinać cię do węzła kontynentalnego (Aliyun/Shenzhen) — dzięki temu użytkownicy spoza kontynentalnych Chin nie zawieszają się już („dźwięk leci, obraz się zamraża”). Nadal możesz ręcznie przypiąć CDN w ustawieniach.
- **Strona „Motyw i kolor” w stylu Material You.** Jasny / ciemny / zgodny z systemem wybiera się spośród **trzech kart z podglądem na żywo** — każda renderuje miniaturę prawdziwego interfejsu w dokładnych kolorach, które dany tryw zastosowałby (karta „zgodny z systemem” jest podzielona po przekątnej, jasna nad ciemną). Pod nimi: **kolor dynamiczny** (pobierany z tapety systemowej tam, gdzie urządzenie to obsługuje), **ciemny wysokiego kontrastu** (powierzchnie w czystej czerni, łagodniejsze dla oczu nocą) i **odtwarzacz zawsze ciemny**. Część kolorystyczna zachowuje pełną paletę FlexScheme — **19 kolorów bazowych** plus osobny **„styl palety”**, który decyduje, jak każdy kolor kontenera jest wyprowadzany z koloru bazowego, niezależnie od tego, który bazowy wybierzesz.
- **LXGW WenKai w zestawie z aplikacją.** Krój **LXGW WenKai (霞鹜文楷)** jest **dołączony i ustawiony domyślnie** — ciepła, bardzo czytelna chińska czcionka dostępna od razu po instalacji, zamiast szukać jej w wyborze. Dotyczy całego interfejsu *i* danmaku. Nadal możesz wrócić do czcionki systemowej, wybrać dowolną zainstalowaną czcionkę systemową albo zaimportować własną `.ttf` / `.otf` / `.ttc`; krój wybrany wcześniej jawnie jest zachowywany przez aktualizację. Grubość i rozmiar pozostają regulowane jak dotąd.

## Buforowanie audio offline i pobieranie do folderu lokalnego (unikatowe w PiliBabel)

Dwie możliwości, których nie mają nadrzędne PiliNara / PiliPlus — obie wymierzone w faktyczne posiadanie swoich mediów offline.

### Buforuj audio (offline'owy bufor samego audio)

- **Utwór, nie wideo.** Pozycja *Buforuj audio* znajduje się tuż pod *Buforuj wideo* w menu strony wideo, plus dedykowany przycisk buforowania audio w górnym pasku strony odsłuchiwania wideo.
- **Wybierz poziom jakości.** Hi-Res bezstratne, Dolby Atmos, 192K, 132K lub 64K — ta sama lista ustawień wstępnych, której używa wybór jakości wideo.
- **Oryginalny kontener, bez transkodowania.** Plik zapisywany jest dokładnie tak, jak serwuje go CDN: `m4a`, `mp3`, `flac`, `wav`, `aac` lub `ogg`.
- **Własny moduł.** Strona bufora jest podzielona na *Zbuforowane wideo* / *Zbuforowane audio* i pamięta, na którym module byłeś ostatnio.
- Dotknięcie zbuforowanego nagrania audio od razu otwiera odtwarzacz audio; elementy usuwa się pojedynczo lub masowo.

### Pobierz do folderu lokalnego

- **Własna pozycja w menu.** *Pobierz do folderu lokalnego* to osobna pozycja w menu strony wideo, tuż pod *Buforuj audio* — buforowanie w aplikacji i zapisywanie do folderu to dwie różne czynności.
- **Pobierz wideo albo pobierz audio.** Pozycja najpierw pyta, które z dwóch, potem o poziom jakości (wybór jakości wideo / audio).
- **Twój folder, twoje zasady.** Wybierz dowolny folder przez systemowy menedżer plików (Ustawienia → *Pobierz do folderu lokalnego*) i zmieniaj lub czyszcz go, kiedy chcesz. Jeśli jeszcze żadnego nie wybrałeś, wybór folderu otwiera się od razu.
- **Pliki odtwarzalne bezpośrednio.** Wideo jest pobierane jako jeden strumień zmultipleksowany (`fnval=1`), więc na dysk trafia zwykły MP4, który możesz oddać dowolnemu odtwarzaczowi — bez osobnych strumieni do sklejenia.
- **Audio zachowuje oryginalny format** — bez transkodowania, dokładnie jak bufor w aplikacji.
- Pliki otrzymują nazwę od tytułu wideo i nigdy nie nadpisują istniejącego pobrania.

## Dwa silniki tłumaczenia

| | Wbudowany (domyślny) | Własne API |
|---|---|---|
| Model | bilibili **Index-Translate** (`Auto / 2B / 9B / 35B`) | dowolny zgodny z OpenAI |
| Punkt końcowy | `index-translate.bilibili.com/v1` | twój bazowy adres URL |
| Klucz API | **niepotrzebny** | twój |
| Koszt | darmowy | cokolwiek pobiera twój dostawca |
| Żądania | mikropaczki JSON (6 widocznych / 8 wstępnych) + 4× fallback | paczkowane (≤ 16 na żądanie) |
| Dodatkowe języki | — | każdy język, który zna twój model |

**Mikropaczki JSON dla silnika wbudowanego.** PiliBabel wysyła małe mikropaczki JSON (6 widocznych / 8 wstępnych tekstów na żądanie), redukując liczbę zapytań HTTP ok. 6–8×. W razie błędnego formatu powtarzane są tylko wadliwe pozycje z płynnym przejściem na 4 równoległe pojedyncze żądania.

**Aktualizacja z 0.3.x.** Twoje ustawienia własnego API — bazowy adres URL, klucz i model — są **zostawione dokładnie tak, jak je skonfigurowałeś**. Wybór silnika po prostu domyślnie wskazuje model wbudowany, więc przy pierwszym uruchomieniu po aktualizacji będziesz na darmowym modelu bilibili; otwórz *Ustawienia → AI → Funkcje AI → silnik tłumaczenia* i wróć do *Własne API*, by natychmiast przywrócić poprzednią konfigurację.

## Jak działa tłumaczenie interfejsu przez AI (technicznie)

Repozytorium **nie ma warstwy zasobów i18n / ARB** — ciągi interfejsu to zaszyty w kodzie chiński. Zamiast przepisywać każdy widget, PiliBabel dodaje na wierzchu cienką warstwę tłumaczeniową:

1. **Globalny wrapper wyszukiwania.** `lib/services/ui_translate/` wystawia `uiTx(String src)` najwyższego poziomu. Tekst widgetu, który był `Text('中文')`, staje się `Text(uiTx('中文'))`. Skryptowy **codemod** zastosował to w całym projekcie (`tool/ui_translate_*.py`) — około **223 plików / ~1650+ ciągów** — automatycznie usuwając teraz nieprawidłowe słowo kluczowe `const` tam, gdzie było trzeba (łącznie z generykami takimi jak `const X<T>(...)` i nazwami kropkowymi takimi jak `const Positioned.fill(...)`, oraz zamieniając deklaracje listy/mapy `static const` na `static final`).
2. **Rdzeń `GetxService`** (`ui_translate_service.dart`):
   - trwała pamięć podręczna **źródło → tłumaczenie** (na GetStorage), więc każdy ciąg jest tłumaczony raz i używany w nieskończoność;
   - `tx()` najpierw czyta `RxInt revision`, potem decyduje: jeśli wyłączone → zwróć oryginał; jeśli celem jest **chiński uproszczony (`zh-CN`)**, zwróć oryginał bez żądania API (treści źródłowe bilibili w przytłaczającej większości to chiński uproszczony). Każdy inny cel — łącznie z chińskim tradycyjnym, kantońskim, wu/szanghajskim i hokkien/min nan — przechodzi przez skonfigurowany silnik; sama przynależność do rodziny chińskiej nie pomija tłumaczenia. Następnie podaje z pamięci podręcznej albo **kolejkuje**;
   - kolejki obsługuje **ciągła pula workerów** na 4 ograniczonych kolejkach LIFO (`urgent` ↔ widoczne maks. 96 > pseudonimy 96 > wstępne 300, limit 3 workerów), z okresowym ograniczeniem `250ms` i zapisem `4s` po fladze zmian + zrzutem w tle. Rozmiary: wbudowany **6 / 8**, własne API **≤ 16 (≤ 10 równolegle)**.
3. **Rozstrzyganie silnika.** `TranslateProvider` (`builtin` / `custom`) decyduje, jakiego adresu URL, klucza i modelu używa transport; poza tym oba silniki dzielą jedną ścieżkę kodu i jedną listę języków, więc przełączenie silnika to pojedyncze ustawienie i nigdy inny zestaw funkcji.
4. **Transport** ponownie używa tego samego sprawdzonego kanału **streamingowego** co AI-streszczenie wideo — `AiChatService.streamChat` → `{base}/chat/completions` z `stream: true` (zgodny z bramkami obsługującymi wyłącznie streaming) — rozszerzonego tak, by tłumaczenie mogło używać **własnych** `apiUrl` / `apiKey` / `model` i flagi `enable_thinking`. Zmiana jest **wstecznie zgodna**, więc streszczenie wideo działa bez zmian.
5. **Zdania z interpolacją** używają `uiTxP(template, args)`: całe zdanie z zastępnikami `{0}`/`{1}` jest tłumaczone jako jeden stabilny klucz (prompt prosi model o zachowanie zastępników), po czym wartości są podstawiane z powrotem — dzięki czemu ciągi w stylu `"共 {0} 条"` tłumaczą się bez kaleczenia części dynamicznych.
6. **Tablica języków** (`app_language.dart`): każdy `AppLanguage` niesie autonim wyświetlany, ciąg promptu `toModel` kodujący konwencje pisma/regionu oraz flagę, czy oficjalny spis bilibili go obejmuje. Reguły pisma (uproszczony kontra tradycyjny oraz instrukcje spójności dialektu) trafiają do modelu wyłącznie przez prompt, a deterministyczna normalizacja po stronie klienta poprawia potem błędne glify.
7. **Komentarze** przechodzą przez `uiTxComment(text, id)`, zachowując `@ / [emoji] / #temat# / link` jako nienaruszone tokeny; spany rich text niosące linki są tłumaczone przy zachowaniu rozpoznawania linków, a zbiór id per komentarz steruje przełącznikiem Oryginał ⇄ Tłumaczenie.
8. **Danmaku** (`danmaku/view.dart`): po włączeniu wstępne tłumaczenie przechodzi `[pozycja, +15s]` co `3s` z pełnym skanowaniem koszyków `100ms` w odizolowanej puli HTTP w tle (`6` połączeń, semafor); żywe danmaku czyta wyłącznie synchroniczny cache `txCachedOnly`.
9. **Klucze pamięci**: `uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`. **Interfejs ustawień**: jedna strona pierwszego poziomu „Funkcje AI” (`lib/pages/setting/ui_translate/`) z niezależnymi blokami dla AI-streszczenia wideo i tłumaczenia AI.

**Ogólnoświatowy CDN (`VideoUtils.getCdnUrl`).** Adresy URL strumieni są podpisane, a przepisanie hosta adresu powoduje odrzucenie go z 403 — dlatego odtwarzanie nigdy nie przepisuje hostów. PiliBabel zwraca adres z routingu geograficznego, który bilibili przydziela IP klienta, a gdy lista kandydatów zawiera już węzeł brzegowy spoza Chin (`*.akamaized.net`, `mirror(cos|ali|hw)ov`, `cn-hk-eq-bcache`), ten jest preferowany. Pobrania, gdzie podmiana hosta jest bezpieczna, dodatkowo preferują globalny węzeł Akamai i rotują na kolejnego podpisanego kandydata, gdy linia się zacina lub odrzuca wznowienie. Surowe linki P2P `/v/resource` nadal spadają na istniejący relay, by uniknąć 404.

**Kompromisy projektowe / znane ograniczenia.** Ponieważ ciągi są opatrywane w miejscu, a nie wyodrębniane do zasobów, kilka parametrów tekstowych poza `Text` i część spanów rich text jest nadal uzupełnianych przyrostowo. Ciągi pełniące jednocześnie rolę **kluczy logicznych** (porównywane `==`, używane jako nazwy zakładek jak `简介` albo etykiety enumów w switchach) celowo **nie** są opatrywane masowo, żeby nie psuć zachowania. Tłumaczenie danmaku działa na zasadzie best-effort na przewijającej się kanwie — przy ekstremalnie gęstych danmaku możesz chwilę widzieć oryginał, zanim przyjdzie tłumaczenie. Tłumaczenie wymaga sieci; bez niej cele niechińskie po prostu nie wchodzą w życie. Wbudowany punkt końcowy to darmowa usługa publiczna prowadzona przez bilibili — jeśli kiedykolwiek będzie limitowana lub niedostępna, aplikacja cię o tym poinformuje i możesz przejść na własne API.

## Budowanie i weryfikacja

Aplikacja jest budowana z patchowanym SDK Fluttera plus patchowanymi pakietami `material_ui` / `cupertino_ui` za pomocą `lib/scripts/patch.ps1` i `lib/scripts/build.ps1` (dokładnie jak PiliNara / PiliPlus). GitHub Actions produkuje **APK debug** przy każdym pushu (`.github/workflows/ui-translate-debug.yml`), a **opublikowanie tagu `v*` automatycznie buduje i publikuje artefakty Android, Windows i Linux** (`.github/workflows/release.yml`, `win_x64.yml`, `linux_x64.yml`).

<br/>

## Platformy
- [x] Android
- [ ] iOS
- [ ] Pad
- [x] Windows
- [x] Linux

PiliBabel dostarcza kompilacje **Android (APK), Windows i Linux** z Releases; iOS/Pad nie jest jeszcze pakowany w tym forku.

<br/>

## Pobieranie

Weź kompilację z **Releases**, albo sklonuj repozytorium i zbuduj lokalnie.

### Arch Linux

Podziękowania dla [@nlsdt](https://github.com/nlsdt) za pakowanie (receptura PiliNara przenosi się na PiliBabel).

```bash
sudo pacman -S pilinara      # przez repozytorium Arch Linux CN
paru -S pilinara-bin         # lub przez AUR: pilinara-bin (skompilowany) / pilinara (źródła)
```

<br/>

## Dziennik zmian: 2.6.x → 3.13.31

Podsumowanie głównych etapów; szczegółowa historia znajduje się w `CHANGELOG.md`.

- **2.6.x–3.8.x** — Pamięć podręczna audio offline i lokalne pobieranie, baza zagranicznego CDN i gRPC, adaptacyjne buforowanie, wielojęzyczny słownik gier/VTuberów, napisy AI na żywo, zbiorcze wstępne tłumaczenie danmaku oraz odbicie RTL.
- **3.9.x–3.10.21** — Synchronizacja PiliNara, wyszukiwanie na żywo w piśmie uproszczonym/tradycyjnym, język systemu, rozdzielone odtwarzanie audio, edytor układu pełnoekranowego, komentarze wątkowe, lokalna historia bez logowania, tradycyjny mongolski offline (`mn-Mong`) z przyciętą czcionką i przeciąganie okna bez ramki.
- **3.10.22–3.10.35** — Synchronizacja PiliNara 2.2.1 i PiliPlus (przenośne `PiliBabelData`, podwójne stuknięcie dwoma palcami dla danmaku, SponsorBlock `bsb.prts.cc`, filtr list, przycisk `skip`), brak zawieszania na napisach, pojedyncze ID BV, kopiowanie tłumaczenia i przebudowa `GlossaryMatcher` (rozróżnianie kontekstowe, krótkie nazwy własne, czyszczenie Ruby/Wiki, wyszukiwanie odwrotne i kontekst tytułu dla danmaku).
- **3.11.0** — Ulepsza dopasowywanie słownika (normalizacja źródeł tradycyjny→uproszczony, +64 blokady zwykłych słów, wspólny kontekst wideo dla napisów/danmaku i tytuł wideo w napisach) oraz kończy 3-etapowe oficjalne rozszerzenie słownika (+8 818 pól, +5 685 pełnych wpisów w 5 językach do 31 014 / 34 663 w 20 grach; 34 684 wbudowane hasła, w tym `ananta`, `genshin`, `wuwa`, `hi3`, `ak`, `ba` 100%, `bd` 100%, `zzz` i `imas`/`holo`/`niji`).
- **3.11.1** — Przyspiesza `GlossaryMatcher` dzięki indeksowi masek bitowych prefiksów 2-jednostkowych, jednoprzebiegowemu skanowaniu kontekstu i terminów, tablicy O(1) BMP tradycyjny→uproszczony i ścieżkom bez alokacji (budowa indeksu 7,6× szybsza ~260 ms, wyszukiwanie dokładne 35×, skanowanie listy/EN/napisów/danmaku 102×–660×, komentarze 500 znaków 763× szybsze 5,8 ms; pełna zgodność i zachowana pamięć podręczna).
- **3.11.2** — Naprawia wolne i nieudane wbudowane tłumaczenia: wybór modelu (`Auto / 2B / 9B / 35B`) z automatycznym przełączaniem (domyślnie `Index-Translate-2B`, sonda `35B/9B` w tle, powrót przy 504), oddzielna kolejka precache z małymi oknami, prawdziwe anulowanie `CancelToken` (`25s/75s`), ponowienia z opóźnieniem (`2s→300s`), pula połączeń Keep-Alive i 4-wątkowy fallback napisów (20 pozycji `1.07s` / śr. `0.49s`, 20 linii `3.50s`, cache zachowany).
- **3.11.3** — Naprawia trzy pozycje `0 min` w wyłączniku czasowym (walidacja znaczników, autokorekta pamięci podręcznej, stałe szablony) i ucięte dolne przyciski (`Wrap`); ulepsza przycisk **Ścieżka dźwiękowa** w prawym dolnym rogu odtwarzacza (ikona + etykieta, podświetlenie, zaznaczenie, zachowanie pozycji) i wprowadza wybór 2 opcji w *Ustawienia → Tłumaczenie AI* (*Język aplikacji* / *Oryginalny dźwięk*, cache zachowany).
- **3.11.4** — Synchronizacja PiliNara/PiliPlus: przyspieszenie łączenia danmaku (indeks odwrócony, kolumnowe IPC, współdzielony Worker, dekodowanie offline), czyszczenie cyklu życia i referencji PiP, kontekst multi-P i skok po czasie AI, autoodświeżanie tokenu i Geetest4, SponsorBlock AIGC/lista węzłów/skok ms, wyszukiwalny wybór, limitowanie popularnych, ochrona TCP/ciągłe polubienie/kopiowanie na żywo, poprawki CDN/głośności i desktopu (cache zachowany).
- **3.11.5** — Pilna poprawka białego ekranu przy starcie wywołanego błędną liczbą pól Hive w `LoginAccountAdapter` (`writeByte(6)` → `writeByte(5)`), z bezstratną samonaprawą `account.hive` i ścisłym filtrowaniem wersji wstępnych (cache zachowany).
- **3.12.0** — Duża przebudowa interfejsu bąbelkowego Material You (M3 Expressive) i globalnych animacji (pełna paleta Material You i funkcje zachowane): domyślnie włączony pływający dolny pasek z parabolicznym zwijaniem/rozwijaniem „niewidzialnej ściany”, jednowarstwowym morfem 1:1 i zablokowanym wskaźnikiem karty; *Ustawienia → Styl układu i animacje* (PiliBabel/PiliPlus klasyczny, Pełne/Ograniczone/Wył., podgląd) oraz automatyczne powiadomienie na słabszych urządzeniach; rozszerzenie tłumaczeń powiązane z `Pref.videoTitleFull`, poprawki przycinania, dostosowanie do telefonów/tabletów/desktopu, naprawa `LoginAccountAdapter` i paska wyszukiwania (cache zachowany).
- **3.12.1** — Gruntowna naprawa sprawdzania aktualizacji: `?per_page=10` (~26 KB gzip) i limit czasu Dio `10s`, brak zamykania okna przez ponowienie po 10 s (z deduplikacją), natychmiastowe przerwanie przy `HTTP 403/429` i awaryjne przekierowanie `/releases/latest`, interwał `15 min` oraz porównywanie wersji wstępnych SemVer (cache zachowany).
- **3.12.2** — Kompleksowe usprawnienie harmonogramu tłumaczeń UI, przepustowości, pamięci podręcznej, łączenia tekstu i potoku danmaku (P0–P3): okresowy throttle `250ms`, ciągła pula workerów z 4-poziomowymi ograniczonymi kolejkami LIFO (tytuły/UI > pseudonimy > precache maks. 3), szybki `Index-Translate-2B` dla UI na żywo w `auto` (limit `10s`, sonda pełnego zdania `4s`, natychmiastowy ratunek `2B`), mikro-partie JSON (6/8) z fallbackiem, wstępne tłumaczenie tytułów w `RcmdController` i `HotController`, migracja wszystkich 201 dynamicznych wywołań `uiTx` do `uiTxP`, zapis `4s` z flagą dirty + w tle, `RichTextTranslationMerger` dla komentarzy/dynamik, oddzielne pule HTTP `interactive` (12) i `background` (6), `AsyncSemaphore`, wyszukiwanie `txCachedOnly`, wyprzedzenie `3s` i przyrostowe wstępne tłumaczenie (cache zachowany).
- **3.12.3** — Dokończono drobne poprawki i rozszerzono widoki drugorzędne: przeniesiono ostatnie 3 wielowierszowe dynamiczne wywołania `uiTx` do `uiTxP` (0 w `lib/`), poprawiono `_effectivePrecacheBatchSize` w `_pumpWorkers()`, dodano wstępne tłumaczenie tytułów w wyszukiwarce, filmach twórcy, powiązanych i dynamice, rozszerzono `RichTextTranslationMerger` na reposty i artykuły opus (kod/LaTeX bez zmian), oraz zaktualizowano wszystkie 45 README (`promptRevision = 11` zachowany).
- **3.12.4** — Dopracowanie UI, płynne przejścia i dwuwarstwowe Android Live Updates bez białej listy: usunięto stary pasek `NavigationBar` z Motywu i koloru; płynne przełączanie `PiliBabel ⇄ PiliPlus` (`alwaysAnimate`, opóźnione stosowanie motywu, morfing kart); ikona Układu i animacji zmieniona na `Icons.dashboard_customize_outlined`; szybka animacja bąbelkowa i zsuwanie starych kart przy odświeżaniu głównej (bez opóźnień); okno obniżenia jakości przebudowane na pływający bąbel Material You (opcjonalne rozmycie, sprężyna, pasek 10s); ulepszona `MediaSession` (przetłumaczone tytuły, okładka JPG, prędkość) oraz Android 16+ `Notification.ProgressStyle` dla pobrań i napisów z fallbackiem i przełącznikiem (`promptRevision = 11` zachowany).
- **3.12.5** — Ujednolicone podsumowanie wideo AI (Opcja A): łączy darmowe oficjalne podsumowanie Bilibili z własnym czatem AI zgodnym z OpenAI pod jednym domyślnie włączonym przyciskiem `AI` z przełącznikiem `BubbleSegmentedControl`, automatycznie otwiera darmowe podsumowanie bez skonfigurowanego API, tłumaczy `summary`/`title`/`content` przez `uiTx`, dodaje skoki do znaczników czasu, kopiowanie/odświeżanie, karty pomocy i scala ustawienia (`promptRevision = 11` zachowany).
- **3.13.0** — Pełna wymiana logo na wszystkich platformach (`C5-5D`): zastępuje starą wieżę i zielone `P` nową, śnieżnobiałą 5-warstwową spiralną Wieżą Babel na gradiencie `#000000 → #3A6DA2` — ikony launchera, adaptacyjny wektor Android i ikonę powiadomień/Live Updates, ekrany startowe Android/iOS, Windows `.ico`, zasobnik i pakiety macOS/Linux, awatar „Wszystkie” w Dynamice, ekran O aplikacji, plakietkę zapisu i wszystkie 45 plików README (`promptRevision = 11` zachowany).
- **3.13.1** — Zastępuje odstęp wielkości karty „Ostatnio widziane tutaj” na stronie głównej cienkim poziomym separatorem-bąbelkiem (`RcmdLastSeenDivider` przez `SliverMainAxisGroup`) z reaktywnym tłumaczeniem `uiTx` i wstępnym buforowaniem oraz aktualizuje wszystkie 9 zrzutów demonstracyjnych EN/ZH/JA (`promptRevision = 11` zachowane).
- **3.13.2** — Dodaje automatyczną rotację kolorów po spektrum (domyślnie włączona, przy starcie i wznowieniu, cykl 1–100 kroków, tryb „Nigdy nie powtarzaj” i reset koloru początkowego ponownym kliknięciem) oraz ujednolica interfejs bąbelkowy PiliBabel na tabletach Android, Windows i Linux (okrągłe przyciski w lewym górnym rogu, wyśrodkowany pasek pływający o dynamicznej szerokości, 6 kolumn i paraboliczne chowanie/rozwijanie kółkiem myszy; `promptRevision = 11` zachowane).
- **3.13.3** — Poprawia położenie okrągłych przycisków w lewym górnym rogu i centruje dzwonek powiadomień na tabletach Android, Windows i Linux; przyspiesza zimny start feedu (ponowne użycie prefetchu, równoległe ładowanie na szerokim ekranie, opóźniona inicjalizacja WebView2); upłynnia jednoczesne animacje oraz przełączanie koloru dynamicznego/rotacji (`AppTransitionScheduler`, `RepaintBoundary`); i przyspiesza tłumaczenie napisów oraz danmaku (szybki pas `2B`, mikroczanki po 8 linii, częściowe odzyskiwanie JSON i pula interaktywna; `promptRevision = 11` zachowane).
- **3.13.4** — Naprawia kolizję tłumaczeń zakładek profilu (przypięte krótkie tłumaczenia w 10 językach i reaktywne odświeżanie `MemberPage` / `UserInfoCard`), podpina pod tłumaczenie AI ponad 17 sprawdzonych plików, dodaje pełne dopasowanie trybu poziomego na telefonach Android (domyślnie włączone z jednorazową migracją, kompaktowy pasek `52px`) oraz synchronizuje paraboliczne chowanie/rozwijanie górnego paska i dolnego bąbelka na wszystkich platformach (`promptRevision = 11` zachowane).
- **3.13.5** — Dodaje łaciński ujgurski na żądanie (`ug-Latn`, ULY 2008, LTR z poprawną wielkością liter) oraz przenosi tradycyjny mongolski (`mn-Mong`, słownik + `Noto Sans Mongolian`, ~689 KB mniej) do pakietów pobieranych na żądanie z płynnym postępem, multi-CDN, SHA-256 i usuwaniem nieużywanych; wdraża też matowe szkło Etapy 1–2 (`GlassSurface`, 3 poziomy, OLED, `BackdropGroup`) na ekranie głównym, 5 kartach, nawigacji, dynamice, profilu i wyszukiwarce (`promptRevision = 11` zachowane).
- **3.13.6** — Kończy matowe szkło Etapy 3–5: nakładki, arkusze, okna, menu, Toasty i segmenty (`GlassAppBar`), strony dodatkowe i ustawienia (`extendBodyBehindAppBar` + marginesy) oraz immersję mediów (`AppBarAni` bez rozmycia po ukryciu, ujednolicony `QualityDowngradeBubble`, `AudioPage` z rozmytym tłem i kapsułowy wskaźnik `GalleryViewer`; `promptRevision = 11` zachowane).
- **3.13.7** — Odświeża górny pasek w 3 etapach (wyszukiwarka do koła → wyśrodkowane scalenie → wspólne zmniejszenie, odwrotnie przy rozwijaniu), czyni matowe szkło wyraźnie przezroczystym (niższa kryjącość, mocniejsze rozmycie, jasne krawędzie) i dodaje angielski alfabetem Shawa na żądanie (`en-Shaw`, silnik w czystym Dart + dynamiczna czcionka `Noto Sans Shavian` w `en_shaw_pack.zip`, SHA-256; `promptRevision = 11` zachowane).
- **3.13.8** — Naprawia krytyczny błąd znikania pola wyszukiwania na `SearchPage` (przejście na `GlassAppBar` z ograniczoną wysokością i jawnym stylem tekstu) oraz całkowicie odświeża animację zwijania/rozwijania górnego paska do płynnej, ciągłej choreografii (540/580 ms, symetryczne zwijanie bez cofania, niezmienne drzewo widgetów + `RepaintBoundary` + stały `Visibility`, natychmiastowy ruch na szerokim ekranie; `promptRevision = 11` zachowane).
- **3.13.9** — Łączy zwijanie/rozwijanie górnego paska w jeden płynny jednoczesny ruch (`540/580 ms` z łagodnym `easeInOutSine`: wyszukiwarka zwęża się, a dzwonek i awatar ściśle trzymają się jej prawej strony i razem przesuwają się w górę i w lewo) oraz naprawia niewidoczny kursor w pustym polu na `SearchPage` spowodowany klonowaniem Hero `TextField` (statyczny `flightShuttleBuilder` + opóźniony fokus; `promptRevision = 11` zachowane).
- **3.13.10** — Usuwa biały szklany pierścień wokół awatara zalogowanego użytkownika, dopasowując jego pole dokładnie do przycisku powiadomień (`42×42` / `38×38` / `36×36`), i przyspiesza górny pasek (`280/300 ms`, ograniczony `150/165 ms`), aby zwijanie i rozwijanie kończyły się przed dolną bańką (`360/390 ms`; `promptRevision = 11` zachowane).
- **3.13.11** — Dodaje asymetryczną paraboliczną krzywą grawitacji do górnego paska na wszystkich platformach i orientacjach (`280/300 ms`), ulepsza matowe szkło do ultraprzejrzystego kryształu 3. generacji (`0.10–0.22`) i potwierdza równe średnice awatara oraz powiadomień (`42/38/36`; `promptRevision = 11` zachowane).
- **3.13.12** — Globalny audyt matowego szkła: przywraca przezroczystość wszystkim pierwotnie przezroczystym nakładkom (paski `AppBarAni`, wskaźnik `GalleryViewer`, sterowanie/tło `AudioPage`, paski `DynamicsPage`/`MinePage`, rozmycie tła dialogów), zostawiając szkło tylko na nieprzezroczystych powierzchniach. Przywraca też natywne zachowanie trybu poziomego na telefonach Android (automatyczny pełny ekran w wideo/na żywo; `promptRevision = 11` zachowane).
- **3.13.13** — Naprawia 5 blokad obrotu poziomego na stronach przeglądania (Główna, Dynamika, Ja) na telefonach Android przy zachowaniu automatycznego pełnego ekranu w wideo/na żywo. Przywraca szkło na nieprzezroczystych nagłówkach `DynamicsPage`/`MinePage` oraz angielskie `.github/release-notes.md` (`promptRevision = 11` zachowane).
- **3.13.14** — Płynne przesunięcie górnego paska kart Strony głównej do środka na ekranach poziomych/szerokich przy zwijaniu 3 przycisków po lewej (`layoutWideTopBar`). Naprawia też dwa poważne błędy AudioPage: zamrożenie postępu/pauzy po przełączeniu łącza oraz trwałe znikanie całkowitego czasu (`promptRevision = 11` zachowane).
- **3.13.15** — Przenosi plakietkę długiego obrazu na miniaturach `ImageGridView` z prawego dolnego rogu do prawego górnego z limitem szerokości i wielokropkiem, zapobiegając nakładaniu się na `CoverTranslateButton` (`promptRevision = 11` zachowane).
- **3.13.16** — Zawiera wszystkie 24 poprawki stabilności kategorii A z PiliNara i PiliPlus: ograniczony Range dla Akamai (403), porty UPOS, pamięć podręczną WBI, aktualizację `csrf`, `onCloseAll`/`exitDesktopPip`, odłączony `xdg-open` i poprawkę Wayland Linux, sprawdzenia null odtwarzacza, restart pobierania, ochronę paginacji i `replyCast` `memberV2` (`promptRevision = 11` zachowane).
- **3.13.17** — Integruje partie B1, B2, C1 i C2 z PiliPlus (24 pozycje): odzyskiwanie `playOwner`, wymagany `isPipMode`, uprawnienia emotek live, opcja postępu obrazu, swobodna data wyszukiwania, czyste linki PGC, ochrona `app_logo.png`, panel fanów, iOS `PingFang SC`, dostępność, gRPC `UpdateAck`/`GetTotalUnread`, `dimension`, `CommonReloadMixin` (19 plików), `dlna_dart 0.1.4`, Linux AppStream, refaktor `PlayerBar` (migracja `skip`) i `ThemeExt.bold` w 42 plikach (`promptRevision = 11` zachowane).
- **3.13.18** — Naprawa trybu audio (podwójny dźwięk, martwe play/pause, wymuszone przełączanie zapasowe): zawieszenie `PlPlayerController` w `/audio`, izolacja `MediaProxy` (`video`/`audio`), brak `Referer` dla `BiliDroid`/`noReferer`, `stream-lavf-o` przez `setProperty`, filtr błędów opcji mpv oraz jawne `play()`/`pause()` (`promptRevision = 11` zachowane).
- **3.13.19** — Naprawia Issue #19 (wyszukiwanie w Windows): ogranicza wysokość `appBar` w `SimpleScaffold`, dodaje `24px` u góry w oknach bez ramki (brak nakładania `DragToMoveArea`), czyni całą kapsułę wyszukiwania klikalną i dodaje skrót `Ctrl+K` (`Cmd+K` na macOS) (`promptRevision = 11` zachowane).
- **3.13.20** — Poprawiono kontrast komunikatów na czarnym ekranie wideo i wskaźnika wysyłania danmaku (ciemne szkło, biały tekst), dodano ustawienie ujednoliconego tłumaczenia terminów (domyślnie WŁ.) oraz skrócono regiony IP (`Hongkong`, `Makau`, `Tajwan`, `USA` itd.) (`promptRevision = 11` zachowane).
- **3.13.21** — Kompleksowa poprawa interpunkcji dla wszystkich 159 języków: naprawiono apostrof i przecinek w ujgurskim łacińskim (`ug-Latn`, ASCII `'`, `uey_to_uly_pack.json.gz` przebudowany), dodano `punctuation_normalizer.dart`, autonaprawę pamięci podręcznej (`promptRevision = 11` zachowane) i usunięto znaki CJK z UI.
- **3.13.22** — Naprawiono okno aktualizacji: usunięto dodatkowy link do commitów pod opisem, naprawiono przycisk `Github` przy fallbacku 302 (zawsze otwiera stronę Release) oraz dodano pobieranie notatek bez limitu REST (`promptRevision = 11` zachowane).
- **3.13.23** — Naprawiono częściowe zasłonięcie nagłówka strony profilu po tłumaczeniu: gdy przetłumaczone teksty przychodzą asynchronicznie i nagłówek rośnie, przypięty pasek aplikacji nie mierzył ponownie wysokości rozwiniętej, przez co ostatnie wiersze (lista doładowań i flota) były ucinane za paskiem kart; wysokość jest teraz mierzona ponownie przy każdej przebudowie delegate'a i nasłuchuje rewizji tłumaczenia (`promptRevision = 11` zachowane).
- **3.13.24** — Wbudowany silnik transliteracji na pismo Shaviana (`en-Shaw`) zaktualizowano do shavian-transliteratar v1.0.0: poprawiono pisownię amerykańską (ligatury r, np. `car` → 𐑒𐑸, samogłoska LOT 𐑪, znak `and` 𐑯) i dodano oba standardy: ReadLex (domyślny) oraz General American; suwak ReadLex / General American płynnie rozwija się i zwija pod wyborem języka aplikacji tylko przy wybranym angielskim (Shavian) (`promptRevision = 11` zachowane).
- **3.13.25** — Naprawia rzadki błąd, w którym dolne tło głównej ramki w jasnym trybie zmieniało się na pełny kolor motywu (np. ciemnozielony) i zastygało aż do następnej zmiany koloru podczas rotacji. Dolne tło jest teraz rysowane jako zwykła nieprzezroczysta warstwa koloru w osobnej RepaintBoundary, której klucz zmienia się wraz z kolorem tła i generacją rotacji, więc każda zmiana koloru tworzy nową warstwę; przezroczysty Material zachowuje efekty atramentu.
- **3.13.26** — Naprawiono halucynacje kodu i pętle powtórzeń w tłumaczeniu napisów: ujednolicone wykrywanie degeneracji, wczesne przerywanie strumienia z ponowieniem `9B`, odrzucanie błędnych slotów JSON oraz `verifierVersion = 3` do ponownej weryfikacji cache VTT (`promptRevision = 11` zachowane).
- **3.13.27** — Dodano obsługę HDR i zdjęć Live Photo dla obrazów i okładek (mikro-plakietki w lewym górnym rogu, przełączanie szary→pomarańczowy, sprzętowy HDR na Android 14+, zachowanie metadanych przy wysyłaniu) oraz matowe bąbelki nieprzeczytanych Material You z elastycznym przeciąganiem i kaskadą od góry do dołu (`promptRevision = 11` zachowane).
- **3.13.28** — Dopracowano matowe bąbelki nieprzeczytanych Material You: idealne koło (kropka, 1–2 cyfry, `99+`) w bardziej minimalistycznym stylu, poprawione umiejscowienie w prawym górnym rogu bez zasłaniania dzwonka i przycinania, płynne śledzenie 1:1 z odbiciem sprężynowym i żywy efekt pękania w stylu QQ (`promptRevision = 11` zachowane).
- **3.13.29** — Dodano migrację oficjalnej pamięci podręcznej Bilibili na Androidzie, Windows i Linuksie (automatyczna prośba o Shizuku przy starcie, SAF/folder publiczny, wykrywanie na komputerze bez uprawnień, podgląd z wyborem, ponowne łączenie online i archiwizacja offline z danmaku XML→PB) oraz przeniesiono okrągłe plakietki do wnętrza okrągłych przycisków w prawym górnym rogu ikony (`promptRevision = 11` zachowane).
- **3.13.30** — Przycisk importu pamięci podręcznej działa teraz automatycznie (porównanie osobno dla wideo/audio, domyślnie zaznaczona lista, wybór ręczny tylko przy błędzie), a wszystkie okna dialogowe w aplikacji zyskały płynne otwieranie/zamykanie i efekt matowego szkła (`promptRevision = 11` zachowane).
- **3.13.31** — Naprawia wykrywanie Shizuku na Androidzie (`ShizukuProvider`, propagacja błędów, `onResume`, podwójne skanowanie). Usuwa automatyczne wykrywanie przy wejściu do pamięci podręcznej i okno „Nie pokazuj ponownie”. Naprawia odświeżanie przy usuwaniu wideo z folderów i dodaje płynną animację znikania dla cache wideo/audio. Przebudowuje menu 3 kropek na czytelne matowe szkło bez zasłaniania przycisku (`promptRevision = 11` zachowane).

## Dziennik odziedziczonych funkcji (z PiliNara / PiliPlus)

Wszystko poniżej pochodzi z PiliNara (i, przenośnie, PiliPlus); PiliBabel dodaje na wierzchu warstwę tłumaczenia AI.

**Interfejs i adaptacja platformowa**
- [x] Aplikacja przemianowana per platforma, aby wiele klientów mogło współistnieć (PiliBabel instaluje się obok PiliNara)
- [x] Naprawione renderowanie Fluttera pod minioknem Xiaomi HyperOS ([#161086](https://github.com/flutter/flutter/issues/161086), przez [venera#467](https://github.com/venera-app/venera/pull/467)); animacja predykcyjnego cofania na Androidzie
- [x] Konfigurowalna kolejność/liczba kart „Moje”; podgląd na kartach historii i sekcje „do obejrzenia później”
- [x] Automatyczne przełączanie panelu bocznego z konfigurowalną szerokością wyzwalacza; kopiowanie obrazu z długiego naciśnięcia / prawego kliknięcia; duże odświeżenie stylu MD3E

**System czcionek** — ujednolicona pula importu z deduplikacją po haszu treści, czcionki danmaku scalone do tej samej puli, `loadFontFromList` ze wsparciem ttc i nazwy rodzin z czystego hasza ASCII.

**Odtwarzanie, miniokno i jakość** — miniokno w aplikacji (przeciąganie, zmiana rozmiaru, pomijanie SponsorBlock, automatyczny systemowy PIP, pasek samoratowania na żywo), równoległe odtwarzanie audio, głośność w aplikacji do 200%, własna domena CDN wideo i wybór węzła regionalnego z testem opóźnień, oddzielna domyślna jakość dla pół/pełnego ekranu, blokada prędkości przy przesunięciu w górę, sterowanie klawiaturą na tablecie, znaczniki czasu SuperChat na żywo, heartbeat transmisji dla zażyłości z fanami.

**Napisy, AI i offline** — dwujęzyczne napisy z niezależną stylizacją napisów drugoplanowych, analiza napisów przez AI (własny punkt zgodny z OpenAI, skok po znaczniku czasu, szablony, trwałe rozmowy, miękkie przejście przy braku napisów), eksport WEBVTT/SRT, podwójny widok bufora offline z zarządzaniem folderami i utrwalaniem metadanych, eksport pobrań do publicznego folderu Download (Android).

**Danmaku i blokowanie** — ulepszone skalowanie scalonych danmaku (w stylu [Pakku.js](https://github.com/xmcp/pakku.js)), listowe wizualne blokowanie regexami z importem/eksportem, pomijanie seek-do-segmentu SponsorBlock, pasek postępu wysokiej energii z jądrem gaussowskim.

**Filtrowanie poleceń / dynamik / komentarzy** — słowa kluczowe tytułu/UP/kanału, czas trwania, liczba odtworzeń, wskaźnik polubień, zwolnienie dla obserwowanych UP, filtrowanie nieautoryzowanych/tylko płatnych, współdzielona biała lista, dynamiki komercyjne/nieautoryzowane, zwolnienia dla komentarza własnego UP i komentarza przypiętego, tryb scalonego feedu App+Web.

**Dynamiki, wyszukiwanie i informacje o użytkowniku** — własne notatki o UP, notatka zastępuje pseudonim w 13 miejscach nazw, niezależne sortowanie komentarzy zagnieżdżonych, lokalny filtr słów kluczowych w wyszukiwarce, przeskok po krótkim linku b23.tv, plakietka tylko płatne, przełącznik ukrywania powodu polecenia, wyświetlanie XP monet.

**Ulepszenia transmisji na żywo** — panel zakładania medali fana, rzut DLNA preferujący HLS, wyświetlanie czasu SuperChat, dolny pasek sterowania miniokna do samoratowania.

**Integracja z systemem i desktop** — SMTC na Windows, MPRIS na Linuksie (`audio_service_mpris`), przebudowana obsługa audio-focus.

<details>
<summary>Pełna oryginalna lista funkcji/checklista (dosłownie, z PiliNara — kliknij, aby rozwinąć)</summary>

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

## Zastrzeżenia

PiliBabel to projekt osobisty, tworzony z zamiłowania, dostarczany **wyłącznie do nauki i testów**; prosimy usunąć go w ciągu **24 godzin** od pobrania.

- PiliBabel jest **nieoficjalnym klientem osób trzecich** i **nie jest powiązany, popierany ani sponsorowany przez bilibili**.
- Wszystkie API pochodzą z oficjalnych publicznych punktów końcowych; **nie dostarczamy treści łamanych, nadmiarowo uprzywilejowanych ani omijających paywalla**.
- **Tłumaczenie AI działa na punkcie końcowym modelu strony trzeciej.** Domyślnie jest to darmowa publiczna usługa Index-Translate samej bilibili; jeśli przejdziesz na własne API, jest to punkt, który skonfigurowałeś. Jakość i zgodność tłumaczenia są odpowiedzialnością użytkownika i wybranego dostawcy modelu; ten projekt nie hostuje **żadnego modelu i żadnego klucza API**.
- Szanuj prawa autorskie i warunki korzystania bilibili. Korzystaj odpowiedzialnie.

Z szacunkiem dla oryginalnych i nadrzędnych autorów za ich otwartoźródłowe oddanie:
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — projekt bezpośrednio nadrzędny wobec PiliBabel
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — otwartoźródłowa rodzina modeli tłumaczeniowych, którą wywołuje silnik wbudowany

Jeśli jakakolwiek treść narusza twoje prawa, skontaktuj się z nami w celu usunięcia.

<br/>

## Licencja

PiliBabel jest licencjonowany na warunkach **GNU General Public License v3.0 (GPL-3.0)** — tej samej licencji co PiliNara, PiliPlus i PiliPala. Ponieważ jest to praca pochodna, **PiliBabel również musi być dystrybuowany na GPL-3.0**: możesz go swobodnie używać, studiować, udostępniać i modyfikować, pod warunkiem zachowania tej samej licencji, informacji o prawach autorskich i tego tekstu licencji. Zobacz [`LICENSE`](./LICENSE).

Komponenty stron trzecich (pakiety Flutter, [`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect), [`media-kit`](https://github.com/media-kit/media-kit), [`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer), [`dio`](https://pub.dev/packages/dio), itd.) pozostają pod własnymi licencjami.

Dołączony krój **LXGW WenKai** jest licencjonowany osobno na **SIL Open Font License 1.1**; tekst licencji wchodzi w skład aplikacji jako `assets/fonts/LXGWWenKai-OFL.txt`.

<br/>

## Podziękowania

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — otwartoźródłowa rodzina modeli tłumaczeniowych bilibili i darmowy publiczny punkt końcowy stojący za silnikiem wbudowanym
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) (霞鹜文楷) — otwartoźródłowa chińska czcionka dołączona do aplikacji, na licencji SIL Open Font License 1.1
- i więcej
- Zainspirowane oficjalnym „tłumaczeniem interfejsu AI” bilibili.
<br/>

---

> **Uwaga o języku dokumentacji.** Ten README i jego tłumaczenia są pisane i utrzymywane z pomocą narzędzi do tłumaczenia AI; jeśli jakieś sformułowanie wydaje się niespójne, wersją odniesienia jest angielska.
