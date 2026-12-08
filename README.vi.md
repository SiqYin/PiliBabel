> **Tuyên bố:** việc phân phối các gói cài đặt PiliBabel mà không có sự cho phép là hành vi xâm phạm quyền. Vui lòng chỉ tải xuống từ kênh chính thức [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Toàn văn: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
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
- **Hai bộ máy, một công tắc.** *Tích hợp* (mặc định) dùng điểm truy cập miễn phí của mô hình chính thức **Index-Translate-35B-A3B** của bilibili — không cần cấu hình gì. *API riêng* giữ nguyên hành vi trước đây: trỏ tới bất kỳ điểm truy cập `/chat/completions` tương thích OpenAI nào, với URL gốc / khóa / mô hình của bạn. Tính năng tóm tắt video bằng AI và dịch bằng AI vẫn có điểm truy cập và cài đặt **hoàn toàn độc lập**, cùng nằm trong một trang **«Tính năng AI»**.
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
| Mô hình | bilibili **Index-Translate-35B-A3B** | bất kỳ mô hình tương thích OpenAI |
| Điểm truy cập | `index-translate.bilibili.com/v1` | URL gốc của bạn |
| Khóa API | **không cần** | của bạn |
| Chi phí | miễn phí | tùy nhà cung cấp |
| Cách gửi | một chuỗi mỗi yêu cầu | theo lô (≤ 16 mỗi yêu cầu) |
| Ngôn ngữ thêm | — | mọi ngôn ngữ mô hình của bạn biết |

**Vì sao bộ máy tích hợp gửi từng chuỗi một.** Index-Translate là mô hình **chuyên** dịch, và cách gọi mà chính tác giả tài liệu hóa là một mẫu đơn phần («dịch đoạn văn sau sang X, chỉ xuất bản dịch»). Vì vậy trên bộ máy này PiliBabel gửi một chuỗi mỗi yêu cầu, thay vì lời nhắc theo lô kiểu «danh sách đánh số / mảng JSON» dùng cho API riêng. Điểm truy cập miễn phí, nên chẳng có gì để được khi đánh cược vào đầu ra theo lô — đây là một đánh đổi có chủ đích: thêm vài yêu cầu để đổi lấy ít hơn hẳn khả năng thất bại.

**Nâng cấp từ 0.3.x.** Phần API riêng bạn đã cấu hình — URL gốc, khóa và mô hình — được **giữ nguyên xi, không bị ghi đè**. Việc chọn bộ máy chỉ mặc định sang mô hình tích hợp, nên lần mở đầu tiên sau khi nâng cấp bạn sẽ dùng mô hình miễn phí của bilibili; mở *Cài đặt → AI → Tính năng AI → bộ máy dịch* và chuyển về *API riêng* là quay lại cấu hình cũ ngay.

## Cách hoạt động của dịch giao diện (kỹ thuật)

Kho mã **không có lớp tài nguyên i18n / ARB nào** — chuỗi giao diện được viết cứng bằng tiếng Trung. Thay vì viết lại từng widget, PiliBabel phủ lên một lớp dịch mỏng:

1. **Một lớp bọc tra cứu toàn cục.** `lib/services/ui_translate/` cung cấp hàm cấp cao nhất `uiTx(String src)`. Chỗ từng là `Text('中文')` nay thành `Text(uiTx('中文'))`. Một **codemod bằng script** đã áp dụng điều này khắp dự án (`tool/ui_translate_*.py`) — khoảng **223 tệp / 1650 chuỗi** — đồng thời tự động bỏ từ khóa `const` đã trở nên không hợp lệ ở những chỗ cần thiết (kể cả generics như `const X<T>(...)` và tên có dấu chấm như `const Positioned.fill(...)`), và chuyển các khai báo `static const` dạng danh sách / map thành `static final`.
2. **Lõi `GetxService`** (`ui_translate_service.dart`):
   - một bộ nhớ đệm lâu dài **nguyên văn → bản dịch** (dựa trên GetStorage), nên mỗi chuỗi chỉ dịch một lần và dùng lại mãi mãi;
   - `tx()` đọc `RxInt revision` trước, rồi quyết định: nếu đang tắt → trả nguyên văn; nếu đích là **tiếng Trung giản thể (`zh-CN`)** → trả nguyên văn mà không gọi API (nội dung bilibili áp đảo là giản thể). Mọi đích khác — kể cả phồn thể, tiếng Quảng Đông, tiếng Ngô và Mân Nam — đều đi qua bộ máy đã cấu hình; **chỉ thuộc nhóm ngôn ngữ Trung Quốc là chưa đủ để bỏ qua dịch**. Sau đó: phục vụ từ bộ nhớ đệm hoặc **xếp hàng**;
   - các chuỗi trong hàng được một **nhóm worker** xử lý, với **áp dụng tăng dần theo từng khối** (mỗi khối trả về lại tăng `revision`, nên chữ cập nhật dần), và kết quả được **lưu bền** (có tiết chế tần suất). Cỡ lô và số luồng đồng thời đi theo bộ máy: **1 mỗi yêu cầu** trên mô hình tích hợp, **≤ 16 với ≤ 10 đang bay** trên API riêng.
3. **Xác định bộ máy.** `TranslateProvider` (`builtin` / `custom`) quyết định URL, khóa và mô hình mà lớp truyền tải dùng; ngoài điều đó, hai bộ máy chia sẻ một đường mã và một danh sách ngôn ngữ — nên đổi bộ máy chỉ là một cài đặt, **không bao giờ là một bộ tính năng khác**.
4. **Lớp truyền tải** dùng lại đúng kênh **truyền phát** đã được kiểm chứng của tính năng tóm tắt video bằng AI — `AiChatService.streamChat` → `{base}/chat/completions` với `stream: true` (tương thích cả với gateway chỉ hỗ trợ truyền phát) — mở rộng để phần dịch dùng được `apiUrl` / `apiKey` / `model` **riêng** và cờ `enable_thinking`. Thay đổi này **tương thích ngược**, nên tóm tắt video vẫn chạy như cũ.
5. **Câu có phần giữ chỗ** đi qua `uiTxP(template, args)`: một câu trọn vẹn chứa `{0}`/`{1}` được dịch như một khóa ổn định (lời nhắc yêu cầu mô hình giữ nguyên phần giữ chỗ), rồi các giá trị được đắp lại — nên những câu kiểu `"共 {0} 条"` được dịch mà không làm hỏng phần động.
6. **Bảng ngôn ngữ** (`app_language.dart`): mỗi `AppLanguage` mang một tên tự gọi để hiển thị, một chuỗi lời nhắc `toModel` mã hóa quy ước chữ viết và vùng miền, cùng một dấu cho biết danh mục chính thức của bilibili có bao phủ nó hay không. Quy tắc chữ viết (giản thể / phồn thể) và yêu cầu nhất quán phương ngữ chỉ **đi tới mô hình qua lời nhắc**, sau đó một lượt chuẩn hóa chữ viết tất định ở phía ứng dụng sẽ sửa những ký tự lạc.
7. **Bình luận** đi qua `uiTxComment(text, id)`, giữ `@ / [biểu tượng] / #chủ đề# / liên kết` nguyên vẹn như token; các đoạn văn bản giàu định dạng có liên kết vẫn được dịch mà vẫn nhận diện được liên kết, và một tập id theo từng bình luận điều khiển nút chuyển «Nguyên văn ⇄ Bản dịch».
8. **Danmaku** (`danmaku/view.dart`): khi công tắc bật, một bộ lắng nghe vị trí chạy qua `[vị trí phát, vị trí phát + 15 giây]` từng giây một và làm nóng `uiTx()` trên nội dung mỗi danmaku, nên chúng được dịch trước khi lên màn hình; khi bật sẽ xóa và vẽ lại khung vẽ.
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

## Nhật ký thay đổi: 2.6.x → 3.10.21

- **2.6.x** — bộ nhớ đệm âm thanh (mô-đun riêng cho video và âm thanh, ghi nhớ lựa chọn gần nhất, có lối vào ở trang video, trang chỉ âm thanh và trình phát âm thanh; giữ nguyên định dạng gốc; chọn được chất lượng) và tải về thiết bị (mục menu riêng: chọn video/âm thanh trước rồi chọn chất lượng; nếu chưa đặt thư mục sẽ mở trình chọn tệp của hệ thống).

- **3.0.x–3.1.0** — mạng tự phục hồi khi ở nước ngoài: theo dõi tình trạng từng máy chủ và chuyển giữa chính và dự phòng, phân giải DNS kèm bộ nhớ đệm, làm nóng kết nối trước, hạ nhiệt sau khi bị kiểm soát rủi ro (412), nhận diện khu vực và chọn thủ công, bài đo tốc độ CDN dùng chung với tầng API; bộ đệm tiến của trình phát nay theo tốc độ bit của luồng video.

- **3.2.0–3.3.3** — nền tảng mạng theo phong cách ứng dụng chính thức: dấu vân tay yêu cầu (buvid/fp/session_id/env), chuyển máy chủ gRPC khi lỗi, bộ chặn thử lại, giới hạn yêu cầu đồng thời mỗi máy chủ, tải trước luồng đầu khi khởi động lạnh, tham số sự kiện luồng chính thức, thứ tự ứng viên CDN kèm phương án dự phòng nước ngoài; tải trước trang thứ hai, hàng đợi tải trước ảnh bìa có giới hạn, tải trước URL phát; sau đó hiển thị dynamics (P3) qua gRPC và các sửa lỗi: lỗi biên dịch thời lượng bộ đệm ở trang âm thanh và lỗi chuyển kiểu khi tải trước bình luận khiến mọi lần thử lại thất bại ngay lập tức.

- **3.3.4** — thẻ dynamics cho bài đăng trả phí, ứng dụng nhỏ, bộ chủ đề và đăng ký; đã sửa lỗi màn hình đầu trang chủ không hiện ảnh bìa nào; đưa các thay đổi từ PiliNara vào (thanh trạng thái, tiếp tục tải sau khi đóng tiến trình, cập nhật media-kit, tránh màn hình đen trên Wayland, chọn chất lượng âm thanh khi lưu đệm); rà soát dịch AI cho toàn bộ văn bản giao diện thêm từ 3.0.5; nhật ký này.

- **3.3.x — phần đuôi dài.** Kết xuất Dynamics (P3) qua gRPC và thẻ động cho nạp tiền, mini-app, bộ chủ đề và đăng ký; sửa lỗi ảnh bìa biến mất ở màn hình đầu của trang chủ; đồng bộ với PiliNara (thanh trạng thái đen, tải xuống tiếp tục sau khi tiến trình bị dừng, cập nhật media-kit, cách xử lý video đen trên Wayland); rồi một lượt hoàn thiện đã làm lại đường ống hình ảnh theo hướng kết nối trực tiếp (sửa cả «ảnh bìa phải kéo để cập nhật» lẫn sự cố dữ liệu diện rộng), chuyển yêu cầu dữ liệu sang kết nối trực tiếp mặc định, đưa âm thanh và video qua proxy phân đoạn đa kết nối, giới hạn chờ tua ở 600 ms và khôi phục hành vi «hiện tiêu đề đầy đủ» trên từng màn hình.

- **3.4.0 — đợt rà soát.** Analyzer về **0 lỗi / 0 cảnh báo**, cả 44 README ngôn ngữ được thêm ghi chú về dịch bằng AI, và danh sách việc còn lại cùng những khác biệt hành vi đã biết so với ứng dụng chính thức được ghi vào `docs/`.

- **3.5.0–3.10.21 — thuật ngữ, dịch, phụ đề, hoàn thiện và sửa lỗi trình phát.** Bảng thuật ngữ lớn lên thành **19 bảng trong năm ngôn ngữ** (12 game cùng hololive, NIJISANJI và THE iDOLM@STER, Silver Palace, Petit Planet Honkai: Nexus Anima, Azur Promilia, hơn 20.100 thuật ngữ) và biết phân giải tên viết tắt, từng phần của tên nhiều đoạn và thuật ngữ nằm giữa câu, có công tắc riêng cho từng bảng. Ngoài ra: track lồng tiếng AI chính thức đi theo ngôn ngữ giao diện, từ khóa thịnh hành ở trang tìm kiếm được dịch và hiển thị hai dòng, hộp thoại cập nhật đọc như văn bản thường thay vì Markdown thô và được dịch trước nên không bao giờ mở bằng tiếng Trung, tự động kiểm tra cập nhật bảng thuật ngữ, và hiện tượng giật khi bật dịch AI đã hết. Lỗi xuất hiện ở 3.6.3 (bật dịch AI có thể để trang trống rồi đóng ứng dụng) đã được sửa ở 3.6.4. Ở 3.6.5, thuật ngữ nhúng không còn chặn phần còn lại của đoạn văn được dịch, màn hình thuật ngữ đi theo giao diện ứng dụng, các bảng bật mặc định và phiên bản ứng dụng tự báo khớp với tag phát hành. 3.6.6 sửa việc phần họ của tên bị mở rộng thành tên đầy đủ, cho màn hình thuật ngữ theo giao diện trở lại (công tắc hoạt động) và để tên chính thức lấn át bản dịch cũ trong bộ nhớ đệm; 3.6.7 sửa bộ đếm kẹt ở 14/15 dù bật hết công tắc, và số liệu hiển thị sai của ba bảng (Reverse: 1999 không nhúng mục nào). 3.6.8 thêm dịch phụ đề bằng AI: phụ đề tiếng Trung được dịch theo từng khối có ngữ cảnh, đệm theo thời gian thực, quản lý từng track, từ điển tiếng Việt ngoại tuyến và định tuyến qua proxy tùy chọn (đóng góp bởi [saukhoai](https://github.com/saukhoai) qua [PR #2](https://github.com/SiqYin/PiliBabel/pull/2)). 3.6.9 chỉnh kích thước nút phụ đề, thêm tự động thiết lập lần đầu với nhận diện ngôn ngữ hệ thống, dịch thông tin phân đoạn trên thanh phát, cho lựa chọn track âm thanh theo ngôn ngữ giao diện và sửa các thông báo chưa dịch. 3.7.0 thêm nhãn HiRes trên thanh phát, sửa lỗi tua và vào lại của trình phát âm thanh, tự động phát hiện mất track âm thanh và khôi phục không mất dữ liệu, đồng thời sửa hiện tượng nhấp nháy thanh tiến trình video khi tua. Bản 3.7.1 đổi nút dịch phụ đề trên ảnh bìa thành một biểu tượng đơn giản cùng cỡ với nút dịch ảnh bìa và đặt ngay phía trên nó, giải thích hai nút một lần khi mở lần đầu, bắt đầu dịch trước phụ đề ngay khi mở video, và không còn coi «không có phụ đề / chưa đăng nhập» là lỗi. Bản 3.7.2 sửa lỗi khiến dịch phụ đề không bao giờ thành công: thay vì loại từng dòng trùng bản gốc, nay kiểm tra cả khối (miễn trừ các ngôn ngữ họ Hán), yêu cầu theo lô thất bại thì lui về dịch từng dòng, bỏ các mốc thời gian hỏng, tác vụ bị kẹt kết thúc kèm nguyên nhân thật, cả thành công lẫn thất bại đều có thông báo, và các thông báo như «chưa đăng nhập» cũng được dịch. 3.7.3 rà soát toàn bộ chuỗi phụ đề: anime nay dùng chung một khóa định danh giữa tác vụ nền và trình phát, nên bản dịch đã xong thực sự được tìm thấy và «xóa bản dịch» xóa đúng tệp; nhấn hai lần không còn biến thành công thành thất bại; các track đã tải mang mã ngôn ngữ đích đầy đủ, nên chuyển giữa giản thể, phồn thể, Quảng Đông và Ngô không còn gắn sai kiểu chữ; các mốc thời gian lộn xộn được sắp xếp trước khi làm sạch, track rỗng không còn bị coi là tải thành công, tiếng Nhật và tiếng Hàn không còn bị coi là chưa dịch, trạng thái nhiều phần được tổng hợp thay vì ghi đè, và mọi thông báo phụ đề đều được dịch trước. 3.7.4 sửa lỗi nút lưu cache phụ đề có thể quay mãi không dừng: các tác vụ hàng loạt giờ luôn kết thúc (một phần không có phụ đề không còn chặn cả bộ), cùng một tập mở từ các lối vào khác nhau không còn bị dịch hai lần hay bỏ sót, thông báo hoàn thành và lỗi luôn đến nơi, tên track tiếng Việt không còn nháy tiếng Trung trước, tải phụ đề cũng thử địa chỉ v2, và bản dịch hỏng không bao giờ bị sao chép vào video ngoại tuyến. 3.7.5 khiến dịch danmaku thực sự hiệu quả: cả phân đoạn được dịch sẵn theo lô nên bình luận lên màn hình đã là bản dịch; hàng đợi dịch không còn để tiêu đề vừa tải bị bỏ đói sau các chuỗi làm nóng sẵn; vòng tiến độ nút bìa chuyển thành dấu tick ngay khi đầy và dễ đọc hơn khi đang tải; các track dịch cũ chỉ mang mã ngôn ngữ chính được khôi phục thay vì dịch lại; và kho release-notes lại hoàn chỉnh. 3.7.6 thống nhất vòng tiến độ của cả hai nút trên bìa: cả hai giờ dùng cùng một vòng 17 pixel với tiến độ xác định, lấp đầy theo chiều kim đồng hồ từ số 0 thay vì quay mãi không dừng; đồng thời đã sửa lỗi khiến tác vụ hàng loạt (bộ sưu tập / nhiều phần) xung đột với khóa trạng thái của phần được chọn — giờ phần đó thực sự bắt đầu dịch và hàng loạt có thể kết thúc. 3.7.7 biến các nút bìa thành cột ba nút — danmaku, phụ đề và dịch bìa: mỗi nút nhỏ khi nghỉ, phình to khi tải và co lại với dấu tích xanh khi xong, cả cột né sang một bên mượt mà khi có nút to lên; vòng bìa giờ hiển thị tiến độ tải thật; dịch trước danmaku có nút riêng, chạm là lấy tất cả phân đoạn và dịch theo lô; tên người đăng luôn dùng dạng đầy đủ của bảng thuật ngữ trong khi tiêu đề và bình luận giữ dạng rút gọn — スターレイル cũng có dạng rút gọn riêng là スタレ. 3.7.8 tiếp tục đà tốt đẹp: bảng giới thiệu lần đầu giờ giải thích cả ba nút trên bìa (danmaku, phụ đề và dịch bìa); mở video sẽ tự động bắt đầu dịch trước danmaku cùng lúc với phụ đề; dịch trước danmaku chuyển sang cùng nhóm worker song song giúp phụ đề tức thì; và các yêu cầu nhận diện bìa được xếp hàng theo thứ tự chạm với tự động thử lại khi cổng dịch vụ quá tải — chạm vài bìa liên tiếp không còn làm hỏng những nút đầu và 504 tự phục hồi. 3.7.9 thêm phản chiếu giao diện từ phải sang trái: khi ngôn ngữ giao diện viết từ phải sang trái (tiếng Ả Rập, Do Thái, Uyghur và các biến thể chữ Ả Rập/Do Thái khác), điều hướng, danh sách, căn lề và khoảng cách tự động phản chiếu; hình ảnh và nội dung video không bao giờ bị lật — thanh thời gian của trình phát vẫn từ trái sang phải. Cột nút dịch bìa và các nhãn cũng đổi bên theo hướng đọc. 3.7.10 thêm phản chiếu giao diện từ phải sang trái: khi ngôn ngữ giao diện viết từ phải sang trái (tiếng Ả Rập, Do Thái, Uyghur và các biến thể chữ Ả Rập/Do Thái khác), điều hướng, danh sách, căn lề và khoảng cách tự động phản chiếu; hình ảnh và nội dung video không bao giờ bị lật — thanh thời gian của trình phát vẫn từ trái sang phải. Cột nút dịch bìa và các nhãn cũng đổi bên theo hướng đọc. 3.7.11 bố trí ba nút trên bìa theo hàng ngang thay vì hàng dọc — dịch bìa neo ở góc, rồi phụ đề, rồi danmaku — cùng hiệu ứng phóng to/thu về và cơ chế đẩy nhường giờ chạy theo chiều ngang; mirror RTL theo hướng đọc. 3.7.12 thêm hủy/hoàn tác cho ba nút trên bìa: chạm vào nút đang tải sẽ dừng công việc, xóa mọi thứ nó đã lưu cache và đưa nút về trạng thái nghỉ; nút đã hoàn tất (dấu tích xanh) chạm lần nữa cũng được thu hồi và xóa cache — kể cả công việc thành công vẫn luôn có thể hủy. 3.7.12→3.8.0: danmaku chuyển sang bản dịch ngay tại chỗ — nếu bản dịch chưa kịp khi hiển thị, văn bản sẽ tự động đổi khi bản dịch về phía sau, không cần khởi động lại phát. Ba nút trên bìa giờ nằm ngang (dịch bìa, phụ đề, danmaku), popup giới thiệu lần đầu mô tả từ trái sang phải, và bộ dựng canvas_danmaku đã được đưa vào kho để hỗ trợ thay tại chỗ. 3.7.12→3.8.1 khép lại thời 3.7: phụ đề được gia cố toàn tuyến, danmaku dịch trước với chuyển đổi tại chỗ, nhận diện bìa có hủy/hoàn tác, mirror RTL với hiệu ứng lật mượt — và mọi ngôn ngữ giờ tìm được bằng tên tự gọi hoặc tên tiếng Anh (có cả Uyghur). 3.8.2 biến việc đổi hướng thành an toàn và tìm kiếm thành liền mạch: hiệu ứng lật khi bật mirror không còn làm màn hình tối thẫm — giao diện xoay cạnh, đổi hướng tại chỗ rồi mở ra lại; cách cũ gắn navigator hai lần đã được thay thế. Bộ chọn ngôn ngữ còn loại các ký tự điều khiển vô hình khỏi văn bản dán vào, tự chỉnh hướng ô tìm kiếm theo nội dung gõ và cập nhật kết quả ngay tức thời — không cần Enter. 3.8.3 đưa biểu tượng thương hiệu trở lại nơi nó đã trống rỗng: avatar «tất cả người đăng» ở phần động thái và logo của bảng lưu hiển thị lại logo màu thật, thay cho chiếc đĩa đơn sắc còn sót lại khi artwork viền cũ được thay bằng artwork gradient tràn khung. 3.8.4 hợp nhất các bản gia cố do saukhoai đóng góp: việc chờ một tuyến proxy dịch giờ hết thời gian sau 60 giây và những người chờ bị bỏ rơi không còn có thể chiếm chỗ vừa được giải phóng; một công tắc mới (bật theo mặc định) quyết định việc phát có thể tạm dừng khi bộ đệm phụ đề thời gian thực tụt lại hay không, và việc phát luôn tiếp diễn khi công việc phụ đề bỏ cuộc; mười một nhãn cố định khác có bản dịch tiếng Việt ngoại tuyến. 3.8.5 bắt đầu dịch phụ đề từ đúng mốc thời gian mà bạn thực sự bắt đầu phát: xem tiếp một video dài không còn phải dịch hết phần phía trước trước đã, còn mở từ 0:00 thì vẫn y như cũ. 3.8.6 khiến huy hiệu HiRes trên thanh trình phát thực sự xuất hiện: trước đây nó đọc một trường thường bên trong khối phản ứng, điều mà GetX từ chối thẳng, nên nó chưa từng được hiển thị kể từ 3.7.0; giờ đây nó nằm bên trái phần thông tin phân đoạn, tự ẩn khi video không có track HiRes, sáng lên khi phát HiRes và có thể chạm để chuyển giữa HiRes và track không-HiRes tốt nhất. 3.8.7 — Tâi-gí. 3.8.8 sửa ô tìm kiếm ngôn ngữ — danh sách lọc ngay khi gõ, không cần nhấn Enter — và thêm hai công tắc cho bản dịch tự động phụ đề và danmaku khi mở video (mặc định cả hai đều bật). 3.8.9 hoàn thiện hai công tắc tự động dịch (tắt đi thì mọi bản dịch tự động của phụ đề và danmaku thực sự dừng lại), tách bộ nhớ đệm bản dịch theo ngôn ngữ và tăng tốc dịch danmaku. (3.8.10, 3.8.11, 3.8.12) (3.8.10, 3.8.11, 3.8.12, 3.8.13) Trong 3.8.12 / 3.8.13 / 3.8.14 / 3.9.0 / 3.9.1 đã chuyển các tính năng của PiliNara: tìm kiếm `#tag`, ẩn nhãn thanh bên, âm lượng bằng con lăn, số av, phân đoạn jumpscare, tua lùi liên tục, xoay video, độ trong suốt SuperChat, dừng trò chuyện AI và bảng phân đoạn. **3.9.2 / 3.9.3** mở rộng bảng thuật ngữ tích hợp từ 11.742 lên 19.482 mục (Genshin 5.788, Star Rail 2.823, ZZZ 1.815, Wuthering Waves 1.443), bổ sung tên trò chơi cho cả 15 bảng (异环 trong tiếng Nhật nay là NTE) và thêm dạng đầy đủ/dạng viết tắt cho mọi bảng mới. 3.9.4 khiến biểu tượng tải xuống của trình phát âm thanh làm đúng điều nó hứa: trước đây nó mở bộ nhớ đệm trong ứng dụng, ghi vào kho của ứng dụng nên trong thư mục của bạn không thấy gì. Nay nó lưu âm thanh vào thư mục tải xuống bạn đã chọn, mục bộ nhớ đệm cũ vẫn nằm trong menu ⋮, cả hai đều có dòng phụ đề nói rõ tệp sẽ ở đâu. 3.9.5 giúp mọi ô tìm kiếm dùng được với cả chữ Hán giản thể lẫn phồn thể: từ khoá được tự động tìm theo cả hai dạng chữ rồi gộp kết quả (kể cả dạng thay thế cho các chữ có nhiều ứng viên như 發/髮 và 幹/乾). Những ô tìm kiếm trước đây chưa đi qua phần dịch từ khoá bằng AI — livestream, trang UP, bình luận, chủ đề, nhắc @, danh sách tải, cài đặt, danh sách video âm nhạc — giờ cũng nối vào cùng một quy trình. 3.9.6 làm mọi ô tìm kiếm ngoài màn hình chính hiện kết quả ngay khi bạn gõ (chống dội 200ms, không cần Enter) — lịch sử, yêu thích, xem sau, đang theo dõi, danh sách tải, livestream, trang UP, bình luận, chủ đề và nhắc @. Thanh phân đoạn dưới video giờ tự xuống dòng cho tiêu đề dài tới tối đa 3 dòng trong chính phân đoạn của nó (tràn thì dấu ba chấm); cỡ chữ cố định và thanh tự điều chỉnh chiều cao thay vì thu nhỏ chữ đến mức không đọc nổi. 3.9.7 thêm bên dưới bộ chọn ngôn ngữ ứng dụng một công tắc «theo ngôn ngữ hệ thống / khóa lựa chọn của tôi»: mặc định, ứng dụng giờ theo ngôn ngữ hệ thống mỗi lần mở — nếu ngôn ngữ đã chọn khác, một hoạt hình hướng dẫn cuộn tới ô đó, mở danh sách và chuyển tự động (cái bạn tự chạm trong lúc đó mới là quyết định); khi quay lại «theo» sẽ căn chỉnh ngay. Ở «khóa», không còn tự chuyển nữa. Phần hướng dẫn chỉ hiện ở lần cài đầu đã được bỏ, gộp vào một luồng duy nhất này. 3.9.8 sửa hai lỗi cài đặt phông chữ mà @masktao đã báo (#5, #6) — cảm ơn bạn đã báo cáo! Ở bố cục hai cột của cửa sổ rộng, trang phông chữ trước đây không hề có nút Đặt lại/Áp dụng nên thay đổi âm thầm trở lại sau khi khởi động lại — cặp nút ấy nay nằm ở chân trang nhúng (và Áp dụng không còn đóng cả trang cài đặt); tìm kiếm cài đặt cuối cùng cũng lập chỉ mục các mục cấp trang (phông chữ, dịch AI, giao diện, WebDAV, Giới thiệu) trước đây hoàn toàn vắng mặt. 3.9.9 tách hẳn trang chỉ nghe khỏi video: trang tự lấy luồng âm thanh và phát ngay khi âm thanh sẵn sàng, còn yêu cầu luồng đang chờ, các tác vụ phụ đề và trình phát bị treo phía video sẽ bị bỏ ngay khi vào — video không tải được không còn kéo âm thanh xuống theo. Nếu đường truyền không phản hồi, địa chỉ ứng viên kế tiếp được thử rồi lấy lại luồng, kèm dòng «Đang tải âm thanh» thay cho hai con số 00:00 đứng im. 3.9.10 tăng cỡ chữ hiển thị thời gian của trình phát từ 10 cố định lên 12 và cho nó tuân theo «Cài đặt → Phông chữ → Cỡ chữ» (trước đây chỉnh mục này không có tác dụng). Đồng thời khôi phục việc kéo cửa sổ không có thanh tiêu đề: một dải trong suốt ở trên cùng kéo cửa sổ (nhấp đúp để phóng to/khôi phục), và ở chế độ toàn màn hình trong ứng dụng hoặc PiP trên máy tính, có thể kéo chính hình ảnh để di chuyển cửa sổ. Cảm ơn @masktao đã báo lỗi (#7, #8). 3.10.0 đồng bộ nhiều tính năng từ upstream PiliPlus 2.2.1 / PiliNara: bật/tắt bộ lọc danmaku kèm biểu ngữ tạm dừng, mật độ danmaku cho video đã lưu, lọc từ khóa tên người bình luận, danh sách bài viết đảo ngược, bình luận dạng luồng, chuẩn hóa âm lượng ngoại tuyến, trace xem trực tiếp, và trang quản lý huy hiệu fan với tự động đeo. Cũng sửa hàng đợi tải xuống sau khi đổi chất lượng, lấy buvid ẩn danh, lỗi luồng DASH rỗng, điều hướng bài viết/dynamic và thiếu dữ liệu âm lượng trong mục tải xuống. 3.10.1 bổ sung trình chỉnh bố cục trình phát toàn màn hình (kéo điều khiển giữa tiêu đề/hành động/dưới/trái/phải, ẩn và khôi phục theo hướng), tỷ lệ khung kéo được trên trang video với mục «Tỷ lệ trang», sửa vùng an toàn và kích thước xem trước của trình chỉnh dọc, hoãn toàn màn hình macOS đến sau khi xác nhận nhấp đúp, và đồng bộ UI bảng tải xuống cùng hoàn thiện dynamic fold_action từ upstream. 3.10.2 sửa bản dịch giao diện ở «Trang chủ → Tin nhắn → Lượt thích đã nhận»: tiêu đề Mới nhất/Tất cả, «đã thích danmaku/bình luận/video của tôi», biệt danh người thích, nội dung bình luận/danmaku của tôi và tiêu đề video, cùng các văn bản tương ứng ở «Chi tiết lượt thích» nay đều được dịch. 3.10.3 hoàn tất đồng bộ upstream: bình luận dạng luồng đầy đủ với thụt lề, thu gọn/mở rộng và danh sách bình luận có thể thu gọn, nội dung bài viết đảo ngược, trường proto mới (ReplyInfo/HotReplyInfo/HotspotCard/FoldCard), điều hướng bài viết thống nhất, quay lại ESC của main qua maybePop, thẻ quản lý bộ lọc danmaku trong cài đặt live, dịch vụ start/stop live-trace và chuyển mô hình live_dm_block → live_info_by_user. 3.10.4 tách bộ điều khiển phòng live thành mười một mô-đun mixin (tái cấu trúc, không đổi hành vi, khoảng 1330→554 dòng) và đưa các văn bản giao diện mới thêm vào ứng dụng qua quy trình dịch bằng AI. 3.10.5 bổ sung điều khiển 'số danmaku' vào bố cục trình phát toàn màn hình, hiển thị số danmaku của phần hiện tại ở phần đầu. 3.10.6 sửa lỗi không thể đổi lại tốc độ phát sau lần đầu, và danh sách CDN nơi mọi bài kiểm tra tốc độ đều thất bại và CDN đã chọn bị bỏ qua khi phát theo yêu cầu (giật). Cảm ơn @masktao đã báo cáo. 3.10.7 giới hạn tiêu đề thẻ video gợi ý trên trang chủ tối đa hai dòng và bố cục gọn hơn, giống bản web. Cảm ơn @masktao đã báo cáo. 3.10.8 khôi phục thanh bên video liên quan về một cột và sửa tùy chọn 'hiển thị tiêu đề đầy đủ' (mặc định hai dòng, đầy đủ khi bật). Cảm ơn @masktao đã báo cáo. 3.10.9 bổ sung nút 'đóng cửa sổ' ở cuối thanh điều hướng bên trái khi thanh tiêu đề hệ thống bị ẩn. Cảm ơn @masktao đã góp ý. 3.10.10 đổi tên tệp sao lưu cài đặt thành pilibabel_settings (không còn piliplus) và giữ khả năng khôi phục bản sao lưu cũ. Cảm ơn @masktao đã báo cáo. 3.10.11 đặt mặc định 'hiển thị tiêu đề đầy đủ' theo ngôn ngữ đích: tiếng Trung (giản/phồn), tiếng Quảng Đông, tiếng Ngô (giản/phồn) và tiếng Hokkien Đài Loan tắt (tối đa hai dòng), các ngôn ngữ khác (kể cả Tâi-gí) bật; nút luôn có thể chỉnh thủ công. Cảm ơn @masktao đã báo cáo. 3.10.12 sửa lỗi bản dịch dừng sau khi đổi ngôn ngữ đích của dịch AI (trước đây phải khởi động lại) và thêm ba bảng thuật ngữ trống: Silver Palace, Petit Planet, Honkai: Nexus Anima. 3.10.13 cập nhật cả 18 bảng thuật ngữ lên phiên bản game mới nhất (Star Rail 4.7, ZZZ 3.3, Arknights 2.7.91, Genshin lấy lại dữ liệu HoYoWiki, Wuthering Waves đến 4.0) — 19.482 → 19.876 mục — và điền ba bảng trước đây để trống: Silver Palace (21), Petit Planet (25) và Honkai: Nexus Anima (105). 3.10.14 cho phép điều chỉnh ngưỡng tiếp tục của tạm dừng tự động khi phụ đề thời gian thực không đủ (5–120 giây, mặc định 15) với thanh trượt, ô nhập số và hiển thị số giây trực tiếp; sửa lỗi tạm dừng lặp lại ngay cả khi đã tắt 'chờ dịch xong'. Cảm ơn @masktao đã báo cáo. 3.10.15 bổ sung lịch sử xem cục bộ khi chưa đăng nhập (mặc định 200 mục, tùy chỉnh giới hạn, lọc, tìm kiếm và phát tiếp) và sửa lỗi MediaProxy khựng ở cuối video nhờ phân mảnh cửa sổ trượt theo tầng và bảo vệ cuối video. Cảm ơn @mklm1525 đã đóng góp PR #16 và PR #17. 3.10.16 bổ sung bảng thuật ngữ Azur Promilia 5 ngôn ngữ (263 mục), thêm README và mục tiêu dịch trong ứng dụng bằng chữ Mông Cổ truyền thống viết ngang từ trái sang phải (README.mn-Mong.md, mn-Mong), đồng thời tích hợp sẵn phông chữ Noto Sans Mongolian (~328 KB, SIL OFL 1.1) để hiển thị rõ nét không cần phông hệ thống. Bản 3.10.17 làm lại luồng dịch tiếng Mông Cổ truyền thống (mn-Mong) tích hợp sang một yêu cầu tiếng Mông Cổ Kirin (mn) nhanh gọn kết hợp chuyển tự ngoại tuyến bằng Dart thuần từ @gege-mn/gege-converter (MIT, từ điển nén ~345 KB, 87 chuỗi UI ngoại tuyến, chú thích xanh dương và tự sửa bộ nhớ đệm 3.10.16), đồng thời khôi phục phông LXGW WenKai và phông tùy chọn trên danmaku, phụ đề và giao diện bằng cách rút gọn Noto Sans Mongolian còn đúng glyph Mông Cổ (~328 KB) và đặt mặc định enableCustomDanmakuFont = true. 3.10.18 relaxes realtime-subtitle playback gating: playback resumes as soon as the subtitle chunk at the current position is translated (it no longer waits for the whole video), and the buffer setting now controls how many seconds of subtitles are prefetched ahead. Thanks to @masktao for reporting. 3.10.19 fixes Traditional Mongolian (mn-Mong) layout and numerals: reduced line height so 4-line titles and multi-line buttons are no longer clipped or overflowing, and transliterates Arabic digits and Western punctuation in translations to Traditional Mongolian script digits/punctuation. Thanks to @masktao for reporting. 3.10.18~3.10.19 added the Traditional Mongolian option. 3.10.20 saves video covers at their original resolution by stripping Bilibili's @resize/format suffix, so a saved cover is always the full-quality original image. 3.10.21 fixes the fallback when opening external links: if the matching app is missing (e.g. Google Maps), it now opens the web page in the browser with a clear message instead of dumping the raw exception.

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
