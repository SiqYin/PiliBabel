> **Tuyên bố:** việc phân phối các gói cài đặt PiliBabel mà không có sự cho phép là hành vi xâm phạm quyền. Vui lòng chỉ tải xuống từ kênh chính thức [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Toàn văn: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <p><sub><i>Biểu trưng: Tháp Babel xoắn ốc trừu tượng và tiên phong — năm vầng lưỡi liềm trắng vót sắc vươn lên theo nhịp điệu, tượng trưng cho đa ngôn ngữ hội tụ vượt qua mọi rào cản.</i></sub></p>
    <h1>PiliBabel</h1>
    <p><b>Ứng dụng khách Bilibili của bên thứ ba, có dịch bằng AI.</b></p>
    <p>Babel — phá bỏ bức tường ngôn ngữ, để ai cũng được thưởng thức bilibili bằng tiếng của mình.</p>
    <p>Hợp nhất 151 ngôn ngữ được bilibili chính thức hỗ trợ với 7 ngôn ngữ nữa mà nó chưa bao phủ — tiếng Trung phồn thể, tiếng Ngô giản thể và phồn thể, tiếng Hokkien Đài Loan, và tiếng Choang, Tâi-gí — thành một danh sách.</p>
    <p>Dịch hoạt động ngay sau khi cài, trên mô hình miễn phí của bilibili — không cần khóa API.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <b>Tiếng Việt</b> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_en_home.jpg" width="32%" alt="Trang chủ" />
    <img src="assets/screenshots/readme_en_dynamics.jpg" width="32%" alt="Động thái" />
    <img src="assets/screenshots/readme_en_mine.jpg" width="32%" alt="Của tôi" />
</div>

<br/>

> **Tuyên bố miễn trách.** PiliBabel là ứng dụng **không chính thức, mã nguồn mở, của bên thứ ba**. Nó **không liên kết, không được xác nhận và không được tài trợ bởi** bilibili / bilibili Inc. Mọi API đều lấy từ các điểm truy cập công khai chính thức; **không mở khóa hay bẻ khóa bất kỳ nội dung trả phí nào**. Vui lòng đọc trọn hai mục [Tuyên bố miễn trách](#tuyên-bố-miễn-trách) và [Giấy phép](#giấy-phép).

## PiliBabel là gì?

PiliBabel là một **bản fork độc lập của bên thứ ba, dựng trên [PiliNara](https://github.com/Starfallan/PiliNara)**, và thừa hưởng mọi thứ mà PiliNara thừa hưởng:

```
bilibili (API công khai chính thức)
        ▲
   PiliPala / PiliPalaX        — dự án gốc
        ▲
   PiliPlus                    — bản fork đang phát triển
        ▲
   PiliNara                    — bản fork của PiliPlus (chỉnh sửa cá nhân)
        ▲
   PiliBabel  ← bạn đang ở đây   — bản fork của PiliNara
```

PiliBabel giữ **toàn bộ tính năng của PiliNara / PiliPlus** (xem [danh sách tính năng kế thừa](#danh-sách-tính-năng-kế-thừa-từ-pilinara--piliplus) ở cuối) và bổ sung **hai năng lực chủ đạo mà các ứng dụng gốc không có**:

> **Dịch giao diện và nội dung bằng AI** — toàn bộ ứng dụng (nhãn giao diện, tiêu đề video, tên chủ kênh, bình luận, động thái, bảng tin, và cả danmaku trực tiếp) hiển thị bằng ngôn ngữ **mà bạn** chọn.

Và từ phiên bản 1.0, việc đó chạy **ngay sau khi cài**: mô hình dịch đã được **tích hợp sẵn**. bilibili đã mở mã nguồn mô hình dịch của chính mình, [Index-Translate](https://github.com/bilibili/Index-Translate), và phục vụ nó qua một điểm truy cập công khai miễn phí. PiliBabel mặc định trỏ vào đó, nên bản dịch chạy ngay khi bạn cài ứng dụng — không đăng ký, không khóa, không hóa đơn. Nếu muốn dùng mô hình của riêng mình, đường dẫn «API riêng» vẫn còn nguyên, chỉ cách một lần chạm.

> **Âm thanh tai nghe đồng bộ thật sự** — với tai nghe Bluetooth hay có dây, tiếng không còn chậm hơn hình. Ứng dụng chính thức làm được điều này; PiliNara và PiliPlus thì không, ít nhất là ở trạng thái mặc định. PiliBabel nay yêu cầu mpv dùng **AudioTrack** trước: giống ứng dụng chính thức, backend này **đo** độ trễ đầu ra âm thanh, trong khi **OpenSL ES** (mặc định cũ) chỉ **ước lượng**.

## Tính năng chính

- **Âm thanh tai nghe không còn trễ.** Trình phát mặc định dùng backend **AudioTrack** của mpv (thứ tự `audiotrack,aaudio,opensles`) thay cho **OpenSL ES**. AudioTrack báo độ trễ **đo được** — nó đọc số khung đã phát ra và mốc thời gian trình bày của thiết bị — đúng cách ứng dụng bilibili chính thức và `MediaSync` của Android giữ hình và tiếng khớp nhau. OpenSL ES chỉ **ước lượng**, nên với tai nghe Bluetooth đồng hồ âm thanh bị lệch và hình bị hiển thị sớm. Qua thử nghiệm, độ trễ gần như không còn. Có thể đổi thứ tự bất cứ lúc nào trong Cài đặt → Video → Thiết bị xuất âm thanh.

- **Dịch bằng AI, ở khắp mọi nơi.** Thanh điều hướng, thẻ video, trang chi tiết, bình luận, động thái, cùng các màn hình Của tôi / Yêu thích / Lịch sử / Tin nhắn / Tìm kiếm — một lượt quét toàn cục bao phủ **khoảng 1650 chuỗi giao diện**, cộng thêm nội dung động (tiêu đề, tên tác giả, các bộ đếm).
- **Hai engine, một công tắc.** *Tích hợp* (mặc định) dùng điểm cuối miễn phí chính thức **Index-Translate** của bilibili (mức `Auto / 2B / 9B / 35B`; `Auto` định tuyến UI trực tiếp sang `Index-Translate-2B` nhanh kèm bộ ngắt mạch và cứu hộ `2B` tức thì). *API riêng* hỗ trợ mọi điểm cuối `/chat/completions` tương thích OpenAI; tóm tắt và dịch vẫn **độc lập hoàn toàn**.
- **Một danh sách ngôn ngữ, dùng chung cho cả hai bộ máy.** Danh sách ngôn ngữ đích không chia theo bộ máy: bạn chọn bộ máy nào cũng là cùng một danh sách. Nó hợp nhất **151 ngôn ngữ** của mô hình chính thức bilibili với **7 ngôn ngữ nữa mà nó chưa bao phủ** — tiếng Trung phồn thể, tiếng Ngô giản thể và phồn thể, tiếng Hokkien Đài Loan, và tiếng Choang, Tâi-gí. Các biến thể khu vực và chữ viết được giữ thành **mục riêng** thay vì gộp lại: tiếng Ả Rập Maroc / Ai Cập / Najd / Levant mỗi loại là một lựa chọn riêng, cũng như tiếng Serbia, Uzbek và Urdu ở dạng Kirin hoặc Latinh.
- **Nói thẳng về phạm vi bao phủ.** Những ngôn ngữ nằm trong danh mục chính thức do mô hình bilibili đảm nhiệm. Vài ngôn ngữ nằm ngoài — tiếng Trung phồn thể, cùng các phương ngữ tiếng Trung và ngôn ngữ dân tộc thiểu số nêu trên mà bilibili không liệt kê — vẫn xuất hiện trong danh sách, có đánh dấu rõ, để bạn thấy ngay rằng muốn kết quả tốt hơn có thể cần mô hình của riêng bạn.
- **Dịch một lần rồi cố định.** Mỗi chuỗi gốc được dịch **đúng một lần**; kết quả lưu cục bộ và **không bao giờ dịch lại** khi bạn mở lại màn hình — cùng nguyên tắc với ứng dụng chính thức, cho bản dịch ổn định và dễ đoán.
- **Nút chuyển «Nguyên văn ⇄ Bản dịch» cho từng bình luận** (một biểu tượng nhỏ, không phải một từ). `@lượt nhắc / [biểu tượng cảm xúc] / #chủ đề# / liên kết` được giữ nguyên như các token, và **bình luận chứa siêu liên kết vẫn được dịch trong khi liên kết vẫn bấm được**.
- **Dịch danmaku** — một công tắc riêng trong hàng điều khiển góc trên bên phải trình phát, **mặc định tắt** và có bước xác nhận mà chính nội dung xác nhận cũng được dịch. Khi đã bật, danmaku phía trước vị trí phát được dịch trước theo **từng lô khoảng 15 giây** (nhảy vào giữa được xử lý đúng chỗ, không phải từ đầu), nên bản dịch thường sẵn sàng khi chúng lướt qua.
- **Công tắc chế độ suy luận** (`enable_thinking`) để cân giữa chất lượng và tốc độ, kèm hai nút **«thử dịch»** và **xóa bộ nhớ đệm** trong cài đặt.
- **Đổi ngôn ngữ nhanh**: yêu cầu theo lô với số luồng đồng thời giới hạn trên bộ nhớ đệm lâu dài; đổi ngôn ngữ sẽ dựng lại màn hình hiện tại một lần, để bạn không phải nhìn mãi vào phần chữ chưa dịch. Tắt dịch bằng AI sẽ trả toàn bộ giao diện về nguyên văn và **không gửi bất kỳ yêu cầu nào**.
- **Hướng dẫn ở lần mở đầu tiên.** Lần đầu mở ứng dụng, một hộp thoại tiếng Anh đề nghị bật dịch. Nếu đồng ý, nó bật dịch, chọn mô hình tích hợp, mở trang cài đặt AI và hỏi ngay bạn muốn ngôn ngữ nào — người dùng mới đi từ «vừa cài xong» tới «đã dịch xong» chỉ với hai lần chạm.
- **Phát được ở mọi nơi trên thế giới.** PiliBabel chọn điểm biên ở nước ngoài (global **Akamai**, `mirror*ov`, `cn-hk-eq-bcache`) mà `playurl` định tuyến theo vị trí của bilibili vốn đã cung cấp, thay vì ghim bạn vào một nút ở Trung Quốc đại lục (Alibaba Cloud / Thâm Quyến) — nên người dùng ngoài Trung Quốc đại lục không còn gặp cảnh «tiếng vẫn chạy, hình đứng im». Bạn vẫn có thể chỉ định CDN thủ công trong cài đặt.
- **Trang "Chủ đề & Màu sắc" theo phong cách Material You.** Sáng / tối / theo hệ thống được chọn từ **ba thẻ xem trước trực tiếp** — mỗi thẻ vẽ bản thu nhỏ của giao diện thật với đúng bộ màu mà chế độ đó sẽ áp dụng (thẻ "theo hệ thống" được chia theo đường chéo, sáng ở góc trên trái, tối ở góc dưới phải). Bên dưới là **màu động** (lấy từ ảnh nền hệ thống nếu thiết bị hỗ trợ), **tối tương phản cao** (nền đen tuyệt đối, dịu mắt hơn ban đêm) và **trình phát luôn tối**. Phần màu sắc giữ nguyên bảng màu FlexScheme — **19 màu gốc** cùng một **"kiểu bảng màu"** riêng biết quyết định mọi màu vùng chứa được suy ra từ màu gốc ra sao, độc lập với việc bạn chọn màu gốc nào.
- **LXGW WenKai đi kèm sẵn trong ứng dụng.** Phông chữ **霞鹜文楷 (LXGW WenKai)** được **đóng gói và đặt làm mặc định** — một phông Trung Quốc ấm áp và rất dễ đọc, có ngay sau khi cài đặt mà không phải tìm trong danh sách. Nó áp dụng cho toàn bộ giao diện *và* cho danmaku. Bạn vẫn có thể chuyển về phông hệ thống, chọn bất kỳ phông nào đã cài, hoặc nhập phông `.ttf` / `.otf` / `.ttc` của riêng mình; nếu trước đây bạn đã chủ động chọn một phông, lựa chọn đó được giữ nguyên khi nâng cấp. Độ đậm và cỡ chữ vẫn chỉnh được như trước.

## Bộ nhớ đệm âm thanh ngoại tuyến & tải về thư mục máy (riêng PiliBabel)

Hai tính năng mà PiliNara / PiliPlus không có — cũng là lý do chính để dùng bản fork này.

### Bộ nhớ đệm âm thanh (chỉ lưu track âm thanh)

- Trong menu góc trên bên phải của trang video, *Bộ nhớ đệm âm thanh* nằm ngay dưới *Bộ nhớ đệm video*; ở thanh trên của trang nghe cũng có nút *Bộ nhớ đệm âm thanh* bên trái nút sắp xếp / hẹn giờ / thêm.
- Chọn mức chất lượng: Hi-Res không mất dữ liệu, Dolby Atmos, 192K, 132K hoặc 64K — cùng danh sách với chất lượng video.
- Tệp được ghi đúng định dạng gốc (`m4a` / `mp3` / `flac` / `wav` / `aac` / `ogg`), không chuyển mã.
- Trang bộ nhớ đệm chia thành *Video đã lưu* / *Âm thanh đã lưu* và ghi nhớ mục bạn mở lần trước.
- Chạm vào mục âm thanh đã lưu là mở luôn trình phát âm thanh; xoá từng mục hoặc xoá hàng loạt.

### Tải về thư mục máy

- *Tải về thư mục máy* là một mục riêng trong menu trang video, ngay dưới *Bộ nhớ đệm âm thanh* — lưu trong ứng dụng và lưu vào thư mục của bạn là hai thao tác khác nhau.
- Mở ra sẽ hỏi trước *Tải video* hay *Tải âm thanh*, rồi hỏi chất lượng (video / âm thanh).
- Chọn thư mục bằng trình quản lý tệp của hệ thống (Cài đặt → *Vị trí tải về máy*); đổi hoặc xoá bất cứ lúc nào. Nếu chưa đặt, hộp chọn sẽ mở ngay.
- Video được lấy dưới dạng một luồng ghép sẵn (`fnval=1`), nên tệp trên đĩa là MP4 mà trình phát nào cũng mở được.
- Âm thanh giữ nguyên định dạng gốc, giống bộ nhớ đệm trong ứng dụng.
- Tệp được đặt tên theo tiêu đề video và không bao giờ ghi đè bản đã tải.

## Hai bộ máy dịch

| | Tích hợp (mặc định) | API riêng |
|---|---|---|
| Mô hình | bilibili **Index-Translate** (`Auto / 2B / 9B / 35B`) | bất kỳ mô hình tương thích OpenAI |
| Điểm truy cập | `index-translate.bilibili.com/v1` | URL gốc của bạn |
| Khóa API | **không cần** | của bạn |
| Chi phí | miễn phí | tùy nhà cung cấp |
| Yêu cầu | vi lô JSON (6 hiển thị / 8 tải trước) + dự phòng 4× | theo lô (≤ 16 mỗi yêu cầu) |
| Ngôn ngữ thêm | — | mọi ngôn ngữ mô hình của bạn biết |

**Vi lô JSON cho engine tích hợp.** PiliBabel gửi các vi lô JSON nhỏ (6 chuỗi hiển thị / 8 chuỗi tải trước mỗi yêu cầu) để giảm ~6–8× số lượt HTTP. Nếu phản hồi sai định dạng, chỉ các ô lỗi được dịch lại hoặc tự động dự phòng bằng 4 yêu cầu đơn song song.

**Nâng cấp từ 0.3.x.** Phần API riêng bạn đã cấu hình — URL gốc, khóa và mô hình — được **giữ nguyên xi, không bị ghi đè**. Việc chọn bộ máy chỉ mặc định sang mô hình tích hợp, nên lần mở đầu tiên sau khi nâng cấp bạn sẽ dùng mô hình miễn phí của bilibili; mở *Cài đặt → AI → Tính năng AI → bộ máy dịch* và chuyển về *API riêng* là quay lại cấu hình cũ ngay.

## Cách hoạt động của dịch giao diện (kỹ thuật)

Kho mã **không có lớp tài nguyên i18n / ARB nào** — chuỗi giao diện được viết cứng bằng tiếng Trung. Thay vì viết lại từng widget, PiliBabel phủ lên một lớp dịch mỏng:

1. **Một lớp bọc tra cứu toàn cục.** `lib/services/ui_translate/` cung cấp hàm cấp cao nhất `uiTx(String src)`. Chỗ từng là `Text('中文')` nay thành `Text(uiTx('中文'))`. Một **codemod bằng script** đã áp dụng điều này khắp dự án (`tool/ui_translate_*.py`) — khoảng **223 tệp / 1650 chuỗi** — đồng thời tự động bỏ từ khóa `const` đã trở nên không hợp lệ ở những chỗ cần thiết (kể cả generics như `const X<T>(...)` và tên có dấu chấm như `const Positioned.fill(...)`), và chuyển các khai báo `static const` dạng danh sách / map thành `static final`.
2. **Lõi `GetxService`** (`ui_translate_service.dart`):
   - một bộ nhớ đệm lâu dài **nguyên văn → bản dịch** (dựa trên GetStorage), nên mỗi chuỗi chỉ dịch một lần và dùng lại mãi mãi;
   - `tx()` đọc `RxInt revision` trước, rồi quyết định: nếu đang tắt → trả nguyên văn; nếu đích là **tiếng Trung giản thể (`zh-CN`)** → trả nguyên văn mà không gọi API (nội dung bilibili áp đảo là giản thể). Mọi đích khác — kể cả phồn thể, tiếng Quảng Đông, tiếng Ngô và Mân Nam — đều đi qua bộ máy đã cấu hình; **chỉ thuộc nhóm ngôn ngữ Trung Quốc là chưa đủ để bỏ qua dịch**. Sau đó: phục vụ từ bộ nhớ đệm hoặc **xếp hàng**;
   - chuỗi xếp hàng được xử lý bởi **bể worker liên tục** với 4 hàng đợi LIFO có giới hạn (`urgent` ↔ hiển thị tối đa 96 > biệt danh 96 > tải trước 300, tối đa 3 worker), điều tiết định kỳ `250ms`, lưu dirty-flag `4s` và ghi nền. Kích thước: tích hợp **6 / 8**, API riêng **≤ 16 (≤ 10 song song)**.
3. **Xác định bộ máy.** `TranslateProvider` (`builtin` / `custom`) quyết định URL, khóa và mô hình mà lớp truyền tải dùng; ngoài điều đó, hai bộ máy chia sẻ một đường mã và một danh sách ngôn ngữ — nên đổi bộ máy chỉ là một cài đặt, **không bao giờ là một bộ tính năng khác**.
4. **Lớp truyền tải** dùng lại đúng kênh **truyền phát** đã được kiểm chứng của tính năng tóm tắt video bằng AI — `AiChatService.streamChat` → `{base}/chat/completions` với `stream: true` (tương thích cả với gateway chỉ hỗ trợ truyền phát) — mở rộng để phần dịch dùng được `apiUrl` / `apiKey` / `model` **riêng** và cờ `enable_thinking`. Thay đổi này **tương thích ngược**, nên tóm tắt video vẫn chạy như cũ.
5. **Câu có phần giữ chỗ** đi qua `uiTxP(template, args)`: một câu trọn vẹn chứa `{0}`/`{1}` được dịch như một khóa ổn định (lời nhắc yêu cầu mô hình giữ nguyên phần giữ chỗ), rồi các giá trị được đắp lại — nên những câu kiểu `"共 {0} 条"` được dịch mà không làm hỏng phần động.
6. **Bảng ngôn ngữ** (`app_language.dart`): mỗi `AppLanguage` mang một tên tự gọi để hiển thị, một chuỗi lời nhắc `toModel` mã hóa quy ước chữ viết và vùng miền, cùng một dấu cho biết danh mục chính thức của bilibili có bao phủ nó hay không. Quy tắc chữ viết (giản thể / phồn thể) và yêu cầu nhất quán phương ngữ chỉ **đi tới mô hình qua lời nhắc**, sau đó một lượt chuẩn hóa chữ viết tất định ở phía ứng dụng sẽ sửa những ký tự lạc.
7. **Bình luận** đi qua `uiTxComment(text, id)`, giữ `@ / [biểu tượng] / #chủ đề# / liên kết` nguyên vẹn như token; các đoạn văn bản giàu định dạng có liên kết vẫn được dịch mà vẫn nhận diện được liên kết, và một tập id theo từng bình luận điều khiển nút chuyển «Nguyên văn ⇄ Bản dịch».
8. **Danmaku** (`danmaku/view.dart`): khi bật, tác vụ dịch trước quét `[vị trí phát, +15s]` theo bước `3s` cùng bucket `100ms` đầy đủ trên bể HTTP nền cô lập (`6` kết nối, semaphore); danmaku trực tiếp chỉ đọc bộ nhớ đệm đồng bộ `txCachedOnly`.
9. **Khóa lưu trữ**: `uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`. **Giao diện cài đặt**: một trang cấp một duy nhất «Tính năng AI» (`lib/pages/setting/ui_translate/`) với các khối độc lập cho tóm tắt video AI và dịch giao diện.

**CDN toàn cầu (`VideoUtils.getCdnUrl`).** URL luồng được ký, và việc đổi máy chủ của một URL sẽ bị từ chối với 403 — nên phần phát **không bao giờ đổi máy chủ**. PiliBabel trả về URL đã định tuyến theo vị trí mà bilibili giao cho IP của ứng dụng, và khi danh sách ứng viên vốn đã có một điểm biên nước ngoài (`*.akamaized.net`, `mirror(cos|ali|hw)ov`, `cn-hk-eq-bcache`) thì ưu tiên điểm đó. Với tải xuống, nơi việc đổi máy chủ là an toàn, hệ thống còn ưu tiên điểm biên Akamai toàn cầu và xoay sang ứng viên đã ký kế tiếp khi một tuyến đứng hoặc từ chối nối tiếp. Các liên kết P2P thô `/v/resource` vẫn quay về trung chuyển sẵn có để tránh lỗi 404.

**Đánh đổi thiết kế / giới hạn đã biết.** Vì các chuỗi được bọc tại chỗ thay vì tách ra thành tài nguyên, một số tham số chuỗi không phải `Text` và vài đoạn văn bản giàu định dạng vẫn đang được bổ sung dần. Những chuỗi đồng thời làm **khóa logic** (so sánh bằng `==`, dùng làm tên tab như `简介`, hoặc nhãn liệt kê trong công tắc) **cố ý không** được bọc hàng loạt, để khỏi phá vỡ hành vi. Dịch danmaku là nỗ lực hết mức trên một khung vẽ cuộn — với danmaku cực dày, bạn có thể thấy nguyên văn trong chốc lát trước khi bản dịch tới. Dịch cần mạng; không có mạng thì các đích ngoài tiếng Trung đơn giản là không hiện. Điểm truy cập tích hợp là dịch vụ công khai miễn phí do bilibili vận hành — nếu bị giới hạn tốc độ hay tạm ngưng, ứng dụng sẽ báo rõ và bạn có thể chuyển sang API riêng.

## Biên dịch và kiểm chứng

Ứng dụng được biên dịch bằng Flutter SDK đã vá cùng các gói `material_ui` / `cupertino_ui` đã vá, qua `lib/scripts/patch.ps1` và `lib/scripts/build.ps1` (giống hệt PiliNara / PiliPlus). GitHub Actions tạo **APK gỡ lỗi** sau mỗi lần đẩy mã (`.github/workflows/ui-translate-debug.yml`), và **phát hành thẻ `v*` sẽ tự động biên dịch và phát hành các gói cho Android, Windows và Linux** (`.github/workflows/release.yml`, `win_x64.yml`, `linux_x64.yml`).

<br/>

## Nền tảng
- [x] Android
- [ ] iOS
- [ ] Máy tính bảng
- [x] Windows
- [x] Linux

PiliBabel phát hành bản dựng cho **Android (APK), Windows và Linux** trong Releases; bản fork này chưa đóng gói iOS và máy tính bảng.

<br/>

## Tải về

Lấy một bản dựng từ **Releases**, hoặc nhân bản kho mã và tự biên dịch tại máy.

### Arch Linux

Cảm ơn [@nlsdt](https://github.com/nlsdt) đã đóng gói (công thức của PiliNara dùng được luôn cho PiliBabel).

```bash
sudo pacman -S pilinara      # từ kho Arch Linux CN
paru -S pilinara-bin         # hoặc qua AUR: pilinara-bin (dựng sẵn) / pilinara (mã nguồn)
```

<br/>

## Nhật ký thay đổi: 2.6.x → 3.13.31

Tóm tắt các cột mốc phát triển; lịch sử chi tiết từng mục nằm trong `CHANGELOG.md`.

- **2.6.x–3.8.x** — Bộ nhớ đệm âm thanh ngoại tuyến và tải xuống cục bộ, nền tảng CDN quốc tế & gRPC, phát thích ứng, bảng thuật ngữ game/VTuber đa ngôn ngữ, phụ đề AI thời gian thực, dịch trước danmaku hàng loạt và giao diện RTL.
- **3.9.x–3.10.21** — Đồng bộ PiliNara, tìm kiếm tức thì giản/phồn thể, theo ngôn ngữ hệ thống, tách riêng phát âm thanh, trình sửa bố cục toàn màn hình, bình luận phân luồng, lịch sử xem cục bộ khi chưa đăng nhập, tiếng Mông Cổ truyền thống ngoại tuyến (`mn-Mong`) kèm phông chữ rút gọn và kéo cửa sổ không viền.
- **3.10.22–3.10.35** — Đồng bộ PiliNara 2.2.1 & PiliPlus (`PiliBabelData` di động, chạm đúp hai ngón bật/tắt danmaku, SponsorBlock `bsb.prts.cc`, lọc danh sách, nút `skip`), dự phòng phụ đề không đứng hình, mã video BV duy nhất, sao chép bản dịch hiển thị và làm lại `GlossaryMatcher` (khử nhập nhằng ngữ cảnh, danh từ riêng 2 chữ, làm sạch Ruby/Wiki, tra ngược tìm kiếm và ngữ cảnh tiêu đề cho danmaku).
- **3.11.0** — Tinh chỉnh khớp thuật ngữ (chuẩn hóa nguồn phồn→giản, +64 từ thông dụng chống khớp nhầm, dùng chung ngữ cảnh phụ đề/danmaku trong một video, truyền tiêu đề video cho phụ đề) và hoàn tất 3 đợt mở rộng từ điển chính thức đa ngôn ngữ (+8.818 trường, +5.685 mục đủ 5 ngôn ngữ lên 31.014 / 34.663 trên 20 tựa game; 34.684 mục nhúng gồm `ananta`, `genshin`, `wuwa`, `hi3`, `ak`, `ba` 100%, `bd` 100%, `zzz` và `imas`/`holo`/`niji`).
- **3.11.1** — Tăng tốc `GlossaryMatcher` bằng chỉ mục mặt nạ bit tiền tố 2 đơn vị mã, quét một lượt ngữ cảnh/thuật ngữ, bảng O(1) BMP phồn→giản và đường dẫn nóng không cấp phát (xây chỉ mục nhanh hơn 7,6× còn ~260 ms, tra chính xác 35×, quét bảng tin/EN/phụ đề/danmaku 102×–660×, bình luận 500 ký tự nhanh hơn 763× còn 5,8 ms; kết quả khớp 100% và giữ nguyên bộ nhớ đệm).
- **3.11.2** — Khắc phục dịch tích hợp chậm và lỗi: chọn cấp mô hình (`Auto / 2B / 9B / 35B`) kèm tự động chuyển dự phòng (mặc định `Index-Translate-2B`, thăm dò `35B/9B` nền, tự quay về khi 504), tách hàng đợi tải trước ưu tiên thấp theo cửa sổ nhỏ, hủy thật `CancelToken` (`25s/75s`), thử lại lùi thời gian (`2s→300s`), nhóm kết nối Keep-Alive và dự phòng phụ đề 4 luồng (20 mục nóng `1.07s` / TB `0.49s`, 20 dòng `3.50s`, giữ cache).
- **3.11.3** — Sửa lỗi hẹn giờ tắt hiện ba dòng `0 phút` (kiểm tra ký hiệu giữ chỗ, tự làm sạch cache, mẫu cố định) và cắt nút phía dưới (`Wrap`); nâng cấp nút **Âm thanh** ở góc phải dưới trình phát (biểu tượng + nhãn, nổi bật, dấu chọn, giữ vị trí phát) và chuyển cài đặt *AI dịch* thành 2 lựa chọn (*Theo ngôn ngữ ứng dụng* / *Âm thanh gốc*, giữ cache).
- **3.11.4** — Đồng bộ PiliNara/PiliPlus: tối ưu gộp danmaku (chỉ mục đảo ngược, IPC theo cột, Worker dùng chung, giải mã ngoại tuyến), dọn vòng đời & đếm tham chiếu PiP, ngữ cảnh đa-P & nhảy mốc thời gian AI, tự làm mới token & Geetest4, SponsorBlock AIGC/danh sách nút/bỏ qua ms, bộ chọn có tìm kiếm, giới hạn trang thịnh hành, bảo vệ TCP/thích liên tục/sao chép trực tiếp, sửa lỗi CDN/tăng âm lượng & desktop (giữ cache).
- **3.11.5** — Bản vá khẩn cấp lỗi màn hình trắng khi khởi động do `LoginAccountAdapter` ghi sai số trường Hive (`writeByte(6)` → `writeByte(5)`), bổ sung tự phục hồi `account.hive` không mất dữ liệu và lọc nghiêm ngặt bản thử nghiệm (giữ cache).
- **3.12.0** — Đại tu giao diện bong bóng Material You (M3 Expressive) & chuyển động toàn cục (giữ nguyên bảng màu Material You và mọi tính năng): thanh dưới nổi bật mặc định với hiệu ứng thu gọn/mở rộng parabol "bức tường vô hình", biến hình đơn lớp 1:1 và chỉ báo tab khóa chặt theo chỉ số chuẩn hóa; *Cài đặt → Kiểu bố cục & Chuyển động* (PiliBabel/PiliPlus cổ điển, Đầy đủ/Rút gọn/Tắt, xem thử) cùng hộp thoại tự điều chỉnh trên máy yếu; mở rộng văn bản dịch gắn với `Pref.videoTitleFull`, sửa cắt chữ toàn app, thích ứng đa nền tảng điện thoại/máy tính bảng/desktop, tự phục hồi `LoginAccountAdapter` và sửa thanh tìm kiếm (giữ cache).
- **3.12.1** — Sửa triệt để trình kiểm tra cập nhật: thêm `?per_page=10` (~26 KB gzip) và timeout Dio `10s`, ngăn lần thử lại sau 10s đóng hộp thoại cập nhật đang mở (chống trùng), dừng ngay khi `HTTP 403/429` kèm dự phòng chuyển hướng `/releases/latest`, giảm chu kỳ còn `15 phút` và hỗ trợ so sánh SemVer bản thử nghiệm (giữ cache).
- **3.12.2** — Cải tổ toàn diện bộ lập lịch dịch UI, thông lượng, bộ nhớ đệm, gộp văn bản giàu định dạng và cách ly luồng danmaku (P0–P3): throttle định kỳ `250ms`, nhóm worker liên tục với 4 tầng hàng đợi LIFO giới hạn (tiêu đề/UI > biệt danh > precache tối đa 3), định tuyến `auto` UI trực tiếp sang `Index-Translate-2B` nhanh (timeout `10s`, kiểm tra cả câu `4s`, cứu hộ tức thì `2B`), micro-batch JSON (6/8) có dự phòng, dịch trước tiêu đề cuối trang/trang kế trong `RcmdController` và `HotController`, chuyển toàn bộ 201 lời gọi `uiTx` động sang `uiTxP`, lưu trì hoãn `4s` với cờ dirty + khi vào nền, `RichTextTranslationMerger`, tách biệt 2 pool HTTP `interactive` (12) và `background` (6), `AsyncSemaphore`, tra cứu `txCachedOnly`, quét trước `3s` và dịch tăng dần theo phân đoạn (giữ nguyên cache).
- **3.12.3** — Hoàn tất tinh chỉnh cuối và mở rộng màn phụ: chuyển 3 lời gọi `uiTx` nhiều dòng động cuối cùng sang `uiTxP` (còn 0 trong `lib/`), sửa `_effectivePrecacheBatchSize` trong `_pumpWorkers()`, thêm dịch trước tiêu đề cho tìm kiếm, video tác giả, video liên quan và bảng tin động, mở rộng `RichTextTranslationMerger` cho danh sách chia sẻ lại và bài opus (giữ nguyên mã/LaTeX), và cập nhật kiến trúc cho cả 45 README (`promptRevision = 11` được giữ).
- **3.12.4** — Tinh chỉnh UI, chuyển cảnh mượt và hỗ trợ Android Live Updates hai lớp không cần whitelist: xóa `NavigationBar` cũ sót lại trong Chủ đề & Màu sắc; làm mượt chuyển đổi `PiliBabel ⇄ PiliPlus` (`alwaysAnimate`, áp dụng theme trễ, morph thẻ); đổi biểu tượng Bố cục & Chuyển động sang `Icons.dashboard_customize_outlined`; thêm hiệu ứng bong bóng bật nhanh & đẩy thẻ cũ khi kéo làm mới trang chủ (không tăng độ trễ); thiết kế lại thông báo hạ chất lượng thành bong bóng nổi Material You (mờ tùy chọn, đàn hồi, thanh đếm 10s); nâng cấp `MediaSession` (tiêu đề đã dịch, ảnh bìa JPG, tốc độ) và thêm `Notification.ProgressStyle` Android 16+ cho tải xuống/phụ đề kèm công tắc và dự phòng (`promptRevision = 11` giữ nguyên).
- **3.12.5** — Tóm tắt video AI hợp nhất (Phương án A): gộp tóm tắt chính thức miễn phí của Bilibili và trò chuyện AI tùy chỉnh vào một nút `AI` bật sẵn với bộ chuyển `BubbleSegmentedControl`, tự mở tóm tắt miễn phí khi chưa cấu hình API, dịch `summary`/`title`/`content` qua `uiTx`, thêm nhảy mốc thời gian, sao chép/làm mới, thẻ hướng dẫn và hợp nhất Cài đặt (`promptRevision = 11` giữ nguyên).
- **3.13.0** — Làm mới toàn diện biểu tượng thương hiệu (`C5-5D`): thay thế tháp cũ và biểu tượng `P` xanh lá bằng tháp Babel xoắn ốc 5 tầng lưỡi liềm trắng tinh trên nền chuyển sắc `#000000 → #3A6DA2` trên mọi nền tảng — biểu tượng ứng dụng, vector thích ứng Android và biểu tượng thông báo/Live Updates, màn hình khởi động Android/iOS, Windows `.ico`, khay hệ thống và gói macOS/Linux, ảnh đại diện «Tất cả» ở Động thái, trang Giới thiệu, huy hiệu lưu và cả 45 README (`promptRevision = 11` được giữ nguyên).
- **3.13.1** — Thay khoảng trống cỡ thẻ “Lần trước xem đến đây, chạm để làm mới” ở trang chủ bằng thanh bong bóng ngang mảnh (`RcmdLastSeenDivider` qua `SliverMainAxisGroup`) có dịch phản ứng `uiTx` và làm ấm trước, đồng thời cập nhật toàn bộ 9 ảnh chụp màn hình minh họa EN/ZH/JA (`promptRevision = 11` được giữ nguyên).
- **3.13.2** — Thêm xoay màu tự động theo quang phổ (mặc định bật, đổi khi mở mới và quay lại ứng dụng, chu kỳ 1–100 bước, chế độ Không lặp lại và chạm lại màu để đặt lại gốc) đồng thời thống nhất giao diện bong bóng PiliBabel trên máy tính bảng Android, Windows và Linux (cụm nút tròn góc trên trái, thanh nổi giữa bên dưới tự co giãn độ rộng, lưới 6 cột và thu/mở parabol theo con lăn chuột; `promptRevision = 11` được giữ nguyên).
- **3.13.3** — Sửa vị trí cụm nút tròn góc trên trái và căn giữa chuông thông báo trên máy tính bảng Android, Windows và Linux; tăng tốc tải trang chủ khi mở lạnh nhờ tái sử dụng tiền nạp, tải song song màn hình rộng và trì hoãn khởi tạo WebView2; làm mượt nhiều hiệu ứng chuyển động đồng thời và chuyển đổi màu động/xoay màu (`AppTransitionScheduler`, `RepaintBoundary`); đồng thời tăng tốc dịch phụ đề & danmaku bằng làn nhanh `2B`, khối nhỏ 8 dòng, cứu JSON từng phần và ưu tiên nhóm kết nối tương tác (`promptRevision = 11` giữ nguyên).
- **3.13.4** — Sửa trùng lặp bản dịch tab trang cá nhân (ghim bản dịch ngắn 10 ngôn ngữ và cập nhật phản ứng cho `MemberPage` / `UserInfoCard`); rà soát và kết nối hơn 17 tệp văn bản chưa dịch vào dịch AI; bổ sung thích ứng ngang đầy đủ cho điện thoại Android (bật mặc định kèm di chuyển một lần, thanh nổi gọn `52px`); và đồng bộ hiệu ứng thu/mở parabol giữa thanh trên và bong bóng dưới trên mọi nền tảng (`promptRevision = 11` giữ nguyên).
- **3.13.5** — Thêm tiếng Duy Ngô Nhĩ Latin tải theo yêu cầu (`ug-Latn`, ULY 2008, LTR viết hoa chuẩn) và chuyển tiếng Mông Cổ truyền thống (`mn-Mong`, từ điển + phông `Noto Sans Mongolian`, giảm ~689 KB) sang gói tải theo yêu cầu với thanh tiến trình mượt, nhiều CDN, xác minh SHA-256 và xóa khi không dùng; đồng thời triển khai kính mờ Đợt 1–2 (`GlassSurface`, 3 mức, OLED, `BackdropGroup`) cho trang chủ, 5 tab, điều hướng, động thái, hồ sơ và tìm kiếm (`promptRevision = 11` giữ nguyên).
- **3.13.6** — Hoàn tất kính mờ Đợt 3–5: lớp phủ, bảng, hộp thoại, menu, Toast và nút phân đoạn (`GlassAppBar`), trang phụ và cài đặt (`extendBodyBehindAppBar` + khoảng đệm trên) và HUD đa phương tiện (`AppBarAni` bỏ làm mờ khi ẩn, `QualityDowngradeBubble` thống nhất, `AudioPage` nền mờ và chỉ báo viên thuốc `GalleryViewer`; `promptRevision = 11` giữ nguyên).
- **3.13.7** — Nâng cấp thanh trên trang chủ thành hoạt ảnh 3 giai đoạn (ô tìm kiếm thu thành nút tròn → hợp nhất giữa → cùng thu nhỏ, ngược lại khi mở), làm kính mờ trong suốt rõ rệt để thấy màu bên dưới, và thêm tiếng Anh chữ Shavian tải theo yêu cầu (`en-Shaw`, bộ chuyển đổi Dart thuần + phông `Noto Sans Shavian` trong `en_shaw_pack.zip`, SHA-256; `promptRevision = 11` giữ nguyên).
- **3.13.8** — Sửa lỗi nghiêm trọng khiến ô tìm kiếm biến mất trên `SearchPage` (chuyển sang `GlassAppBar` giới hạn chiều cao với kiểu chữ rõ ràng), và thiết kế lại hoàn toàn hoạt ảnh thanh trên trang chủ cho mượt mà liên tục (540/580ms, thu gọn đối xứng không giật ngược, cây widget bất biến + `RepaintBoundary` + `Visibility` cố định, chuyển động ngay trên màn rộng; `promptRevision = 11` giữ nguyên).
- **3.13.9** — Hợp nhất thu gọn/mở rộng thanh trên trang chủ thành một chuyển động liên tục đồng thời (`540/580ms` với `easeInOutSine` mượt mà: ô tìm kiếm thu nhỏ trong khi chuông và avatar bám sát cạnh phải cùng trượt chéo lên-trái) và sửa lỗi mất con trỏ khi ô trống trên `SearchPage` do Hero nhân bản `TextField` (`flightShuttleBuilder` tĩnh + lấy tiêu điểm sau chuyển cảnh; `promptRevision = 11` giữ nguyên).
- **3.13.10** — Xóa viền kính trắng quanh ảnh đại diện đã đăng nhập để có diện tích bằng hệt nút thông báo bên cạnh (`42×42` / `38×38` / `36×36`), và tăng tốc hoạt ảnh thanh trên (`280/300ms`, giảm chuyển động `150/165ms`) để cả thu gọn lẫn mở rộng đều xong trước bong bóng phía dưới (`360/390ms`; `promptRevision = 11` giữ nguyên).
- **3.13.11** — Thêm đường cong trọng lực parabol bất đối xứng cho thanh trên ở mọi nền tảng và hướng xoay (`280/300ms`), nâng cấp kính mờ lên kính pha lê siêu trong thế hệ 3 (`0.10–0.22`) và xác nhận đường kính ảnh đại diện bằng hệt nút thông báo (`42/38/36`; `promptRevision = 11` giữ nguyên).
- **3.13.12** — Kiểm toán kính mờ toàn cục: khôi phục trong suốt cho mọi lớp phủ vốn trong suốt (thanh `AppBarAni`, chỉ báo `GalleryViewer`, nút/nền `AudioPage`, dải đầu `DynamicsPage`/`MinePage`, làm mờ nền hộp thoại) và chỉ giữ kính trên bề mặt đặc. Đồng thời khôi phục hành vi xoay ngang gốc trên điện thoại Android (tự toàn màn hình ở video/live; `promptRevision = 11` giữ nguyên).
- **3.13.13** — Sửa 5 lỗi khóa hướng khiến các trang duyệt (Trang chủ/Động/Tôi) trên điện thoại Android không xoay ngang được, vẫn giữ tự động toàn màn hình ở video/live. Khôi phục kính pha lê trên thanh đầu đặc của `DynamicsPage`/`MinePage` và khôi phục `.github/release-notes.md` tiếng Anh (`promptRevision = 11` giữ nguyên).
- **3.13.14** — Trượt mượt thanh tab trên ở chế độ ngang/màn hình rộng về chính giữa khi 3 nút góc trên trái ẩn đi (`layoutWideTopBar`). Đồng thời sửa hai lỗi nghiêm trọng của AudioPage: thanh tiến trình/nút phát-tạm dừng bị đơ khi chuyển đường truyền dự phòng và tổng thời lượng biến mất vĩnh viễn (`promptRevision = 11` giữ nguyên).
- **3.13.15** — Di chuyển huy hiệu ảnh dài trên ảnh thu nhỏ `ImageGridView` từ góc dưới phải lên góc trên phải kèm giới hạn chiều rộng và dấu ba chấm một dòng, tránh chồng lấn với `CoverTranslateButton` (`promptRevision = 11` giữ nguyên).
- **3.13.16** — Tích hợp đủ 24 bản sửa lỗi ổn định nhóm A từ PiliNara và PiliPlus: Akamai Range giới hạn (403), cổng UPOS, bộ nhớ đệm WBI, cập nhật `csrf`, `onCloseAll`/`exitDesktopPip`, tách `xdg-open` và vá Wayland trên Linux, kiểm tra null trình phát và `replyCast` `memberV2` (`promptRevision = 11` giữ nguyên).
- **3.13.17** — Tích hợp các lô B1, B2, C1 và C2 từ PiliPlus (24 mục): khôi phục `playOwner`, bắt buộc `isPipMode`, quyền emote live, bật/tắt tiến trình ảnh, mở khóa ngày tìm kiếm, liên kết PGC sạch, bảo vệ `app_logo.png`, bảng fan live, `PingFang SC` iOS, gRPC `UpdateAck`/`GetTotalUnread`, `dimension`, `CommonReloadMixin` (19 tệp), `dlna_dart 0.1.4`, Linux AppStream, `PlayerBar` (di trú `skip`) và `ThemeExt.bold` trên 42 tệp (`promptRevision = 11` giữ nguyên).
- **3.13.18** — Sửa tận gốc lỗi chế độ âm thanh (phát kép, nút phát/tạm dừng liệt, ép chuyển tuyến dự phòng): tạm ngưng `PlPlayerController` khi ở `/audio`, tách phạm vi `MediaProxy` (`video`/`audio`), ngừng chèn `Referer` cho `BiliDroid`/`noReferer`, chuyển `stream-lavf-o` sang `setProperty`, lọc lỗi tùy chọn mpv và dùng `play()`/`pause()` tường minh (`promptRevision = 11` giữ nguyên).
- **3.13.19** — Sửa Issue #19 (trang tìm kiếm Windows): giới hạn chiều cao `appBar` trong `SimpleScaffold`, thêm khoảng đệm trên `24px` cho cửa sổ không viền tránh chồng lấp `DragToMoveArea`, cho phép nhấp toàn bộ thanh tìm kiếm và thêm `Ctrl+K` (`Cmd+K` trên macOS) (`promptRevision = 11` giữ nguyên).
- **3.13.20** — Sửa độ tương phản bong bóng trên màn hình đen video và vòng xoay gửi danmaku (kính tối, chữ trắng, vòng xoay sáng), thêm cài đặt dịch thống nhất thuật ngữ cụ thể (mặc định BẬT) và rút gọn khu vực IP (Hồng Kông, Ma Cao, Đài Loan, Mỹ, v.v.) (`promptRevision = 11` giữ nguyên).
- **3.13.21** — Cải tổ toàn diện dấu câu cho cả 159 ngôn ngữ: sửa dấu nháy trên và dấu phẩy ở tiếng Duy Ngô Nhĩ Latin (`ug-Latn`, dùng ASCII `'` và dựng lại `uey_to_uly_pack.json.gz`), thêm `punctuation_normalizer.dart` và tự sửa bộ nhớ đệm (`promptRevision = 11` giữ nguyên).
- **3.13.22** — Sửa hộp thoại cập nhật: xóa liên kết commit thừa bên dưới mô tả, sửa nút `Github` không phản hồi khi dự phòng 302 (luôn mở trang Release) và lấy ghi chú không tốn hạn mức REST (`promptRevision = 11` giữ nguyên).
- **3.13.23** — Sửa phần đầu trang hồ sơ bị che một phần sau khi dịch: khi bản dịch đến không đồng thời và phần đầu cao hơn, thanh ứng dụng đã ghim không đo lại chiều cao mở rộng nên các dòng dưới cùng (danh sách sạc và đội tàu) bị cắt sau thanh tab; giờ chiều cao được đo lại mỗi khi delegate được dựng lại và theo dõi bản dịch thay đổi (`promptRevision = 11` giữ nguyên).
- **3.13.24** — Nâng cấp công cụ chuyển tự chữ Shavian (`en-Shaw`) tích hợp lên shavian-transliteratar v1.0.0: sửa cách viết tiếng Anh Mỹ (các chữ ghép vần r như `car` → 𐑒𐑸, nguyên âm LOT 𐑪, dấu `and` 𐑯) và hỗ trợ cả hai chuẩn ReadLex (mặc định) và General American; thanh trượt ReadLex / General American mở ra/thu lại mượt mà dưới mục ngôn ngữ ứng dụng chỉ khi chọn tiếng Anh (Shavian) (`promptRevision = 11` giữ nguyên).
- **3.13.25** — Sửa lỗi hiếm gặp khi màu nền chính bị kẹt lại trong quá trình luân chuyển màu: ở chế độ sáng, lớp nền dưới cùng của khung chính đôi khi chuyển sang một màu chủ đề đặc (ví dụ xanh lá đậm) và cứ nằm yên đến lần đổi màu tiếp theo. Lớp nền giờ được vẽ bằng một lớp màu đục đơn giản nằm trong RepaintBoundary riêng có key đổi theo màu nền và thế hệ luân chuyển, nên mỗi lần đổi màu đều tạo lớp mới; Material trong suốt vẫn giữ hiệu ứng mực.
- **3.13.26** — Sửa lỗi dịch phụ đề bị ảo giác mã hoặc lặp vô hạn: bổ sung phát hiện suy thoái thống nhất, ngắt luồng sớm và thử lại bằng `9B`, loại bỏ ô JSON lỗi và nâng `verifierVersion` lên `3` để kiểm tra lại bộ nhớ đệm VTT (`promptRevision = 11` giữ nguyên).
- **3.13.27** — Bổ sung tương thích HDR và ảnh động cho mọi hình ảnh và ảnh bìa (huy hiệu góc trên bên trái đồng bộ nút dịch, nhấn xám→cam để phát, HDR phần cứng Android 14+, giữ nguyên dữ liệu gốc khi tải lên, cài đặt giao diện đầy đủ), cùng bong bóng chưa đọc kính mờ Material You kéo bung và vỡ dây chuyền từ trên xuống kiểu QQ (`promptRevision = 11` giữ nguyên).
- **3.13.28** — Tinh chỉnh bong bóng chưa đọc kính mờ Material You: chuyển sang hình tròn hoàn hảo (chấm, 1–2 chữ số, `99+`) tối giản hơn, sửa vị trí góc trên bên phải không che chuông hay bị cắt, theo dõi ngón tay 1:1 không trễ với đàn hồi lò xo và hiệu ứng nổ sinh động kiểu QQ (`promptRevision = 11` giữ nguyên).
- **3.13.29** — Bổ sung di chuyển bộ nhớ đệm Bilibili chính thức trên Android, Windows và Linux (tự động xin quyền Shizuku khi mở app, dự phòng SAF/thư mục công khai, tự động quét máy tính bỏ tiền tố 9 byte Electron, danh sách xem trước chọn lọc, liên kết lại trực tuyến và lưu trữ ngoại tuyến kèm chuyển danmaku XML→PB) và đưa huy hiệu tròn vào bên trong nút tròn góc trên phải biểu tượng (`promptRevision = 11` giữ nguyên).
- **3.13.30** — Chuyển nút nhập bộ nhớ đệm sang quy trình tự động đọc và so sánh (tách riêng video/âm thanh, danh sách chọn sẵn mặc định, chỉ hiện chọn thủ công khi lỗi đọc) và thêm hiệu ứng mở/đóng mượt cùng kính mờ cho mọi hộp thoại trong ứng dụng (`promptRevision = 11` giữ nguyên).
- **3.13.31** — Sửa lỗi không nhận diện Shizuku trên Android (`ShizukuProvider`, truyền lỗi, `onResume`, quét hai đường dẫn). Bỏ tự động kiểm tra khi mở trang bộ nhớ đệm và hộp thoại 'Không hiện lại'. Sửa lỗi xóa video cache trong thư mục không làm mới danh sách và thêm hiệu ứng biến mất mượt mà. Nâng cấp menu 3 chấm sang kính mờ rõ nét không che nút (`promptRevision = 11` giữ nguyên).

## Danh sách tính năng kế thừa (từ PiliNara / PiliPlus)

Toàn bộ phần dưới đây được kế thừa từ PiliNara (và xa hơn nữa là PiliPlus); PiliBabel phủ thêm lớp dịch bằng AI lên trên.

**Giao diện và thích ứng nền tảng**
- [x] Đổi tên ứng dụng theo từng nền tảng để nhiều ứng dụng cùng tồn tại (PiliBabel cài song song với PiliNara)
- [x] Sửa lỗi hiển thị Flutter trong cửa sổ nhỏ của Xiaomi HyperOS ([#161086](https://github.com/flutter/flutter/issues/161086), qua [venera#467](https://github.com/venera-app/venera/pull/467)); hiệu ứng quay lại dự đoán trên Android
- [x] Tùy chỉnh thứ tự và số lượng thẻ «Của tôi»; xem trước thẻ lịch sử và mục «xem sau»
- [x] Tự động chuyển thanh bên với ngưỡng kích hoạt điều chỉnh được; sao chép ảnh bằng nhấn giữ / nhấp chuột phải; đổi mới diện mạo MD3E

**Hệ thống phông chữ** — một nhóm nhập thống nhất có khử trùng lặp bằng băm nội dung, phông danmaku gộp chung vào cùng nhóm, `loadFontFromList` hỗ trợ ttc, và tên họ phông thuần ASCII.

**Phát, cửa sổ nhỏ và chất lượng** — cửa sổ nhỏ trong ứng dụng (kéo, đổi kích thước, bỏ qua SponsorBlock, PIP hệ thống tự động, thanh tự cứu cho luồng trực tiếp), phát âm thanh đồng thời, âm lượng trong ứng dụng tới 200 %, tên miền CDN video tùy chỉnh và chọn nút theo vùng kèm đo độ trễ, chất lượng mặc định riêng cho nửa màn hình và toàn màn hình, khóa tốc độ khi vuốt lên, điều khiển bằng bàn phím trên máy tính bảng, mốc thời gian SuperChat trực tiếp, nhịp tim cho độ thân thiết của fan khi xem trực tiếp.

**Phụ đề, AI và ngoại tuyến** — phụ đề song ngữ với kiểu dáng phụ đề phụ độc lập, phân tích phụ đề bằng AI (điểm truy cập tương thích OpenAI tùy chỉnh, nhảy tới mốc thời gian, mẫu, hội thoại lưu bền, dự phòng mềm khi không có phụ đề), xuất WEBVTT/SRT, chế độ xem kép cho bộ nhớ đệm ngoại tuyến với quản lý thư mục và lưu bền siêu dữ liệu, xuất bản tải về thư mục Download công khai (Android).

**Danmaku và chặn** — cải thiện tỉ lệ phóng đại danmaku gộp (kiểu [Pakku.js](https://github.com/xmcp/pakku.js)), chặn bằng biểu thức chính quy trực quan dạng danh sách có nhập và xuất, bỏ qua vào trong đoạn SponsorBlock, thanh tiến trình năng lượng cao bằng nhân Gauss.

**Lọc gợi ý / động thái / bình luận** — từ khóa tiêu đề / chủ kênh / khu vực, thời lượng, số lượt xem, tỉ lệ thích, miễn trừ kênh đã theo dõi, lọc nội dung chưa cấp phép / chỉ dành cho người ủng hộ, danh sách trắng chia sẻ, động thái thương mại / chưa cấp phép, miễn trừ bình luận của chính chủ kênh và bình luận ghim, chế độ bảng tin hợp nhất App + Web.

**Động thái, tìm kiếm và thông tin người dùng** — ghi chú riêng cho chủ kênh, ghi chú thay thế biệt danh ở 13 vị trí, sắp xếp độc lập cho trả lời lồng nhau, lọc tìm kiếm bằng từ khóa cục bộ, nhảy qua liên kết rút gọn b23.tv, huy hiệu «chỉ dành cho người ủng hộ», công tắc ẩn lý do gợi ý, hiển thị kinh nghiệm xu.

**Cải thiện xem trực tiếp** — bảng đeo huy hiệu fan, truyền DLNA ưu tiên HLS, hiển thị thời gian SuperChat, thanh điều khiển dưới của cửa sổ nhỏ để tự cứu.

**Tích hợp hệ thống và máy tính để bàn** — Windows SMTC, Linux MPRIS (`audio_service_mpris`), xử lý tiêu điểm âm thanh viết lại.

<details>
<summary>Danh sách tính năng gốc đầy đủ (nguyên văn từ PiliNara — bấm để mở)</summary>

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

## Tuyên bố miễn trách

PiliBabel là dự án cá nhân làm vì hứng thú, cung cấp **chỉ để học tập và thử nghiệm**; vui lòng xóa nó trong vòng **24 giờ** sau khi tải về.

- PiliBabel là ứng dụng **bên thứ ba không chính thức** và **không liên kết, không được xác nhận, không được tài trợ bởi bilibili**.
- Mọi API đều lấy từ các điểm truy cập công khai chính thức; **không cung cấp nội dung bẻ khóa, vượt quyền hay vượt tường trả phí**.
- **Dịch bằng AI chạy trên điểm truy cập mô hình của bên thứ ba.** Mặc định đó là dịch vụ Index-Translate công khai miễn phí của chính bilibili; nếu bạn chuyển sang API riêng thì đó là điểm truy cập bạn đã cấu hình. Chất lượng và tính tuân thủ của bản dịch thuộc trách nhiệm của người dùng và nhà cung cấp mô hình đã chọn; dự án này **không lưu trữ mô hình nào và không cung cấp khóa API nào**.
- Hãy tôn trọng bản quyền và điều khoản sử dụng của bilibili. Dùng một cách có trách nhiệm.

Tri ân các tác giả gốc và các dự án tiền nhiệm vì sự cống hiến cho mã nguồn mở:
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — dự án cha trực tiếp của PiliBabel
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — họ mô hình dịch mã nguồn mở mà bộ máy tích hợp gọi tới

Nếu có nội dung nào xâm phạm quyền của bạn, hãy liên hệ để chúng tôi gỡ bỏ.

<br/>

## Giấy phép

PiliBabel được cấp phép theo **GNU General Public License v3.0 (GPL-3.0)** — cùng giấy phép với PiliNara, PiliPlus và PiliPala. Vì là tác phẩm phái sinh, **PiliBabel cũng phải được phân phối theo GPL-3.0**: bạn được tự do dùng, nghiên cứu, chia sẻ và sửa đổi, miễn là giữ nguyên giấy phép, các thông báo bản quyền và toàn văn giấy phép này. Xem [`LICENSE`](./LICENSE).

Các thành phần bên thứ ba (các gói Flutter, [`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect), [`media-kit`](https://github.com/media-kit/media-kit), [`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer), [`dio`](https://pub.dev/packages/dio), v.v.) vẫn theo giấy phép riêng của chúng.

Phông chữ **霞鹜文楷** được đóng gói được cấp phép riêng theo **SIL Open Font License 1.1**; văn bản giấy phép đi kèm trong ứng dụng tại `assets/fonts/LXGWWenKai-OFL.txt`.

<br/>

## Lời cảm ơn

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — họ mô hình dịch mã nguồn mở của bilibili, và là điểm truy cập công khai miễn phí đứng sau bộ máy tích hợp
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) (霞鹜文楷) — phông chữ Trung Quốc mã nguồn mở được đóng gói trong ứng dụng, theo giấy phép SIL Open Font License 1.1
- và nhiều dự án khác
- Lấy cảm hứng từ «dịch giao diện bằng AI» chính thức của bilibili.
<br/>

---

> **Ghi chú về ngôn ngữ tài liệu.** README này và các bản dịch được viết và duy trì với sự hỗ trợ của công cụ dịch bằng AI; nếu có câu chữ trông không nhất quán, bản tiếng Anh là chuẩn tham chiếu.
