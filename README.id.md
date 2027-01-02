> **Pernyataan:** mendistribusikan paket instalasi PiliBabel tanpa izin merupakan pelanggaran hak. Unduh hanya dari kanal resmi [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Naskah lengkap: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <p><sub><i>Logo: Menara Babel spiral abstrak dan avant-garde — lima sabit putih berujung tajam yang naik berirama, melambangkan beragam bahasa yang bertemu melampaui batas.</i></sub></p>
    <h1>PiliBabel</h1>
    <p><b>Klien Bilibili pihak ketiga dengan terjemahan AI.</b></p>
    <p>Babel — meruntuhkan dinding bahasa, agar setiap orang dapat menikmati bilibili dalam bahasanya sendiri.</p>
    <p>Menyatukan 151 bahasa yang didukung resmi bilibili dengan 7 bahasa lain yang belum dicakupnya — Tionghoa Tradisional, Wu Sederhana dan Tradisional, Hokkien Taiwan, serta Zhuang, Tâi-gí — dalam satu daftar.</p>
    <p>Terjemahan langsung berfungsi begitu dipasang, memakai model gratis bilibili — tanpa perlu kunci API.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <b>Bahasa Indonesia</b> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_en_home.jpg" width="32%" alt="Beranda" />
    <img src="assets/screenshots/readme_en_dynamics.jpg" width="32%" alt="Dinamika" />
    <img src="assets/screenshots/readme_en_mine.jpg" width="32%" alt="Saya" />
</div>

<br/>

> **Penafian.** PiliBabel adalah klien **tidak resmi, sumber terbuka, dan pihak ketiga**. Ia **tidak berafiliasi dengan, tidak disahkan oleh, maupun disponsori oleh** bilibili / bilibili Inc. Semua API diambil dari titik akhir publik resmi; **tidak ada konten berbayar yang dibuka atau dibajak**. Harap baca bagian [Penafian](#penafian) dan [Lisensi](#lisensi) selengkapnya.

## Apa itu PiliBabel?

PiliBabel adalah **fork pihak ketiga yang independen, dibangun di atas [PiliNara](https://github.com/Starfallan/PiliNara)**, dan mewarisi segala hal yang diwarisi PiliNara:

```
bilibili (API publik resmi)
        ▲
   PiliPala / PiliPalaX        — proyek awal
        ▲
   PiliPlus                    — fork aktif
        ▲
   PiliNara                    — fork PiliPlus (penyesuaian pribadi)
        ▲
   PiliBabel  ← Anda di sini    — fork PiliNara
```

PiliBabel mempertahankan **seluruh fitur PiliNara / PiliPlus** (lihat [daftar fitur warisan](#daftar-fitur-warisan-dari-pilinara--piliplus) di bawah) dan menambahkan **dua kemampuan utama yang tidak dimiliki klien hulu**:

> **Terjemahan antarmuka dan konten dengan AI** — seluruh aplikasi (label antarmuka, judul video, nama kreator, komentar, dinamika, feed, bahkan danmaku siaran langsung) ditampilkan dalam bahasa **yang Anda** pilih.

Dan sejak 1.0, hal itu **langsung bekerja begitu dipasang**: model terjemahannya **sudah terpasang di dalam**. bilibili membuka sumber model terjemahannya sendiri, [Index-Translate](https://github.com/bilibili/Index-Translate), dan menyediakannya lewat titik akhir publik gratis. PiliBabel secara bawaan menunjuk ke sana, jadi terjemahan berjalan begitu Anda memasang aplikasi — tanpa pendaftaran, tanpa kunci, tanpa tagihan. Kalau Anda lebih suka model sendiri, jalur «API sendiri» tetap ada, hanya sejauh satu ketukan.

> **Audio headphone yang benar-benar tersinkron** — dengan headphone Bluetooth maupun kabel, suara tidak lagi tertinggal di belakang gambar. Aplikasi resmi bisa melakukannya; PiliNara dan PiliPlus tidak, setidaknya secara bawaan. PiliBabel kini meminta **AudioTrack** lebih dulu kepada mpv: seperti klien resmi, backend ini **mengukur** latensi keluaran audio, sedangkan **OpenSL ES** (bawaan sebelumnya) hanya **memperkirakannya**.

## Fitur utama

- **Audio headphone tanpa latensi.** Pemutar kini memakai backend **AudioTrack** milik mpv secara bawaan (urutan `audiotrack,aaudio,opensles`), bukan **OpenSL ES**. AudioTrack melaporkan latensi yang **terukur** — ia membaca jumlah frame yang sudah diputar dan stempel waktu penyajian perangkat — persis seperti yang dilakukan aplikasi resmi bilibili dan `MediaSync` milik Android untuk menyelaraskan gambar dan suara. OpenSL ES hanya **memperkirakan**, sehingga pada headphone Bluetooth jam audio bergeser dan gambar ditampilkan terlalu awal. Dalam pengujian, latensinya praktis hilang. Urutannya bisa diubah kapan saja di Pengaturan → Video → Perangkat keluaran audio.

- **Terjemahan AI di mana-mana.** Bilah navigasi, kartu video, halaman detail, komentar, dinamika, serta layar Saya / Favorit / Riwayat / Pesan / Pencarian — satu sapuan global mencakup **sekitar 1650 teks antarmuka**, ditambah konten dinamis (judul, nama penulis, penghitung).
- **Dua mesin, satu sakelar.** *Bawaan* (default) memakai endpoint gratis resmi **Index-Translate** bilibili (tingkat `Auto / 2B / 9B / 35B`; `Auto` mengarahkan UI langsung ke `Index-Translate-2B` cepat dengan pemutus arus dan penyelamatan `2B` instan). *API Sendiri* mendukung endpoint `/chat/completions` yang kompatibel OpenAI; ringkasan dan terjemahan tetap **terpisah penuh**.
- **Satu daftar bahasa, dipakai kedua mesin.** Daftar bahasa tujuan tidak dipisah per mesin: daftarnya sama, mesin mana pun yang Anda pilih. Daftar itu menyatukan **151 bahasa** model resmi bilibili dengan **7 lagi yang belum dicakupnya** — Tionghoa Tradisional, Wu Sederhana dan Tradisional, Hokkien Taiwan, serta Zhuang, Tâi-gí. Varian regional dan aksara tetap menjadi **entri terpisah** alih-alih digabung: Arab Maroko / Mesir / Najdi / Levant masing-masing pilihan tersendiri, begitu pula Serbia, Uzbek, dan Urdu dalam aksara Kiril atau Latin.
- **Jujur soal cakupan.** Bahasa di dalam daftar resmi ditangani model bilibili. Beberapa yang di luarnya — Tionghoa Tradisional, serta dialek Tionghoa dan bahasa minoritas di atas yang tidak dicantumkan bilibili — tetap muncul di daftar, ditandai demikian, supaya Anda tahu sekilas bahwa hasil yang lebih baik mungkin memerlukan model sendiri.
- **Diterjemahkan sekali, lalu tetap.** Setiap teks sumber diterjemahkan **tepat satu kali**; hasilnya disimpan secara lokal dan **tidak pernah diterjemahkan ulang** saat Anda membuka layar itu lagi — prinsip yang sama dengan klien resmi, demi terjemahan yang stabil dan bisa diprediksi.
- **Sakelar «Asli ⇄ Terjemahan» per komentar** (ikon kecil, bukan kata). `@sebutan / [emoji] / #topik# / tautan` dipertahankan sebagai token, dan **komentar yang memuat tautan tetap diterjemahkan sementara tautannya tetap bisa diklik**.
- **Terjemahan danmaku** — sakelar terpisah di baris kontrol kanan atas pemutar, **mati secara bawaan** dan didahului konfirmasi yang teksnya sendiri juga diterjemahkan. Setelah dinyalakan, danmaku di depan posisi putar diterjemahkan lebih dulu dalam **kelompok sekitar 15 detik** (melompat ke tengah ditangani dengan benar, bukan dari awal), jadi terjemahannya biasanya sudah siap saat melintas.
- **Sakelar mode penalaran** (`enable_thinking`) untuk memilih antara kualitas dan kecepatan, plus tombol **«uji terjemahan»** dan **kosongkan cache** di pengaturan.
- **Ganti bahasa yang cepat**: permintaan berkelompok dengan konkurensi terbatas di atas cache permanen; mengganti bahasa membangun ulang layar saat ini sekali, supaya Anda tidak terus menatap teks yang belum diterjemahkan. Mematikan terjemahan AI mengembalikan seluruh antarmuka ke teks asli dan **tidak mengirim permintaan sama sekali**.
- **Panduan saat pertama dibuka.** Saat pertama kali membuka aplikasi, dialog berbahasa Inggris menawarkan untuk menyalakan terjemahan. Jika setuju, ia menyalakan terjemahan, memilih model bawaan, membuka halaman pengaturan AI, dan langsung menanyakan bahasa yang Anda inginkan — pengguna baru berpindah dari «baru dipasang» ke «sudah diterjemahkan» hanya dengan dua ketukan.
- **Pemutaran yang bekerja di seluruh dunia.** PiliBabel memilih simpul luar negeri (global **Akamai**, `mirror*ov`, `cn-hk-eq-bcache`) yang memang sudah ditawarkan `playurl` berperutean geo milik bilibili, alih-alih memaku Anda ke simpul daratan Tiongkok (Alibaba Cloud / Shenzhen) — sehingga pengguna di luar daratan Tiongkok tidak lagi mengalami «suara jalan, gambar membeku». Anda tetap bisa menetapkan CDN secara manual di pengaturan.
- **Halaman "Tema & Warna" bergaya Material You.** Terang / gelap / ikuti sistem dipilih dari **tiga kartu pratinjau langsung** — setiap kartu menggambar versi mini antarmuka asli dengan warna yang benar-benar akan dipakai mode tersebut (kartu "ikuti sistem" terbelah diagonal, terang di kiri atas, gelap di kanan bawah). Di bawahnya: **warna dinamis** (diambil dari wallpaper sistem bila perangkat mendukungnya), **gelap kontras tinggi** (permukaan hitam pekat, lebih nyaman di malam hari) dan **pemutar selalu gelap**. Bagian warna mempertahankan palet FlexScheme penuh — **19 warna dasar** ditambah **"gaya palet"** tersendiri yang menentukan bagaimana setiap warna wadah diturunkan dari warna dasar, secara independen dari warna dasar yang Anda pilih.
- **LXGW WenKai sudah disertakan.** Fon **霞鹜文楷 (LXGW WenKai)** **dikemas dan dijadikan bawaan** — fon Tionghoa yang hangat dan sangat mudah dibaca, langsung tersedia begitu aplikasi dipasang, tanpa perlu mencarinya di dalam daftar. Fon ini berlaku untuk seluruh antarmuka *dan* untuk danmaku. Anda tetap bisa beralih ke fon sistem, memilih fon sistem mana pun yang terpasang, atau mengimpor `.ttf` / `.otf` / `.ttc` sendiri; fon yang sebelumnya Anda pilih secara eksplisit tetap dipertahankan saat pembaruan. Berat dan ukuran fon tetap bisa diatur seperti sebelumnya.

## Cache audio offline & unduh ke folder lokal (khusus PiliBabel)

Dua kemampuan yang tidak dimiliki PiliNara / PiliPlus — dan alasan utama memakai fork ini.

### Cache audio (hanya trek audionya)

- Di menu kanan atas halaman video, *Cache audio* berada tepat di bawah *Cache video*; di bilah atas halaman dengar ada juga tombol *Cache audio* di sebelah kiri tombol urutkan / timer tidur / lainnya.
- Pilih tingkat kualitas: Hi-Res lossless, Dolby Atmos, 192K, 132K, atau 64K — daftar preset yang sama dengan kualitas video.
- Berkas ditulis dalam kontainer aslinya (`m4a` / `mp3` / `flac` / `wav` / `aac` / `ogg`), tanpa transcode.
- Halaman cache dibagi menjadi *Video ter-cache* / *Audio ter-cache* dan mengingat modul terakhir yang dibuka.
- Menekan item audio ter-cache langsung membuka pemutar audio; bisa dihapus satu per satu atau sekaligus.

### Unduh ke folder lokal

- *Unduh ke folder lokal* adalah entri tersendiri di menu halaman video, tepat di bawah *Cache audio* — cache di dalam aplikasi dan menyimpan ke folder Anda adalah dua tindakan berbeda.
- Saat dibuka, pilih dulu *Unduh video* atau *Unduh audio*, lalu pilih kualitas (video / audio).
- Folder dipilih lewat pengelola berkas sistem (Pengaturan → *Lokasi unduh ke lokal*); bisa diganti atau dihapus kapan saja. Kalau belum diatur, pemilih folder langsung terbuka.
- Video diambil sebagai satu aliran mux tunggal (`fnval=1`), jadi yang tersimpan di disk adalah MP4 yang bisa dibuka pemutar apa pun.
- Audio tetap memakai format aslinya, sama seperti cache di dalam aplikasi.
- Berkas dinamai sesuai judul video dan tidak pernah menimpa unduhan yang sudah ada.

## Dua mesin terjemahan

| | Bawaan (default) | API sendiri |
|---|---|---|
| Model | bilibili **Index-Translate** (`Auto / 2B / 9B / 35B`) | apa pun yang kompatibel OpenAI |
| Titik akhir | `index-translate.bilibili.com/v1` | URL dasar Anda |
| Kunci API | **tidak perlu** | milik Anda |
| Biaya | gratis | tergantung penyedia Anda |
| Permintaan | mikro-batch JSON (6 terlihat / 8 pra-muat) + cadangan 4× | berkelompok (≤ 16 per permintaan) |
| Bahasa tambahan | — | bahasa apa pun yang diketahui model Anda |

**Mikro-batch JSON pada mesin bawaan.** PiliBabel mengirim mikro-batch JSON kecil (6 teks terlihat / 8 pra-muat per permintaan) untuk memangkas perjalanan HTTP sekitar 6–8×. Jika format respons rusak, hanya slot gagal yang diterjemahkan ulang dengan cadangan mulus ke 4 panggilan tunggal paralel.

**Peningkatan dari 0.3.x.** Pengaturan API sendiri Anda — URL dasar, kunci, dan model — **dibiarkan persis seperti yang Anda tetapkan**. Pemilihan mesin hanya beralih ke model bawaan, jadi pada pembukaan pertama setelah peningkatan Anda akan memakai model gratis bilibili; buka *Pengaturan → AI → Fitur AI → mesin terjemahan* dan kembali ke *API sendiri* untuk langsung kembali ke konfigurasi Anda.

## Bagaimana terjemahan antarmuka bekerja (teknis)

Repositori ini **tidak punya lapisan sumber daya i18n / ARB sama sekali** — teks antarmuka ditulis keras dalam bahasa Tionghoa. Alih-alih menulis ulang setiap widget, PiliBabel menambahkan lapisan terjemahan tipis di atasnya:

1. **Pembungkus pencarian global.** `lib/services/ui_translate/` menyediakan fungsi tingkat atas `uiTx(String src)`. Tempat yang dulu `Text('中文')` kini menjadi `Text(uiTx('中文'))`. Sebuah **codemod berskrip** menerapkannya ke seluruh proyek (`tool/ui_translate_*.py`) — sekitar **223 berkas / 1650 teks** — sekaligus membuang kata kunci `const` yang jadi tidak sah di tempat yang diperlukan (termasuk generik seperti `const X<T>(...)` dan nama bertitik seperti `const Positioned.fill(...)`), dan mengubah deklarasi `static const` untuk daftar / peta menjadi `static final`.
2. **Inti `GetxService`** (`ui_translate_service.dart`):
   - cache permanen **asal → terjemahan** (berbasis GetStorage), jadi setiap teks diterjemahkan sekali dan dipakai ulang selamanya;
   - `tx()` membaca `RxInt revision` lebih dulu, lalu memutuskan: jika dimatikan → kembalikan aslinya; jika tujuan adalah **Tionghoa Sederhana (`zh-CN`)** → kembalikan aslinya tanpa permintaan API (konten bilibili mayoritas besar Sederhana). Tujuan lain mana pun — termasuk Tionghoa Tradisional, Kanton, Wu, dan Minnan — melewati mesin yang dikonfigurasi; **sekadar termasuk rumpun Tionghoa tidak cukup untuk melewati terjemahan**. Setelah itu: sajikan dari cache atau **masukkan ke antrean**;
   - antrean diproses oleh **pool worker pipa kontinu** pada 4 tingkat antrean LIFO terbatas (`urgent` ↔ terlihat maks 96 > nama panggilan maks 96 > pra-muat maks 300, maks 3 worker), throttle berkala `250ms`, serta simpan dirty-flag `4s` + flush latar belakang. Ukuran: bawaan **6 / 8**, API sendiri **≤ 16 (≤ 10 paralel)**.
3. **Penentuan mesin.** `TranslateProvider` (`builtin` / `custom`) menentukan URL, kunci, dan model yang dipakai lapisan transportasi; selain itu kedua mesin berbagi satu jalur kode dan satu daftar bahasa — jadi mengganti mesin hanyalah satu pengaturan dan **tidak pernah menjadi kumpulan fitur yang berbeda**.
4. **Lapisan transportasi** memakai ulang kanal **streaming** yang sama dan sudah terbukti seperti ringkasan video AI — `AiChatService.streamChat` → `{base}/chat/completions` dengan `stream: true` (kompatibel dengan gateway yang hanya mendukung streaming) — diperluas agar terjemahan bisa memakai `apiUrl` / `apiKey` / `model` **sendiri** dan flag `enable_thinking`. Perubahan ini **kompatibel ke belakang**, jadi ringkasan video tetap berjalan.
5. **Kalimat dengan penanda** melewati `uiTxP(template, args)`: kalimat utuh berisi `{0}`/`{1}` diterjemahkan sebagai satu kunci stabil (perintah meminta model mempertahankan penandanya), lalu nilainya dimasukkan kembali — jadi teks seperti `"共 {0} 条"` diterjemahkan tanpa merusak bagian dinamisnya.
6. **Tabel bahasa** (`app_language.dart`): setiap `AppLanguage` membawa nama mandiri untuk ditampilkan, teks perintah `toModel` yang menyandikan konvensi tulisan dan wilayah, serta penanda apakah daftar resmi bilibili mencakupnya. Aturan tulisan (Sederhana / Tradisional) dan arahan konsistensi dialek sampai ke model **hanya lewat perintah**, lalu satu putaran penormalan tulisan yang deterministik di sisi klien membetulkan aksara yang menyimpang.
7. **Komentar** melewati `uiTxComment(text, id)`, menjaga `@ / [emoji] / #topik# / tautan` tetap utuh sebagai token; potongan teks kaya yang memuat tautan tetap diterjemahkan sementara pengenalan tautan dipertahankan, dan kumpulan id per komentar mengendalikan sakelar «Asli ⇄ Terjemahan».
8. **Danmaku** (`danmaku/view.dart`): saat aktif, pra-terjemahan memindai `[posisi, +15d]` per langkah `3s` dengan bucket `100ms` penuh di pool HTTP latar belakang terisolasi (`6` koneksi, semafor); danmaku langsung hanya membaca cache sinkron `txCachedOnly`.
9. **Kunci penyimpanan**: `uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`. **Antarmuka pengaturan**: satu halaman tingkat pertama «Fitur AI» (`lib/pages/setting/ui_translate/`) dengan blok terpisah untuk ringkasan video AI dan terjemahan antarmuka.

**CDN global (`VideoUtils.getCdnUrl`).** URL stream ditandatangani, dan menulis ulang hos sebuah URL akan ditolak dengan 403 — jadi pemutaran **tidak pernah menulis ulang hos**. PiliBabel mengembalikan URL berperutean geo yang bilibili berikan ke IP klien, dan bila daftar kandidat sudah memuat simpul luar negeri (`*.akamaized.net`, `mirror(cos|ali|hw)ov`, `cn-hk-eq-bcache`) maka itu yang diutamakan. Untuk unduhan, di mana menukar hos aman, sistem juga mengutamakan simpul global Akamai dan berpindah ke kandidat bertanda tangan berikutnya saat satu jalur macet atau menolak lanjutan. Tautan P2P mentah `/v/resource` tetap mundur ke perantara yang ada agar terhindar dari 404.

**Kompromi desain / batasan yang diketahui.** Karena teks dibungkus di tempatnya alih-alih diekstrak menjadi sumber daya, beberapa parameter teks non-`Text` dan sebagian potongan teks kaya masih dilengkapi bertahap. Teks yang sekaligus menjadi **kunci logika** (dibandingkan dengan `==`, dipakai sebagai nama tab seperti `简介`, atau label enum di sakelar) **sengaja tidak** dibungkus menyeluruh, agar perilakunya tidak rusak. Terjemahan danmaku adalah upaya terbaik di kanvas yang bergerak — pada danmaku yang sangat padat Anda mungkin sempat melihat teks aslinya sebelum terjemahan tiba. Terjemahan memerlukan jaringan; tanpanya, tujuan selain Tionghoa tidak akan berlaku. Titik akhir bawaan adalah layanan publik gratis yang dijalankan bilibili — jika suatu saat dibatasi lajunya atau tidak tersedia, aplikasi akan memberitahukan Anda dan Anda bisa beralih ke API sendiri.

## Membangun dan memverifikasi

Aplikasi dibangun dengan Flutter SDK yang ditambal serta paket `material_ui` / `cupertino_ui` yang ditambal, melalui `lib/scripts/patch.ps1` dan `lib/scripts/build.ps1` (persis seperti PiliNara / PiliPlus). GitHub Actions menghasilkan **APK debug** pada setiap push (`.github/workflows/ui-translate-debug.yml`), dan **menerbitkan tag `v*` akan otomatis membangun dan merilis artefak Android, Windows, dan Linux** (`.github/workflows/release.yml`, `win_x64.yml`, `linux_x64.yml`).

<br/>

## Platform
- [x] Android
- [ ] iOS
- [ ] Tablet
- [x] Windows
- [x] Linux

PiliBabel menyediakan build **Android (APK), Windows, dan Linux** di Releases; iOS dan tablet belum dikemas dalam fork ini.

<br/>

## Unduhan

Ambil build dari **Releases**, atau klon repositori dan bangun sendiri.

### Arch Linux

Terima kasih kepada [@nlsdt](https://github.com/nlsdt) atas pengemasannya (resep PiliNara juga berlaku untuk PiliBabel).

```bash
sudo pacman -S pilinara      # dari repositori Arch Linux CN
paru -S pilinara-bin         # atau lewat AUR: pilinara-bin (siap pakai) / pilinara (sumber)
```

<br/>

## Catatan perubahan: 2.6.x → 3.13.31

Ringkasan tiap tonggak versi; riwayat lengkap per butir ada di `CHANGELOG.md`.

- **2.6.x–3.8.x** — Cache audio luring dan unduhan lokal, fondasi CDN luar negeri & gRPC, pemutaran adaptif, glosarium game/VTuber multibahasa, takarir AI waktu nyata, pra-terjemahan danmaku massal, serta pencerminan antarmuka RTL.
- **3.9.x–3.10.21** — Sinkronisasi PiliNara, pencarian langsung aksara sederhana/tradisional, ikuti bahasa sistem, pemisahan mode audio, editor tata letak layar penuh, komentar berulir, riwayat tonton lokal tanpa login, bahasa Mongolia tradisional luring (`mn-Mong`) dengan font ringkas, dan seret jendela tanpa bingkai.
- **3.10.22–3.10.35** — Sinkronisasi PiliNara 2.2.1 & PiliPlus (`PiliBabelData` portabel, ketuk ganda dua jari untuk danmaku, SponsorBlock `bsb.prts.cc`, filter daftar, tombol `skip`), cadangan takarir tanpa macet, ID video BV tunggal, salin teks terjemahan, dan perombakan `GlossaryMatcher` (disambiguasi konteks, nama diri 2 karakter, pembersihan Ruby/Wiki, pencarian balik, dan konteks judul untuk danmaku).
- **3.11.0** — Menyempurnakan pencocokan glosarium (normalisasi sumber tradisional→sederhana, +64 penjaga kata sehari-hari, konteks bersama satu video untuk takarir/danmaku, serta konteks judul video pada takarir) dan menuntaskan perluasan glosarium resmi 3 tahap (+8.818 bidang, +5.685 entri 5 bahasa lengkap menjadi 31.014 / 34.663 di 20 game; 34.684 istilah tertanam termasuk `ananta`, `genshin`, `wuwa`, `hi3`, `ak`, `ba` 100%, `bd` 100%, `zzz`, dan `imas`/`holo`/`niji`).
- **3.11.1** — Mempercepat `GlossaryMatcher` dengan indeks bitmask panjang awalan 2 unit kode, pemindaian konteks/istilah satu kali jalan, tabel O(1) BMP tradisional→sederhana, dan jalur panas tanpa alokasi (pembuatan indeks 7,6× lebih cepat ~260 ms, pencarian tepat 35×, pemindaian umpan/EN/takarir/danmaku 102×–660×, komentar 500 karakter 763× lebih cepat 5,8 ms; hasil identik 100% dan cache tetap aman).
- **3.11.2** — Memperbaiki terjemahan bawaan yang lambat dan gagal: pemilih model (`Auto / 2B / 9B / 35B`) dengan fallback otomatis (default `Index-Translate-2B`, cek `35B/9B` di latar, kembali saat 504), antrean precache prioritas rendah berjendela, pembatalan nyata `CancelToken` (`25s/75s`), coba ulang backoff (`2s→300s`), pool Keep-Alive, dan fallback takarir 4 jalur (20 item hangat `1.07s` / rata-rata `0.49s`, 20 baris `3.50s`, cache tetap).
- **3.11.3** — Memperbaiki timer tidur yang menampilkan tiga `0 mnt` (validasi placeholder, pemulihan cache, templat tetap) dan tombol bawah terpotong (`Wrap`); meningkatkan tombol **Trek Audio** di kanan bawah pemutar (ikon + label, sorotan, centang, simpan posisi) serta mengganti sakelar di *Setelan → Terjemahan AI* menjadi 2 pilihan (*Ikuti Bahasa Aplikasi* / *Audio Asli*, cache tetap).
- **3.11.4** — Sinkronisasi PiliNara/PiliPlus: perombakan kinerja gabung danmaku (indeks terbalik, IPC kolumnar, Worker bersama, dekode luring), pembersihan siklus hidup & refcount PiP, konteks multi-P & lompat waktu AI, segarkan token otomatis & Geetest4, SponsorBlock AIGC/daftar node/lewati ms, pemilih dengan pencarian, batas halaman populer, penjaga TCP/suka tahan/salin siaran langsung, perbaikan CDN/penguat volume & desktop (cache tetap).
- **3.11.5** — Perbaikan darurat layar putih saat mulai dingin akibat ketidaksesuaian jumlah kolom Hive di `LoginAccountAdapter` (`writeByte(6)` → `writeByte(5)`), dengan pemulihan mandiri `account.hive` tanpa kehilangan data dan filter pembaruan pra-rilis yang ketat (cache tetap).
- **3.12.0** — Perombakan besar UI gelembung Material You (M3 Expressive) & animasi global (palet Material You dan semua fitur tetap): bilah bawah gelembung mengambang aktif bawaan dengan lipat/buka parabola "dinding tak terlihat", morph satu lapis 1:1 & indikator tab terkunci presisi; *Setelan → Gaya Tata Letak & Gerak* (PiliBabel/PiliPlus klasik, Penuh/Ringkas/Mati, pratinjau) dan popup otomatis di perangkat rendah; perluasan teks terjemahan tertaut `Pref.videoTitleFull`, perbaikan pemotongan teks, adaptasi lintas platform ponsel/tablet/desktop, pemulihan `LoginAccountAdapter` & bilah pencarian beranda (cache tetap).
- **3.12.1** — Perbaikan akar masalah pemeriksa pembaruan: tambah `?per_page=10` (~26 KB gzip) & timeout Dio `10s`, cegah percobaan ulang 10 dtk menutup dialog aktif (deduplikasi), berhenti seketika saat `HTTP 403/429` dengan cadangan redirect `/releases/latest`, interval `15 mnt` & perbandingan pra-rilis SemVer (cache tetap).
- **3.12.2** — Perombakan menyeluruh penjadwal terjemahan UI, throughput, cache, penggabungan rich-text, dan isolasi pipeline danmaku (P0–P3): throttle periodik `250ms`, worker pool kontinu dengan antrean LIFO 4 tingkat terbatas (judul/UI > nama panggilan > precache maks. 3), `Index-Translate-2B` cepat untuk live UI di `auto` (timeout `10s`, probe kalimat penuh `4s`, penyelamatan instan `2B`), micro-batch JSON (6/8) dengan fallback, praterjemahan judul di `RcmdController` dan `HotController`, migrasi 201 panggilan dinamis `uiTx` ke `uiTxP`, simpan `4s` dengan dirty flag + flush latar belakang, `RichTextTranslationMerger` untuk komentar/dinamika, pemisahan pool HTTP `interactive` (12) dan `background` (6), `AsyncSemaphore`, lookup `txCachedOnly` untuk danmaku, lookahead `3s`, dan praterjemahan segmen inkremental (cache tetap).
- **3.12.3** — Menyelesaikan detail tersisa dan perluasan layar sekunder: memigrasi 3 panggilan `uiTx` multibaris dinamis terakhir ke `uiTxP` (0 tersisa di `lib/`), memperbaiki `_effectivePrecacheBatchSize` pada `_pumpWorkers()`, menambah pra-terjemahan judul di pencarian, unggahan kreator, video terkait, dan feed dinamis, memperluas `RichTextTranslationMerger` ke daftar repost dan artikel opus (kode/LaTeX tetap utuh), serta memperbarui arsitektur di semua 45 README (`promptRevision = 11` tetap).
- **3.12.4** — Penyempurnaan UI, transisi mulus, dan dukungan Android Live Updates dua lapis tanpa whitelist: menghapus sisa `NavigationBar` lama di Tema & Warna; menghaluskan peralihan `PiliBabel ⇄ PiliPlus` (`alwaysAnimate`, tunda tema, morph kartu); mengganti ikon Tata Letak & Gerak ke `Icons.dashboard_customize_outlined`; menambah animasi gelembung cepat & geser kartu lama saat tarik-segarkan beranda (tanpa jeda tambahan); merombak popup turun kualitas menjadi gelembung mengambang Material You (blur opsional, pegas, bilah 10d); memperkuat `MediaSession` (judul terjemahan, sampul JPG, sinkron kecepatan) serta `Notification.ProgressStyle` Android 16+ untuk unduhan & subtitle dengan cadangan otomatis dan sakelar (`promptRevision = 11` tetap).
- **3.12.5** — Ringkasan Video AI Terpadu (Opsi A): menggabungkan ringkasan resmi gratis Bilibili dan obrolan AI kustom ke satu tombol `AI` aktif secara bawaan dengan pengalih `BubbleSegmentedControl`, otomatis memakai ringkasan gratis jika API kustom belum diatur, menerjemahkan `summary`/`title`/`content` via `uiTx`, menambah lompat stempel waktu, salin/muat ulang, kartu panduan, serta menyatukan pengaturan (`promptRevision = 11` tetap).
- **3.13.0** — Pembaruan ikon merek menyeluruh lintas platform (`C5-5D`): mengganti ikon menara lama dan `P` hijau dengan menara Babel spiral 5 lapis sabit putih murni di atas gradasi `#000000 → #3A6DA2` — ikon peluncur, vektor adaptif Android dan ikon notifikasi/Live Updates, layar splash Android/iOS, Windows `.ico`, ikon baki dan paket macOS/Linux, avatar «Semua» di Dinamika, halaman Tentang, lencana simpan, serta seluruh 45 README (`promptRevision = 11` dipertahankan).
- **3.13.1** — Mengganti celah seukuran kartu “Terakhir dilihat di sini, ketuk untuk menyegarkan” di beranda menjadi pemisah gelembung horizontal tipis (`RcmdLastSeenDivider` via `SliverMainAxisGroup`) dengan terjemahan `uiTx` reaktif dan pra-pemanasan, serta memperbarui 9 tangkapan layar demo EN/ZH/JA (`promptRevision = 11` dipertahankan).
- **3.13.2** — Menambahkan rotasi warna otomatis berbasis spektrum (aktif default, berganti saat buka & kembali ke aplikasi, siklus 1–100 langkah, mode Tidak Pernah Berulang, dan reset titik awal dengan mengetuk ulang warna) serta menyatukan UI gelembung PiliBabel di tablet Android, Windows, dan Linux (tombol bulat kiri atas, bilah mengambang tengah berlebar dinamis, kisi 6 kolom, dan lipat/buka parabola dengan roda mouse; `promptRevision = 11` dipertahankan).
- **3.13.3** — Memperbaiki posisi tombol bulat kiri atas dan menengahkan lonceng notifikasi di tablet Android, Windows, dan Linux; mempercepat muat awal beranda lewat penggunaan ulang prefetch, muat paralel layar lebar, dan inisialisasi WebView2 tertunda; menghaluskan animasi simultan serta pergantian warna dinamis/rotasi (`AppTransitionScheduler`, `RepaintBoundary`); dan mempercepat terjemahan subjudul serta danmaku dengan jalur cepat `2B`, blok mikro 8 baris, pemulihan JSON parsial, dan pool interaktif (`promptRevision = 11` dipertahankan).
- **3.13.4** — Memperbaiki tabrakan terjemahan tab profil (terjemahan singkat tersemat untuk 10 bahasa dan pembaruan reaktif `MemberPage` / `UserInfoCard`); menyambungkan 17+ file teks yang belum diterjemahkan ke terjemahan AI; menambahkan adaptasi lanskap penuh ponsel Android (aktif default dengan migrasi sekali jalan, bilah ringkas `52px`); dan menyinkronkan lipat/buka parabola bilah atas serta gelembung bawah di semua platform (`promptRevision = 11` dipertahankan).
- **3.13.5** — Menambahkan Uighur Latin sesuai permintaan (`ug-Latn`, ULY 2008, LTR dengan huruf kapital tepat) dan memindahkan Mongolia Tradisional (`mn-Mong`, kamus + `Noto Sans Mongolian`, hemat ~689 KB) ke paket unduhan sesuai permintaan dengan progres halus, multi-CDN, verifikasi SHA-256, dan hapus saat tidak dipakai; sekaligus menerapkan kaca buram Batch 1–2 (`GlassSurface`, 3 tingkat, OLED, `BackdropGroup`) di beranda, 5 tab, navigasi, dinamika, profil, dan pencarian (`promptRevision = 11` dipertahankan).
- **3.13.6** — Menyelesaikan kaca buram Batch 3–5: overlay, sheet, dialog, menu, Toast, dan segmen (`GlassAppBar`), halaman sekunder dan pengaturan (`extendBodyBehindAppBar` + jarak atas), serta HUD media (`AppBarAni` tanpa blur saat tersembunyi, `QualityDowngradeBubble` terpadu, `AudioPage` latar buram, dan indikator kapsul `GalleryViewer`; `promptRevision = 11` dipertahankan).
- **3.13.7** — Memperbarui bilah atas beranda menjadi animasi 3 tahap (pencarian mengecil jadi lingkaran → bergabung di tengah → mengecil bersama, kebalikan saat dibuka), membuat kaca buram jauh lebih tembus cahaya, dan menambahkan Inggris aksara Shavian sesuai permintaan (`en-Shaw`, mesin Dart murni + font `Noto Sans Shavian` di `en_shaw_pack.zip`, SHA-256; `promptRevision = 11` dipertahankan).
- **3.13.8** — Memperbaiki bug kritis kotak pencarian menghilang di `SearchPage` (beralih ke `GlassAppBar` berbatas tinggi dengan gaya teks eksplisit), dan merombak total animasi bilah atas beranda menjadi koreografi halus berkelanjutan (540/580ms, penyusutan simetris tanpa pantulan balik, pohon widget stabil + `RepaintBoundary` + `Visibility` tetap, gerak instan di layar lebar; `promptRevision = 11` dipertahankan).
- **3.13.9** — Menyatukan ciut/kembang bilah atas beranda menjadi satu gerakan kontinu serentak (`540/580ms` dengan `easeInOutSine` halus: bilah pencarian mengecil sementara lonceng dan avatar menempel di sisi kanannya lalu meluncur serong ke kiri atas bersama) dan memperbaiki bug kursor tak terlihat di kolom kosong `SearchPage` akibat kloning Hero `TextField` (`flightShuttleBuilder` statis + fokus tertunda; `promptRevision = 11` dipertahankan).
- **3.13.10** — Menghapus bingkai kaca putih di luar avatar masuk agar luasnya sama persis dengan tombol notifikasi di sebelahnya (`42×42` / `38×38` / `36×36`), dan mempercepat animasi bilah atas (`280/300ms`, gerak dikurangi `150/165ms`) agar ciut dan kembang selesai lebih dulu dari gelembung bawah (`360/390ms`; `promptRevision = 11` dipertahankan).
- **3.13.11** — Menambahkan kurva gravitasi parabola asimetris pada bilah atas di semua platform dan orientasi (`280/300ms`), meningkatkan kaca buram ke kristal super-transparan generasi ke-3 (`0.10–0.22`), serta mengonfirmasi diameter avatar dan tombol notifikasi identik (`42/38/36`; `promptRevision = 11` dipertahankan).
- **3.13.12** — Audit kaca buram global: mengembalikan semua overlay yang semula transparan (bilah `AppBarAni`, indikator `GalleryViewer`, kontrol/latar `AudioPage`, bilah atas `DynamicsPage`/`MinePage`, blur latar dialog) ke transparan dan hanya mempertahankan kaca pada permukaan padat. Juga memulihkan perilaku lanskap asli ponsel Android (layar penuh otomatis di video/live; `promptRevision = 11` dipertahankan).
- **3.13.13** — Memperbaiki 5 kebocoran kunci orientasi yang membuat halaman jelajah (Beranda/Dinamika/Saya) di ponsel Android gagal berputar lanskap sambil tetap menjaga layar penuh otomatis di video/live. Memulihkan kaca kristal pada header padat `DynamicsPage`/`MinePage` dan mengembalikan `.github/release-notes.md` ke bahasa Inggris (`promptRevision = 11` dipertahankan).
- **3.13.14** — Menggeser bilah tab atas di mode lanskap/lebar dengan mulus tepat ke tengah saat 3 tombol kiri atas tersembunyi (`layoutWideTopBar`). Juga memperbaiki dua bug berat AudioPage: progres/putar-jeda beku saat pindah jalur cadangan dan durasi total hilang permanen (`promptRevision = 11` dipertahankan).
- **3.13.15** — Memindahkan lencana gambar panjang pada thumbnail `ImageGridView` dari kanan bawah ke kanan atas dengan batas lebar dan elipsis satu baris agar tidak bertumpuk dengan `CoverTranslateButton` (`promptRevision = 11` dipertahankan).
- **3.13.16** — Menggabungkan semua 24 perbaikan stabilitas kategori A dari PiliNara dan PiliPlus: Range terbatas Akamai (403), port UPOS, cache WBI, pembaruan `csrf`, `onCloseAll`/`exitDesktopPip`, `xdg-open` terpisah & perbaikan Wayland Linux, serta `replyCast` `memberV2` (`promptRevision = 11` dipertahankan).
- **3.13.17** — Menggabungkan batch B1, B2, C1, dan C2 dari PiliPlus (24 item): pemulihan `playOwner`, `isPipMode` wajib, izin emote live, opsi progres gambar, tanggal pencarian bebas, tautan PGC bersih, proteksi `app_logo.png`, panel fans live, iOS `PingFang SC`, gRPC `UpdateAck`/`GetTotalUnread`, `dimension`, `CommonReloadMixin` (19 berkas), `dlna_dart 0.1.4`, Linux AppStream, `PlayerBar` (migrasi `skip`), dan `ThemeExt.bold` di 42 berkas (`promptRevision = 11` dipertahankan).
- **3.13.18** — Perbaikan akar masalah mode audio (audio ganda, play/pause mati, paksa pindah jalur cadangan): tangguhkan `PlPlayerController` saat di `/audio`, isolasi scope `MediaProxy` (`video`/`audio`), hentikan injeksi `Referer` untuk `BiliDroid`/`noReferer`, pindahkan `stream-lavf-o` ke `setProperty`, saring error opsi mpv, dan gunakan `play()`/`pause()` eksplisit (`promptRevision = 11` dipertahankan).
- **3.13.19** — Perbaikan Issue #19 (halaman pencarian Windows): membatasi tinggi `appBar` di `SimpleScaffold`, menambah inset atas `24px` pada jendela tanpa bingkai agar tidak tertimpa `DragToMoveArea`, membuat seluruh pil pencarian dapat diklik, serta menambah `Ctrl+K` (`Cmd+K` di macOS) (`promptRevision = 11` dipertahankan).
- **3.13.20** — Memperbaiki kontras gelembung layar hitam video dan spinner kirim danmaku (kaca gelap, teks putih, indikator terang), menambah pengaturan terjemahan seragam istilah tertentu (default AKTIF), dan menyingkat wilayah IP (`Hong Kong`, `Makau`, `Taiwan`, `AS`, dll.) (`promptRevision = 11` dipertahankan).
- **3.13.21** — Perombakan tanda baca menyeluruh untuk 159 bahasa: memperbaiki apostrof dan koma di Uyghur Latin (`ug-Latn`, ASCII `'` dan `uey_to_uly_pack.json.gz` dibangun ulang), menambah `punctuation_normalizer.dart`, dan memperbaiki cache otomatis (`promptRevision = 11` dipertahankan).
- **3.13.22** — Memperbaiki dialog pembaruan: menghapus tautan commit tambahan di bawah deskripsi, memperbaiki tombol `Github` yang tidak merespons pada fallback 302 (selalu membuka halaman Release), dan memuat catatan tanpa kuota REST (`promptRevision = 11` dipertahankan).
- **3.13.23** — Memperbaiki header halaman profil yang sebagian tertutup setelah terjemahan: ketika teks hasil terjemahan tiba secara asinkron dan header menjadi lebih tinggi, app bar yang dipin tidak mengukur ulang tinggi terurai sehingga baris terbawah (daftar pengisian dan armada) terpotong di belakang bilah tab; kini tinggi diukur ulang setiap kali delegate dibangun ulang dan berlangganan revisi terjemahan (`promptRevision = 11` dipertahankan).
- **3.13.24** — Memperbarui mesin transliterasi aksara Shavian (`en-Shaw`) bawaan ke shavian-transliteratar v1.0.0: memperbaiki ejaan Amerika (ligatur r seperti `car` → 𐑒𐑸, vokal LOT 𐑪, tanda `and` 𐑯) dan mendukung kedua standar ReadLex (bawaan) serta General American; penggeser ReadLex / General American mengembang dan menutup mulus di bawah pilihan bahasa aplikasi hanya saat bahasa Inggris (Shavian) dipilih (`promptRevision = 11` dipertahankan).
- **3.13.25** — Memperbaiki bug langka di mana warna dasar bingkai utama berubah menjadi warna tema solid (misalnya hijau tua) dan tersangkut hingga pergantian warna berikutnya saat rotasi warna di mode terang. Latar terbawah kini digambar sebagai lapisan warna buram biasa di dalam RepaintBoundary tersendiri yang kuncinya berubah mengikuti warna latar dan generasi rotasi, sehingga setiap pergantian warna membuat lapisan baru; Material transparan mempertahankan efek tinta.
- **3.13.26** — Memperbaiki halusinasi kode dan loop pengulangan tanpa batas pada terjemahan subtitle: deteksi degenerasi terpadu, penghentian dini stream dengan coba ulang `9B`, penolakan slot JSON rusak, dan `verifierVersion = 3` (`promptRevision = 11` dipertahankan).
- **3.13.27** — Menambahkan kompatibilitas HDR dan Foto Bergerak pada semua gambar dan sampul (lencana mikro kiri atas, tombol abu→oranye, HDR perangkat keras Android 14+, pertahankan metadata saat unggah, pengaturan tampilan lengkap) serta gelembung belum dibaca kaca buram Material You dengan tarik-pecah beruntun dari atas ke bawah ala QQ (`promptRevision = 11` dipertahankan).
- **3.13.28** — Menyempurnakan gelembung belum dibaca kaca buram Material You: lingkaran sempurna (titik, 1–2 digit, `99+`) lebih minimalis, posisi kanan atas tepat tanpa menutupi lonceng atau terpotong, pelacakan 1:1 tanpa jeda dengan pantulan pegas dan ledakan lincah ala QQ (`promptRevision = 11` dipertahankan).
- **3.13.29** — Menambahkan migrasi cache resmi Bilibili di Android, Windows, dan Linux (permintaan izin Shizuku otomatis saat mulai, cadangan SAF/folder publik, deteksi desktop tanpa izin dengan pemotongan header 9 byte, pratinjau yang dapat dipilih, taut ulang online, dan arsip offline dengan konversi danmaku XML→PB) serta memindahkan lencana bulat ke dalam tombol bulat di kanan atas ikon (`promptRevision = 11` dipertahankan).
- **3.13.30** — Mengubah tombol impor cache menjadi alur baca-dan-bandingkan otomatis (dipisah video/audio, daftar tercentang default, pemilih manual hanya saat gagal) serta menambahkan animasi buka/tutup halus dan kaca buram ke seluruh dialog aplikasi (`promptRevision = 11` dipertahankan).
- **3.13.31** — Memperbaiki deteksi Shizuku di Android (`ShizukuProvider`, propagasi error, `onResume`, pindai ganda). Menghapus deteksi otomatis saat membuka halaman cache dan dialog 'Jangan tampilkan lagi'. Memperbaiki bug daftar tidak diperbarui saat menghapus video cache dalam folder dan menambah animasi hilang yang halus. Merombak menu 3 titik menjadi kaca buram jelas tanpa menutupi tombol (`promptRevision = 11` dipertahankan).

## Daftar fitur warisan (dari PiliNara / PiliPlus)

Semua di bawah ini diwarisi dari PiliNara (dan, secara transitif, PiliPlus); PiliBabel menambahkan lapisan terjemahan AI di atasnya.

**Antarmuka dan adaptasi platform**
- [x] Aplikasi diganti nama per platform agar beberapa klien bisa hidup berdampingan (PiliBabel terpasang berdampingan dengan PiliNara)
- [x] Perbaikan rendering Flutter di jendela mini Xiaomi HyperOS ([#161086](https://github.com/flutter/flutter/issues/161086), lewat [venera#467](https://github.com/venera-app/venera/pull/467)); animasi kembali prediktif di Android
- [x] Urutan dan jumlah kartu «Saya» dapat disesuaikan; pratinjau kartu riwayat dan bagian «tonton nanti»
- [x] Peralihan bilah samping otomatis dengan lebar pemicu yang bisa diatur; salin gambar lewat tekan lama / klik kanan; pembaruan gaya MD3E besar

**Sistem fon** — kumpulan impor terpadu dengan deduplikasi lewat hash konten, fon danmaku digabung ke kumpulan yang sama, `loadFontFromList` dengan dukungan ttc, dan nama keluarga fon ASCII murni.

**Pemutaran, jendela mini, dan kualitas** — jendela mini dalam aplikasi (seret, ubah ukuran, lewati SponsorBlock, PIP sistem otomatis, bilah penyelamat diri untuk siaran langsung), pemutaran audio bersamaan, volume dalam aplikasi hingga 200 %, domain CDN video kustom dan pemilihan simpul regional dengan uji latensi, kualitas bawaan terpisah untuk setengah layar dan layar penuh, kunci kecepatan dengan geser ke atas, kendali papan tombol pada tablet, cap waktu SuperChat siaran langsung, detak keakraban penggemar siaran langsung.

**Subtitle, AI, dan luring** — subtitle dua bahasa dengan gaya subtitle kedua yang independen, analisis subtitle AI (titik akhir kompatibel OpenAI kustom, lompat ke cap waktu, templat, percakapan tersimpan, cadangan lembut saat tanpa subtitle), ekspor WEBVTT/SRT, tampilan ganda cache luring dengan manajemen folder dan penyimpanan metadata, ekspor unduhan ke folder Download publik (Android).

**Danmaku dan pemblokiran** — peningkatan skala danmaku gabungan (gaya [Pakku.js](https://github.com/xmcp/pakku.js)), pemblokiran ekspresi reguler visual berbentuk daftar dengan impor dan ekspor, lewati ke dalam segmen SponsorBlock, bilah kemajuan energi tinggi dengan kernel Gaussian.

**Penyaringan rekomendasi / dinamika / komentar** — kata kunci judul / kreator / kanal, durasi, jumlah tayangan, rasio suka, pengecualian kreator yang diikuti, penyaringan konten tak sah / khusus pendukung, daftar putih bersama, dinamika komersial / tak sah, pengecualian komentar milik kreator sendiri dan komentar yang disematkan, mode feed gabungan App + Web.

**Dinamika, pencarian, dan info pengguna** — catatan khusus untuk kreator, catatan menggantikan nama panggilan di 13 posisi, pengurutan independen untuk balasan bersarang, penyaring pencarian kata kunci lokal, lompatan tautan pendek b23.tv, lencana khusus pendukung, sakelar sembunyikan alasan rekomendasi, tampilan pengalaman koin.

**Peningkatan siaran langsung** — panel pemakaian medali penggemar, penyiaran DLNA yang mengutamakan HLS, tampilan waktu SuperChat, bilah kendali bawah jendela mini untuk penyelamatan diri.

**Integrasi sistem dan desktop** — Windows SMTC, Linux MPRIS (`audio_service_mpris`), penanganan fokus audio yang ditulis ulang.

<details>
<summary>Daftar fitur asli selengkapnya (apa adanya, dari PiliNara — klik untuk membuka)</summary>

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

PiliBabel adalah proyek pribadi yang digerakkan minat, disediakan **hanya untuk pembelajaran dan pengujian**; mohon hapus dalam **24 jam** setelah diunduh.

- PiliBabel adalah klien **pihak ketiga tidak resmi** dan **tidak berafiliasi dengan, tidak disahkan oleh, maupun disponsori oleh bilibili**.
- Semua API diambil dari titik akhir publik resmi; **tidak ada konten yang dibajak, melebihi hak, atau menembus dinding pembayaran** yang disediakan.
- **Terjemahan AI berjalan pada titik akhir model pihak ketiga.** Secara bawaan itu adalah layanan Index-Translate publik gratis milik bilibili sendiri; jika Anda beralih ke API sendiri, itu adalah titik akhir yang Anda konfigurasi. Kualitas dan kepatuhan terjemahan menjadi tanggung jawab pengguna dan penyedia model yang dipilih; proyek ini **tidak menghosting model apa pun dan tidak menyediakan kunci API apa pun**.
- Hormati hak cipta dan ketentuan layanan bilibili. Gunakan dengan bertanggung jawab.

Dengan penghormatan kepada penulis asli dan hulu atas dedikasi sumber terbuka mereka:
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — proyek induk langsung PiliBabel
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — keluarga model terjemahan sumber terbuka yang dipanggil mesin bawaan

Jika ada konten yang melanggar hak Anda, hubungi kami untuk menghapusnya.

<br/>

## Lisensi

PiliBabel dilisensikan di bawah **GNU General Public License v3.0 (GPL-3.0)** — lisensi yang sama dengan PiliNara, PiliPlus, dan PiliPala. Karena merupakan karya turunan, **PiliBabel juga harus didistribusikan di bawah GPL-3.0**: Anda bebas memakainya, mempelajarinya, membagikannya, dan memodifikasinya, asalkan mempertahankan lisensi yang sama, pemberitahuan hak cipta, dan teks lisensi ini. Lihat [`LICENSE`](./LICENSE).

Komponen pihak ketiga (paket Flutter, [`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect), [`media-kit`](https://github.com/media-kit/media-kit), [`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer), [`dio`](https://pub.dev/packages/dio), dan lain-lain) tetap tunduk pada lisensinya masing-masing.

Fon **霞鹜文楷** yang disertakan berlisensi secara terpisah di bawah **SIL Open Font License 1.1**; teks lisensinya disertakan bersama aplikasi sebagai `assets/fonts/LXGWWenKai-OFL.txt`.

<br/>

## Ucapan terima kasih

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — keluarga model terjemahan sumber terbuka bilibili, dan titik akhir publik gratis di balik mesin bawaan
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) (霞鹜文楷) — font Tionghoa sumber terbuka yang disertakan dalam aplikasi, berlisensi SIL Open Font License 1.1
- dan masih banyak lagi
- Terinspirasi oleh «terjemahan antarmuka AI» resmi bilibili.
<br/>

---

> **Catatan tentang bahasa dokumentasi.** README ini dan terjemahannya ditulis serta dirawat dengan bantuan perkakas terjemahan AI; bila ada susunan kata yang terasa tidak konsisten, versi Inggris adalah acuannya.
