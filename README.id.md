> **Pernyataan:** mendistribusikan paket instalasi PiliBabel tanpa izin merupakan pelanggaran hak. Unduh hanya dari kanal resmi [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Naskah lengkap: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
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
- **Dua mesin, satu sakelar.** *Bawaan* (default) memakai titik akhir gratis model resmi **Index-Translate-35B-A3B** milik bilibili — tidak ada yang perlu dikonfigurasi. *API sendiri* mempertahankan perilaku sebelumnya: arahkan ke titik akhir `/chat/completions` yang kompatibel dengan OpenAI, dengan URL dasar / kunci / model Anda sendiri. Ringkasan video AI dan terjemahan AI tetap memiliki titik akhir dan pengaturan yang **sepenuhnya independen**, keduanya berada dalam satu halaman **«Fitur AI»**.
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
| Model | bilibili **Index-Translate-35B-A3B** | apa pun yang kompatibel dengan OpenAI |
| Titik akhir | `index-translate.bilibili.com/v1` | URL dasar Anda |
| Kunci API | **tidak perlu** | milik Anda |
| Biaya | gratis | tergantung penyedia Anda |
| Cara permintaan | satu teks per permintaan | berkelompok (≤ 16 per permintaan) |
| Bahasa tambahan | — | bahasa apa pun yang diketahui model Anda |

**Mengapa satu teks per permintaan pada mesin bawaan.** Index-Translate adalah model **spesialis** terjemahan, dan cara pemanggilan yang didokumentasikan penulisnya adalah templat satu item («terjemahkan teks berikut ke X, keluarkan hanya terjemahannya»). Karena itu pada mesin ini PiliBabel mengirim satu teks per permintaan, bukan perintah berkelompok «daftar bernomor / larik JSON» yang dipakai untuk API sendiri. Titik akhirnya gratis, jadi tidak ada yang bisa didapat dari mempertaruhkan keluaran berkelompok — ini pertukaran yang disengaja: beberapa permintaan lebih banyak ditukar dengan jauh lebih sedikit cara untuk gagal.

**Peningkatan dari 0.3.x.** Pengaturan API sendiri Anda — URL dasar, kunci, dan model — **dibiarkan persis seperti yang Anda tetapkan**. Pemilihan mesin hanya beralih ke model bawaan, jadi pada pembukaan pertama setelah peningkatan Anda akan memakai model gratis bilibili; buka *Pengaturan → AI → Fitur AI → mesin terjemahan* dan kembali ke *API sendiri* untuk langsung kembali ke konfigurasi Anda.

## Bagaimana terjemahan antarmuka bekerja (teknis)

Repositori ini **tidak punya lapisan sumber daya i18n / ARB sama sekali** — teks antarmuka ditulis keras dalam bahasa Tionghoa. Alih-alih menulis ulang setiap widget, PiliBabel menambahkan lapisan terjemahan tipis di atasnya:

1. **Pembungkus pencarian global.** `lib/services/ui_translate/` menyediakan fungsi tingkat atas `uiTx(String src)`. Tempat yang dulu `Text('中文')` kini menjadi `Text(uiTx('中文'))`. Sebuah **codemod berskrip** menerapkannya ke seluruh proyek (`tool/ui_translate_*.py`) — sekitar **223 berkas / 1650 teks** — sekaligus membuang kata kunci `const` yang jadi tidak sah di tempat yang diperlukan (termasuk generik seperti `const X<T>(...)` dan nama bertitik seperti `const Positioned.fill(...)`), dan mengubah deklarasi `static const` untuk daftar / peta menjadi `static final`.
2. **Inti `GetxService`** (`ui_translate_service.dart`):
   - cache permanen **asal → terjemahan** (berbasis GetStorage), jadi setiap teks diterjemahkan sekali dan dipakai ulang selamanya;
   - `tx()` membaca `RxInt revision` lebih dulu, lalu memutuskan: jika dimatikan → kembalikan aslinya; jika tujuan adalah **Tionghoa Sederhana (`zh-CN`)** → kembalikan aslinya tanpa permintaan API (konten bilibili mayoritas besar Sederhana). Tujuan lain mana pun — termasuk Tionghoa Tradisional, Kanton, Wu, dan Minnan — melewati mesin yang dikonfigurasi; **sekadar termasuk rumpun Tionghoa tidak cukup untuk melewati terjemahan**. Setelah itu: sajikan dari cache atau **masukkan ke antrean**;
   - teks dalam antrean diproses oleh **kumpulan worker** dengan **penerapan bertahap per blok** (setiap blok yang kembali menaikkan `revision`, jadi teks diperbarui bertahap), dan hasilnya **disimpan permanen** (dengan pembatasan laju). Ukuran kelompok dan konkurensi mengikuti mesin: **1 per permintaan** pada model bawaan, **≤ 16 dengan ≤ 10 berjalan** pada API sendiri.
3. **Penentuan mesin.** `TranslateProvider` (`builtin` / `custom`) menentukan URL, kunci, dan model yang dipakai lapisan transportasi; selain itu kedua mesin berbagi satu jalur kode dan satu daftar bahasa — jadi mengganti mesin hanyalah satu pengaturan dan **tidak pernah menjadi kumpulan fitur yang berbeda**.
4. **Lapisan transportasi** memakai ulang kanal **streaming** yang sama dan sudah terbukti seperti ringkasan video AI — `AiChatService.streamChat` → `{base}/chat/completions` dengan `stream: true` (kompatibel dengan gateway yang hanya mendukung streaming) — diperluas agar terjemahan bisa memakai `apiUrl` / `apiKey` / `model` **sendiri** dan flag `enable_thinking`. Perubahan ini **kompatibel ke belakang**, jadi ringkasan video tetap berjalan.
5. **Kalimat dengan penanda** melewati `uiTxP(template, args)`: kalimat utuh berisi `{0}`/`{1}` diterjemahkan sebagai satu kunci stabil (perintah meminta model mempertahankan penandanya), lalu nilainya dimasukkan kembali — jadi teks seperti `"共 {0} 条"` diterjemahkan tanpa merusak bagian dinamisnya.
6. **Tabel bahasa** (`app_language.dart`): setiap `AppLanguage` membawa nama mandiri untuk ditampilkan, teks perintah `toModel` yang menyandikan konvensi tulisan dan wilayah, serta penanda apakah daftar resmi bilibili mencakupnya. Aturan tulisan (Sederhana / Tradisional) dan arahan konsistensi dialek sampai ke model **hanya lewat perintah**, lalu satu putaran penormalan tulisan yang deterministik di sisi klien membetulkan aksara yang menyimpang.
7. **Komentar** melewati `uiTxComment(text, id)`, menjaga `@ / [emoji] / #topik# / tautan` tetap utuh sebagai token; potongan teks kaya yang memuat tautan tetap diterjemahkan sementara pengenalan tautan dipertahankan, dan kumpulan id per komentar mengendalikan sakelar «Asli ⇄ Terjemahan».
8. **Danmaku** (`danmaku/view.dart`): saat sakelarnya menyala, pendengar posisi menyusuri `[posisi putar, posisi putar + 15 detik]` detik demi detik dan memanaskan `uiTx()` pada konten tiap danmaku, jadi itemnya sudah diterjemahkan sebelum sampai ke layar; menyalakannya mengosongkan dan menggambar ulang kanvas.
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

## Catatan perubahan: 2.6.x → 3.10.19

- **2.6.x** — cache audio (modul terpisah untuk video dan audio, mengingat pilihan terakhir, tersedia pintasan di halaman video, halaman khusus audio, dan pemutar audio; format asli dipertahankan; kualitas dapat dipilih) dan unduh ke perangkat (item menu tersendiri: pilih video/audio lalu kualitas; bila folder belum diatur, pemilih berkas sistem akan terbuka).

- **3.0.x–3.1.0** — pemulihan jaringan otomatis di luar negeri: kesehatan tiap host dengan peralihan utama/cadangan, resolusi DNS dengan cache, pemanasan koneksi, pendinginan setelah kontrol risiko (412), deteksi wilayah dengan pilihan manual, uji kecepatan CDN yang dipakai bersama lapisan API; buffer maju pemutar kini mengikuti bitrate jalur video.

- **3.2.0–3.3.3** — fondasi jaringan bergaya aplikasi resmi: sidik jari permintaan (buvid/fp/session_id/env), failover host gRPC, interceptor percobaan ulang, batas permintaan bersamaan per host, pramuat feed pertama saat cold start, parameter peristiwa feed resmi, urutan kandidat CDN dengan cadangan luar negeri; pramuat halaman kedua, antrean pramuat sampul yang terbatas, pramuat URL pemutaran; lalu perenderan dynamics (P3) via gRPC dan perbaikan: galat kompilasi durasi buffer di halaman audio dan galat konversi tipe pada pramuat komentar yang membuat setiap percobaan ulang gagal seketika.

- **3.3.4** — kartu dynamics untuk postingan berbayar, mini-app, kumpulan topik, dan langganan; diperbaiki masalah layar pertama beranda yang tidak menampilkan sampul sama sekali; perubahan dari PiliNara ikut diambil (bilah status, unduhan lanjut setelah proses ditutup, pembaruan media-kit, menghindari video hitam di Wayland, pemilihan kualitas audio saat menyimpan cache); audit terjemahan AI untuk seluruh teks antarmuka yang ditambahkan sejak 3.0.5; catatan ini.

- **3.3.x — ekor panjang.** Render Dynamics (P3) lewat gRPC dan kartu dinamis untuk charging, mini-app, kumpulan topik dan langganan; cover di layar pertama beranda tidak lagi hilang; sinkronisasi dengan PiliNara (status bar hitam, unduhan dilanjutkan setelah proses dimatikan, pembaruan media-kit, akal-akalan video hitam di Wayland); lalu satu putaran perapian yang menulis ulang pipeline gambar menjadi koneksi langsung (memperbaiki sekaligus «cover perlu ditarik untuk diperbarui» dan gangguan data menyeluruh), menjadikan permintaan data langsung secara bawaan, mengalirkan audio dan video lewat proxy tersegmentasi multi-koneksi, membatasi tunggu seek di 600 ms, dan memulihkan perilaku «tampilkan judul lengkap» per layar.

- **3.4.0 — audit menyeluruh.** Analyzer turun ke **0 galat / 0 peringatan**, ke-44 README bahasa diberi catatan tentang terjemahan AI, dan sisa pekerjaan serta perbedaan perilaku yang diketahui dibanding aplikasi resmi dituliskan di `docs/`.

- **3.5.0–3.10.19 — terminologi, terjemahan, subtitel, perapian, dan perbaikan pemutar.** Glosarium tumbuh menjadi **19 tabel dalam lima bahasa** (12 gim plus hololive, NIJISANJI dan THE iDOLM@STER, Silver Palace, Petit Planet Honkai: Nexus Anima, Azur Promilia, 20.100+ istilah) dan belajar mengenali nama pendek, setiap potongan nama bertingkat, serta istilah di dalam kalimat, dengan sakelar per tabel. Selain itu: trek sulih suara AI resmi mengikuti bahasa antarmuka, kata kunci trending di pencarian diterjemahkan dan ditampilkan dua baris, dialog pembaruan dibaca sebagai teks biasa alih-alih Markdown mentah dan diterjemahkan lebih dulu sehingga tidak pernah terbuka dalam bahasa Mandarin, pemeriksaan pembaruan tabel glosarium otomatis, dan tersendat-sendat saat terjemahan AI menyala sudah hilang. Crash yang muncul di 3.6.3 (menyalakan terjemahan AI bisa membuat halaman kosong lalu aplikasi tertutup) diperbaiki di 3.6.4. Di 3.6.5 istilah yang tertanam tidak lagi menghalangi terjemahan sisa paragraf, layar glosarium mengikuti tema aplikasi, tabel aktif secara bawaan, dan versi yang dilaporkan aplikasi cocok dengan tag rilis. 3.6.6 memperbaiki potongan nama keluarga yang melebar jadi nama lengkap, membuat layar glosarium kembali mengikuti tema (sakelar berfungsi) dan membiarkan nama resmi menimpa terjemahan lama di cache; 3.6.7 memperbaiki penghitung yang tertahan di 14/15 meski semua sakelar menyala, serta angka yang salah tampil di tiga tabel (Reverse: 1999 tidak menyertakan satu entri pun). 3.6.8 menambahkan terjemahan subtitel AI: subtitel Mandarin diterjemahkan per potongan dengan mempertimbangkan konteks, penyangga waktu nyata, pengelolaan per trek, kamus Vietnam offline, dan perutean proksi opsional (disumbangkan oleh [saukhoai](https://github.com/saukhoai) lewat [PR #2](https://github.com/SiqYin/PiliBabel/pull/2)). 3.6.9 merapikan ukuran tombol subtitel, menambahkan penyiapan otomatis saat pertama dijalankan dengan deteksi bahasa sistem, menerjemahkan info segmen di bilah pemutar, menyelaraskan pilihan trek audio dengan perubahan bahasa, dan memperbaiki pesan yang belum diterjemahkan. 3.7.0 menambahkan lencana audio HiRes di bilah pemutar, memperbaiki bug geser dan masuk kembali di pemutar audio, mendeteksi otomatis hilangnya trek audio dan memulihkannya tanpa rugi, serta memperbaiki kedipan bilah kemajuan video saat menggeser. 3.7.1 mengubah tombol subtitel di sampul menjadi ikon polos seukuran tombol terjemah sampul dan menempatkannya tepat di atasnya, menjelaskan kedua tombol sekali saat pertama dibuka, mulai menerjemahkan subtitel lebih awal begitu video dibuka, dan tidak lagi menganggap «tidak ada subtitel / belum masuk» sebagai kegagalan. 3.7.2 memperbaiki kegagalan yang membuat terjemahan subtitel tak pernah berhasil: alih-alih menolak setiap baris yang sama dengan aslinya, kini seluruh blok diperiksa (bahasa rumpun Tionghoa dikecualikan), permintaan batch yang gagal kembali ke terjemahan per baris, penanda waktu rusak dibuang, pekerjaan yang mandek dihentikan dengan alasan sebenarnya, baik berhasil maupun gagal diberi pemberitahuan, dan pesan «belum masuk» ikut diterjemahkan. 3.7.3 meninjau seluruh rantai subtitel: anime kini berbagi satu kunci identitas antara tugas latar belakang dan pemutar, sehingga terjemahan yang selesai benar-benar ditemukan dan «hapus terjemahan» benar-benar menghapus; ketukan ganda tidak lagi mengubah keberhasilan menjadi kegagalan; trek yang diunduh membawa kode bahasa tujuan lengkap, jadi berpindah antara Tionghoa sederhana, tradisional, Kanton, dan Wu tidak lagi memasang aksara yang salah; penanda waktu yang tidak urut diurutkan lebih dulu, trek kosong tidak lagi dihitung sebagai unduhan berhasil, Jepang dan Korea tidak lagi dianggap belum diterjemahkan, status banyak bagian digabung alih-alih ditimpa, dan semua pesan subtitel disiapkan lebih dulu. 3.7.4 memperbaiki tombol cache subtitle yang bisa berputar terus: tugas batch kini selalu selesai (bagian tanpa subtitle tidak lagi menghentikan seluruh set), episode yang sama yang dibuka dari pintu berbeda tidak lagi diterjemahkan dua kali atau terlewat, notifikasi selesai dan gagal selalu sampai, nama trek berbahasa Vietnam tidak lagi berkedip dalam bahasa Tionghoa dulu, unduhan subtitle juga mencoba alamat v2, dan terjemahan yang rusak tidak pernah disalin ke video luring. 3.7.5 membuat terjemahan danmaku benar-benar berfungsi: seluruh segmen diterjemahkan di muka secara batch sehingga komentar sudah tampil sebagai terjemahan; antrean terjemahan tidak lagi membiarkan judul yang baru dimuat kelaparan di belakang teks yang dipanaskan lebih dulu; cincin progres tombol sampul berubah menjadi centang begitu penuh dan lebih mudah dibaca saat memuat; trek terjemahan lama yang hanya berlabel bahasa utama dipulihkan, bukan diterjemahkan ulang; dan arsip release-notes kembali lengkap. 3.7.6 menyatukan cincin progres dua tombol sampul: keduanya kini memakai cincin 17 piksel dengan progres pasti, terisi searah jarum jam dari nol alih-alih berputar tanpa henti; selain itu bug yang membuat tugas massal (koleksi / banyak bagian) bentrok dengan kunci status bagian yang dipilih juga diperbaiki — bagian itu kini benar-benar mulai diterjemahkan dan tugas massal bisa selesai. 3.7.7 mengubah tombol sampul menjadi kolom tiga — danmaku, subtitle dan terjemahan sampul: tiap tombol kecil saat diam, membesar saat memuat dan kembali kecil dengan tanda centang hijau saat selesai, dan kolom bergeser mulus saat ada yang membesar; cincin sampul kini menunjukkan progres unduhan nyata; praterjemahan danmaku mendapat tombolnya sendiri yang mengambil semua segmen lebih dulu dan menerjemahkannya secara batch; dan nama pengunggah selalu memakai bentuk penuh dari glosarium sementara judul dan komentar mempertahankan bentuk pendek — スターレイル juga mendapat bentuk pendek independennya スタレ. 3.7.8 melanjutkan momentum: popup perkenalan pertama kini menjelaskan ketiga tombol sampul (danmaku, subtitle, dan terjemahan); membuka video otomatis memulai praterjemahan danmaku bersama subtitle; praterjemahan danmaku beralih ke pool worker paralel yang sama dengan subtitle, sama cepatnya; dan permintaan visi sampul diserialkan sesuai urutan klik dengan percobaan ulang otomatis saat gateway timeout — menekan beberapa sampul berturut-turut tidak lagi merusak yang pertama dan 504 pulih sendiri. 3.7.9 menambahkan pencerminan antarmuka kanan-ke-kiri: ketika bahasa antarmuka ditulis kanan-ke-kiri (Arab, Ibrani, Uighur dan varian tulisan Arab/Ibrani lainnya), navigasi, daftar, perataan dan spasi dicerminkan otomatis; gambar dan konten video tidak pernah dibalik — garis waktu pemutar tetap kiri-ke-kanan. Kolom tombol terjemahan sampul dan lencana juga berpindah sisi mengikuti arah baca. 3.7.10 menambahkan pencerminan antarmuka kanan-ke-kiri: ketika bahasa antarmuka ditulis kanan-ke-kiri (Arab, Ibrani, Uighur dan varian tulisan Arab/Ibrani lainnya), navigasi, daftar, perataan dan spasi dicerminkan otomatis; gambar dan konten video tidak pernah dibalik — garis waktu pemutar tetap kiri-ke-kanan. Kolom tombol terjemahan sampul dan lencana juga berpindah sisi mengikuti arah baca. 3.7.11 menata tiga tombol sampul secara horizontal alih-alih vertikal — terjemahan sampul berlabuh di sudut, lalu subtitle, lalu danmaku — dengan animasi membesar/kembali dan penyesuaian geser yang sama kini sepanjang barisan; pencerminan RTL mengikuti arah baca. 3.7.12 menambahkan batal/urungkan pada tiga tombol sampul: menyentuh tombol saat memuat menghentikan tugas, membersihkan semua yang di-cache dan mengembalikannya ke istirahat; yang selesai (centang hijau) juga dapat dicabut dan cache-nya dibersihkan — bahkan tugas yang berhasil selalu dapat dibatalkan. 3.7.12→3.8.0: danmaku berpindah ke terjemahannya di tempat — jika terjemahan belum siap saat tampil, teks otomatis berubah begitu terjemahan datang dari latar belakang, tanpa memulai ulang pemutaran. Tiga tombol sampul kini dalam baris horizontal (sampul, subtitle, danmaku), popup perkenalan pertama menjelaskannya kiri-ke-kanan, dan renderer canvas_danmaku dimasukkan ke repo untuk mendukung pertukaran di tempat. 3.7.12→3.8.1 menutup era 3.7: subtitle diperkuat menyeluruh, danmaku praterjemah dengan pertukaran di tempat, visi sampul dengan batal/urungkan, pencerminan RTL dengan transisi flip yang mulus — dan semua bahasa kini dapat dicari lewat nama asli atau nama Inggris (termasuk Uighur). 3.8.2 membuat pergantian arah aman dan pencarian mulus: transisi flip saat mengaktifkan cermin tidak lagi menggelapkan layar — tampilan berputar ke sisi, mengubah arah di tempat lalu terbuka lagi; cara lama yang memasang navigator dua kali sudah diganti. Pemilih bahasa juga menghapus karakter kontrol tak terlihat dari teks yang ditempel, menyesuaikan arah kotak pencarian dengan yang diketik, dan memperbarui hasil secara realtime — tanpa Enter. 3.8.3 mengembalikan ikon merek di tempat yang menjadi kosong: avatar «semua pengunggah» di dinamika dan logo di panel simpan kembali menampilkan logo berwarna aslinya, alih-alih cakram satu warna yang tersisa ketika grafik garis lama diganti grafik gradien penuh. 3.8.4 menggabungkan penguatan yang dikontribusikan saukhoai: menunggu rute proxy terjemahan kini kehabisan waktu setelah 60 detik dan penunggu yang ditinggal tidak lagi bisa mencuri slot yang baru dilepaskan; sakelar baru (aktif secara bawaan) menentukan apakah pemutaran boleh berhenti ketika penyanggaan subtitle realtime tertinggal, dan pemutaran selalu berlanjut ketika pekerjaan subtitle menyerah; sebelas label UI tetap lain mendapat terjemahan Vietnam offline. 3.8.5 memulai terjemahan subtitle dari stempel waktu tempat pemutaran benar-benar dimulai: melanjutkan video panjang tidak lagi harus menerjemahkan semua bagian sebelumnya lebih dulu, sedangkan memulai dari 0:00 tetap sama. 3.8.6 membuat lencana HiRes di bilah pemutar benar-benar muncul: sebelumnya ia membaca bidang biasa di dalam blok reaktif, yang ditolak mentah-mentah oleh GetX, sehingga tidak pernah dirender sejak 3.7.0; kini ia berada di kiri informasi segmen, menyembunyikan diri saat video tidak punya trek HiRes, menyala saat audio HiRes diputar, dan bisa diketuk untuk beralih antara HiRes dan trek non-HiRes terbaik. 3.8.7 — Tâi-gí. 3.8.8 memperbaiki kotak pencarian bahasa — daftar kini tersaring seketika Anda mengetik, tanpa perlu menekan Enter — dan menambahkan dua sakelar untuk terjemahan otomatis subtitle dan danmaku saat membuka video (keduanya aktif secara bawaan). 3.8.9 merampungkan dua sakelar terjemahan otomatis (mematikannya kini benar-benar menghentikan semua terjemahan subtitle dan danmaku otomatis), memisahkan cache terjemahan per bahasa, dan mempercepat terjemahan danmaku. (3.8.10, 3.8.11, 3.8.12) (3.8.10, 3.8.11, 3.8.12, 3.8.13) Pada 3.8.12 / 3.8.13 / 3.8.14 / 3.9.0 / 3.9.1 fitur PiliNara dipindahkan: pencarian `#tag`, sembunyikan label sidebar, volume roda, nomor av, segmen jumpscare, mundur terus-menerus, rotasi video, transparansi SuperChat, hentikan obrolan AI, dan panel bagian. **3.9.2 / 3.9.3** memperluas glosarium bawaan dari 11.742 menjadi 19.482 entri (Genshin 5.788, Star Rail 2.823, ZZZ 1.815, Wuthering Waves 1.443), menambahkan nama gim ke semua 15 tabel (异环 dalam bahasa Jepang kini NTE), dan memberi setiap tabel baru bentuk panjang serta singkat. 3.9.4 membuat ikon unduhan di pemutar audio melakukan apa yang dijanjikannya: sebelumnya ikon itu membuka cache dalam aplikasi, yang menulis ke penyimpanan aplikasi sehingga tidak ada berkas di folder Anda. Sekarang audio disimpan ke folder unduhan yang Anda pilih, dan entri cache lama tetap ada di menu ⋮, keduanya dengan subjudul yang menjelaskan lokasi berkasnya. 3.9.5 membuat semua kotak pencarian mendukung aksara Tionghoa sederhana dan tradisional sekaligus: kata kunci otomatis dicari dalam kedua bentuk tulisan dan hasilnya digabungkan (termasuk bentuk pengganti untuk karakter dengan banyak kandidat seperti 發/髮 dan 幹/乾). Kotak pencarian yang masih melewati terjemahan kata kunci AI — live, halaman UP, komentar, topik, @mention, daftar unduhan, pengaturan, daftar video musik — kini terhubung ke alur yang sama. 3.9.6 membuat semua kotak pencarian di luar layar utama menampilkan hasil saat Anda mengetik (debounce 200ms, tanpa Enter) — riwayat, favorit, tonton nanti, mengikuti, daftar unduhan, live, halaman UP, komentar, topik, dan @mention. Bar segmen di bawah video kini membungkus judul panjang hingga maksimal 3 baris di dalam segmennya sendiri (dengan elipsis bila tak muat); ukuran huruf tetap dan tinggi bar menyesuaikan — bukan mengecilkan teks sampai tak terbaca. 3.9.7 menambahkan sakelar «ikuti bahasa sistem / kunci pilihan saya» di bawah pemilih bahasa aplikasi: secara bawaan, aplikasi kini mengikuti bahasa sistem setiap kali dibuka — jika bahasa yang dipilih berbeda, animasi terpandu menggulir ke kolom itu, membuka daftar, dan mengubah secara otomatis (yang Anda sentuh sendiri dalam jendela itu yang menang); kembali ke «ikuti» langsung menyetarakannya. Pada «kunci», tidak ada lagi perubahan otomatis. Panduan yang dulu hanya muncul saat pemasangan pertama dihapus dan disatukan ke dalam alur ini. 3.9.8 memperbaiki dua bug pengaturan font yang dilaporkan @masktao (#5, #6) — terima kasih atas laporannya! Pada tata letak dua kolom jendela lebar, halaman font sama sekali tidak memiliki tombol Atur ulang/Terapkan sehingga perubahan kembali diam-diam setelah mulai ulang — pasangan yang sama kini berada di kaki halaman yang disematkan (dan Terapkan tidak lagi menutup seluruh halaman pengaturan); pencarian pengaturan akhirnya turut mengindeks entri tingkat halaman (font, terjemahan AI, tema, WebDAV, Tentang) yang sebelumnya sama sekali tidak ada. 3.9.9 menjadikan halaman dengar-saja sepenuhnya independen dari video: halaman mengambil streaming audionya sendiri dan memutar begitu audio siap, sementara permintaan streaming yang tertunda, tugas subtitle, dan pemutar yang tersangkut di sisi video dibuang begitu masuk — video yang gagal dimuat tidak lagi menyeret audio bersamanya. Jika jalur tidak merespons, alamat kandidat berikutnya dicoba lalu streaming diambil ulang, dengan «Memuat audio» menggantikan dua 00:00 yang membeku. 3.9.10 memperbesar tampilan waktu pemutar dari 10 yang dipatok menjadi 12 dan membuatnya mengikuti «Setelan → Font → Ukuran font» (sebelumnya mengubahnya tidak berpengaruh). Jendela tanpa bilah judul juga bisa diseret lagi: garis transparan di atas memindahkan jendela (klik dua kali untuk memaksimalkan/memulihkan), dan dalam layar penuh di dalam aplikasi atau PiP desktop, gambar itu sendiri bisa diseret. Terima kasih @masktao atas laporannya (#7, #8). 3.10.0 menyinkronkan banyak fitur dari upstream PiliPlus 2.2.1 / PiliNara: sakelar filter danmaku dengan banner jeda, kepadatan danmaku untuk video yang di-cache, filter kata kunci nama komentator, daftar artikel terbalik, komentar berutas, normalisasi volume offline, trace menonton live, dan halaman manajemen medali fan dengan pemakaian otomatis. Juga memperbaiki antrean unduhan setelah perubahan kualitas, pengambilan buvid anonim, crash pada stream DASH kosong, navigasi artikel/dinamis, dan data volume yang hilang pada entri unduhan. 3.10.1 menambahkan editor tata letak pemutar layar penuh (seret kontrol antar header/aksi/bawah/kiri/kanan, sembunyikan dan pulihkan per orientasi), rasio panel yang dapat diseret di halaman video dengan entri «Rasio halaman», memperbaiki area aman dan ukuran pratinjau editor potret, menunda layar penuh macOS hingga klik ganda dikonfirmasi, serta menyinkronkan UI panel unduhan dan penyempurnaan dynamic fold_action dari upstream. 3.10.2 memperbaiki terjemahan UI di «Beranda → Pesan → Suka yang diterima»: header Terbaru/Semua, «menyukai danmaku/komentar/video saya», nama pengguna yang menyukai, isi komentar/danmaku saya dan judul video, serta teks terkait di «Detail suka» kini diterjemahkan. 3.10.3 menyelesaikan sinkronisasi upstream: komentar berutas lengkap dengan indentasi, ciutkan/perluas dan daftar komentar yang dapat diciutkan, konten artikel terbalik, bidang proto baru (ReplyInfo/HotReplyInfo/HotspotCard/FoldCard), navigasi artikel terpadu, kembali ESC main melalui maybePop, kartu pengelolaan filter danmaku di pengaturan live, layanan start/stop live-trace, dan migrasi model live_dm_block → live_info_by_user. 3.10.4 memecah pengontrol ruang live menjadi sebelas modul mixin (refaktor struktural tanpa perubahan perilaku, sekitar 1330→554 baris) dan mengalirkan teks UI baru di aplikasi melalui pipeline terjemahan AI. 3.10.5 menambahkan kontrol 'jumlah danmaku' ke tata letak pemutar layar penuh yang menampilkan jumlah danmaku bagian saat ini di header. 3.10.6 memperbaiki pengaturan kecepatan putar yang tidak bisa diubah lagi setelah sekali diubah, dan daftar CDN yang semua uji kecepatannya gagal serta CDN terpilih diabaikan saat pemutaran sesuai permintaan (tersendat). Terima kasih @masktao atas laporannya. 3.10.7 membatasi judul kartu video rekomendasi beranda maksimal dua baris dan membuat tata letak lebih rapat seperti versi web. Terima kasih @masktao atas laporannya. 3.10.8 mengembalikan bilah samping video terkait ke satu kolom dan memperbaiki opsi 'tampilkan judul penuh' (dua baris secara bawaan, penuh saat diaktifkan). Terima kasih @masktao atas laporannya. 3.10.9 menambahkan tombol 'tutup jendela' di bagian bawah bilah navigasi kiri saat bilah judul sistem disembunyikan. Terima kasih @masktao atas sarannya. 3.10.10 mengganti nama file cadangan pengaturan menjadi pilibabel_settings (bukan lagi piliplus) dan tetap mendukung pemulihan cadangan lama. Terima kasih @masktao atas laporannya. 3.10.11 menetapkan bawaan 'tampilkan judul penuh' sesuai bahasa tujuan: Tionghoa (sederhana/tradisional), Kanton, Wu (sederhana/tradisional), dan Hokkien Taiwan nonaktif (maks. dua baris), bahasa lain (termasuk Tâi-gí) aktif; tombol selalu bisa diubah manual. Terima kasih @masktao atas laporannya. 3.10.12 memperbaiki terjemahan yang berhenti setelah mengganti bahasa tujuan terjemahan AI (sebelumnya harus mulai ulang) dan menambahkan tiga glosarium kosong: Silver Palace, Petit Planet, Honkai: Nexus Anima. 3.10.13 memperbarui seluruh 18 tabel glosarium ke versi game terbaru (Star Rail 4.7, ZZZ 3.3, Arknights 2.7.91, Genshin dengan data HoYoWiki diambil ulang, Wuthering Waves hingga 4.0) — 19.482 → 19.876 entri — dan mengisi tiga tabel yang tadinya kosong: Silver Palace (21), Petit Planet (25), dan Honkai: Nexus Anima (105). 3.10.14 membuat ambang lanjut dari jeda otomatis saat subtitle real-time kurang dapat diatur (5–120 dtk, bawaan 15) dengan slider, input angka, dan tampilan detik langsung; memperbaiki jeda berulang meski 'tunggu terjemahan selesai' dimatikan. Terima kasih @masktao atas laporannya. 3.10.15 menambahkan riwayat tonton lokal saat keluar akun (bawaan 200 entri, batas dapat diatur, filter, cari, dan lanjutkan) serta memperbaiki macet di akhir video pada MediaProxy lewat pemecahan sliding-window bertingkat dan perlindungan akhir. Terima kasih kepada @mklm1525 atas PR #16 dan PR #17. 3.10.16 menambahkan tabel glosarium Azur Promilia 5 bahasa (263 entri), menambahkan README dan target terjemahan aplikasi berbahasa Mongol Tradisional horizontal kiri-ke-kanan (README.mn-Mong.md, mn-Mong), serta menyertakan font Noto Sans Mongolian (~328 KB, SIL OFL 1.1) agar tampil jelas tanpa font sistem. 3.10.17 membangun ulang terjemahan bawaan Mongolia Tradisional (mn-Mong) menjadi satu permintaan cepat Mongolia Kiril (mn) dengan konversi luring lokal di Dart dari @gege-mn/gege-converter (MIT, leksikon ~345 KB, 87 string UI luring, catatan biru pemilih bahasa, dan perbaikan otomatis cache 3.10.16), serta memulihkan font LXGW WenKai dan font pilihan pengguna pada danmaku, subtitle, dan UI dengan memangkas Noto Sans Mongolian (~328 KB) dan mengaktifkan enableCustomDanmakuFont secara default. 3.10.18 relaxes realtime-subtitle playback gating: playback resumes as soon as the subtitle chunk at the current position is translated (it no longer waits for the whole video), and the buffer setting now controls how many seconds of subtitles are prefetched ahead. Thanks to @masktao for reporting. 3.10.19 fixes Traditional Mongolian (mn-Mong) layout and numerals: reduced line height so 4-line titles and multi-line buttons are no longer clipped or overflowing, and transliterates Arabic digits and Western punctuation in translations to Traditional Mongolian script digits/punctuation. Thanks to @masktao for reporting. 3.10.18~3.10.19 added the Traditional Mongolian option.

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
