> **Bildiri:** PiliBabel kurulum paketlerini izinsiz dağıtmak bir hak ihlalidir. Lütfen yalnızca resmi kanal [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases) üzerinden indirin. Tam metin: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <h1>PiliBabel</h1>
    <p><b>Yapay zekâ destekli çeviri sunan üçüncü taraf bir Bilibili istemcisi.</b></p>
    <p>Babel — dil engelini yıkmak için; herkes bilibili'nin tadını kendi dilinde çıkarabilsin diye.</p>
    <p>bilibili'nin resmî 151 dilli envanterini, kapsamadığı 7 dil daha ile birleştirir — Geleneksel Çince, Basitleştirilmiş ve Geleneksel Wu dili, anakara ve Tayvan Hokkiencesi ile Zhuang dili, Tâi-gí.</p>
    <p>Çeviri, bilibili'nin kendi ücretsiz modeliyle kutudan çıktığı gibi çalışır — API anahtarı gerekmez.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <b>Türkçe</b> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_en_home.jpg" width="32%" alt="Ana Sayfa" />
    <img src="assets/screenshots/readme_en_dynamics.jpg" width="32%" alt="Dinamikler" />
    <img src="assets/screenshots/readme_en_mine.jpg" width="32%" alt="Benim" />
</div>

<br/>

> **Sorumluluk Reddi.** PiliBabel **gayri resmî, açık kaynaklı, üçüncü taraf** bir istemcidir. bilibili / bilibili Inc. ile **hiçbir şekilde bağlantılı değildir, onaylanmamıştır veya sponsor edilmemiştir**. Kullanılan her API resmî herkese açık uç noktalardan toplanmıştır; **hiçbir ücretli içeriğin kilidi açılmaz veya kırılmaz**. Lütfen tam [Sorumluluk Reddi](#sorumluluk-reddi) ve [Lisans](#lisans) bölümlerini okuyun.

## PiliBabel nedir?

PiliBabel, **[PiliNara](https://github.com/Starfallan/PiliNara) üzerine inşa edilmiş bağımsız bir üçüncü taraf fork'tur** ve PiliNara'nın devraldığı her şeyi devralır:

```
bilibili (resmî herkese açık API)
        ▲
   PiliPala / PiliPalaX        — özgün proje
        ▲
   PiliPlus                    — aktif fork
        ▲
   PiliNara                    — PiliPlus'ın fork'u (kişisel ince ayarlar)
        ▲
   PiliBabel  ← buradasınız    — PiliNara'nın fork'u
```

PiliBabel, **PiliNara / PiliPlus'ın tüm özelliklerini korur** (en altta, yakınındaki [devralınan özellik günlüğüne](#devralınan-özellik-günlüğü-pilinara--piliplus) bakın) ve **yukarı akış istemcilerinde bulunmayan iki başlıca yetenek ekler**:

> **Yapay zekâ arayüz ve içerik çevirisi** — uygulamanın tamamı (arayüz etiketleri, video başlıkları, UP adları, yorumlar, dinamikler, akış ve hatta canlı danmaku) **sizin** seçtiğiniz dilde görüntülenir.

Ve 1.0 sürümünden itibaren bunu **kutudan çıktığı gibi** yapar: çeviri modeli **içine gömülüdür**. bilibili, kendi çeviri model ailesi [Index-Translate](https://github.com/bilibili/Index-Translate)'ı açık kaynak yaptı ve onu ücretsiz bir herkese açık uç noktadan sunuyor. PiliBabel buna işaret edecek şekilde gelir; dolayısıyla uygulamayı kurduğunuz anda çeviri çalışır — kayıt yok, anahtar yok, fatura yok. Kendi modelinizi kullanmayı tercih ederseniz, kendi API'niz yolu hâlâ oradadır, bir dokunuş uzağınızda.

> **Gerçekten eşzamanlı kalan kulaklık sesi** — Bluetooth veya kablolu kulaklıkla ses artık görüntünün gerisinde kalmaz. Resmî uygulama bunu doğru yapar; PiliNara ve PiliPlus, kutudan çıktıkları hâliyle yapamaz. PiliBabel artık mpv'den önce **AudioTrack**'i ister; bu, ses çıkışı gecikmesini resmî istemcinin yaptığı aynı şekilde *ölçer* — bunu yalnızca *tahmin eden* **OpenSL ES**'in yerine.

## Öne çıkan özellikler

- **Kulaklık sesinde eşzamanlılık.** Oynatıcı artık varsayılan olarak mpv'nin **AudioTrack** arka ucunu kullanır (`audiotrack,aaudio,opensles` sırası), **OpenSL ES** yerine. AudioTrack *ölçülmüş* bir çıkış gecikmesi bildirir — çalınıp biten kare sayısını ve aygıt sunum zaman damgasını okur — resmî bilibili uygulamasının ve Android'in kendi `MediaSync`'inin görüntü ile sesi birlikte tuttuğu yöntemin ta kendisidir. OpenSL ES bunu yalnızca *tahmin eder*; bu yüzden Bluetooth kulaklıklarda ses saati kayar ve görüntü erken gösterilirdi. Testlerde gecikme fiilen yok oldu. Sırayı istediğiniz zaman Ayarlar → Video → Ses çıkış aygıtı bölümünden değiştirebilirsiniz.

- **Yapay zekâ çevirisi, her yerde.** Gezinme sekmeleri, video kartları, ayrıntı sayfaları, yorumlar, dinamikler ve Benim / Favoriler / Geçmiş / Mesajlar / Arama yüzeyleri — küresel bir tarama **~1,650+ arayüz dizesini** artı dinamik içeriği (başlıklar, yazar adları, eylem sayıları) kapsar.
- **İki motor, tek anahtar.** *Yerleşik* (varsayılan), bilibili'nin resmî **Index-Translate-35B-A3B** ücretsiz uç noktasını kullanır — yapılandırılacak hiçbir şey yoktur. *Kendi API'niz* önceki davranışı korur: onu kendi temel URL'niz / anahtarınız / modelinizle herhangi bir OpenAI uyumlu `/chat/completions` uç noktasına yönlendirin. Yapay zekâ video özeti özelliği ile yapay zekâ çeviri özelliğinin hâlâ **tamamen bağımsız** uç noktaları ve ayarları vardır; ikisi de tek bir **"AI özellikleri"** sayfası altında yaşar.
- **Tek dil listesi, iki motor birlikte.** Hedef dil listesi mote göre bölünmez — hangi motoru seçerseniz seçin aynı liste sunulur. Liste, bilibili'nin resmî modelinin **151 dilini**, onun kapsamadığı **7 dil daha** ile birleştirir — Geleneksel Çince, Basitleştirilmiş ve Geleneksel Wu dili, anakara ve Tayvan Hokkiencesi ve Zhuang dili, Tâi-gí. Bölgesel ve yazı sistemi varyantları bir araya katlanmak yerine **ayrı girdiler** olarak tutulur — Fas / Mısır / Necid / Levanten Arapçası, tıpkı Kiril'e karşı Latin Sırpçası, Özbekçe ve Urduca gibi, her biri kendi başına bir seçenektir.
- **Kapsam konusunda dürüst.** Resmî envanterin içindeki diller bilibili'nin modeli tarafından karşılanır. Envanterin dışındaki az sayıda dil — Geleneksel Çince, Basitleştirilmiş ve Geleneksel Wu dili, anakara ve Tayvan Hokkiencesi ve Zhuang dili, Tâi-gí — listede yine görünür ve bu şekilde işaretlenir; böylece daha iyi bir sonuç için kendi modelinizin gerekebileceğini bir bakışta görürsünüz.
- **Bir kez çevirin, sonra sabittir.** Her kaynak dize **tam olarak bir kez** çevrilir; sonuç yerel olarak kalıcı hâle getirilir ve bir ekranı yeniden açtığınızda **asla yeniden çevrilmez** — kararlı, öngörülebilir çeviriler için resmî istemciyle aynı ilke.
- **Yorum başına Orijinal ⇄ Çeviri düğmesi** (Çince bir kelime değil, küçük bir simge). `@mentions / [emoji] / #topics# / links` belirteç olarak korunur ve **köprü bağlantısı içeren yorumlar bile çevrilirken bağlantı tıklanabilir kalır**.
- **Danmaku (弹幕) çevirisi** — oynatıcının sağ üst kontrol sırasında bağımsız bir düğme, **varsayılan olarak kapalıdır** ve kendi metni çevrilmiş bir onay ekranının arkasındadır. Etkinleştirildiğinde, oynatma konumunun ilerisindeki danmakular **~15 saniyelik gruplar** hâlinde önceden çevrilir (ortaya atlamak baştan değil doğru şekilde ele alınır), böylece çeviri genellikle ekrana kaydığı anda hazırdır.
- **Düşünme modu düğmesi** (`enable_thinking`) kaliteye karşı hız için, ayrıca ayarlar içinde **"çeviriyi sına"** ve **önbelleği temizle** düğmeleri.
- **Hızlı dil değiştirme**: kalıcı bir önbelleğe karşı sınırlı eşzamanlılıkla toplu istekler; dili değiştirmek geçerli ekranı bir kez zorla yeniden inşa eder, böylece çevrilmemiş metne bakakalmazsınız. Yapay zekâ çevirisini kapatmak tüm arayüzü özgün metne geri döndürür ve hiçbir istek göndermez.
- **İlk açılış karşılama rehberi.** Uygulamayı ilk açtığınızda İngilizce bir iletişim kutusu çeviriyi açmayı önerir. Kabul etmek çeviriyi etkinleştirir, yerleşik modeli seçer, yapay zekâ ayarları sayfasını açar ve hemen hangi dili istediğinizi sorar — böylece yeni bir kullanıcı, kurulumdan çevrilmiş uygulamaya iki dokunuşla gider.
- **Dünya çapında çalışan oynatma.** PiliBabel, sizi bir anakara (Aliyun/Shenzhen) düğümüne sabitlemek yerine, bilibili'nin coğrafi yönlendirmeli `playurl`'sinin zaten sunduğu yurt dışı kenar düğümünü (küresel **Akamai**, `mirror*ov`, `cn-hk-eq-bcache`) seçer — böylece anakara Çin dışındaki kullanıcılar artık takılmez ("ses çalmaya devam eder, video donar"). Ayarlar'dan yine de el ile bir CDN sabitleyebilirsiniz.
- **"Tema ve Renk" sayfası, Material You tarzı.** Açık / koyu / sistemle birlikte seçenekleri **üç canlı önizleme kartından** seçilir — her biri, o modun uygulayacağı tam renklerle gerçek arayüzün bir minyatürünü çizer ("sistemi izle" kartı çapraz olarak bölünmüştür, koyunun üzerinde açık). Altlarında: **dinamik renk** (aygıtın desteklediği yerlerde sistem duvar kâğıdından alınır), **yüksek kontrastlı koyu** (gerçek siyah yüzeyler, gece gözler için daha rahat) ve **her zaman koyu oynatıcı**. Renk yarısı tam FlexScheme paletini korur — **19 tohum rengi** artı, her kapsayıcı renginin tohumdan nasıl türetileceğine karar veren ve seçtiğiniz tohumdan bağımsız, ayrı bir **"palet stili"**.
- **LXGW WenKai uygulamayla birlikte gelir.** **LXGW WenKai (霞鹜文楷)** yazı tipi **paketin içine gömülüdür ve varsayılan olarak ayarlanmıştır** — uygulamayı kurduğunuz anda sahip olduğunuz, sıcak, yüksek okunabilirlikli bir Çince yazı tipi; bir seçicide tek tek aramak yerine. Tüm arayüze *ve* danmakuya uygulanır. Yine sistem yazı tipine dönebilir, kurulu herhangi bir sistem yazı tipini seçebilir veya kendi `.ttf` / `.otf` / `.ttc` dosyanızı içe aktarabilirsiniz; yükseltmeden önce açıkça seçtiğiniz bir yazı tipi yükseltme sonrasında da korunur. Kalınlık ve boyut eskisi gibi ayarlanabilir kalır.

## Çevrimdışı ses önbellekleme ve yerel klasöre indirme (PiliBabel'e özgü)

Yukarı akış PiliNara / PiliPlus'ta bulunmayan iki yetenek — ikisi de medyanızı çevrimdışı olarak gerçekten sahiplenmenize yöneliktir.

### Sesi önbelleğe al (yalnızca ses için çevrimdışı önbellek)

- **Parça, video değil.** Video sayfası menüsünde *Videoyu önbelleğe al* seçeneğinin hemen altında bir *Sesi önbelleğe al* girdisi bulunur; ayrıca sesle-dinleme sayfasının üst çubuğunda ayrı bir ses-önbelleği düğmesi vardır.
- **Kalite kademesini seçin.** Hi-Res kayıpsız, Dolby Atmos, 192K, 132K veya 64K — video kalite seçicisinin kullandığı aynı ön ayarlı liste.
- **Özgün kapsayıcı, kod dönüştürme yok.** Dosya, CDN'nin sunduğu biçimle tam olarak yazılır: `m4a`, `mp3`, `flac`, `wav`, `aac` veya `ogg`.
- **Kendi modülü.** Önbellek sayfası *Önbelleğe alınmış videolar* / *Önbelleğe alınmış sesler* olarak ikiye bölünür ve en son hangi modülde olduğunuzu hatırlar.
- Önbelleğe alınmış bir ses ögesine dokunmak ses oynatıcıyı anında açar; ögeler tek tek veya toplu olarak silinebilir.

### Yerel klasöre indir

- **Kendi menü girdisi.** *Yerel klasöre indirme*, video sayfası menüsünde *Sesi önbelleğe al*'ın hemen altında ayrı bir girdidir — uygulama içinde önbelleğe almak ile bir klasöre kaydetmek iki farklı eylemdir.
- **Video ya da ses indirin.** Girdi önce hangisini istediğinizi sorar, ardından kalite kademesini sorar (video kalitesi / ses kalitesi seçici).
- **Sizin klasörünüz, sizin kurallarınız.** Sistem dosya yöneticisiyle dilediğiniz klasörü seçin (Ayarlar → *Yerel klasöre indirme*) ve istediğiniz zaman değiştirin veya temizleyin. Henüz bir klasör seçmediyseniz, klasör seçici anında açılır.
- **Doğrudan çalınabilir dosyalar.** Video, tek bir Birleşik akış olarak alınır (`fnval=1`); böylece diske inen şey, herhangi bir oynatıcıya verebileceğiniz düz bir MP4'tür — birleştirilecek yan akış yoktur.
- **Ses özgün biçimini korur** — uygulama içi önbellekteki gibi tamamen kod dönüştürme yoktur.
- Dosyalar video başlığına göre adlandırılır ve var olan bir indirmenin üzerine asla yazmaz.

## İki çeviri motoru

| | Yerleşik (varsayılan) | Kendi API'niz |
|---|---|---|
| Model | bilibili **Index-Translate-35B-A3B** | OpenAI uyumlu her şey |
| Uç nokta | `index-translate.bilibili.com/v1` | kendi temel URL'niz |
| API anahtarı | **gerekli değildir** | sizinki |
| Maliyet | ücretsiz | sağlayıcınızın talep ettiği her ne ise |
| İstekler | istek başına bir dize | toplu (istek başına ≤ 16) |
| Ek diller | — | modelinizin bildiği her dil |

**Yerleşik motor için neden istek başına bir dize.** Index-Translate bir çeviri *uzmanıdır* ve yazarlarının belgelediği çağrı kuralı tek ögeli bir şablondur ("aşağıdaki metni X diline çevir, yalnızca çeviriyi çıkar"). PiliBabel bu nedenle bu motorda, kendi API'niz kurulumlarında kullandığı numaralı liste/JSON dizisi toplu istemi yerine istek başına bir dize gönderir. Uç nokta ücretsizdir; yani toplu çıktıya bahse girmekten kazanılacak bir şey yoktur — bu, çok daha az hata yolu karşılığında birkaç istek daha vermenin bilinçli bir takasıdır.

**0.3.x'ten yükseltme.** Kendi API ayarlarınız — temel URL, anahtar ve model — **tam olarak yapılandırdığınız gibi bırakılır**. Motor seçimi yalnızca varsayılan olarak yerleşik modeli seçer; dolayısıyla yükseltmeden sonraki ilk açılışta bilibili'nin ücretsiz modelinde olacaksınız. Önceki kurulumunuza anında dönmek için *Ayarlar → AI → AI özellikleri → çeviri motoru*'nu açın ve *Kendi API'niz*'e geri dönün.

## Yapay zekâ arayüz çevirisi nasıl çalışır (teknik)

Depoda **i18n / ARB kaynak katmanı yoktur** — arayüz dizeleri sabit kodlanmış Çincedir. Her parçacığı (widget) yeniden yazmak yerine PiliBabel üstüne ince bir çeviri katmanı ekler:

1. **Genel arama sarmalayıcısı.** `lib/services/ui_translate/`, üst düzey bir `uiTx(String src)` sunar. Eskiden `Text('中文')` olan parçacık metni `Text(uiTx('中文'))` olur. Betikleştirilmiş bir **codemod** bunu proje genelinde uyguladı (`tool/ui_translate_*.py`) — yaklaşık **223 dosya / ~1,650+ dize** — gerektiğinde artık geçersiz olan `const` anahtar sözcüğünü otomatik olarak düşürerek (`const X<T>(...)` gibi genel türler ile `const Positioned.fill(...)` gibi noktalı adlar dahil ve `static const` liste/eşleme bildirimlerini `static final` değerine dönüştürerek).
2. **Bir `GetxService` çekirdeği** (`ui_translate_service.dart`):
   - kalıcı bir **kaynak → çeviri** önbelleği (GetStorage ile desteklenir); böylece her dize bir kez çevrilir ve sonsuza dek yeniden kullanılır;
   - `tx()` önce bir `RxInt revision` okur, sonra karar verir: devre dışıysa → özgünü döndür; hedef **Basitleştirilmiş Çince (`zh-CN`)** ise, bir API isteği yapılmadan özgün döndürülür (Bilibili'nin kaynak içeriği ezici çoğunlukla Basitleştirilmiş Çincedir). Diğer her hedef — Geleneksel Çince, Kantonca, Wu/Şanghayca ve Hokkien/Min Nan dahil — yapılandırılan motordan geçer; yalnızca Çince ailesinin üyesi olması başlı başına çeviriyi atlamaz. Sonra önbellekten sun veya **kuyruğa al**;
   - kuyruğa alınan diziler, **öbek başına artımlı uygulama** yapan bir **işçi havuzu** tarafından boşaltılır (dönen her öbek `revision` değerini yükseltir, böylece metin kademeli olarak güncellenir) ve sonuçlar **kalıcılaştırılır** (kısılarak). Toplu iş boyutu ve eşzamanlılık motora uyar: yerleşik modelde **istek başına 1**, kendi API'nizde **aynı anda en fazla 10 ile istek başına ≤ 16**.
3. **Motor çözümlemesi.** `TranslateProvider` (`builtin` / `custom`), taşıma katmanının hangi URL'yi, anahtarı ve modeli kullanacağına karar verir; iki motor bunun dışında tek bir kod yolunu ve tek bir dil listesini paylaşır, dolayısıyla motor değiştirmek tek bir ayardır ve asla farklı bir özellik seti değildir.
4. **Taşıma katmanı**, yapay zekâ video özetiyle aynı doğrulanmış **akış** kanalını yeniden kullanır — `AiChatService.streamChat` → `{base}/chat/completions`, `stream: true` ile (yalnızca akışı destekleyen ağ geçitleriyle uyumludur) — çevirinin **kendi** `apiUrl` / `apiKey` / `model` değerlerini ve bir `enable_thinking` bayrağı kullanabilmesi için genişletilmiştir. Değişiklik **geriye dönük olarak uyumludur**; böylece video özeti değişmeden çalışmaya devam eder.
5. **Ara değerli cümleler** `uiTxP(template, args)` kullanır: `{0}`/`{1}` yer tutucuları içeren bütün bir cümle, tek bir kararlı anahtar olarak çevrilir (istemin istediği üzere model yer tutucuları korur), ardından değerler geri yerleştirilir — böylece `"共 {0} 条"` tarzı diziler, dinamik kısımları bozmadan çevrilir.
6. **Dil tablosu** (`app_language.dart`): her `AppLanguage`; bir görünen öz ad, yazı sistemi/bölge kurallarını kodlayan bir `toModel` istem dizesi ve bilibili'nin resmî envanterinin kapsayıp kapsamadığına dair bir bayrak taşır. Yazı sistemi kuralları (Basitleştirilmiş ve Geleneksel, ayrıca lehçe tutarlılığı yönergeleri) modele yalnızca istem üzerinden ulaşır ve istemcideki kararlı bir normalleştirme geçişi, sonradan yolundan çıkmış karakterleri düzeltir.
7. **Yorumlar** `uiTxComment(text, id)` üzerinden geçer; `@ / [emoji] / #topic# / link` bozulmamış belirteçler olarak tutulur; bağlantı taşıyan zengin metin aralıkları, bağlantı tanıyıcı korunarak çevrilir ve yorum başına bir kimlik kümesi Orijinal ⇄ Çeviri düğmesini yönlendirir.
8. **Danmaku** (`danmaku/view.dart`): düğmesi açıkken, bir konum dinleyicisi `[oynatma konumu, oynatma konumu + 15s]` aralığını saniye saniye dolaşır ve her danmakunun içeriğinde `uiTx()`'i ısıtır; böylece ögeler ekrana ulaşmadan önce çevrilir. Etkinleştirmek tuvali temizler ve yeniden çizer.
9. **Depolama anahtarları**: `uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`. **Ayarlar arayüzü**: yapay zekâ video özeti ve yapay zekâ çevirisi için bağımsız bloklar içeren, birinci düzey tek bir "AI özellikleri" sayfası (`lib/pages/setting/ui_translate/`).

**Dünya çapında CDN (`VideoUtils.getCdnUrl`).** Akış URL'leri imzalıdır ve bir URL'nin ana makine adını yeniden yazmak, URL'nin 403 ile reddedilmesine yol açar — dolayısıyla oynatma asla ana makine adını yeniden yazmaz. PiliBabel, bilibili'nin istemcinin IP'sine verdiği coğrafi yönlendirmeli URL'yi döndürür; aday listesi zaten bir yurt dışı kenar düğümü (`*.akamaized.net`, `mirror(cos|ali|hw)ov`, `cn-hk-eq-bcache`) içeriyorsa o tercih edilir. Bir ana makine değişiminin güvenli olduğu indirmeler ayrıca küresel Akamai kenar düğümünü tercih eder ve bir hat takıldığında ya da sürdürme isteği reddedildiğinde bir sonraki imzalı adaya geçer. Ham `/v/resource` P2P bağlantıları, 404'lerden kaçınmak için hâlâ mevcut aktarma hizmetine geri düşer.

**Tasarım takasları / bilinen sınırlar.** Diziler kaynaklara ayrılmak yerine yerinde sarmalandığından, `Text` olmayan birkaç dize parametresi ve bazı zengin metin aralıkları hâlâ kademeli olarak doldurulmaktadır. **Mantık anahtarı** olarak kullanılan diziler (`==` ile karşılaştırılanlar, `简介` gibi sekme adları olarak kullanılanlar veya anahtar sözcüklerde kullanılan sabit liste etiketleri) davranışı bozmamak için bilinçli olarak **genel olarak sarılmaz**. Danmaku çevirisi, kayan bir tuvalde elden gelenin en iyisidir — son derece yoğun danmakularda, çeviri gelmeden önce özgünü kısaca görebilirsiniz. Çevirinin ağa ihtiyacı vardır; ağ yokken Çince olmayan hedefler basitçe etkili olmaz. Yerleşik uç nokta, bilibili'nin işlettiği ücretsiz bir herkese açık hizmettir — hiçbir zaman hız sınırına takılır ya da kullanılamaz hâle gelirse uygulama size bunu bildirir ve kendi API'nize geçebilirsiniz.

## Derleme ve doğrulama

Uygulama; `lib/scripts/patch.ps1` ve `lib/scripts/build.ps1` aracılığıyla yamalanmış bir Flutter SDK artı yamalanmış `material_ui` / `cupertino_ui` paketleriyle derlenir (tam olarak PiliNara / PiliPlus gibi). GitHub Actions her itişte bir **hata ayıklama APK**'sı üretir (`.github/workflows/ui-translate-debug.yml`) ve **bir `v*` etiketi yayımlamak, Android, Windows ve Linux yapıtlarını otomatik olarak derler ve yayınlar** (`.github/workflows/release.yml`, `win_x64.yml`, `linux_x64.yml`).

<br/>

## Platformlar
- [x] Android
- [ ] iOS
- [ ] Pad
- [x] Windows
- [x] Linux

PiliBabel, Releases'ten **Android (APK), Windows ve Linux** derlemelerini sunar; iOS/Pad henüz bu fork'ta paketlenmemiştir.

<br/>

## İndir

**Releases**'ten bir derleme alın ya da depoyu klonlayın ve yerel olarak derleyin.

### Arch Linux

Paketleme için [@nlsdt](https://github.com/nlsdt)'ye teşekkürler (PiliNara tarifi PiliBabel'e aynen geçer).

```bash
sudo pacman -S pilinara      # Arch Linux CN deposu aracılığıyla
paru -S pilinara-bin         # ya da AUR aracılığıyla: pilinara-bin (önceden derlenmiş) / pilinara (kaynak koddan)
```

<br/>

## Değişiklik günlüğü: 2.6.x → 3.10.21

- **2.6.x** — ses önbelleği (video ve ses için ayrı modüller, son seçimi hatırlar, video sayfası, yalnızca ses sayfası ve ses oynatıcıda girişler; özgün biçim korunur; kalite seçilebilir) ve cihaza indirme (ayrı menü öğesi: önce video/ses, sonra kalite; klasör ayarlı değilse sistem dosya seçicisi açılır).

- **3.0.x–3.1.0** — yurt dışında ağın kendini onarması: her ana makinenin sağlığı ve birincil/yedek arasında geçiş, önbellekli DNS çözümlemesi, bağlantıları önceden ısıtma, risk denetiminden (412) sonra soğuma, bölge algılama ve elle seçim, CDN hız testinin API katmanıyla paylaşılması; oynatıcının ileri arabelleği artık video izinin bit hızına uyuyor.

- **3.2.0–3.3.3** — resmî uygulama tarzında ağ temeli: istek parmak izi (buvid/fp/session_id/env), gRPC ana makine yedeklemesi, yeniden deneme arabulucusu, ana makine başına eşzamanlı istek sınırı, soğuk başlatmada ilk akışı önceden yükleme, resmî akış olay parametreleri, yurt dışı yedekli CDN aday sırası; ikinci sayfayı önceden yükleme, sınırlı kapak ön yükleme kuyruğu, oynatma adreslerini önceden yükleme; ardından dynamics (P3) için gRPC çizimi ve düzeltmeler: ses sayfasındaki arabellek süresi derleme hatası ve yorumların ön yüklenmesindeki tür dönüşümü hatası (her yeniden deneme anında başarısız oluyordu).

- **3.3.4** — ücretli gönderiler, mini uygulamalar, konu kümeleri ve abonelikler için dynamics kartları; ana sayfanın ilk ekranında hiç kapak görünmemesi sorunu giderildi; PiliNara'daki değişiklikler alındı (durum çubuğu, süreç kapatıldıktan sonra indirmenin sürmesi, media-kit güncellemesi, Wayland'de siyah videoyu aşma, önbelleğe alırken ses kalitesi seçimi); 3.0.5'ten beri eklenen tüm arayüz metinleri için AI çeviri denetimi; bu günlük.

- **3.3.x — uzun kuyruk.** Dynamics (P3) gRPC ile işlendi ve yükleme, mini uygulama, konu kümesi ve abonelik için dinamik kartlar eklendi; ana sayfanın ilk ekranında kapakların kaybolması düzeltildi; PiliNara ile eşitleme (siyah durum çubuğu, süreç öldürüldükten sonra indirmeye devam, media-kit güncellemesi, Wayland’de siyah video için çözüm); ardından görüntü hattını doğrudan bağlantıya taşıyan bir kapanış turu (hem «kapaklar için yenilemek üzere çekmek gerekiyor» hem de geniş çaplı veri kesintisi aynı anda giderildi), veri istekleri varsayılan olarak doğrudan bağlantıya alındı, ses ve video çok bağlantılı parçalı proxy üzerinden geçirildi, sarma beklemesi 600 ms ile sınırlandı ve «tam başlığı göster» davranışı her ekranda geri getirildi.

- **3.4.0 — denetim.** Analyzer **0 hata / 0 uyarı** seviyesine indirildi, 44 dildeki README’nin tamamına AI çevirisi notu eklendi, kalan işler ve resmî uygulamaya göre bilinen davranış farkları `docs/` içine yazıldı.

- **3.5.0–3.10.21 — terminoloji, çeviri, altyazı, cila ve oynatıcı düzeltmeleri.** Sözlük **beş dilde 19 tabloya** (12 oyun ile hololive, NIJISANJI ve THE iDOLM@STER, Silver Palace, Petit Planet Honkai: Nexus Anima, Azur Promilia, 20.100’den fazla terim) çıktı ve kısa adları, çok parçalı bir adın her parçasını ve cümle içindeki terimleri çözmeyi öğrendi; her tablo için ayrı anahtar var. Ayrıca: resmî AI seslendirme izi arayüz dilini izliyor, arama sayfasındaki trend kelimeler çevrilip iki satıra alınıyor, güncelleme penceresi ham Markdown yerine düz metin olarak okunuyor ve önce çevrildiği için hiçbir zaman Çince açılmıyor, sözlük tablolarının otomatik güncelleme denetimi ve AI çevirisi açıkken görülen takılma ortadan kalktı. 3.6.3’te giren çökme (AI çevirisini açmak sayfaları boş bırakıp uygulamayı kapatabiliyordu) 3.6.4’te giderildi. 3.6.5’te gömülü bir terim artık paragrafın kalanının çevrilmesini engellemiyor, sözlük ekranı uygulamanın temasını izliyor, tablolar varsayılan olarak açık ve uygulamanın kendisi hakkında bildirdiği sürüm sürüm etiketiyle eşleşiyor. 3.6.6 adın soyadı parçalarının tam ada genişlemesini düzeltiyor, sözlük ekranını yeniden temayı izler hâle getiriyor (anahtarlar çalışıyor) ve resmî adların eski önbellek çevirilerini geçmesine izin veriyor; 3.6.7 tüm anahtarlar açıkken 14/15’te takılan sayacı ve üç tablonun yanlış gösterilen sayılarını düzeltiyor (Reverse: 1999’da tek kayıt bile gömülü değildi). 3.6.8 AI altyazı çevirisini ekliyor: Çince altyazılar bağlamı gözeten parçalar hâlinde çevriliyor; gerçek zamanlı arabellekleme, iz başına yönetim, çevrimdışı Vietnamca sözlük ve isteğe bağlı proxy yönlendirmesi var ([saukhoai](https://github.com/saukhoai) tarafından [PR #2](https://github.com/SiqYin/PiliBabel/pull/2) ile katkı). 3.6.9 altyazı düğmesinin boyutunu düzenliyor, sistem dilini algılayan ilk açılış otomatik kurulumunu ekliyor, oynatıcı çubuğundaki bölüm bilgisini çeviriyor, ses izi seçimini dil değişimine uyduruyor ve çevrilmemiş bildirimleri düzeltiyor. 3.7.0 oynatıcı çubuğuna HiRes ses rozeti ekliyor, ses oynatıcısındaki atlama ve yeniden giriş hatalarını gideriyor, ses izinin kaybını otomatik algılayıp kayıpsız geri yüklüyor ve atlama sırasında video ilerleme çubuğunun titremesini gideriyor. 3.7.1 kapak üzerindeki altyazı düğmesini kapak çevirisi düğmesiyle aynı boyutta sade bir simgeye indirip tam üstüne yerleştirir, ilk açılışta iki düğmeyi bir kez açıklar, video açılır açılmaz altyazıları önceden çevirmeye başlar ve «altyazı yok / giriş yapılmadı» durumunu artık hata saymaz. 3.7.2 altyazı çevirisinin hiçbir zaman tamamlanamamasına yol açan hatayı düzeltir: özgünle aynı olan her satırı reddetmek yerine artık tüm blok denetlenir (Çin dil ailesi hariç tutulur), toplu istek başarısız olunca satır satır çeviriye dönülür, bozuk zaman işaretleri atılır, ilerlemeyen iş gerçek nedeni belirtilerek sonlandırılır, başarı ve başarısızlık bildirilir; «giriş yapılmadı» gibi iletiler de çevrilir. 3.7.3 altyazı zincirinin tamamını gözden geçirir: anime artık arka plan görevi ile oynatıcı arasında aynı kimlik anahtarını paylaşıyor, böylece tamamlanan çeviri gerçekten bulunuyor ve «çeviriyi sil» gerçekten siliyor; iki kez dokunmak artık başarıyı hataya çevirmiyor; indirilen izler tam hedef dil kodunu taşıyor, bu yüzden basitleştirilmiş, geleneksel Çince, Kantonca ve Wu arasında geçiş yanlış yazıyı takmıyor; sırasız zaman kodları önce sıralanıyor, boş iz artık başarılı indirme sayılmıyor, Japonca ve Korece artık çevrilmemiş sayılmıyor, çok parçalı durum üzerine yazılmak yerine birleştiriliyor ve tüm altyazı bildirimleri önceden hazırlanıyor. 3.7.4 sonsuza dek dönebilen altyazı önbellek düğmesini düzeltir: toplu işler artık her zaman biter (altyazısız bir bölüm artık tüm seti durdurmaz), farklı girişlerden açılan aynı bölüm artık iki kez çevrilmez ya da kaybolmaz, tamamlanma ve hata bildirimleri her zaman ulaşır, Vietnamca parça adları önce Çince olarak yanıp sönmüyor, altyazı indirmeleri v2 adresini de dener ve bozuk bir çeviri asla çevrimdışı videolara kopyalanmaz. 3.7.5 danmaku çevirisini gerçekten çalışır hale getirir: bütün segmentler önceden toplu çevrilir, böylece yorumlar ekrana zaten çevrilmiş gelir; çeviri kuyruğu yeni yenilenen başlıkları önceden ısıtılmış metinlerin arkasında aç bırakmaz; kapak düğmesinin ilerleme halkası dolduğu anda onay işaretine dönüşür ve yüklenirken daha okunaklıdır; yalnızca dil etiketi taşıyan eski çeviri izleri yeniden çevirmek yerine geri alınır; release-notes arşivi yeniden eksiksizdir. 3.7.6 kapak düğmelerinin iki ilerleme halkasını birleştirir: artık ikisi de 17 piksellik, belirli ilerleme gösteren aynı halkayı kullanıyor; halka sonsuza dek dönmek yerine saat yönünde sıfırdan doluyor. Ayrıca toplu (koleksiyon / çok bölümlü) görevlerin seçilen bölümün durum anahtarıyla çakışmasına yol açan hata da giderildi: artık o bölüm gerçekten çeviriye başlıyor ve toplu görev tamamlanabiliyor. 3.7.7 kapak düğmelerini üçlü bir sütuna dönüştürür — danmaku, altyazı ve kapak çevirisi: her düğme durgun halde küçük, yüklerken büyür ve bitince yeşil onay işaretiyle küçülür, biri büyüdüğünde sütun yumuşakça yer açar; kapak halkası artık gerçek indirme ilerlemesini gösterir; danmaku ön-çevirisi kendi düğmesini alır, tek dokunuşta tüm bölümleri önceden çekip toplu çevirir; ve yükleyici adları her zaman sözlükteki tam biçimi kullanırken başlıklar ve yorumlar kısa biçimi korur — スターレイル ayrıca kendi bağımsız kısa biçimi スタレ'yi kazanır. 3.7.8 ivmeyi sürdürüyor: ilk açılış tanıtımı artık üç kapak düğmesini de açıklıyor (danmaku, altyazı ve çeviri); video açmak danmaku ön-çevirisini altyazıyla birlikte otomatik başlatıyor; danmaku ön-çevirisi, altyazıyı anlık kılan aynı eşzamanlı işçi havuzuna geçti; ve kapak tanıma istekleri tıklama sırasına göre sıraya alınıp ağ geçidi zaman aşımlarında otomatik yeniden deneniyor — arka arkaya birden çok kapağa dokunmak artık ilkleri bozmuyor, 504'ler kendini onarıyor. 3.7.9 sağdan-sola arayüz aynalaması ekler: arayüz dili sağdan sola yazılıyorsa (Arapça, İbranice, Uygurca ve diğer Arap/İbrani yazı varyantları), gezinme, listeler, hizalama ve boşluklar otomatik aynalanır; görseller ve video içeriği asla çevrilmez — oynatıcı zaman çizelgesi soldan-sağa kalır. Kapak çeviri düğmeleri sütunu ve rozetler de okuma yönüne göre taraf değiştirir. 3.7.10 sağdan-sola arayüz aynalaması ekler: arayüz dili sağdan sola yazılıyorsa (Arapça, İbranice, Uygurca ve diğer Arap/İbrani yazı varyantları), gezinme, listeler, hizalama ve boşluklar otomatik aynalanır; görseller ve video içeriği asla çevrilmez — oynatıcı zaman çizelgesi soldan-sağa kalır. Kapak çeviri düğmeleri sütunu ve rozetler de okuma yönüne göre taraf değiştirir. 3.7.11 kapaktaki üç düğmeyi dikey yerine yatay diziyor — kapak çevirisi köşede sabit, sonra altyazı, sonra danmaku — büyüme/geri dönme animasyonu ve yer açma uyumu artık sıra boyunca; RTL aynalaması okuma yönünü izliyor. 3.7.12 üç kapak düğmesine iptal/geri al ekler: yüklenirken düğmeye tekrar dokunmak görevi durdurur, önbelleğe aldığı her şeyi siler ve düğmeyi durgun haline döndürür; tamamlanmış (yeşil onaylı) olan da geri alınabilir ve önbelleği temizlenir — başarılı bir iş bile her zaman geri çekilebilir. 3.7.12→3.8.0: danmaku kendi yerinde çeviriye geçiyor — görünürken çeviri hazır değildiyse, arka planda çeviri geldiği anda metin otomatik değişiyor, oynatma yeniden başlatılmadan. Kapaktaki üç düğme artık yatay sırada (kapak, altyazı, danmaku), ilk açılış tanıtımı bunları soldan sağa tanımlıyor ve yerinde değişimi desteklemek için canvas_danmaku işleyicisi depoya alındı. 3.7.12→3.8.1 3.7 dönemini kapatıyor: altyazı uçtan uca sağlamlaştırıldı, danmaku ön-çevrildi ve yerinde değiştiriliyor, kapak tanıma iptal/geri al destekli, RTL aynalaması akıcı flip geçişli — ve tüm diller artık öz adı veya İngilizce adıyla bulunuyor (Uygurca dahil). 3.8.2 yön değiştirmeyi güvenli, aramayı akıcı hale getiriyor: aynalamayı açarkenki flip geçişi artık ekranı karartmıyor — görünüm kenara döner, orada yön değiştirir ve yeniden açılır; gezgini iki kez bağlayan eski yöntem kaldırıldı. Dil seçici ayrıca yapıştırılan metindeki görünmez denetim karakterlerini temizler, arama kutusunun yönünü yazdıklarınıza uyarlar ve sonuçları gerçek zamanlı günceller — Enter gerekmez. 3.8.3 boşalmış olan marka simgesini yerine koyuyor: dinamiklerdeki «tüm yükleyiciler» avatarsı ve kayıt panelindeki logo yeniden gerçek renkli logoyu gösteriyor — eski kontur grafiği tam-yüzey gradyan grafikle değiştirilirken geride kalan tek renkli disk yerine. 3.8.4 saukhoai'nin katkıda bulunduğu sağlamlaştırmayı birleştiriyor: bir çeviri proxy rotası bekleme artık 60 saniyede zaman aşımına uğrayıyor ve terk edilen bekleyenler serbest bırakılan yuvayı çalamıyor; yeni bir anahtar (varsayılan olarak açık), gerçek zamanlı altyazı tamponu geride kalınca oynatmanın duraklatılıp duraklatılamayacağına karar veriyor ve bir altyazı işi vazgeçtiğinde oynatma her zaman devam ediyor; on bir daha sabit UI etiketi çevrimdışı Vietnamca çeviri kazandı. 3.8.5 altyazı çevirisini oynatmanın gerçekten başladığı zaman damgasından başlatır: uzun bir videoyu sürdürürken artık önceki her şeyin çevrilmesini beklemek gerekmez, 0:00'dan başlatmak ise eskisi gibi kalır. 3.8.6 oynatıcı çubuğundaki HiRes rozetini nihayet gerçekten görünür kılar: eskiden tepkisel bir blok içinde sıradan bir alan okuyordu, GetX bunu doğrudan reddeder, bu yüzden 3.7.0'dan beri hiç oluşturulmamıştı; artık segment bilgisinin solunda duruyor, videoda HiRes parça yoksa gizleniyor, HiRes ses çalarken yanıyor ve dokunarak HiRes ile en iyi HiRes olmayan parça arasında geçiş yapılabiliyor. 3.8.7 — Tâi-gí. 3.8.8 dil arama kutusunu düzeltiyor — liste artık yazarken anında süzülüyor, Enter'a basmaya gerek yok — ayrıca bir video açıldığında altyazı ve danmaku otomatik çevirisini kontrol etmek için iki anahtar ekliyor (ikisi de varsayılan olarak açık). 3.8.9 iki otomatik çeviri anahtarını tamamlıyor (kapatınca tüm otomatik altyazı ve danmaku çevirileri gerçekten duruyor), çeviri önbelleğini dile göre ayırıyor ve danmaku çevirisini hızlandırıyor. (3.8.10, 3.8.11, 3.8.12) (3.8.10, 3.8.11, 3.8.12, 3.8.13) 3.8.12 / 3.8.13 / 3.8.14 / 3.9.0 / 3.9.1 sürümünde PiliNara özellikleri aktarıldı: `#tag` araması, kenar çubuğu etiketlerini gizleme, tekerlekle ses, av numarası, jumpscare bölümleri, basılı tutarak sürekli geri sarma, video döndürme, SuperChat saydamlığı, AI sohbetini durdurma ve bölüm paneli. **3.9.2 / 3.9.3** yerleşik sözlüğü 11.742'den 19.482 kayda çıkarıyor (Genshin 5.788, Star Rail 2.823, ZZZ 1.815, Wuthering Waves 1.443), 15 tablonun tamamına oyun adı ekliyor (异环 Japoncada artık NTE) ve her yeni tabloya uzun/kısa biçim ayrımı getiriyor. 3.9.4 ses oynatıcısındaki indirme simgesine vaat ettiği işi yaptırır: önceden uygulama içi önbelleği açıyordu; o da uygulamanın kendi deposuna yazdığı için kendi klasörlerinizde bir şey görünmüyordu. Artık sesi seçtiğiniz indirme klasörüne kaydediyor; eski önbellek girdisi ⋮ menüsünde kalıyor ve ikisinin de altında dosyanın nereye gideceği yazıyor. 3.9.5 tüm arama kutularını hem basitleştirilmiş hem de geleneksel Çince ile uyumlu hale getirir: arama terimleri otomatik olarak iki yazı biçiminde de aranır ve sonuçlar birleştirilir (發/髮 ve 幹/乾 gibi çok adaylı karakterlerin yedek biçimleri dahil). AI anahtar kelime çevirisini hâlâ atlayan arama kutuları — canlı yayın, UP profili, yorumlar, konular, @bahsetmeler, indirme listesi, ayarlar, müzik videosu listesi — artık aynı akışa bağlandı. 3.9.6, ana ekran dışındaki tüm arama kutularının yazarken sonuç vermesini sağlar (200ms gecikme, Enter gerekmez) — geçmiş, favoriler, sonra izle, takip edilenler, indirme listesi, canlı yayın, UP profili, yorumlar, konular ve @bahsetmeler. Videonun altındaki bölüm çubuğu artık uzun başlıkları kendi bölümü içinde en fazla 3 satıra kadar sarar (sığmazsa üç nokta); yazı boyutu sabittir ve çubuk yüksekliğini ayarlar — metni okunmaz kadar küçültmek yerine. 3.9.7, uygulama dili seçicinin altına «sistem dilini izle / kendi seçimimi kilitle» düğmesini ekler: varsayılan olarak uygulama artık her açılışta sistem dilini izler — seçilen dil farklıysa yönlendirmeli bir animasyon o alana kaydırır, listeyi açar ve otomatik değiştirir (o sırada sizin dokunduğunuz geçerli olur); «izle»ye dönmek hemen hizalar. «kilitle»de artık otomatik değişim yok. Yalnızca ilk kurulumda gösterilen eski yönlendirme kaldırılıp bu tek akışa birleştirildi. 3.9.8, @masktao'nun bildirdiği iki yazı tipi ayarı hatasını (#5, #6) düzeltir — bildirim için teşekkürler! Geniş pencerelerin iki sütunlu düzeninde yazı tipi sayfasında Sıfırla/Uygula düğmeleri hiç yoktu ve değişiklikler yeniden başlatınca sessizce geri dönüyordu — aynı çift artık gömülü sayfanın altında (ve Uygula artık tüm ayarlar sayfasını kapatmıyor); ayar araması, eskiden tamamen eksik olan sayfa düzeyi girdileri (yazı tipi, AI çevirisi, tema, WebDAV, Hakkında) artık dizine ekliyor. 3.9.9 yalnızca dinleme sayfasını videodan tamamen bağımsız hâle getirir: sayfa kendi ses akışını çeker ve ses hazır olur olmaz çalar; videonun bekleyen akış isteği, altyazı işleri ve takılı oynatıcısı sayfaya girildiği anda bırakılır — yüklenmeyen video artık sesi peşinden sürüklemez. Hat yanıt vermezse sıradaki aday adres denenir, ardından akış yeniden istenir; iki donmuş 00:00 yerine «Ses yükleniyor» görünür. 3.9.10 oynatıcının sabit 10 olan süre görünümünü 12'ye çıkarır ve «Ayarlar → Yazı Tipi → Yazı Boyutu» ayarına uymasını sağlar (önceden bunu değiştirmek hiçbir etki yaratmıyordu). Ayrıca başlık çubuğu gizli pencereler yeniden sürüklenebilir: üstteki saydam şerit pencereyi taşır (çift tıklama büyütür/geri yükler) ve uygulama içi tam ekranda ya da masaüstü PiP'te görüntünün kendisini sürükleyerek pencereyi taşıyabilirsiniz. Bildirim için @masktao'ya teşekkürler (#7, #8). 3.10.0, upstream PiliPlus 2.2.1 / PiliNara'dan birçok özelliği eşitler: duraklatma bildirimli danmaku filtresi açma/kapama, önbelleğe alınmış videolar için danmaku yoğunluğu, yorumcu adı anahtar kelime filtresi, ters makale listeleri, dizili yorumlar, çevrimdışı ses seviyesi normalizasyonu, canlı izleme trace'i ve otomatik takma ile fan madalyası yönetim sayfası. Ayrıca kalite değişiminden sonra indirme kuyruğu, anonim buvid alma, boş DASH akışlarında çökme, makale/dinamik gezinme ve indirme girdilerinde eksik ses verisi sorunlarını düzeltir. 3.10.1 tam ekran oynatıcı düzen editörü (kontrolleri başlık/eylemler/alt/sol/sağ arasında sürükleme, gizleme ve yönelime göre geri yükleme), video sayfasında sürüklenebilir bölme oranı ve «Sayfa oranı» girişi ekler, dikey editörün güvenli alan ve önizleme boyutunu düzeltir, macOS çift tık tam ekranı onay sonrasına erteler, indirme paneli UI ve dynamic fold_action son dokunuşlarını upstream’den eşitler. 3.10.2 «Ana Sayfa → Mesajlar → Alınan beğeniler» sayfasındaki arayüz çevirisini düzeltir: En son/Tümü başlıkları, «danmaku/yorum/video mu beğenildi», beğenenin takma adı, yorum/danmaku içeriğim ve video başlığı ile «Beğeni ayrıntıları» sayfasındaki ilgili metinler artık çevriliyor. 3.10.3, upstream eşitlemesini tamamlar: girinti, daralt/genişlet ve daraltılabilir yorum listesiyle tam dizili yorumlar, ters makale içeriği, yeni proto alanları (ReplyInfo/HotReplyInfo/HotspotCard/FoldCard), birleşik makale gezinme, main ESC geri maybePop ile, canlı ayarlarında danmaku filtre yönetim kartı, live-trace başlat/durdur hizmeti ve live_dm_block → live_info_by_user model geçişi. 3.10.4 canlı oda denetleyicisini on bir mixin modülüne böler (davranış değişmeden yapısal yeniden düzenleme, yaklaşık 1330→554 satır) ve yeni eklenen uygulama içi UI metinlerini AI çeviri hattına bağlar. 3.10.5 tam ekran oynatıcı düzenine, geçerli bölümün danmaku sayısını başlıkta gösteren bir 'danmaku sayısı' denetimi ekler. 3.10.6, oynatma hızının bir kez değiştirildikten sonra tekrar değiştirilememesini ve tüm hız testlerinin başarısız olduğu, seçilen CDN'in isteğe bağlı oynatmada yok sayıldığı CDN listesini (takılma) düzeltir. Bildirdiği için @masktao'ya teşekkürler. 3.10.7 ana sayfa öneri video kartlarının başlığını en fazla iki satırla sınırlar ve düzeni web gibi daha kompakt yapar. Bildirdiği için @masktao'ya teşekkürler. 3.10.8 ilgili video kenar çubuğunu tek sütuna döndürür ve 'tam başlığı göster' seçeneğini düzeltir (varsayılan iki satır, etkinleştirildiğinde tam). Bildirdiği için @masktao'ya teşekkürler. 3.10.9 sistem başlık çubuğu gizliyken sol gezinme çubuğunun altına bir 'pencereyi kapat' düğmesi ekler. Öneri için @masktao'ya teşekkürler. 3.10.10 ayarlar yedekleme dosyasının adını pilibabel_settings olarak değiştirir (artık piliplus değil) ve eski yedeklerin geri yüklenmesini korur. Bildirdiği için @masktao'ya teşekkürler. 3.10.11 'tam başlığı göster' varsayılanını hedef dile göre ayarlar: Çince (basitleştirilmiş/geleneksel), Kantonca, Wu (basitleştirilmiş/geleneksel) ve Tayvan Hokkeni kapalı (en fazla iki satır), diğer diller (Tâi-gí dahil) açık; düğme her zaman elle değiştirilebilir. Bildirdiği için @masktao'ya teşekkürler. 3.10.12 AI çevirisinin hedef dili değiştirildikten sonra çevirinin durmasını düzeltir (önceden yalnızca yeniden başlatma çözüyordu) ve üç boş sözlük ekler: Silver Palace, Petit Planet, Honkai: Nexus Anima. 3.10.13, 18 sözlük tablosunun tamamını oyunların en yeni sürümlerine günceller (Star Rail 4.7, ZZZ 3.3, Arknights 2.7.91, Genshin için HoYoWiki verileri yeniden alındı, Wuthering Waves 4.0'a kadar) — 19.482 → 19.876 kayıt — ve boş gelen üç tabloyu doldurur: Silver Palace (21), Petit Planet (25) ve Honkai: Nexus Anima (105). 3.10.14 gerçek zamanlı altyazı yetersizken otomatik duraklatmanın devam eşiğini ayarlanabilir yapar (5–120 sn, varsayılan 15); kaydırıcı, sayı girişi ve canlı saniye gösterimi ekler; 'tam çeviriye kadar bekle' kapatılsa da tekrarlayan duraklamaları düzeltir. Bildirdiği için @masktao'ya teşekkürler. 3.10.15 oturum açılmadığında yerel izleme geçmişi ekler (varsayılan 200 kayıt, ayarlanabilir sınır, filtre, arama ve kaldığı yerden devam) ve kademeli kayan pencere parçalama ile son saniye korumasıyla MediaProxy sonundaki takılmaları düzeltir. PR #16 ve PR #17 için @mklm1525'e teşekkürler. 3.10.16, 5 dilli Azur Promilia sözlük tablosunu (263 kayıt), soldan sağa yatay Geleneksel Moğolca README (README.mn-Mong.md) ve uygulama içi çeviri hedefini (mn-Mong) ekler; sistem yazı tiplerine bağımlı olmadan net görünüm için Noto Sans Mongolian (~328 KB, SIL OFL 1.1) gömülü olarak gelir. 3.10.17 yerleşik Geleneksel Moğolca (mn-Mong) çevirisini tek bir hızlı Kiril Moğolca (mn) isteği ve MIT lisanslı @gege-mn/gege-converter'ın saf Dart çevrimdışı dönüştürücüsü (~345 KB sözlük, 87 çevrimdışı arayüz metni, dil seçicide mavi not ve 3.10.16 önbellek onarımı) üzerine kurar; ayrıca Noto Sans Mongolian'ı yalnızca Moğolca gliflere indirgeyerek (~328 KB) ve enableCustomDanmakuFont varsayılanını true yaparak danmaku, altyazı ve arayüzde LXGW WenKai ile seçili yazı tiplerinin ezilmesini düzeltir. 3.10.18 relaxes realtime-subtitle playback gating: playback resumes as soon as the subtitle chunk at the current position is translated (it no longer waits for the whole video), and the buffer setting now controls how many seconds of subtitles are prefetched ahead. Thanks to @masktao for reporting. 3.10.19 fixes Traditional Mongolian (mn-Mong) layout and numerals: reduced line height so 4-line titles and multi-line buttons are no longer clipped or overflowing, and transliterates Arabic digits and Western punctuation in translations to Traditional Mongolian script digits/punctuation. Thanks to @masktao for reporting. 3.10.18~3.10.19 added the Traditional Mongolian option. 3.10.20 saves video covers at their original resolution by stripping Bilibili's @resize/format suffix, so a saved cover is always the full-quality original image. 3.10.21 fixes the fallback when opening external links: if the matching app is missing (e.g. Google Maps), it now opens the web page in the browser with a clear message instead of dumping the raw exception.

## Devralınan özellik günlüğü (PiliNara / PiliPlus)

Aşağıdaki her şey PiliNara'dan (ve dolaylı olarak PiliPlus'tan) devralınmıştır; PiliBabel üstüne yapay zekâ çeviri katmanını ekler.

**Arayüz ve platform uyarlama**
- [x] Uygulama, platform başına yeniden adlandırılır, böylece birden çok istemci yan yana var olabilir (PiliBabel, PiliNara ile birlikte kurulur)
- [x] Xiaomi HyperOS mini penceresi altında Flutter işleme düzeltildi ([#161086](https://github.com/flutter/flutter/issues/161086), [venera#467](https://github.com/venera-app/venera/pull/467) aracılığıyla); Android'de öngörülü geri animasyonu
- [x] Özelleştirilebilir "Benim" kart sırası/sayısı; geçmiş kartı önizlemesi ve "sonra izle" bölümleri
- [x] Yapılandırılabilir tetikleme genişliğiyle otomatik kenar çubuğu değiştirme; uzun basma / sağ tıklamadan görüntü kopyalama; geniş kapsamlı MD3E tarzı yenileme

**Yazı tipi sistemi** — içerik karmasıyla tekilleştirilen birleşik bir içe aktarma havuzu, aynı havuza birleştirilen danmaku yazı tipleri, ttc destekli `loadFontFromList` ve yalnızca-ASCII karmalı aile adları.

**Oynatma, mini pencere ve kalite** — uygulama içi mini pencere (sürükleme, boyutlandırma, SponsorBlock atlama, otomatik sistem resim-içi-penceresi, canlı kurtarma çubuğu), eşzamanlı ses oynatma, %200'e varan uygulama içi ses seviyesi, gecikme testiyle özel video CDN etki alanı ve bölgesel düğüm seçimi, ayrı yarı/tam ekran varsayılan kalitesi, yukarı kaydırma hız kilidi, tablet klavye denetimi, canlı SuperChat zaman damgaları, hayran-yakınlığı için canlı nabız.

**Altyazılar, yapay zekâ ve çevrimdışı** — bağımsız ikincil altyazı biçimlendirmesiyle iki dilli altyazılar, yapay zekâ altyazı analizi (özel OpenAI uyumlu uç nokta, zaman damgasına atlama, şablonlar, kalıcı konuşmalar, altyazı yokken yumuşak geri düşüş), WEBVTT/SRT dışa aktarma, klasör yönetimi ve üst veri kalıcılığıyla çevrimdışı önbellek çift görünümü, indirmeleri herkese açık İndirilenler klasörüne dışa aktarma (Android).

**Danmaku ve engelleme** — geliştirilmiş birleştirilmiş danmaku ölçekleme ([Pakku.js](https://github.com/xmcp/pakku.js) tarzı), içe/dışa aktarma destekli liste tabanlı görsel regex engelleme, SponsorBlock bölüme-atlamayı-atlama, Gauss çekirdekli yüksek enerji ilerleme çubuğu.

**Öneri / dinamik / yorum filtreleme** — başlık/UP/kanal anahtar sözcükleri, süre, oynatma sayısı, beğeni oranı, takip edilen UP muafiyeti, yetkisiz/yalnızca-ücretli filtreleme, paylaşılan beyaz liste, ticari/yetkisiz dinamikler, UP'un kendi yorumu ve sabitlenmiş yorum muafiyetleri, App+Web birleştirilmiş akış modu.

**Dinamikler, arama ve kullanıcı bilgisi** — UP'ler için özel notlar, 13 ad yuvasında notun-takma-adın-yerini-alması, bağımsız iç içe yorum sıralaması, yerel anahtar sözcük arama filtresi, b23.tv kısa bağlantı atlama, yalnızca-ücretli rozeti, öneri-nedenini-gizleme düğmesi, coin XP görünümü.

**Canlı yayın geliştirmeleri** — hayran madalyası takma paneli, HLS'yi tercih eden DLNA yayın, SuperChat zaman gösterimi, kurtarma için mini pencere alt denetim çubuğu.

**Sistem entegrasyonu ve masaüstü** — Windows SMTC, Linux MPRIS (`audio_service_mpris`), yeniden inşa edilmiş ses-odak yönetimi.

<details>
<summary>Tam özgün özellik/denetim listesi (birebir, PiliNara'dan — genişletmek için tıklayın)</summary>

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

## Sorumluluk Reddi

PiliBabel kişisel, ilgiye dayalı bir projedir ve **yalnızca öğrenme ve test amacıyla** sağlanmıştır; lütfen indirdikten sonra **24 saat** içinde silin.

- PiliBabel **gayri resmî bir üçüncü taraf** istemcidir ve **bilibili ile bağlantılı değildir, onun tarafından onaylanmamıştır veya desteklenmemiştir**.
- Tüm API'ler resmî herkese açık uç noktalardan toplanmıştır; **kırılmış, aşırı yetkili veya ödeme duvarını atlayan hiçbir içerik** sağlanmaz.
- **Yapay zekâ çevirisi üçüncü taraf bir model uç noktasında çalışır.** Varsayılan olarak bu, bilibili'nin kendi ücretsiz herkese açık Index-Translate hizmetidir; kendi API'nize geçerseniz, bu yapılandırdığınız uç noktadır. Çeviri kalitesi ve uygunluk, kullanıcının ve seçilen model sağlayıcısının sorumluluğundadır; bu proje **model veya API anahtarı barındırmaz**.
- Telif hakkına ve bilibili'nin Hizmet Şartlarına saygı gösterin. Sorumlu bir şekilde kullanın.

Açık kaynak alanlarındaki adanmışlıkları için özgün ve yukarı akış yazarlarına saygıyla:
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — PiliBabel'in doğrudan üst projesi
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — yerleşik motorun çağırdığı açık kaynak çeviri model ailesi

Herhangi bir içerik haklarınızı ihlal ediyorsa, lütfen kaldırılması için bizimle iletişime geçin.

<br/>

## Lisans

PiliBabel, **GNU Genel Kamu Lisansı v3.0 (GPL-3.0)** altında lisanslanmıştır — PiliNara, PiliPlus ve PiliPala ile aynı lisans. Türetilmiş bir çalışma olduğu için **PiliBabel de GPL-3.0 altında dağıtılmalıdır**: aynı lisansı, telif hakkı bildirimlerini ve bu lisans metnini korumanız şartıyla onu kullanmak, incelemek, paylaşmak ve değiştirmekte özgürsünüz. Bakınız: [`LICENSE`](./LICENSE).

Üçüncü taraf bileşenler (Flutter paketleri, [`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect), [`media-kit`](https://github.com/media-kit/media-kit), [`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer), [`dio`](https://pub.dev/packages/dio) vb.) kendi lisansları altında kalır.

Uygulamayla birlikte gelen **LXGW WenKai** yazı tipi, ayrı olarak **SIL Open Font License 1.1** altında lisanslanmıştır; lisans metni uygulamanın içinde `assets/fonts/LXGWWenKai-OFL.txt` olarak yer alır.

<br/>

## Teşekkürler

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — bilibili'nin açık kaynak çeviri model ailesi ve yerleşik motorun arkasındaki ücretsiz herkese açık uç nokta
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) (霞鹜文楷) — uygulamayla birlikte gelen açık kaynak Çince yazı tipi, SIL Open Font License 1.1 altında
- ve dahası
- bilibili'nin resmî "AI arayüz çevirisi" özelliğinden ilham alınmıştır.
<br/>

---

> **Belge dili hakkında not.** Bu README ve çevirileri AI çeviri araçlarının yardımıyla yazılır ve sürdürülür; bir ifade tutarsız görünüyorsa İngilizce sürüm esas alınır.
