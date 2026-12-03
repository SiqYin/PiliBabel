> **Penyataan:** mengedarkan pakej pemasangan PiliBabel tanpa kebenaran merupakan pelanggaran hak. Sila muat turun hanya daripada saluran rasmi [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Teks penuh: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <h1>PiliBabel</h1>
    <p><b>Klien Bilibili pihak ketiga dengan terjemahan AI.</b></p>
    <p>Babel — meruntuhkan tembok bahasa, supaya setiap orang boleh menikmati bilibili dalam bahasanya sendiri.</p>
    <p>Menyatukan 151 bahasa yang disokong rasmi oleh bilibili dengan 7 lagi yang tidak diliputinya — Cina Tradisional, Wu Ringkas dan Tradisional, Hokkien Taiwan, serta Zhuang, Tâi-gí, ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ — dalam satu senarai.</p>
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
- **Dua enjin, satu suis.** *Terbina dalam* (lalai) menggunakan titik akhir percuma model rasmi **Index-Translate-35B-A3B** bilibili — tiada apa perlu dikonfigurasi. *API sendiri* mengekalkan tingkah laku sebelum ini: halakan ke mana-mana titik akhir `/chat/completions` serasi OpenAI, dengan URL asas / kunci / model anda sendiri. Ringkasan video AI dan terjemahan AI masih mempunyai titik akhir serta tetapan yang **sepenuhnya bebas**, kedua-duanya di bawah satu halaman **«Ciri AI»**.
- **Satu senarai bahasa, dikongsi kedua-dua enjin.** Senarai bahasa sasaran tidak dipecahkan mengikut enjin: senarai yang sama digunakan walau enjin mana anda pilih. Ia menyatukan **151 bahasa** model rasmi bilibili dengan **7 lagi yang tidak diliputinya** — Cina Tradisional, Wu Ringkas dan Tradisional, Hokkien Taiwan, serta Zhuang, Tâi-gí, ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ. Varian serantau dan tulisan dikekalkan sebagai **entri berasingan** daripada digabungkan: Arab Maghribi / Mesir / Najdi / Levant masing-masing pilihan tersendiri, begitu juga Serbia, Uzbek dan Urdu dalam tulisan Cyril atau Latin.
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
| Model | bilibili **Index-Translate-35B-A3B** | apa-apa yang serasi OpenAI |
| Titik akhir | `index-translate.bilibili.com/v1` | URL asas anda |
| Kunci API | **tidak perlu** | milik anda |
| Kos | percuma | bergantung penyedia anda |
| Cara permintaan | satu rentetan setiap permintaan | berkumpulan (≤ 16 setiap permintaan) |
| Bahasa tambahan | — | apa-apa bahasa yang model anda tahu |

**Mengapa satu rentetan setiap permintaan pada enjin terbina dalam.** Index-Translate ialah model **pakar** terjemahan, dan cara panggilan yang didokumenkan penulisnya ialah templat satu item («terjemah teks berikut ke X, keluarkan terjemahan sahaja»). Jadi pada enjin ini PiliBabel menghantar satu rentetan setiap permintaan, bukan gesaan berkumpulan «senarai bernombor / tatasusunan JSON» yang digunakan untuk API sendiri. Titik akhirnya percuma, jadi tiada apa yang diperoleh dengan mempertaruhkan keluaran berkumpulan — ini pertukaran yang disengajakan: beberapa permintaan tambahan ditukar dengan jauh lebih sedikit cara untuk gagal.

**Naik taraf daripada 0.3.x.** Tetapan API sendiri anda — URL asas, kunci dan model — **dibiarkan tepat seperti yang anda tetapkan**. Pemilihan enjin hanya lalai kepada model terbina dalam, jadi pada pelancaran pertama selepas naik taraf anda akan berada pada model percuma bilibili; buka *Tetapan → AI → Ciri AI → enjin terjemahan* dan tukar kembali kepada *API sendiri* untuk kembali serta-merta kepada tetapan anda.

## Bagaimana terjemahan antara muka berfungsi (teknikal)

Repositori ini **tiada lapisan sumber i18n / ARB sama sekali** — rentetan antara muka dikodkan keras dalam bahasa Cina. Daripada menulis semula setiap widget, PiliBabel menambah lapisan terjemahan nipis di atasnya:

1. **Pembalut pencarian global.** `lib/services/ui_translate/` menyediakan fungsi peringkat atas `uiTx(String src)`. Tempat yang dahulunya `Text('中文')` kini menjadi `Text(uiTx('中文'))`. Satu **codemod berskrip** telah menerapkannya ke seluruh projek (`tool/ui_translate_*.py`) — kira-kira **223 fail / 1650 rentetan** — sambil membuang kata kunci `const` yang kini tidak sah di tempat yang perlu (termasuk generik seperti `const X<T>(...)` dan nama bertitik seperti `const Positioned.fill(...)`), dan menukar pengisytiharan `static const` bagi senarai / peta menjadi `static final`.
2. **Teras `GetxService`** (`ui_translate_service.dart`):
   - cache kekal **asal → terjemahan** (disokong GetStorage), jadi setiap rentetan diterjemah sekali dan digunakan semula selama-lamanya;
   - `tx()` membaca `RxInt revision` dahulu, kemudian memutuskan: jika dimatikan → pulangkan asal; jika sasaran ialah **Cina Ringkas (`zh-CN`)** → pulangkan asal tanpa permintaan API (kandungan bilibili sebahagian besarnya Cina Ringkas). Mana-mana sasaran lain — termasuk Cina Tradisional, Kantonis, Wu dan Minnan — melalui enjin yang dikonfigurasi; **keahlian dalam keluarga Cina sahaja tidak cukup untuk melangkau terjemahan**. Kemudian: hidangkan daripada cache atau **masukkan ke baris gilir**;
   - rentetan dalam baris gilir diproses oleh **kolam pekerja** dengan **penggunaan tambahan mengikut blok** (setiap blok yang kembali menaikkan `revision`, jadi teks dikemas kini secara beransur), dan hasilnya **disimpan kekal** (dengan pengehadan kadar). Saiz kelompok dan keserentakan mengikut enjin: **1 setiap permintaan** pada model terbina dalam, **≤ 16 dengan ≤ 10 serentak** pada API sendiri.
3. **Penentuan enjin.** `TranslateProvider` (`builtin` / `custom`) menentukan URL, kunci dan model yang digunakan lapisan pengangkutan; selain itu, kedua-dua enjin berkongsi satu laluan kod dan satu senarai bahasa — jadi menukar enjin hanyalah satu tetapan dan **tidak pernah menjadi set ciri yang berbeza**.
4. **Lapisan pengangkutan** menggunakan semula saluran **penstriman** yang sama dan telah disahkan seperti ringkasan video AI — `AiChatService.streamChat` → `{base}/chat/completions` dengan `stream: true` (serasi dengan gerbang yang hanya menyokong penstriman) — diperluas supaya terjemahan boleh menggunakan `apiUrl` / `apiKey` / `model` **sendiri** dan bendera `enable_thinking`. Perubahan ini **serasi ke belakang**, jadi ringkasan video terus berfungsi.
5. **Ayat dengan pemegang tempat** melalui `uiTxP(template, args)`: ayat penuh dengan `{0}`/`{1}` diterjemah sebagai satu kunci stabil (gesaan meminta model mengekalkan pemegang tempat), kemudian nilainya diisikan semula — jadi rentetan seperti `"共 {0} 条"` diterjemah tanpa merosakkan bahagian dinamik.
6. **Jadual bahasa** (`app_language.dart`): setiap `AppLanguage` membawa nama kendiri untuk paparan, rentetan gesaan `toModel` yang mengekod konvensyen tulisan dan wilayah, serta penanda sama ada senarai rasmi bilibili meliputinya. Peraturan tulisan (ringkas / tradisional) dan arahan ketekalan dialek sampai kepada model **hanya melalui gesaan**, dan selepas itu satu pusingan penormalan tulisan yang deterministik di pihak klien membetulkan aksara yang tersasar.
7. **Komen** melalui `uiTxComment(text, id)`, mengekalkan `@ / [emoji] / #topik# / pautan` sebagai token yang utuh; segmen teks kaya yang membawa pautan tetap diterjemah sambil pengecaman pautan dipelihara, dan set id bagi setiap komen memandu suis «Asal ⇄ Terjemahan».
8. **Danmaku** (`danmaku/view.dart`): apabila suisnya hidup, pendengar kedudukan menelusuri `[kedudukan main, kedudukan main + 15 saat]` satu saat demi satu saat dan memanaskan `uiTx()` pada kandungan setiap danmaku, jadi item sudah diterjemah sebelum sampai ke skrin; menghidupkannya mengosongkan dan melukis semula kanvas.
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

## Senarai perubahan: 2.6.x → 3.10.17

- **2.6.x** — cache audio (modul berasingan untuk video dan audio, mengingati pilihan terakhir, ada pintasan pada halaman video, halaman audio sahaja dan pemain audio; format asal dikekalkan; kualiti boleh dipilih) dan muat turun ke peranti (item menu tersendiri: pilih video/audio dahulu, kemudian kualiti; jika folder belum ditetapkan, pemilih fail sistem akan terbuka).

- **3.0.x–3.1.0** — pemulihan rangkaian automatik di luar negara: kesihatan setiap hos dengan pertukaran utama/sandaran, penyelesaian DNS dengan cache, pemanasan sambungan, penyejukan selepas kawalan risiko (412), pengesanan wilayah dengan pilihan manual, ujian kelajuan CDN dikongsi dengan lapisan API; penimbal ke hadapan pemain kini mengikut bitrate trek video.

- **3.2.0–3.3.3** — asas rangkaian bergaya aplikasi rasmi: cap jari permintaan (buvid/fp/session_id/env), failover hos gRPC, interceptor cuba semula, had permintaan serentak setiap hos, pramuat suapan pertama semasa permulaan sejuk, parameter peristiwa suapan rasmi, susunan calon CDN dengan sandaran luar negara; pramuat halaman kedua, baris gilir pramuat kulit hadapan yang terhad, pramuat URL main; kemudian pemaparan dynamics (P3) melalui gRPC dan pembaikan: ralat kompilasi tempoh penimbal pada halaman audio dan ralat penukaran jenis dalam pramuat komen yang menyebabkan setiap cubaan semula gagal serta-merta.

- **3.3.4** — kad dynamics untuk kiriman berbayar, aplikasi mini, set topik dan langganan; dibaiki masalah skrin pertama laman utama yang langsung tiada kulit hadapan; perubahan daripada PiliNara diambil masuk (bar status, muat turun bersambung selepas proses ditutup, kemas kini media-kit, mengelak video hitam dalam Wayland, pemilihan kualiti audio semasa cache); audit terjemahan AI untuk semua teks antara muka yang ditambah sejak 3.0.5; senarai ini.

- **3.3.x — ekor panjang.** Render Dynamics (P3) melalui gRPC dan kad dinamik untuk pengecasan, mini-apl, set topik dan langganan; masalah kulit hilang pada skrin pertama laman utama dibaiki; penyegerakan dengan PiliNara (bar status hitam, muat turun disambung selepas proses dimatikan, kemas kini media-kit, penyelesaian video hitam di Wayland); kemudian satu pusingan kemasan yang menulis semula saluran imej kepada sambungan langsung (membaiki kedua-dua «kulit perlu ditarik untuk dikemas kini» dan gangguan data menyeluruh), menjadikan permintaan data terus secara lalai, menyalurkan audio dan video melalui proksi bersegmen berbilang sambungan, mengehadkan tunggu gelangsar pada 600 ms dan memulihkan tingkah laku «tunjuk tajuk penuh» pada setiap skrin.

- **3.4.0 — audit penuh.** Penganalisis diturunkan ke **0 ralat / 0 amaran**, kesemua 44 README bahasa diberi nota tentang terjemahan AI, dan baki kerja serta perbezaan tingkah laku yang diketahui berbanding apl rasmi ditulis dalam `docs/`.

- **3.5.0–3.10.17 — istilah, terjemahan, sari kata, kemasan dan pembaikan pemain.** Glosari berkembang kepada **19 jadual dalam lima bahasa** (12 permainan serta hololive, NIJISANJI dan THE iDOLM@STER, Silver Palace, Petit Planet Honkai: Nexus Anima, Azur Promilia, lebih 20,100 istilah) dan belajar mengenal nama pendek, setiap bahagian nama berbilang bahagian dan istilah di dalam ayat, dengan suis bagi setiap jadual. Selain itu: trek alih suara AI rasmi mengikut bahasa antara muka, kata kunci trending di carian diterjemah dan dipaparkan dua baris, dialog kemas kini dibaca sebagai teks biasa bukan Markdown mentah dan diterjemah dahulu supaya tidak pernah terbuka dalam bahasa Cina, pemeriksaan kemas kini jadual glosari secara automatik, dan tersekat-sekat apabila terjemahan AI dihidupkan sudah hilang. Ranap yang masuk dalam 3.6.3 (menghidupkan terjemahan AI boleh membiarkan halaman kosong lalu apl tertutup) dibaiki dalam 3.6.4. Dalam 3.6.5 istilah terbenam tidak lagi menghalang terjemahan baki perenggan, skrin glosari mengikut tema apl, jadual dihidupkan secara lalai, dan versi yang dilaporkan apl sepadan dengan tag keluaran. 3.6.6 membaiki bahagian nama keluarga yang mengembang menjadi nama penuh, membiarkan skrin glosari mengikut tema semula (suis berfungsi) dan membenarkan nama rasmi mengatasi terjemahan cache lama; 3.6.7 membaiki pembilang yang tersekat pada 14/15 walaupun semua suis dihidupkan, serta angka yang salah dipaparkan pada tiga jadual (Reverse: 1999 tidak menyertakan satu entri pun). 3.6.8 menambah terjemahan sari kata AI: sari kata Cina diterjemah mengikut cebisan yang mengambil kira konteks, dengan penimbalan masa nyata, pengurusan setiap trek, kamus Vietnam luar talian dan penghalaan proksi pilihan (sumbangan [saukhoai](https://github.com/saukhoai) melalui [PR #2](https://github.com/SiqYin/PiliBabel/pull/2)). 3.6.9 merapikan saiz butang sari kata, menambah persediaan automatik pada jalan pertama dengan pengesanan bahasa sistem, menterjemah maklumat segmen bar pemain, menyelaraskan pilihan trek audio dengan pertukaran bahasa, dan membaiki mesej yang belum diterjemah. 3.7.0 menambah lencana audio HiRes pada bar pemain, membaiki pepijat leret dan masuk semula pemain audio, mengesan kehilangan trek audio secara automatik dan memulihkannya tanpa kerugian, serta membaiki kelipan bar kemajuan video semasa meleret. 3.7.1 menukar butang sari kata pada kulit kepada ikon ringkas sebesar butang terjemah kulit dan meletakkannya tepat di atasnya, menerangkan kedua-dua butang sekali pada jalan pertama, mula menterjemah sari kata lebih awal sebaik video dibuka, dan tidak lagi menganggap «tiada sari kata / belum log masuk» sebagai kegagalan. 3.7.2 membaiki kegagalan yang menyebabkan terjemahan sari kata tidak pernah berjaya: daripada menolak setiap baris yang sama dengan asal, kini keseluruhan blok diperiksa (bahasa keluarga Cina dikecualikan), permintaan kelompok yang gagal kembali kepada terjemahan sebaris demi sebaris, penanda masa rosak dibuang, kerja yang tersekat dihentikan dengan sebab sebenar, kejayaan dan kegagalan kedua-duanya dimaklumkan, dan mesej «belum log masuk» turut diterjemahkan. 3.7.3 menyemak seluruh rantaian sari kata: anime kini berkongsi satu kunci identiti antara tugas latar belakang dan pemain, jadi terjemahan yang siap benar-benar ditemui dan «padam terjemahan» benar-benar memadam; ketikan dua kali tidak lagi menukar kejayaan menjadi kegagalan; trek yang dimuat turun membawa kod bahasa sasaran penuh, jadi bertukar antara Cina ringkas, tradisional, Kantonis dan Wu tidak lagi memuatkan tulisan yang salah; penanda masa tidak tersusun diisih dahulu, trek kosong tidak lagi dikira muat turun berjaya, Jepun dan Korea tidak lagi dianggap tidak diterjemah, status berbilang bahagian digabungkan bukan ditimpa, dan semua mesej sari kata disediakan lebih awal. 3.7.4 membaiki butang cache sari kata yang boleh berputar selamanya: tugas kumpulan kini sentiasa tamat (bahagian tanpa sari kata tidak lagi menyekat keseluruhan set), episod yang sama yang dibuka dari pintu masuk berbeza tidak lagi diterjemah dua kali atau terlepas, notifikasi selesai dan ralat sentiasa sampai, nama trek bahasa Vietnam tidak lagi berkelip dalam bahasa Cina dahulu, muat turun sari kata juga mencuba alamat v2, dan terjemahan yang rosak tidak pernah disalin ke video luar talian. 3.7.5 menjadikan terjemahan danmaku benar-benar berkesan: seluruh segmen diterjemahkan awal secara kelompok supaya komen muncul di skrin sudah pun terjemahan; giliran terjemahan tidak lagi membiarkan tajuk yang baru dimuat kelaparan di belakang teks yang dipanaskan awal; cincin kemajuan butang kulit bertukar menjadi tanda sebaik sahaja penuh dan lebih mudah dibaca semasa memuat; trek terjemahan lama yang hanya berlabel bahasa utama dipulihkan, bukan diterjemah semula; dan arkib release-notes kembali lengkap. 3.7.6 menyatukan cincin kemajuan dua butang kulit: kedua-duanya kini menggunakan cincin 17 piksel dengan kemajuan pasti, yang diisi mengikut arah jam bermula daripada sifar dan bukannya berputar tanpa henti; selain itu pepijat yang menyebabkan tugas pukal (koleksi / berbilang bahagian) bertindih dengan kunci status bahagian yang dipilih telah dibaiki — bahagian itu kini benar-benar mula diterjemah dan tugas pukal boleh disiapkan. 3.7.7 menukar butang muka depan kepada lajur tiga — danmaku, sari kata dan terjemahan muka depan: setiap butang kecil ketika rehat, membesar semasa memuatkan dan kembali kecil dengan tanda semak hijau apabila siap, dan lajur bergerak lembut apabila salah satu membesar; cincin muka depan kini menunjukkan kemajuan muat turun sebenar; pra-terjemahan danmaku mendapat butang sendiri yang mendapatkan semua segmen lebih awal dan menerjemahkannya secara kelompok; dan nama pemuat naik sentiasa menggunakan bentuk penuh glosari manakala tajuk dan komen kekal bentuk pendek — スターレイル turut mendapat bentuk pendek berdikarinya スタレ. 3.7.8 mengekalkan momentum: popup pengenalan pertama kini menerangkan ketiga-tiga butang muka depan (danmaku, sari kata dan terjemahan); membuka video memulakan pra-terjemahan danmaku secara automatik bersama sari kata; pra-terjemahan danmaku beralih ke kolam pekerja selari yang sama dengan sari kata, sama laju; dan permintaan penglihatan muka depan disusun mengikut urutan klik dengan percubaan semula automatik apabila pintu gerbang tamat masa — menekan beberapa muka depan berturut-turut tidak lagi merosakkan yang pertama dan 504 pulih dengan sendirinya. 3.7.9 menambah pemantulan antara muka kanan-ke-kiri: apabila bahasa antara muka ditulis kanan-ke-kiri (Arab, Ibrani, Uighur dan varian tulisan Arab/Ibrani lain), navigasi, senarai, penjajaran dan jarak dicerminkan secara automatik; imej dan kandungan video tidak pernah dibalik — garis masa pemain kekal kiri-ke-kanan. Lajur butang terjemahan muka depan dan lencana juga bertukar sisi mengikut arah bacaan. 3.7.10 menambah pemantulan antara muka kanan-ke-kiri: apabila bahasa antara muka ditulis kanan-ke-kiri (Arab, Ibrani, Uighur dan varian tulisan Arab/Ibrani lain), navigasi, senarai, penjajaran dan jarak dicerminkan secara automatik; imej dan kandungan video tidak pernah dibalik — garis masa pemain kekal kiri-ke-kanan. Lajur butang terjemahan muka depan dan lencana juga bertukar sisi mengikut arah bacaan. 3.7.11 menyusun tiga butang muka depan secara mendatar dan bukannya menegak — terjemahan muka depan berlabuh di sudut, kemudian sari kata, kemudian danmaku — dengan animasi membesar/pulih dan penyesuaian tolak kini sepanjang barisan; pemantulan RTL mengikut arah bacaan. 3.7.12 menambah batal/buat asal kepada tiga butang muka depan: menyentuh butang semasa memuat menghentikan tugasan, membersihkan semua yang dicache dan mengembalikannya kepada rehat; yang selesai (tanda semak hijau) juga boleh ditarik balik dan cache-nya dibersihkan — walaupun tugasan yang berjaya sentiasa boleh dibatalkan. 3.7.12→3.8.0: danmaku bertukar ke terjemahannya di tempat — jika terjemahan belum siap semasa dipaparkan, teks bertukar secara automatik sebaik sahaja ia tiba dari latar belakang, tanpa memulakan semula main balik. Tiga butang muka depan kini dalam baris mendatar (muka depan, sari kata, danmaku), popup pengenalan pertama menerangkannya dari kiri ke kanan, dan perender canvas_danmaku dimasukkan ke repo untuk menyokong pertukaran di tempat. 3.7.12→3.8.1 menutup era 3.7: sari kata diperkukuh menyeluruh, danmaku praterjemah dengan pertukaran di tempat, penglihatan muka depan dengan batal/buat asal, pemantulan RTL dengan transisi flip yang lancar — dan semua bahasa kini boleh dicari melalui nama sendiri atau nama Inggeris (termasuk Uighur). 3.8.2 menjadikan pertukaran arah selamat dan carian lancar: transisi flip ketika membolehkan cermin tidak lagi menghitamkan skrin — paparan berpusing ke sisi, menukar arah di situ lalu terbuka semula; kaedah lama yang memasang navigator dua kali telah diganti. Pemilih bahasa turut membuang aksara kawalan tidak kelihatan daripada teks yang ditampal, menyesuaikan arah kotak carian dengan apa yang ditaip dan mengemas kini keputusan serta-merta — tanpa Enter. 3.8.3 mengembalikan ikon jenama di tempat yang menjadi kosong: avatar «semua pemuat naik» dalam dinamik dan logo dalam panel simpan memaparkan semula logo berwarna sebenar, bukannya cakera satu warna yang tertinggal apabila grafik garisan lama digantikan dengan grafik gradien penuh. 3.8.4 menggabungkan pengukuhan yang disumbangkan saukhoai: menunggu laluan proksi terjemahan kini tamat masa selepas 60 saat dan penunggu yang ditinggalkan tidak lagi boleh mencuri slot yang baru dilepaskan; suis baharu (hidup secara lalai) menentukan sama ada main semula boleh berhenti apabila penimbal sari kata masa nyata tertinggal, dan main semula sentiasa diteruskan apabila kerja sari kata berputus asa; sebelas lagi label UI tetap mendapat terjemahan Vietnam luar talian. 3.8.5 memulakan terjemahan sari kata daripada cap masa tempat main balik benar-benar bermula: menyambung video panjang tidak lagi perlu menterjemah semua bahagian sebelumnya dahulu, manakala bermula dari 0:00 kekal sama. 3.8.6 menjadikan lencana HiRes pada bar pemain benar-benar muncul: sebelum ini ia membaca medan biasa di dalam blok reaktif, yang ditolak terus oleh GetX, jadi ia tidak pernah dirender sejak 3.7.0; kini ia terletak di kiri maklumat segmen, menyembunyikan diri apabila video tiada trek HiRes, menyala semasa audio HiRes dimainkan dan boleh diketuk untuk bertukar antara HiRes dengan trek bukan-HiRes terbaik. 3.8.7 — Tâi-gí. 3.8.8 membaiki kotak carian bahasa — senarai kini ditapis sambil anda menaip, tanpa perlu menekan Enter — dan menambah dua suis untuk terjemahan automatik sarikata dan danmaku semasa membuka video (kedua-duanya dihidupkan secara lalai). 3.8.9 melengkapkan dua suis terjemahan automatik (mematikannya kini benar-benar menghentikan semua terjemahan sarikata dan danmaku automatik), mengasingkan cache terjemahan mengikut bahasa, dan mempercepat terjemahan danmaku. (3.8.10, 3.8.11, 3.8.12) (3.8.10, 3.8.11, 3.8.12, 3.8.13) Dalam 3.8.12 / 3.8.13 / 3.8.14 / 3.9.0 / 3.9.1 ciri PiliNara dipindahkan: carian `#tag`, sembunyikan label bar sisi, volum roda, nombor av, segmen jumpscare, undur berterusan, putaran video, ketelusan SuperChat, hentikan sembang AI dan panel bahagian. **3.9.2 / 3.9.3** mengembangkan glosari terbina dalam daripada 11,742 kepada 19,482 entri (Genshin 5,788, Star Rail 2,823, ZZZ 1,815, Wuthering Waves 1,443), menambah nama permainan pada kesemua 15 jadual (异环 dalam bahasa Jepun kini NTE) dan memberi setiap jadual baharu bentuk penuh serta ringkas. 3.9.4 menjadikan ikon muat turun pada pemain audio melakukan apa yang dijanjikannya: sebelum ini ia membuka cache dalam aplikasi, yang menulis ke storan aplikasi sehingga tiada fail kelihatan dalam folder anda. Kini audio disimpan ke folder muat turun yang anda pilih, dan entri cache lama kekal dalam menu ⋮, kedua-duanya dengan sari kata yang menerangkan lokasi fail. 3.9.5 menjadikan semua kotak carian menyokong aksara Cina mudah dan tradisional sekali gus: kata kunci dicari secara automatik dalam kedua-dua bentuk tulisan dan hasilnya digabungkan (termasuk bentuk gantian untuk aksara dengan banyak calon seperti 發/髮 dan 幹/乾). Kotak carian yang masih melangkau terjemahan kata kunci AI — langsung, halaman UP, komen, topik, @sebutan, senarai muat turun, tetapan, senarai video muzik — kini disambung ke aliran yang sama. 3.9.6 menjadikan semua kotak carian di luar skrin utama memaparkan hasil semasa anda menaip (debounce 200ms, tanpa Enter) — sejarah, kegemaran, tonton kemudian, diikuti, senarai muat turun, langsung, halaman UP, komen, topik dan @sebutan. Bar segmen di bawah video kini melipat tajuk panjang hingga maksimum 3 baris dalam segmennya sendiri (dengan elipsis jika tidak muat); saiz fon tetap dan tinggi bar menyesuaikan — bukannya mengecilkan teks sehingga tidak boleh dibaca. 3.9.7 menambah suis «ikut bahasa sistem / kunci pilihan saya» di bawah pemilih bahasa aplikasi: secara lalai, aplikasi kini mengikut bahasa sistem setiap kali dibuka — jika bahasa yang dipilih berbeza, animasi berpandukan skrol ke medan itu, membuka senarai dan menukar secara automatik (apa yang anda sendiri sentuh dalam tetingkap itu yang menang); kembali ke «ikut» menjajarkan serta-merta. Pada «kunci», tiada lagi penukaran automatik. Panduan yang dahulu hanya muncul semasa pemasangan pertama telah dibuang dan disatukan ke dalam aliran ini. 3.9.8 membetulkan dua pepijat tetapan fon yang dilaporkan oleh @masktao (#5, #6) — terima kasih atas laporan! Pada susun atur dua lajur tetingkap lebar, halaman fon langsung tidak mempunyai butang Set semula/Guna sehingga perubahan kembali secara senyap selepas mula semula — pasangan yang sama kini di kaki halaman terbenam (dan Guna tidak lagi menutup keseluruhan halaman tetapan); carian tetapan akhirnya turut mengindeks entri peringkat halaman (fon, terjemahan AI, tema, WebDAV, Perihal) yang sebelum ini langsung tiada. 3.9.9 menjadikan halaman dengar-sahaja bebas sepenuhnya daripada video: ia mengambil strim audio sendiri dan bermain sebaik sahaja audio sedia, manakala permintaan strim yang belum selesai, tugas sari kata dan pemain tersekat di bahagian video dilepaskan sebaik masuk — video yang gagal dimuatkan tidak lagi menyeret audio bersamanya. Jika laluan tidak memberi respons, alamat calon seterusnya dicuba dan strim diambil semula, dengan «Memuatkan audio» menggantikan dua 00:00 yang beku. 3.9.10 membesarkan paparan masa pemain daripada 10 yang dipaku kepada 12 dan menjadikannya mengikut «Tetapan → Fon → Saiz fon» (dahulu menukarnya tidak memberi kesan). Tetingkap tanpa bar tajuk juga boleh diseret semula: jalur lutsinar di atas menggerakkan tetingkap (dua klik untuk memaksimumkan/memulihkan), dan dalam skrin penuh dalam apl atau PiP desktop, imej itu sendiri boleh diseret. Terima kasih @masktao atas laporan (#7, #8). 3.10.0 menyegerakkan banyak ciri daripada upstream PiliPlus 2.2.1 / PiliNara: suis penapis danmaku dengan sepanduk jeda, ketumpatan danmaku untuk video cache, penapis kata kunci nama pengulas, senarai artikel terbalik, komen berbenang, normalisasi kelantangan luar talian, trace tontonan langsung, dan halaman pengurusan pingat peminat dengan pemakaian automatik. Turut membaiki barisan muat turun selepas perubahan kualiti, pengambilan buvid tanpa nama, ranap strim DASH kosong, navigasi artikel/dinamik dan data kelantangan yang hilang dalam entri muat turun. 3.10.1 menambah editor susun atur pemain skrin penuh (seret kawalan antara tajuk/tindakan/bawah/kiri/kanan, sembunyikan dan pulihkan mengikut orientasi), nisbah panel boleh seret pada halaman video dengan entri «Nisbah halaman», membaiki kawasan selamat dan saiz pratonton editor potret, melengahkan skrin penuh macOS sehingga klik dua kali disahkan, serta menyegerakkan UI panel muat turun dan kemasan dynamic fold_action daripada upstream. 3.10.2 membaiki terjemahan UI di «Laman Utama → Mesej → Suka diterima»: tajuk Terkini/Semua, «suka danmaku/komen/video saya», nama samaran penyuka, kandungan komen/danmaku saya dan tajuk video, serta teks berkaitan di «Butiran suka» kini diterjemahkan. 3.10.3 melengkapkan penyegerakan upstream: komen berbenang penuh dengan inden, kuncup/kembang dan senarai komen boleh kuncup, kandungan artikel terbalik, medan proto baharu (ReplyInfo/HotReplyInfo/HotspotCard/FoldCard), navigasi artikel bersatu, kembali ESC main melalui maybePop, kad pengurusan penapis danmaku dalam tetapan live, perkhidmatan start/stop live-trace dan migrasi model live_dm_block → live_info_by_user. 3.10.4 memecahkan pengawal bilik langsung kepada sebelas modul mixin (penstrukturan semula tanpa perubahan tingkah laku, kira-kira 1330→554 baris) dan menyalurkan teks UI baharu dalam apl melalui saluran terjemahan AI. 3.10.5 menambah kawalan 'bilangan danmaku' pada susun atur pemain skrin penuh yang memaparkan bilangan danmaku bahagian semasa di pengepala. 3.10.6 membaiki tetapan kelajuan main semula yang tidak boleh diubah lagi selepas sekali diubah, dan senarai CDN yang semua ujian kelajuan gagal serta CDN dipilih diabaikan semasa main atas permintaan (tersekat-sekat). Terima kasih @masktao atas laporan. 3.10.7 mengehadkan tajuk kad video cadangan laman utama kepada maksimum dua baris dan menjadikan susun atur lebih padat seperti web. Terima kasih @masktao atas laporan. 3.10.8 memulihkan bar sisi video berkaitan kepada satu lajur dan membaiki pilihan 'tunjuk tajuk penuh' (dua baris secara lalai, penuh apabila diaktifkan). Terima kasih @masktao atas laporan. 3.10.9 menambah butang 'tutup tetingkap' di bahagian bawah bar navigasi kiri apabila bar tajuk sistem disembunyikan. Terima kasih @masktao atas cadangan. 3.10.10 menukar nama fail sandaran tetapan kepada pilibabel_settings (bukan lagi piliplus) dan mengekalkan pemulihan sandaran lama. Terima kasih @masktao atas laporan. 3.10.11 menetapkan lalai 'tunjuk tajuk penuh' mengikut bahasa sasaran: Cina (ringkas/tradisional), Kantonis, Wu (ringkas/tradisional) dan Hokkien Taiwan mati (maksimum dua baris), bahasa lain (termasuk Tâi-gí) hidup; butang sentiasa boleh diubah secara manual. Terima kasih @masktao atas laporan. 3.10.12 membaiki terjemahan yang terhenti selepas menukar bahasa sasaran terjemahan AI (sebelum ini perlu mula semula) dan menambah tiga glosari kosong: Silver Palace, Petit Planet, Honkai: Nexus Anima. 3.10.13 mengemas kini kesemua 18 jadual glosari kepada versi permainan terkini (Star Rail 4.7, ZZZ 3.3, Arknights 2.7.91, Genshin dengan data HoYoWiki diambil semula, Wuthering Waves hingga 4.0) — 19.482 → 19.876 entri — dan mengisi tiga jadual yang kosong: Silver Palace (21), Petit Planet (25) dan Honkai: Nexus Anima (105). 3.10.14 menjadikan ambang sambung semula jeda automatik apabila sari kata masa nyata tidak cukup boleh dilaraskan (5–120 saat, lalai 15) dengan peluncur, input nombor dan paparan saat langsung; membaiki jeda berulang walaupun 'tunggu terjemahan selesai' dimatikan. Terima kasih @masktao atas laporan. 3.10.15 menambah sejarah tontonan setempat semasa log keluar (lalai 200 entri, had boleh laras, penapis, carian dan sambung semula) serta membaiki sangkut di hujung video pada MediaProxy melalui pemecahan tetingkap gelongsor berperingkat dan perlindungan akhir. Terima kasih kepada @mklm1525 atas PR #16 dan PR #17. 3.10.16 menambah jadual glosari Azur Promilia 5 bahasa (263 entri), menambah README dan sasaran terjemahan dalam aplikasi berbahasa Mongolia Tradisional mendatar kiri-ke-kanan (README.mn-Mong.md, mn-Mong), serta membenamkan fon Noto Sans Mongolian (~328 KB, SIL OFL 1.1) tanpa bergantung pada fon sistem. 3.10.17 membina semula terjemahan terbina dalam Mongolia Tradisional (mn-Mong) melalui satu permintaan pantas Mongolia Cyrillic (mn) dengan penukaran luar talian Dart daripada @gege-mn/gege-converter (MIT, leksikon ~345 KB, 87 rentetan UI luar talian, nota biru pemilih bahasa, dan pembaikan automatik cache 3.10.16), serta memulihkan fon LXGW WenKai dan fon pilihan pada danmaku, sarikata dan UI dengan memangkas Noto Sans Mongolian (~328 KB) serta menetapkan enableCustomDanmakuFont kepada true.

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
