> **Penyataan:** mengedarkan pakej pemasangan PiliBabel tanpa kebenaran merupakan pelanggaran hak. Sila muat turun hanya daripada saluran rasmi [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Teks penuh: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <p><sub><i>Logo: Menara Babel lingkaran abstrak dan avant-garde — lima sabit putih berhujung tajam yang naik berirama, melambangkan kepelbagaian bahasa yang bersatu merentasi sempadan.</i></sub></p>
    <h1>PiliBabel</h1>
    <p><b>Klien Bilibili pihak ketiga dengan terjemahan AI.</b></p>
    <p>Babel — meruntuhkan tembok bahasa, supaya setiap orang boleh menikmati bilibili dalam bahasanya sendiri.</p>
    <p>Menyatukan 151 bahasa yang disokong rasmi oleh bilibili dengan 7 lagi yang tidak diliputinya — Cina Tradisional, Wu Ringkas dan Tradisional, Hokkien Taiwan, serta Zhuang, Tâi-gí — dalam satu senarai.</p>
    <p>Terjemahan berfungsi sebaik sahaja dipasang, menggunakan model percuma bilibili — tanpa perlu kunci API.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <b>Bahasa Melayu</b> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_en_home.jpg" width="32%" alt="Laman utama" />
    <img src="assets/screenshots/readme_en_dynamics.jpg" width="32%" alt="Dinamik" />
    <img src="assets/screenshots/readme_en_mine.jpg" width="32%" alt="Saya" />
</div>

<br/>

> **Penafian.** PiliBabel ialah klien **tidak rasmi, sumber terbuka dan pihak ketiga**. Ia **tidak berkaitan dengan, tidak disahkan oleh, dan tidak ditaja oleh** bilibili / bilibili Inc. Semua API diambil daripada titik akhir awam rasmi; **tiada kandungan berbayar dibuka atau diceroboh**. Sila baca sepenuhnya bahagian [Penafian](#penafian) dan [Lesen](#lesen).

## Apakah PiliBabel?

PiliBabel ialah **cabang pihak ketiga yang bebas, dibina di atas [PiliNara](https://github.com/Starfallan/PiliNara)**, dan ia mewarisi segala yang diwarisi oleh PiliNara:

```
bilibili (API awam rasmi)
        ▲
   PiliPala / PiliPalaX        — projek asal
        ▲
   PiliPlus                    — cabang aktif
        ▲
   PiliNara                    — cabang PiliPlus (ubah suai peribadi)
        ▲
   PiliBabel  ← anda di sini    — cabang PiliNara
```

PiliBabel mengekalkan **semua ciri PiliNara / PiliPlus** (lihat [log ciri yang diwarisi](#log-ciri-yang-diwarisi-daripada-pilinara--piliplus) di bawah) dan menambah **dua keupayaan utama yang tiada pada klien huluan**:

> **Terjemahan antara muka dan kandungan dengan AI** — seluruh aplikasi (label antara muka, tajuk video, nama pencipta, komen, dinamik, suapan, malah danmaku siaran langsung) dipaparkan dalam bahasa **yang anda** pilih.

Dan sejak 1.0, ia berfungsi **sebaik sahaja dipasang**: model terjemahan **terbina dalam**. bilibili telah membuka sumber model terjemahannya sendiri, [Index-Translate](https://github.com/bilibili/Index-Translate), dan menyediakannya melalui titik akhir awam percuma. PiliBabel menghala ke sana secara lalai, jadi terjemahan berjalan sebaik anda memasang aplikasi — tanpa pendaftaran, tanpa kunci, tanpa bil. Jika anda lebih suka model sendiri, laluan «API sendiri» masih ada, hanya sejauh satu ketikan.

> **Audio fon kepala yang benar-benar segerak** — dengan fon kepala Bluetooth atau berwayar, bunyi tidak lagi ketinggalan di belakang gambar. Aplikasi rasmi berjaya melakukannya; PiliNara dan PiliPlus tidak, sebagaimana adanya. PiliBabel kini meminta **AudioTrack** daripada mpv terlebih dahulu: seperti klien rasmi, backend ini **mengukur** kependaman output audio, manakala **OpenSL ES** (tetapan lalai sebelum ini) hanya **menganggar**.

## Ciri utama

- **Audio fon kepala tanpa kependaman.** Pemain kini menggunakan backend **AudioTrack** mpv secara lalai (susunan `audiotrack,aaudio,opensles`) dan bukan **OpenSL ES**. AudioTrack melaporkan kependaman yang **diukur** — ia membaca bilangan bingkai yang telah dimainkan dan cap masa persembahan peranti — sama seperti yang dilakukan aplikasi rasmi bilibili dan `MediaSync` Android untuk memadankan gambar dengan bunyi. OpenSL ES hanya **menganggar**, jadi dengan fon kepala Bluetooth jam audio terpesong dan gambar dipaparkan lebih awal. Dalam ujian, kependaman itu hampir hilang. Susunannya boleh diubah bila-bila masa di Tetapan → Video → Peranti output audio.

- **Terjemahan AI, di merata tempat.** Bar navigasi, kad video, halaman butiran, komen, dinamik, serta skrin Saya / Kegemaran / Sejarah / Mesej / Carian — satu sapuan global meliputi **kira-kira 1650 rentetan antara muka**, ditambah kandungan dinamik (tajuk, nama penulis, pengira).
- **Dua enjin, satu suis.** *Bina dalam* (lalai) menggunakan titik akhir percuma rasmi **Index-Translate** bilibili (tahap `Auto / 2B / 9B / 35B`; `Auto` menghalakan UI langsung ke `Index-Translate-2B` pantas dengan pemutus litar dan penyelamatan `2B` segera). *API Sendiri* menyokong `/chat/completions` serasi OpenAI; ringkasan dan terjemahan kekal **berasingan**.
- **Satu senarai bahasa, dikongsi kedua-dua enjin.** Senarai bahasa sasaran tidak dipecahkan mengikut enjin: senarai yang sama digunakan walau enjin mana anda pilih. Ia menyatukan **151 bahasa** model rasmi bilibili dengan **7 lagi yang tidak diliputinya** — Cina Tradisional, Wu Ringkas dan Tradisional, Hokkien Taiwan, serta Zhuang, Tâi-gí. Varian serantau dan tulisan dikekalkan sebagai **entri berasingan** daripada digabungkan: Arab Maghribi / Mesir / Najdi / Levant masing-masing pilihan tersendiri, begitu juga Serbia, Uzbek dan Urdu dalam tulisan Cyril atau Latin.
- **Jujur tentang liputan.** Bahasa dalam senarai rasmi diliputi oleh model bilibili. Sebilangan kecil di luarnya — Cina Tradisional, serta dialek Cina dan bahasa minoriti di atas yang tidak disenaraikan bilibili — tetap muncul dalam senarai, ditanda sedemikian, supaya anda tahu sepintas lalu bahawa hasil yang lebih baik mungkin memerlukan model sendiri.
- **Diterjemah sekali, kemudian kekal.** Setiap rentetan sumber diterjemah **tepat sekali**; hasilnya disimpan secara setempat dan **tidak pernah diterjemah semula** apabila anda membuka semula skrin — prinsip yang sama seperti klien rasmi, untuk terjemahan yang stabil dan boleh dijangkakan.
- **Suis «Asal ⇄ Terjemahan» bagi setiap komen** (ikon kecil, bukan perkataan). `@sebutan / [emoji] / #topik# / pautan` dikekalkan sebagai token, dan **komen yang mengandungi hiperpautan tetap diterjemah sambil pautan kekal boleh diklik**.
- **Terjemahan danmaku** — suis berasingan pada bar kawalan kanan atas pemain, **mati secara lalai** dan didahului pengesahan yang teksnya sendiri juga diterjemah. Setelah dihidupkan, danmaku di hadapan kedudukan main akan diterjemah awal dalam **kelompok sekitar 15 saat** (melompat ke tengah dikendalikan dengan betul, bukan dari awal), jadi terjemahan biasanya sedia apabila ia melintas.
- **Suis mod penaakulan** (`enable_thinking`) untuk memilih antara kualiti dan kelajuan, serta butang **«uji terjemahan»** dan **kosongkan cache** dalam tetapan.
- **Tukar bahasa pantas**: permintaan berkumpulan dengan keserentakan terhad di atas cache kekal; menukar bahasa akan membina semula skrin semasa sekali, supaya anda tidak terus memandang teks yang belum diterjemah. Mematikan terjemahan AI akan mengembalikan seluruh antara muka kepada teks asal dan **tidak menghantar sebarang permintaan**.
- **Panduan pada pelancaran pertama.** Kali pertama anda membuka aplikasi, dialog bahasa Inggeris menawarkan untuk menghidupkan terjemahan. Jika bersetuju, ia menghidupkan terjemahan, memilih model terbina dalam, membuka halaman tetapan AI dan terus bertanya bahasa mana yang anda mahu — pengguna baharu bergerak daripada «baru dipasang» ke «sudah diterjemah» dengan dua ketikan.
- **Main balik yang berfungsi di seluruh dunia.** PiliBabel memilih nod luar negara (global **Akamai**, `mirror*ov`, `cn-hk-eq-bcache`) yang sudah ditawarkan oleh `playurl` berpenghalaan geo bilibili, bukannya memaku anda pada nod tanah besar China (Alibaba Cloud / Shenzhen) — jadi pengguna di luar tanah besar China tidak lagi mengalami «bunyi berjalan, gambar beku». Anda masih boleh menetapkan CDN secara manual dalam tetapan.
- **Halaman "Tema & Warna" gaya Material You.** Light / dark / ikut sistem dipilih daripada **tiga kad pratonton langsung** — setiap kad melukis miniatur antara muka sebenar dengan warna yang akan digunakan mod tersebut (kad "ikut sistem" dibelah secara diagonal, light di kiri atas, dark di kanan bawah). Di bawahnya: **warna dinamik** (diambil daripada wallpaper sistem bila peranti menyokongnya), **gelap kontras tinggi** (permukaan hitam sepenuhnya, lebih nyaman pada waktu malam) dan **pemain sentiasa gelap**. Bahagian warna mengekalkan palet FlexScheme penuh — **19 warna asas** berserta **"gaya palet"** berasingan yang menentukan bagaimana setiap warna bekas dihasilkan daripada warna asas, secara bebas daripada warna asas yang anda pilih.
- **LXGW WenKai disertakan bersama aplikasi.** Fon **霞鹜文楷 (LXGW WenKai)** telah **dibungkus dan ditetapkan sebagai lalai** — fon Cina yang hangat dan sangat mudah dibaca, ada sebaik sahaja dipasang tanpa perlu mencarinya dalam senarai. Ia digunakan pada keseluruhan antara muka *dan* pada danmaku. Anda masih boleh bertukar kepada fon sistem, memilih mana-mana fon yang telah dipasang, atau mengimport `.ttf` / `.otf` / `.ttc` sendiri; fon yang anda pilih secara jelas sebelum ini akan dikekalkan selepas naik taraf. Berat dan saiz fon masih boleh laras seperti biasa.

## Cache audio luar talian & muat turun ke folder setempat (khas PiliBabel)

Dua keupayaan yang tiada pada PiliNara / PiliPlus — dan sebab utama menggunakan fork ini.

### Cache audio (trek audio sahaja)

- Dalam menu kanan atas halaman video, *Cache audio* terletak betul-betul di bawah *Cache video*; pada bar atas halaman dengar ada juga butang *Cache audio* di sebelah kiri butang susun / pemasa tidur / lagi.
- Pilih tahap kualiti: Hi-Res tanpa hilang, Dolby Atmos, 192K, 132K atau 64K — senarai pratetap yang sama dengan kualiti video.
- Fail ditulis dalam bekas asalnya (`m4a` / `mp3` / `flac` / `wav` / `aac` / `ogg`), tanpa transkod.
- Halaman cache dibahagikan kepada *Video dicache* / *Audio dicache* dan mengingati modul terakhir yang dibuka.
- Menekan item audio yang dicache terus membuka pemain audio; boleh dipadam satu demi satu atau sekaligus.

### Muat turun ke folder setempat

- *Muat turun ke folder setempat* ialah entri tersendiri dalam menu halaman video, tepat di bawah *Cache audio* — cache dalam aplikasi dan simpan ke folder anda ialah dua tindakan berbeza.
- Bila dibuka, pilih dahulu *Muat turun video* atau *Muat turun audio*, kemudian pilih kualiti (video / audio).
- Folder dipilih melalui pengurus fail sistem (Tetapan → *Lokasi muat turun setempat*); boleh ditukar atau dipadam bila-bila masa. Jika belum ditetapkan, pemilih folder terus terbuka.
- Video diambil sebagai satu strim mux tunggal (`fnval=1`), jadi yang tersimpan ialah MP4 yang boleh dibuka oleh mana-mana pemain.
- Audio kekal dalam format asalnya, sama seperti cache dalam aplikasi.
- Fail dinamakan mengikut tajuk video dan tidak akan menimpa muat turun yang sedia ada.

## Dua enjin terjemahan

| | Terbina dalam (lalai) | API sendiri |
|---|---|---|
| Model | bilibili **Index-Translate** (`Auto / 2B / 9B / 35B`) | apa-apa yang serasi OpenAI |
| Titik akhir | `index-translate.bilibili.com/v1` | URL asas anda |
| Kunci API | **tidak perlu** | milik anda |
| Kos | percuma | bergantung penyedia anda |
| Permintaan | kelompok mikro JSON (6 kelihatan / 8 pra-muat) + sandaran 4× | berkelompok (≤ 16 setiap permintaan) |
| Bahasa tambahan | — | apa-apa bahasa yang model anda tahu |

**Kelompok mikro JSON pada enjin bina dalam.** PiliBabel menghantar kelompok mikro JSON kecil (6 teks kelihatan / 8 pra-muat setiap permintaan) bagi mengurangkan perjalanan HTTP sekitar 6–8×. Jika format rosak, hanya slot gagal diterjemah semula dengan sandaran 4 panggilan tunggal selari.

**Naik taraf daripada 0.3.x.** Tetapan API sendiri anda — URL asas, kunci dan model — **dibiarkan tepat seperti yang anda tetapkan**. Pemilihan enjin hanya lalai kepada model terbina dalam, jadi pada pelancaran pertama selepas naik taraf anda akan berada pada model percuma bilibili; buka *Tetapan → AI → Ciri AI → enjin terjemahan* dan tukar kembali kepada *API sendiri* untuk kembali serta-merta kepada tetapan anda.

## Bagaimana terjemahan antara muka berfungsi (teknikal)

Repositori ini **tiada lapisan sumber i18n / ARB sama sekali** — rentetan antara muka dikodkan keras dalam bahasa Cina. Daripada menulis semula setiap widget, PiliBabel menambah lapisan terjemahan nipis di atasnya:

1. **Pembalut pencarian global.** `lib/services/ui_translate/` menyediakan fungsi peringkat atas `uiTx(String src)`. Tempat yang dahulunya `Text('中文')` kini menjadi `Text(uiTx('中文'))`. Satu **codemod berskrip** telah menerapkannya ke seluruh projek (`tool/ui_translate_*.py`) — kira-kira **223 fail / 1650 rentetan** — sambil membuang kata kunci `const` yang kini tidak sah di tempat yang perlu (termasuk generik seperti `const X<T>(...)` dan nama bertitik seperti `const Positioned.fill(...)`), dan menukar pengisytiharan `static const` bagi senarai / peta menjadi `static final`.
2. **Teras `GetxService`** (`ui_translate_service.dart`):
   - cache kekal **asal → terjemahan** (disokong GetStorage), jadi setiap rentetan diterjemah sekali dan digunakan semula selama-lamanya;
   - `tx()` membaca `RxInt revision` dahulu, kemudian memutuskan: jika dimatikan → pulangkan asal; jika sasaran ialah **Cina Ringkas (`zh-CN`)** → pulangkan asal tanpa permintaan API (kandungan bilibili sebahagian besarnya Cina Ringkas). Mana-mana sasaran lain — termasuk Cina Tradisional, Kantonis, Wu dan Minnan — melalui enjin yang dikonfigurasi; **keahlian dalam keluarga Cina sahaja tidak cukup untuk melangkau terjemahan**. Kemudian: hidangkan daripada cache atau **masukkan ke baris gilir**;
   - baris gilir diproses oleh **kumpulan pekerja berterusan** merentasi 4 baris gilir LIFO terhad (`urgent` ↔ kelihatan maks 96 > nama panggilan maks 96 > pra-muat maks 300, had 3 pekerja), pendikitan berkala `250ms`, serta simpanan bendera kotor `4s` + siram latar belakang. Saiz: bina dalam **6 / 8**, API sendiri **≤ 16 (≤ 10 selari)**.
3. **Penentuan enjin.** `TranslateProvider` (`builtin` / `custom`) menentukan URL, kunci dan model yang digunakan lapisan pengangkutan; selain itu, kedua-dua enjin berkongsi satu laluan kod dan satu senarai bahasa — jadi menukar enjin hanyalah satu tetapan dan **tidak pernah menjadi set ciri yang berbeza**.
4. **Lapisan pengangkutan** menggunakan semula saluran **penstriman** yang sama dan telah disahkan seperti ringkasan video AI — `AiChatService.streamChat` → `{base}/chat/completions` dengan `stream: true` (serasi dengan gerbang yang hanya menyokong penstriman) — diperluas supaya terjemahan boleh menggunakan `apiUrl` / `apiKey` / `model` **sendiri** dan bendera `enable_thinking`. Perubahan ini **serasi ke belakang**, jadi ringkasan video terus berfungsi.
5. **Ayat dengan pemegang tempat** melalui `uiTxP(template, args)`: ayat penuh dengan `{0}`/`{1}` diterjemah sebagai satu kunci stabil (gesaan meminta model mengekalkan pemegang tempat), kemudian nilainya diisikan semula — jadi rentetan seperti `"共 {0} 条"` diterjemah tanpa merosakkan bahagian dinamik.
6. **Jadual bahasa** (`app_language.dart`): setiap `AppLanguage` membawa nama kendiri untuk paparan, rentetan gesaan `toModel` yang mengekod konvensyen tulisan dan wilayah, serta penanda sama ada senarai rasmi bilibili meliputinya. Peraturan tulisan (ringkas / tradisional) dan arahan ketekalan dialek sampai kepada model **hanya melalui gesaan**, dan selepas itu satu pusingan penormalan tulisan yang deterministik di pihak klien membetulkan aksara yang tersasar.
7. **Komen** melalui `uiTxComment(text, id)`, mengekalkan `@ / [emoji] / #topik# / pautan` sebagai token yang utuh; segmen teks kaya yang membawa pautan tetap diterjemah sambil pengecaman pautan dipelihara, dan set id bagi setiap komen memandu suis «Asal ⇄ Terjemahan».
8. **Danmaku** (`danmaku/view.dart`): apabila dihidupkan, pra-terjemahan menyapu `[penunjuk, +15s]` pada langkah `3s` dengan imbasan baldi `100ms` penuh dalam kumpulan HTTP latar terasing (`6` sambungan, semafor); danmaku langsung hanya membaca cache segerak `txCachedOnly`.
9. **Kunci storan**: `uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`. **Antara muka tetapan**: satu halaman peringkat pertama «Ciri AI» (`lib/pages/setting/ui_translate/`) dengan blok bebas untuk ringkasan video AI dan terjemahan antara muka.

**CDN global (`VideoUtils.getCdnUrl`).** URL strim ditandatangani, dan menulis semula hos sesuatu URL akan ditolak dengan 403 — jadi main balik **tidak pernah menulis semula hos**. PiliBabel memulangkan URL berpenghalaan geo yang bilibili berikan kepada IP klien, dan apabila senarai calon sudah mengandungi nod luar negara (`*.akamaized.net`, `mirror(cos|ali|hw)ov`, `cn-hk-eq-bcache`) yang itu diutamakan. Muat turun, di mana menukar hos adalah selamat, turut mengutamakan nod global Akamai dan berpindah kepada calon bertandatangan seterusnya apabila satu talian tersekat atau menolak sambungan semula. Pautan P2P mentah `/v/resource` masih berpatah balik kepada penyampai sedia ada untuk mengelakkan 404.

**Tolak ansur reka bentuk / had yang diketahui.** Kerana rentetan dibalut di tempatnya dan bukan diekstrak menjadi sumber, beberapa parameter rentetan bukan `Text` dan sebahagian segmen teks kaya masih diisi secara beransur-ansur. Rentetan yang turut berfungsi sebagai **kunci logik** (dibandingkan dengan `==`, digunakan sebagai nama tab seperti `简介`, atau label enum dalam suis) **sengaja tidak** dibalut secara menyeluruh, supaya tingkah laku tidak terjejas. Terjemahan danmaku ialah usaha terbaik di atas kanvas yang bergerak — dengan danmaku yang sangat padat anda mungkin melihat teks asal seketika sebelum terjemahan tiba. Terjemahan memerlukan rangkaian; tanpanya, sasaran bukan Cina langsung tidak berkesan. Titik akhir terbina dalam ialah perkhidmatan awam percuma yang dikendalikan bilibili — jika ia pernah dihadkan kadar atau tidak tersedia, aplikasi akan memberitahu anda dan anda boleh bertukar kepada API sendiri.

## Bina dan sahkan

Aplikasi dibina dengan Flutter SDK yang ditampal serta pakej `material_ui` / `cupertino_ui` yang ditampal, melalui `lib/scripts/patch.ps1` dan `lib/scripts/build.ps1` (sama seperti PiliNara / PiliPlus). GitHub Actions menghasilkan **APK nyahpepijat** pada setiap tolakan (`.github/workflows/ui-translate-debug.yml`), dan **menerbitkan tag `v*` akan membina dan menerbitkan artifak Android, Windows dan Linux secara automatik** (`.github/workflows/release.yml`, `win_x64.yml`, `linux_x64.yml`).

<br/>

## Platform
- [x] Android
- [ ] iOS
- [ ] Tablet
- [x] Windows
- [x] Linux

PiliBabel menyediakan binaan **Android (APK), Windows dan Linux** dalam Releases; iOS dan tablet belum dipakejkan dalam cabang ini.

<br/>

## Muat turun

Dapatkan binaan daripada **Releases**, atau klon repositori dan binanya sendiri.

### Arch Linux

Terima kasih kepada [@nlsdt](https://github.com/nlsdt) kerana memakejkan (resipi PiliNara juga terpakai untuk PiliBabel).

```bash
sudo pacman -S pilinara      # melalui repositori Arch Linux CN
paru -S pilinara-bin         # atau melalui AUR: pilinara-bin (siap bina) / pilinara (sumber)
```

<br/>

## Senarai perubahan: 2.6.x → 3.13.31

Ringkasan pencapaian setiap fasa; sejarah terperinci mengikut butiran terdapat dalam `CHANGELOG.md`.

- **2.6.x–3.8.x** — Cache audio luar talian dan muat turun tempatan, asas CDN luar negara & gRPC, main balik adaptif, glosari permainan/VTuber pelbagai bahasa, sari kata AI masa nyata, pra-terjemahan danmaku berkelompok dan cerminan antara muka RTL.
- **3.9.x–3.10.21** — Penyelarasan PiliNara, carian terus ringkas/tradisional, ikut bahasa sistem, mod audio terpisah, editor susun atur skrin penuh, komen berutas, sejarah tontonan tempatan tanpa log masuk, bahasa Mongolia tradisional luar talian (`mn-Mong`) dengan fon ringkas dan seret tetingkap tanpa bingkai.
- **3.10.22–3.10.35** — Penyelarasan PiliNara 2.2.1 & PiliPlus (`PiliBabelData` mudah alih, ketik dua kali dua jari untuk danmaku, SponsorBlock `bsb.prts.cc`, penapis senarai, butang `skip`), sari kata tanpa tersekat, ID video BV tunggal, salinan teks terjemahan dan rombakan `GlossaryMatcher` (penjelasan konteks, kata nama khas 2 aksara, pembersihan Ruby/Wiki, carian songsang dan konteks tajuk danmaku).
- **3.11.0** — Menambah baik padanan glosari (penormalan sumber tradisional→ringkas, +64 penapis perkataan harian, konteks bersama satu video untuk sari kata/danmaku dan konteks tajuk video untuk sari kata) serta melengkapkan peluasan glosari rasmi 3 peringkat (+8,818 medan, +5,685 entri 5 bahasa penuh kepada 31,014 / 34,663 merentas 20 permainan; 34,684 istilah terbenam termasuk `ananta`, `genshin`, `wuwa`, `hi3`, `ak`, `ba` 100%, `bd` 100%, `zzz` dan `imas`/`holo`/`niji`).
- **3.11.1** — Mempercepat `GlossaryMatcher` dengan indeks bitmask panjang awalan 2 unit kod, imbasan konteks/istilah sekali lalu, jadual O(1) BMP tradisional→ringkas dan laluan panas tanpa peruntukan (pembinaan indeks 7,6× lebih pantas ~260 ms, carian tepat 35×, imbasan suapan/EN/sari kata/danmaku 102×–660×, ulasan 500 aksara 763× lebih pantas 5,8 ms; padanan 100% sama dan cache dikekalkan).
- **3.11.2** — Membaiki terjemahan terbina dalam yang perlahan dan gagal: pemilih model (`Auto / 2B / 9B / 35B`) dengan sandaran automatik (lalai `Index-Translate-2B`, semakan `35B/9B` di latar, undur bila 504), barisan precache keutamaan rendah bertingkap, pembatalan sebenar `CancelToken` (`25s/75s`), cuba semula backoff (`2s→300s`), kolam Keep-Alive dan sandaran sari kata 4 laluan (20 item panas `1.07s` / purata `0.49s`, 20 baris `3.50s`, cache dikekalkan).
- **3.11.3** — Membaiki pemasa tidur yang memaparkan tiga `0 min` (pengesahan pemegang tempat, pemulihan cache, templat tetap) dan butang bawah terpotong (`Wrap`); menambah baik butang **Trek Audio** di kanan bawah pemain (ikon + label, serlahan, tanda semak, kekalkan posisi) dan menukar suis di *Tetapan → Terjemahan AI* kepada 2 pilihan (*Ikut Bahasa Aplikasi* / *Audio Asal*, cache dikekalkan).
- **3.11.4** — Segerak PiliNara/PiliPlus: rombakan prestasi gabungan danmaku (indeks terbalik, IPC berkolum, Worker kongsi, nyahkod luar talian), pembersihan kitaran hayat & kiraan rujukan PiP, konteks multi-P & lompat masa AI, segar token automatik & Geetest4, SponsorBlock AIGC/senarai nod/langkau ms, pemilih bercarian, had halaman popular, pengawal TCP/suka berterusan/salin siaran langsung, pembaikan CDN/penggalak bunyi & desktop (cache dikekalkan).
- **3.11.5** — Pembaikan kecemasan skrin putih semasa mula sejuk akibat bilangan medan Hive tidak sepadan dalam `LoginAccountAdapter` (`writeByte(6)` → `writeByte(5)`), dengan pemulihan kendiri `account.hive` tanpa kehilangan data dan penapis pra-keluaran ketat (cache dikekalkan).
- **3.12.0** — Rombakan besar UI buih Material You (M3 Expressive) & animasi global (palet Material You dan semua fungsi dikekalkan): bar bawah buih terapung aktif lalai dengan kuncup/kembang parabola "dinding halimunan", morph satu lapis 1:1 & penunjuk tab terkunci tepat; *Tetapan → Gaya Susun Atur & Gerakan* (PiliBabel/PiliPlus klasik, Penuh/Ringkas/Mati, pratonton) dan dialog automatik pada peranti rendah; peluasan teks terjemahan terikat `Pref.videoTitleFull`, pembaikan potongan teks, penyesuaian merentas platform telefon/tablet/desktop, pemulihan `LoginAccountAdapter` & bar carian utama (cache dikekalkan).
- **3.12.1** — Pembaikan punca penyemak kemas kini: tambah `?per_page=10` (~26 KB gzip) & tamat masa Dio `10s`, halang cubaan semula 10 saat menutup dialog aktif (deduplikasi), henti serta-merta pada `HTTP 403/429` dengan sandaran ubah hala `/releases/latest`, sela `15 min` & perbandingan pra-keluaran SemVer (cache dikekalkan).
- **3.12.2** — Penambahbaikan menyeluruh penjadual terjemahan UI, pemprosesan, kebersihan cache, gabungan teks kaya dan pengasingan saluran danmaku (P0–P3): throttle berkala `250ms`, kolam worker berterusan dengan baris gilir LIFO terhad 4 peringkat (tajuk/UI > nama samaran > precache maks 3), `Index-Translate-2B` pantas untuk UI langsung dalam `auto` (tamat masa `10s`, ujian ayat penuh `4s`, penyelamatan segera `2B`), JSON mikro-kelompok (6/8) dengan sandaran, praterjemahan tajuk dalam `RcmdController` dan `HotController`, migrasi 201 panggilan dinamik `uiTx` ke `uiTxP`, simpanan `4s` bertanda dirty + latar belakang, `RichTextTranslationMerger`, kolam HTTP berasingan `interactive` (12) dan `background` (6), `AsyncSemaphore`, carian `txCachedOnly`, tinjauan awal `3s` dan praterjemahan segmen berperingkat (cache dikekalkan).
- **3.12.3** — Melengkapkan kemasan akhir dan perluasan paparan sekunder: memindahkan 3 panggilan `uiTx` berbilang baris dinamik terakhir kepada `uiTxP` (0 tinggal di `lib/`), membetulkan `_effectivePrecacheBatchSize` dalam `_pumpWorkers()`, menambah pra-terjemahan tajuk pada carian, video pencipta, video berkaitan dan suapan dinamik, memperluas `RichTextTranslationMerger` kepada senarai siaran semula dan artikel opus (kod/LaTeX kekal), serta menyegerakkan dokumentasi seni bina dalam 45 README (`promptRevision = 11` dikekalkan).
- **3.12.4** — Kemasan UI, peralihan lancar dan sokongan Android Live Updates dwilapis tanpa senarai putih: membuang baki `NavigationBar` lama di Tema & Warna; melancarkan pertukaran `PiliBabel ⇄ PiliPlus` (`alwaysAnimate`, tunda tema, morph kad); menukar ikon Susun Atur & Gerakan kepada `Icons.dashboard_customize_outlined`; menambah animasi buih pantas & gelongsor kad lama semasa tarik-segar halaman utama (tiada kelewatan); merombak pop timbul turun kualiti kepada buih terapung Material You (kabur pilihan, spring, bar 10s); memperkukuh `MediaSession` (tajuk terjemahan, kulit JPG, kelajuan) dan `Notification.ProgressStyle` Android 16+ untuk muat turun & sari kata dengan sandaran automatik dan suis (`promptRevision = 11` dikekalkan).
- **3.12.5** — Ringkasan Video AI Bersepadu (Pilihan A): menggabungkan ringkasan rasmi percuma Bilibili dan sembang AI tersuai dalam satu butang `AI` aktif secara lalai dengan penukar `BubbleSegmentedControl`, memaparkan ringkasan percuma secara automatik tanpa API tersuai, menterjemah `summary`/`title`/`content` melalui `uiTx`, menambah lompat cap masa, salin/muat semula, kad panduan serta menyatukan tetapan (`promptRevision = 11` dikekalkan).
- **3.13.0** — Penjenamaan semula ikon penuh merentas platform (`C5-5D`): menggantikan ikon menara lama dan `P` hijau dengan menara Babel lingkaran 5 lapisan sabit putih tulen di atas kecerunan `#000000 → #3A6DA2` — ikon pelancar, vektor adaptif Android dan ikon pemberitahuan/Live Updates, skrin mula Android/iOS, Windows `.ico`, ikon dulang dan pakej macOS/Linux, avatar «Semua» dalam Dinamik, halaman Perihal, lencana simpan dan kesemua 45 README (`promptRevision = 11` dikekalkan).
- **3.13.1** — Menggantikan ruang bersaiz kad “Kali terakhir dilihat di sini, ketik untuk muat semula” di suapan utama kepada pemisah gelembung mendatar nipis (`RcmdLastSeenDivider` melalui `SliverMainAxisGroup`) dengan terjemahan `uiTx` reaktif dan prapemanasan, serta mengemas kini 9 tangkapan skrin demo EN/ZH/JA (`promptRevision = 11` dikekalkan).
- **3.13.2** — Menambah putaran warna automatik berasaskan spektrum (aktif lalai, bertukar semasa mula & kembali, kitaran 1–100 langkah, mod Tidak Berulang dan tetapan semula titik mula dengan menekan semula warna) serta menyatukan UI gelembung PiliBabel pada tablet Android, Windows dan Linux (butang bulat atas kiri, bar terapung tengah berlebar dinamik, grid 6 lajur dan tutup/buka parabola dengan roda tetikus; `promptRevision = 11` dikekalkan).
- **3.13.3** — Membetulkan kedudukan butang bulat atas kiri dan menengahkan loceng pemberitahuan pada tablet Android, Windows dan Linux; mempercepat muatan awal utama melalui guna semula prefetch, muatan selari skrin lebar dan permulaan WebView2 tertunda; melancarkan animasi serentak serta pertukaran warna dinamik/putaran (`AppTransitionScheduler`, `RepaintBoundary`); dan mempercepat terjemahan sari kata serta danmaku dengan lorong pantas `2B`, mikro-blok 8 baris, pemulihan JSON separa dan kolam interaktif (`promptRevision = 11` dikekalkan).
- **3.13.4** — Membetulkan pertindihan terjemahan tab profil (terjemahan pendek dipin untuk 10 bahasa dan kemas kini reaktif `MemberPage` / `UserInfoCard`); menyambung 17+ fail teks belum diterjemah ke terjemahan AI; menambah penyesuaian landskap penuh telefon Android (aktif lalai dengan migrasi sekali, bar padat `52px`); dan menyegerakkan tutup/buka parabola bar atas dan buih bawah di semua platform (`promptRevision = 11` dikekalkan).
- **3.13.5** — Menambah Uighur Latin atas permintaan (`ug-Latn`, ULY 2008, LTR dengan huruf besar tepat) dan menukar Mongolia Tradisional (`mn-Mong`, kamus + `Noto Sans Mongolian`, jimat ~689 KB) kepada pek muat turun atas permintaan dengan kemajuan lancar, multi-CDN, semakan SHA-256 dan pemadaman apabila tidak digunakan; turut melancarkan kaca kabur Fasa 1–2 (`GlassSurface`, 3 tahap, OLED, `BackdropGroup`) pada utama, 5 tab, navigasi, dinamik, profil dan carian (`promptRevision = 11` dikekalkan).
- **3.13.6** — Melengkapkan kaca kabur Fasa 3–5: lapisan tindanan, helaian, dialog, menu, Toast dan segmen (`GlassAppBar`), halaman sekunder dan tetapan (`extendBodyBehindAppBar` + jarak atas) serta HUD media (`AppBarAni` tanpa kabur apabila disembunyikan, `QualityDowngradeBubble` seragam, `AudioPage` latar kabur dan penunjuk kapsul `GalleryViewer`; `promptRevision = 11` dikekalkan).
- **3.13.7** — Menaik taraf bar atas utama kepada animasi 3 peringkat (carian mengecil jadi bulatan → bergabung di tengah → mengecil bersama, terbalik bila dibuka), menjadikan kaca kabur jelas lut sinar, dan menambah bahasa Inggeris tulisan Shavian atas permintaan (`en-Shaw`, enjin Dart tulen + fon `Noto Sans Shavian` dalam `en_shaw_pack.zip`, SHA-256; `promptRevision = 11` dikekalkan).
- **3.13.8** — Memperbaiki pepijat kritikal kotak carian hilang di `SearchPage` (beralih ke `GlassAppBar` berhad tinggi dengan gaya teks jelas), dan merombak sepenuhnya animasi bar atas utama kepada pergerakan licin berterusan (540/580ms, pengecutan simetri tanpa undur, pokok widget kekal + `RepaintBoundary` + `Visibility`, gerak segera pada skrin lebar; `promptRevision = 11` dikekalkan).
- **3.13.9** — Menyatukan pengecutan/pengembangan bar atas utama menjadi satu pergerakan serentak yang licin (`540/580ms` dengan `easeInOutSine` lembut: bar carian mengecil sambil loceng dan avatar rapat di sisi kanannya lalu meluncur serong ke kiri atas bersama) dan membaiki pepijat kursor ghaib pada kotak kosong `SearchPage` akibat klon Hero `TextField` (`flightShuttleBuilder` statik + fokus tertunda; `promptRevision = 11` dikekalkan).
- **3.13.10** — Membuang bingkai kaca putih di luar avatar log masuk supaya sama saiz tepat dengan butang pemberitahuan di sebelahnya (`42×42` / `38×38` / `36×36`), dan mempercepat animasi bar atas (`280/300ms`, dikurangkan `150/165ms`) agar pengecutan dan pengembangan selesai lebih awal daripada buih bawah (`360/390ms`; `promptRevision = 11` dikekalkan).
- **3.13.11** — Menambah lengkung graviti parabola tak simetri pada bar atas di semua platform dan orientasi (`280/300ms`), menaik taraf kaca kabur kepada kristal super lut sinar generasi ke-3 (`0.10–0.22`) dan mengesahkan diameter avatar serta butang pemberitahuan sama tepat (`42/38/36`; `promptRevision = 11` dikekalkan).
- **3.13.12** — Audit kaca kabur global: mengembalikan semua tindanan yang asalnya lut sinar (bar `AppBarAni`, penunjuk `GalleryViewer`, kawalan/latar `AudioPage`, bar atas `DynamicsPage`/`MinePage`, kabur latar dialog) kepada lut sinar dan hanya mengekalkan kaca pada permukaan legap. Turut memulihkan tingkah laku landskap asal telefon Android (skrin penuh automatik dalam video/langsung; `promptRevision = 11` dikekalkan).
- **3.13.13** — Membaiki 5 punca kunci orientasi yang menghalang halaman semak imbas (Utama/Dinamik/Saya) pada telefon Android berputar landskap sambil mengekalkan skrin penuh automatik dalam video/langsung. Memulihkan kaca kristal pada pengepala legap `DynamicsPage`/`MinePage` dan mengembalikan `.github/release-notes.md` ke bahasa Inggeris (`promptRevision = 11` dikekalkan).
- **3.13.14** — Menggelongsorkan bar tab atas dalam mod landskap/lebar dengan lancar ke tengah apabila 3 butang kiri atas tersembunyi (`layoutWideTopBar`). Turut membaiki dua pepijat kritikal AudioPage: kemajuan/main-jeda kaku semasa tukar talian sandaran dan tempoh penuh hilang kekal (`promptRevision = 11` dikekalkan).
- **3.13.15** — Memindahkan lencana imej panjang pada lakaran kecil `ImageGridView` dari kanan bawah ke kanan atas dengan had lebar dan elipsis satu baris supaya tidak bertindih dengan `CoverTranslateButton` (`promptRevision = 11` dikekalkan).
- **3.13.16** — Menggabungkan semua 24 pembaikan kestabilan kategori A daripada PiliNara dan PiliPlus: Range terhad Akamai (403), port UPOS, cache WBI, kemas kini `csrf`, `onCloseAll`/`exitDesktopPip`, `xdg-open` terasing & pembaikan Wayland Linux, serta `replyCast` `memberV2` (`promptRevision = 11` dikekalkan).
- **3.13.17** — Menggabungkan kelompok B1, B2, C1 dan C2 daripada PiliPlus (24 item): pemulihan `playOwner`, `isPipMode` wajib, kebenaran emote live, pilihan kemajuan imej, tarikh carian bebas, pautan PGC bersih, `app_logo.png`, panel peminat, iOS `PingFang SC`, gRPC `UpdateAck`/`GetTotalUnread`, `dimension`, `CommonReloadMixin` (19 fail), `dlna_dart 0.1.4`, Linux AppStream, `PlayerBar` (migrasi `skip`) dan `ThemeExt.bold` dalam 42 fail (`promptRevision = 11` dikekalkan).
- **3.13.18** — Pembaikan punca mod audio (audio berganda, play/pause mati, paksa tukar talian sandaran): gantung `PlPlayerController` semasa `/audio`, asingkan skop `MediaProxy` (`video`/`audio`), henti suntikan `Referer` bagi `BiliDroid`/`noReferer`, pindah `stream-lavf-o` ke `setProperty`, tapis ralat opsyen mpv dan guna `play()`/`pause()` jelas (`promptRevision = 11` dikekalkan).
- **3.13.19** — Pembaikan Issue #19 (halaman carian Windows): menghadkan tinggi `appBar` dalam `SimpleScaffold`, menambah inset atas `24px` pada tetingkap tanpa bingkai elak tindanan `DragToMoveArea`, keseluruhan pil carian boleh diklik serta tambah `Ctrl+K` (`Cmd+K` di macOS) (`promptRevision = 11` dikekalkan).
- **3.13.20** — Membaiki kontras buih skrin hitam video dan penunjuk hantar danmaku (kaca gelap, teks putih, penunjuk cerah), menambah tetapan terjemahan seragam istilah khusus (lalai HIDUP), dan meringkaskan wilayah IP (`Hong Kong`, `Makau`, `Taiwan`, `AS`, dll.) (`promptRevision = 11` dikekalkan).
- **3.13.21** — Penambahbaikan tanda baca menyeluruh untuk 159 bahasa: membaiki apostrof dan koma dalam Uyghur Latin (`ug-Latn`, ASCII `'` dan `uey_to_uly_pack.json.gz` dibina semula), menambah `punctuation_normalizer.dart`, dan membaiki cache secara automatik (`promptRevision = 11` dikekalkan).
- **3.13.22** — Membaiki dialog kemas kini: membuang pautan commit tambahan di bawah penerangan, membaiki butang `Github` pada fallback 302 (sentiasa membuka halaman Release) dan mengambil nota tanpa kuota REST (`promptRevision = 11` dikekalkan).
- **3.13.23** — Membaiki pengepala halaman profil yang sebahagian tertutup selepas terjemahan: apabila teks terjemahan tiba secara tak segerak dan pengepala menjadi lebih tinggi, bar aplikasi yang dipin tidak mengukur semula tinggi terkembang, menyebabkan barisan bawah (senarai caj dan armada) terpotong di sebalik bar tab; kini tinggi diukur semula setiap kali delegate dibina semula dan melanggan semakan terjemahan (`promptRevision = 11` dikekalkan).
- **3.13.24** — Menaik taraf enjin transilterasi aksara Shavian (`en-Shaw`) terbina dalam kepada shavian-transliteratar v1.0.0: membetulkan ejaan Amerika (ligatur r seperti `car` → 𐑒𐑸, vokal LOT 𐑪, tanda `and` 𐑯) dan menyokong kedua-dua piawaian ReadLex (lalai) dan General American; peluncur ReadLex / General American mengembang dan menutup dengan lancar di bawah pilihan bahasa aplikasi hanya apabila bahasa Inggeris (Shavian) dipilih (`promptRevision = 11` dikekalkan).
- **3.13.25** — Membaiki pepijat jarang apabila warna asas bingkai utama bertukar menjadi warna tema pepejal (contohnya hijau gelap) dan tersekat sehingga pertukaran warna seterusnya dalam mod cerah. Latar bawah kini dilukis sebagai lapisan warna legap biasa di dalam RepaintBoundary berasingan yang kuncinya berubah mengikut warna latar dan generasi putaran, jadi setiap pertukaran warna membina lapisan baharu; Material lutsinar mengekalkan kesan dakwat.
- **3.13.26** — Membaiki halusinasi kod dan gelung ulangan tanpa henti pada terjemahan sarikata: pengesanan kemerosotan bersepadu, hentian awal strim dengan cubaan semula `9B`, penolakan slot JSON rosak, dan `verifierVersion = 3` (`promptRevision = 11` dikekalkan).
- **3.13.27** — Menambah keserasian HDR dan Foto Langsung untuk semua imej dan kulit muka (lencana mikro kiri atas, togol kelabu→jingga, HDR perkakasan Android 14+, kekalkan metadata semasa muat naik) serta buih belum dibaca kaca kabur Material You dengan tarik-letup berantai dari atas ke bawah ala QQ (`promptRevision = 11` dikekalkan).
- **3.13.28** — Memperhalusi buih belum dibaca kaca kabur Material You: bulatan sempurna (titik, 1–2 digit, `99+`) lebih ringkas, kedudukan kanan atas tepat tanpa menutup loceng atau terpotong, penjejakan 1:1 tanpa sela dengan lantunan spring dan letupan lincah ala QQ (`promptRevision = 11` dikekalkan).
- **3.13.29** — Menambah pemindahan cache rasmi Bilibili pada Android, Windows dan Linux (permintaan izin Shizuku automatik semasa mula, sandaran SAF/folder awam, pengesanan desktop tanpa izin, pratonton boleh pilih, pautan semula dalam talian dan arkib luar talian) serta meletakkan lencana bulat di dalam butang bulat di kanan atas ikon (`promptRevision = 11` dikekalkan).
- **3.13.30** — Menukar butang import cache kepada aliran baca-dan-banding automatik (mengikut tab video/audio, senarai ditanda lalai, pemilih manual hanya apabila gagal) serta menambah animasi buka/tutup lancar dan kaca kabur pada semua dialog aplikasi (`promptRevision = 11` dikekalkan).
- **3.13.31** — Membaiki pengesanan Shizuku di Android (`ShizukuProvider`, penyebaran ralat, `onResume`, imbasan berganda). Membuang pengesanan automatik ketika membuka halaman cache dan dialog 'Jangan papar lagi'. Membaiki pepijat senarai tidak dikemas kini apabila memadam video cache dalam folder dan menambah animasi hilang yang lancar. Menambah baik menu 3 titik ke kaca kabur jelas tanpa menutup butang (`promptRevision = 11` dikekalkan).

## Log ciri yang diwarisi (daripada PiliNara / PiliPlus)

Semua di bawah diwarisi daripada PiliNara (dan, secara tidak langsung, PiliPlus); PiliBabel menambah lapisan terjemahan AI di atasnya.

**Antara muka dan penyesuaian platform**
- [x] Aplikasi dinamakan semula mengikut platform supaya beberapa klien boleh wujud bersama (PiliBabel dipasang bersebelahan PiliNara)
- [x] Pembetulan pemaparan Flutter dalam tetingkap mini Xiaomi HyperOS ([#161086](https://github.com/flutter/flutter/issues/161086), melalui [venera#467](https://github.com/venera-app/venera/pull/467)); animasi kembali ramalan pada Android
- [x] Susunan dan bilangan kad «Saya» boleh disesuaikan; pratonton kad sejarah dan bahagian «tonton kemudian»
- [x] Penukaran bar sisi automatik dengan lebar pencetus boleh laras; salin imej dengan tekan lama / klik kanan; pembaharuan gaya MD3E yang besar

**Sistem fon** — kolam import bersatu dengan penyahduaan melalui cincang kandungan, fon danmaku digabungkan ke dalam kolam yang sama, `loadFontFromList` dengan sokongan ttc, dan nama keluarga fon ASCII tulen.

**Main balik, tetingkap mini dan kualiti** — tetingkap mini dalam aplikasi (seret, ubah saiz, langkau SponsorBlock, PIP sistem automatik, bar penyelamat diri untuk siaran langsung), main balik audio serentak, kelantangan dalam aplikasi sehingga 200 %, domain CDN video tersuai dan pemilihan nod serantau dengan ujian kependaman, kualiti lalai berasingan untuk separuh skrin dan skrin penuh, kunci kelajuan dengan leret ke atas, kawalan papan kekunci pada tablet, cap masa SuperChat siaran langsung, denyutan kemesraan peminat siaran langsung.

**Sari kata, AI dan luar talian** — sari kata dwibahasa dengan gaya sari kata kedua yang bebas, analisis sari kata AI (titik akhir serasi OpenAI tersuai, lompat ke cap masa, templat, perbualan disimpan kekal, sandaran lembut apabila tiada sari kata), eksport WEBVTT/SRT, paparan dwi cache luar talian dengan pengurusan folder dan penyimpanan metadata, eksport muat turun ke folder Download awam (Android).

**Danmaku dan penyekatan** — penambahbaikan skala danmaku gabungan (gaya [Pakku.js](https://github.com/xmcp/pakku.js)), penyekatan ungkapan nalar visual berbentuk senarai dengan import dan eksport, langkau ke dalam segmen SponsorBlock, bar kemajuan tenaga tinggi dengan kernel Gaussian.

**Penapisan saranan / dinamik / komen** — kata kunci tajuk / pencipta / saluran, tempoh, bilangan tontonan, kadar suka, pengecualian pencipta yang diikuti, penapisan kandungan tidak dibenarkan / khas penyokong, senarai putih dikongsi, dinamik komersial / tidak dibenarkan, pengecualian komen pencipta sendiri dan komen disemat, mod suapan gabungan App + Web.

**Dinamik, carian dan maklumat pengguna** — nota tersuai untuk pencipta, nota menggantikan nama panggilan pada 13 kedudukan, susunan bebas untuk balasan bersarang, penapis carian kata kunci setempat, lompatan pautan pendek b23.tv, lencana khas penyokong, suis sembunyikan sebab saranan, paparan pengalaman syiling.

**Penambahbaikan siaran langsung** — panel pemakaian medal peminat, penghantaran DLNA mengutamakan HLS, paparan masa SuperChat, bar kawalan bawah tetingkap mini untuk penyelamatan diri.

**Integrasi sistem dan desktop** — Windows SMTC, Linux MPRIS (`audio_service_mpris`), pengendalian fokus audio yang ditulis semula.

<details>
<summary>Senarai ciri asal yang lengkap (sebagaimana adanya, daripada PiliNara — klik untuk buka)</summary>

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

## Penafian

PiliBabel ialah projek peribadi atas dasar minat, disediakan **untuk pembelajaran dan ujian sahaja**; sila hapuskannya dalam masa **24 jam** selepas dimuat turun.

- PiliBabel ialah klien **pihak ketiga tidak rasmi** dan **tidak berkaitan dengan, tidak disahkan oleh, dan tidak ditaja oleh bilibili**.
- Semua API diambil daripada titik akhir awam rasmi; **tiada kandungan yang diceroboh, melebihi keistimewaan atau memintas dinding bayaran** disediakan.
- **Terjemahan AI berjalan pada titik akhir model pihak ketiga.** Secara lalai ia ialah perkhidmatan Index-Translate awam percuma bilibili sendiri; jika anda bertukar kepada API sendiri, ia ialah titik akhir yang anda tetapkan. Kualiti dan pematuhan terjemahan menjadi tanggungjawab pengguna dan penyedia model yang dipilih; projek ini **tidak mengehos sebarang model dan tidak menyediakan sebarang kunci API**.
- Hormati hak cipta dan terma perkhidmatan bilibili. Gunakan dengan bertanggungjawab.

Dengan penghormatan kepada penulis asal dan huluan atas dedikasi sumber terbuka mereka:
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — projek induk langsung PiliBabel
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — keluarga model terjemahan sumber terbuka yang dipanggil enjin terbina dalam

Jika mana-mana kandungan melanggar hak anda, hubungi kami untuk penyingkiran.

<br/>

## Lesen

PiliBabel dilesenkan di bawah **GNU General Public License v3.0 (GPL-3.0)** — lesen yang sama seperti PiliNara, PiliPlus dan PiliPala. Kerana ia karya terbitan, **PiliBabel juga mesti diedarkan di bawah GPL-3.0**: anda bebas menggunakannya, mengkajinya, berkongsinya dan mengubah suainya, dengan syarat anda mengekalkan lesen yang sama, notis hak cipta dan teks lesen ini. Lihat [`LICENSE`](./LICENSE).

Komponen pihak ketiga (pakej Flutter, [`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect), [`media-kit`](https://github.com/media-kit/media-kit), [`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer), [`dio`](https://pub.dev/packages/dio), dan lain-lain) kekal di bawah lesen masing-masing.

Fon **霞鹜文楷** yang disertakan dilesenkan secara berasingan di bawah **SIL Open Font License 1.1**; teks lesennya disertakan bersama aplikasi sebagai `assets/fonts/LXGWWenKai-OFL.txt`.

<br/>

## Penghargaan

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — keluarga model terjemahan sumber terbuka bilibili, dan titik akhir awam percuma di sebalik enjin terbina dalam
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) (霞鹜文楷) — fon Tionghoa sumber terbuka yang disertakan bersama aplikasi, di bawah lesen SIL Open Font License 1.1
- dan banyak lagi
- Diilhamkan oleh «terjemahan antara muka AI» rasmi bilibili.
<br/>

---

> **Nota tentang bahasa dokumentasi.** README ini dan terjemahannya ditulis serta diselenggara dengan bantuan alat terjemahan AI; jika ada susunan kata yang kelihatan tidak konsisten, versi Inggeris menjadi rujukan.
