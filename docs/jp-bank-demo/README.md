# Mô phỏng chuyển khoản tại Nhật cho đội sale

**Bản thử 0.7.1+10 · 18/12/2026 · Flutter cho Android và iPhone**

Nhân viên chọn một bộ dữ liệu mẫu trên điện thoại, tìm biểu tượng ứng dụng, hướng dẫn khách xem tài khoản, tra cứu giao dịch và nhập lệnh chuyển khoản. Khi hệ thống mô phỏng báo hạn chế giao dịch, nhân viên giải thích kết quả rồi có thể diễn tập lại. Toàn bộ buổi hướng dẫn thực hiện được khi bật chế độ máy bay sau khi thiết bị đã cài và kích hoạt bản phát hành.

**Đã có bản thử trên nhánh `feature/jp-bank-demo`** từ `core_branch@a4fe3d7`. Xem [hướng dẫn chạy, chỉnh cấu hình và ký trên hai máy Mac](../../README.md), [Ảnh giao diện](previews/README.md) và [trang so sánh trực tiếp với video](doi-chieu.html). Nhấn giữ icon ngân hàng trên Home mô phỏng rồi chọn **デモ設定** hoặc nhấn giữ tab **アカウント** để chỉnh dữ liệu.

[Hướng dẫn hai trang Home và App Store](07-home-search.md) · [Đối chiếu nội dung ảnh mẫu](09-doi-chieu.md)

## Cài cá nhân trên iPhone

[Mở sổ tay build IPA có hình minh họa](08-build-ipa.html) trong Safari hoặc Chrome. Giữ thư mục [ipa-hinh](ipa-hinh) cùng cấp với tệp HTML. Có hai cách xuất IPA, kiểm tra chữ ký, hướng dẫn cài đặt và bảng tra lỗi.

Ngày 20/12/2026 đã build bản **0.7.1 (11)**, ký Development và mở trên iPhone 14 Pro Max. Phiên bản trong mã nguồn vẫn là `0.7.1+10`. Số 11 được truyền qua `--build-number` trong thư mục dựng riêng. Flutter Analyze không báo lỗi, 55 bài kiểm thử đã qua, công cụ kiểm tra xác nhận 113 icon.

## Kiểm tra bản 0.7.1+10

- Flutter 3.41.6 trên máy Mac ký iOS đã chạy phân tích tĩnh và 54 bài kiểm thử. Đã kiểm tra 110 tệp SVG và 110 tệp vector tương ứng trong IPA. Kiểm thử ở mật độ 2× và 3× kiểm tra biểu tượng bài tập, 14 ô Home và 23 dịch vụ khi cuộn danh mục. Tên dài của ngân hàng được kiểm tra ở chiều rộng 375 điểm cả khi mở bàn phím. Mã nguồn dùng thư mục dựng sạch để tránh các tệp cũ của dự án gốc. Không đổi Team trong mã nguồn.
- Đã xuất IPA ký Development, kiểm tra chữ ký và quyền cài theo profile, cập nhật và mở **振込デモ** trên iPhone 14 Pro Max. Trên thiết bị thật mới xác nhận cài đặt, phiên bản và tiến trình sau khi mở.
- Đã chụp 28 trạng thái ứng dụng và màn hình chính iOS trên hai máy mô phỏng iOS 26, gồm iPhone SE 375 × 667 ở 2× và iPhone 14 Pro Max 430 × 932 ở 3×. Đối chiếu với video và 27 ảnh màn hình. Với ảnh 750 × 1334, hàng biểu tượng dịch vụ đầu tại y = 349–402 px và dòng nhãn tại y = 420–438 px ở cả mẫu và bản dựng. Đây là mốc đo bố cục của một vùng.
- Dữ liệu đào tạo, hướng dẫn bảo vệ mẫu đăng nhập, phông chữ, bàn phím, nền hệ thống, khoảng cuộn và thời điểm chụp chuyển cảnh có khác biệt. Một số đoạn ghi hình bị đen. Chưa thể xác nhận độ trùng khớp tuyệt đối hoặc toàn bộ thao tác trên máy thật.
- Nhấn giữ biểu tượng hoặc tab **アカウント** để chọn [cấu hình](02-du-lieu-local.md). Nhóm tin tức, ưu đãi và hạn mức có thể chỉnh bằng tiếng Nhật hoặc tiếng Việt. Mẫu 0円 chỉ áp dụng sau khi xác nhận và lưu.
- Các ảnh trong `previews/` và phép đo cũ là tài liệu tham khảo của bản trước. Có thể chạy `flutter test --dart-define=WRITE_PREVIEWS=true` trong một bản sao để tạo lại ảnh, trong đó `previews/ref/` chứa các màn hình mới. Ảnh gốc và video có dữ liệu cá nhân được giữ riêng trên máy thử.
- Bản APK và kết quả so sánh video cũ thuộc các đợt kiểm tra trước. Bản 0.7.1+10 chưa được dựng lại cho Android hoặc xuất IPA Ad Hoc.

## Kết quả phân tích và kế hoạch ban đầu

| Vấn đề | Đề xuất |
|---|---|
| App nào trong video? | **PayPay銀行** là app đang dùng. **みずほ銀行** là ngân hàng nhận được chọn. **ゆうちょ銀行 / JP Bank** chỉ là một ô trong danh sách. Tên file dễ gây nhầm khi tìm tài nguyên. |
| Điểm kết thúc | Ở khoảng 02:17, thao tác đi tiếp với 100円 dẫn về lịch sử chuyển và mở thông báo **取引制限エラー**. Không suy diễn lý do tài khoản bị hạn chế. Không trừ tiền, không sinh chứng từ thành công. |
| Home và tìm kiếm | Mô phỏng trang điện thoại trong ứng dụng, lưới bốn cột và một kết quả tìm kiếm duy nhất. Video chỉ ghi thao tác chạm icon. [Home và Search](07-home-search.md) được kiểm tra thêm theo hai ảnh tham chiếu. Ô tìm rỗng hiện bốn gợi ý trang trí. |
| Độ giống trên 95% | Có thể đặt mục tiêu cho **bố cục và thao tác** trên một máy chuẩn. Cần chấm trên iPhone thật trước khi cam kết. Video 384 × 848 đã nén không xác định được chính xác font, ảnh gốc hay kích cỡ theo point. |
| Tái sử dụng core | Giữ cách tổ chức, Cubit, thiết lập ngôn ngữ và mẫu kiểm thử. Dựng lại phần khởi động và cấu hình native trên nhánh này để loại bỏ dịch vụ mạng, khóa ký và nhận diện dự án cũ. |
| Cài cho sale | Ưu tiên APK ký riêng và Ad Hoc cho nhóm iPhone nội bộ cố định có thể đăng ký máy. Nếu đội máy thay đổi thường xuyên, đánh giá Custom App qua Apple Business. Cần kiểm tra máy build iOS ngay từ ngày đầu. [Điều kiện và nguồn chính thức](05-phan-phoi.md) |
| Công sức | Ước tính **15–22 ngày công** với một lập trình viên Flutter đã quen core, người duyệt tiếng Nhật và máy thử sẵn sàng. Tách riêng thời gian chờ tài khoản, duyệt ứng dụng, cấp quyền thương hiệu và thiết bị. [Bảng công việc](06-ke-hoach-va-kiem-thu.md) |

## Đọc và dùng bộ tài liệu

1. Mở [Bảng đối chiếu video](doi-chieu.html) bằng trình duyệt trên máy. Chọn `jp_bank.mp4` trên Desktop, bấm mốc để dừng tại khung tương ứng. Có thể đọc chú thích khi chưa chọn video. Không cần máy chủ.
2. Duyệt [luồng và hành vi từng màn](01-luong-nghiep-vu.md) với sale. Phân biệt rõ những gì camera ghi lại và những gì cần bổ sung.
3. Duyệt [cấu hình và cách lưu](02-du-lieu-local.md) cùng [ví dụ hoàn chỉnh](scenario.example.json) và [JSON Schema](scenario.schema.json). Dữ liệu mẫu thay tên riêng, số tài khoản, lịch sử và nhận diện.
4. Kiểm tra [phạm vi tái sử dụng core](03-tach-core.md) và [điều kiện phát hành](05-phan-phoi.md) trước khi làm nhiều màn hình.
5. Dùng [số đo giao diện và danh mục tài nguyên](04-thiet-ke.md) để dựng thử, sau đó chạy [kế hoạch nghiệm thu](06-ke-hoach-va-kiem-thu.md).

### Đã kiểm tra ở giai đoạn đặc tả

- Bảng đối chiếu đọc được video gốc trên Chrome khi máy thử ở chế độ offline của trình duyệt. Đã kiểm tra 26 mốc với ảnh Flutter tương ứng và tám chiều rộng từ 320 đến 1.250 px. Không ghi nhận yêu cầu HTTP từ trang.
- Tệp mẫu qua kiểm tra JSON Schema draft 7 có xác minh định dạng ngày giờ. Đã thử 11 trường hợp sai cấu trúc hoặc định dạng, kiểm tham chiếu và tính độc lập ba số dư sau giao dịch. Kết quả cuối là 371円.
- Các kiểm tra trên chỉ áp dụng cho bộ tài liệu. Khả năng cài đặt, hoạt động offline và mức giống của app Flutter cần kiểm trên bản dựng thực tế.

## Cần chuẩn bị trước đợt thử trên thiết bị

| Ai | Cần quyết định hoặc cung cấp | Mặc định đề xuất nếu chưa có |
|---|---|---|
| Quản lý sale | Số lượng máy theo hệ điều hành, máy do công ty quản lý hay cá nhân, phiên bản thấp nhất, tần suất đổi máy và yêu cầu offline dài nhất | Thử trên một iPhone và một Android, sau đó mới mở rộng |
| Người phụ trách nghiệp vụ | Xác nhận kịch bản kết thúc bằng lỗi, danh sách trường cần chỉnh, nội dung tiếng Nhật và số ngân hàng cần chọn được | Mẫu lỗi duy nhất, chín ô ngân hàng mẫu, một người nhận mới và một người trong lịch sử |
| Chủ sản phẩm | Có yêu cầu dùng đúng thương hiệu và có quyền sử dụng logo, biểu tượng, hình nền, font hay chưa | Dùng tên `振込デモ`, icon tự thiết kế, dữ liệu hư cấu và nhãn `デモ・送金されません` luôn thấy |
| Thiết kế và QA | Nếu có, cung cấp PNG gốc phần ngân hàng đã che dữ liệu cá nhân, model máy và bản iOS | Dùng mốc đo từ video, chọn máy chuẩn ở buổi dựng thử |
| IT | Apple Developer team, máy Mac hoặc CI phù hợp, quyền ký, App ID mới, người giữ khóa Android và quy trình cài thử | Chưa chia sẻ tệp cài đặt. Không gửi mật khẩu, khóa riêng hay thông tin khách hàng qua tài liệu |

**Ranh giới bản đầu.** Giao diện hướng dẫn bằng tiếng Nhật, trình chỉnh sửa bằng tiếng Nhật và tiếng Việt, điện thoại dọc, một kịch bản đang dùng trên mỗi máy. Có thể đặt lại lượt demo mà vẫn giữ cấu hình. Không đăng nhập ngân hàng, không xác thực người nhận thật, không API, không thống kê từ xa. Không đưa video, ảnh trích, mẫu mở khóa hoặc dữ liệu cá nhân vào mã nguồn. Mọi thay đổi cấu hình trên một máy chỉ có hiệu lực ở máy đó.
