# Ảnh kết xuất từ Flutter

[Thao tác trên màn hình chính](../07-home-search.md) · [Đối chiếu 27 ảnh ngân hàng](../09-doi-chieu.md)

## Hai trang ứng dụng và thư viện

| Trang thứ nhất | Trang thứ hai | Thư viện ứng dụng |
|---|---|---|
| ![Trang đầu](sim/home.png) | ![Trang thứ hai](sim/page2.png) | ![Thư viện](sim/library.png) |
| **Nhấn giữ** | **Ẩn hoặc xoá** | **Sắp xếp** |
| ![Menu nhanh](sim/menu.png) | ![Hai lựa chọn](sim/remove.png) | ![Chỉnh lưới](sim/edit.png) |

[Trang tiện ích khi vuốt sang phải](sim/today.png) · [Logo khi mở ứng dụng](sim/logo.png) · [Chọn ngân hàng sau khi cuộn](ref/26-banks-scroll.png)

## App Store mô phỏng

| Today | Kết quả tìm kiếm | Chi tiết và nút mở |
|---|---|---|
| ![Today](sim/store.png) | ![Tìm PayPay銀行](sim/store-search.png) | ![Mở bản thực hành](sim/store-detail.png) |

## Video đối chiếu

[Mở trang đối chiếu](../doi-chieu.html) trong trình duyệt rồi chọn `jp_bank.mp4` trên Desktop. Chọn mốc hoặc phát liên tục để xem ảnh Flutter bên cạnh video. Bấm **Chồng ảnh** để kiểm tra vị trí và khoảng cách, dùng thanh trượt để điều chỉnh độ đậm ảnh Flutter. Trình duyệt đọc tệp cục bộ. Có 26 mốc đối chiếu, gồm ba trạng thái sau khi cuộn và khung chờ mở sao kê.

## Home và Search ở 430 × 932 điểm

| Trang đầu | Gợi ý trước khi nhập | Vùng trên bàn phím |
|---|---|---|
| ![Lưới, nhãn 検索 và dock](iphone/932-launcher.png) | ![Gợi ý ở trạng thái chưa hiện bàn phím](iphone/932-search.png) | ![Vùng Flutter trên bàn phím 320 điểm](iphone/932-search-ime.png) |

Ảnh cuối chỉ chụp vùng Flutter phía trên bàn phím. [Xem tiêu chí đo theo ảnh tham chiếu](../07-home-search.md) và [ảnh thẻ gợi ý ở 390 × 844](30-suggestions.png).

## Luồng thực hành

Ảnh dưới đây được kết xuất ở kích thước logic 390 × 844, độ phân giải PNG 585 × 1.266. Vùng trống trên cùng dành cho hệ điều hành. Đã bật hiệu ứng bóng khi kết xuất. Widget test không hiển thị đồng hồ, Dynamic Island, bàn phím hay thanh Home thật. Các ảnh này chưa được xác minh trên iPhone thật.

| Điện thoại · H0 | Tìm kiếm · H1 | Khởi động · L0 |
|---|---|---|
| ![Home với 22 biểu tượng](01-launcher.png) | ![Một kết quả tìm kiếm](02-search.png) | ![Biểu tượng luyện tập](14-splash.png) |
| **Vẽ thử · L1** | **Chờ · L2** | **Tổng quan · B0** |
| ![Lưới luyện tập](03-practice.png) | ![Đợi mở màn hình](21-practice-wait.png) | ![Số dư và dịch vụ](04-overview.png) |
| **Tài khoản · B1** | **Dịch vụ · B2** | **Sao kê · S1** |
| ![Tài khoản mẫu](05-account.png) | ![Nhóm dịch vụ](06-services.png) | ![Ba dòng sao kê](07-statement.png) |
| **Lịch sử · T0** | **Ngân hàng · T1** | **Chi nhánh · T2** |
| ![Lịch sử](08-transfer.png) | ![Chọn ngân hàng](09-banks.png) | ![Tìm chi nhánh](15-branch.png) |
| **Biểu mẫu · T3** | **Nhập số · T3** | **Kiểm tra tên · T4** |
| ![Nhập tài khoản](16-form.png) | ![Bảy số mẫu](17-number.png) | ![Thông tin tra cứu](18-confirm.png) |
| **Đã điền tên · T3** | **Số tiền ban đầu · T5** | **Nhập 100円 · T5** |
| ![Người nhận mẫu](11-recipient.png) | ![Chưa nhập](19-amount-start.png) | ![Đã nhập](12-amount.png) |
| **Chờ · T6** | **Hạn chế giao dịch · T7** | **Cấu hình tiếng Nhật · C0** |
| ![Chờ mô phỏng](20-loading.png) | ![Thông báo hạn chế](13-restriction.png) | ![Giữ icon hoặc tab tài khoản](10-editor.png) |
| **Tài khoản sau cuộn · B1** | **Dịch vụ sau cuộn · B2** | **Khung chờ · S0** |
| ![Tài khoản phần cuối](22-account-scroll.png) | ![Các nhóm cuối](23-services-scroll.png) | ![Chờ mở sao kê](24-opening.png) |
| **Sao kê sau cuộn · S1** | **Chỉnh giao dịch** | **Chỉnh danh mục** |
| ![Kỳ xem được ghim](25-statement-scroll.png) | ![Số toàn chiều rộng và ghi chú](26-entry.png) | ![Mã ngân hàng và chi nhánh](27-bank.png) |
| **Chỉnh người nhận** | **Xem trước bản nháp** | **Tài liệu** |
| ![Chọn người nhận](28-recipient.png) | ![Xem trước số dư](29-preview.png) | [Hướng dẫn nhập dữ liệu](../02-du-lieu-local.md) |

## So sánh ba kích thước

Mỗi cột hiển thị một bố cục Flutter. Cột cuối dùng vùng an toàn giả lập 59 điểm ở trên và 34 điểm ở dưới. Các ảnh dùng font Noto Sans JP. Cần kiểm tra thêm font hệ thống trên iPhone.

| 375 × 667 · Nút Home | 390 × 844 · Tai thỏ | 430 × 932 · Pro Max |
|---|---|---|
| ![Home nhỏ](iphone/667-launcher.png) | ![Home vừa](01-launcher.png) | ![Home lớn](iphone/932-launcher.png) |
| ![Tổng quan nhỏ](iphone/667-overview.png) | ![Tổng quan vừa](04-overview.png) | ![Tổng quan lớn](iphone/932-overview.png) |
| ![Chuyển khoản nhỏ](iphone/667-transfer.png) | ![Chuyển khoản vừa](08-transfer.png) | ![Chuyển khoản lớn](iphone/932-transfer.png) |

## Đối chiếu giao diện trên máy thật

Dùng [thao tác tìm kiếm của iOS 27](https://support.apple.com/ja-jp/guide/iphone/iph3c511548/27/ios/27) làm tham chiếu cho phần mô phỏng. Bản cài trên Android sử dụng thanh trạng thái và bộ gõ của Android.

Khi có iPhone, thử cỡ chữ và Display Zoom mặc định trước. Đối chiếu B0, B1, S1, T2, T3, T5 và T7, sau đó thử lại với chữ lớn và chế độ Giảm chuyển động. Nếu cần căn sát hơn, ảnh PNG nguyên kích thước của **phần ngân hàng** khi bàn phím Nhật mở và đóng sẽ hữu ích. Che tên, số tài khoản và thông tin cá nhân. Không chia sẻ mật khẩu, mẫu mở khóa hoặc OTP.

## Dựng lại ảnh

Chạy từ thư mục gốc. Cờ WRITE_PREVIEWS cho phép ghi lại ảnh PNG đã đưa vào Git. Lệnh test thông thường giữ nguyên các ảnh này.

```sh
./tool/flutterw test --dart-define=WRITE_PREVIEWS=true test/training_test.dart
```

[Hướng dẫn cài và diễn tập](../../../README.md) · [Tiêu chí đo giao diện](../04-thiet-ke.md)
