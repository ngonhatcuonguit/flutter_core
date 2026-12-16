# Ảnh thực tế từ các widget của bản 0.1.0

[Mở trang đối chiếu](../doi-chieu.html) trong trình duyệt rồi chọn `jp_bank.mp4` trên Desktop. Chọn mốc hoặc phát liên tục để xem ảnh Flutter bên cạnh video. Trình duyệt đọc tệp cục bộ. Hai mốc cuộn dùng ảnh đầu trang tương ứng.

Ảnh dưới đây được kết xuất ở kích thước logic 390 × 844, độ phân giải PNG 585 × 1.266. Vùng trống trên cùng dành cho hệ điều hành. Widget test không hiển thị đồng hồ, Dynamic Island, bàn phím hay thanh Home thật. Chưa có kết quả đo độ giống 95% trên iPhone.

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
| **Chờ · T6** | **Hạn chế giao dịch · T7** | **Cấu hình tiếng Việt · C0** |
| ![Chờ mô phỏng](20-loading.png) | ![Thông báo hạn chế](13-restriction.png) | ![Nhấn giữ nhãn demo](10-editor.png) |

## Tư liệu hữu ích nhất cho vòng chỉnh tiếp theo

1. **Ưu tiên tìm kiếm.** Video hiện chỉ cho thấy đường chạm trực tiếp. Cần ảnh Home, màn tìm kiếm vừa mở, màn có đúng một kết quả và nếu có thể một clip ngắn vuốt xuống → gõ → mở app.
2. **Ưu tiên căn chữ và bố cục.** PNG gốc toàn màn hình của lưới 3 × 3 khi chưa vẽ, Home sau đăng nhập, tab tài khoản, sao kê đầu trang và sau cuộn. Ghi model iPhone, phiên bản iOS, ngôn ngữ, cỡ chữ, chữ đậm và Display Zoom.
3. **Đối chiếu bàn phím và vùng an toàn.** Chụp phần chọn chi nhánh, nhập tài khoản, nhập số tiền khi bàn phím mở và đóng, bảng lỗi. Thêm một bộ trên máy nhỏ hoặc Pro Max nếu có.
4. **Tài nguyên.** Có thể cung cấp icon gốc SVG/PNG, font và hình nền nếu có quyền dùng. Bản hiện tại có icon riêng và Noto Sans JP, có thể chạy ngay.

Che thông tin nhận dạng và số tài khoản thật trên bản sao trước khi gửi. Không gửi mật khẩu, hình vẽ mở khóa, OTP, số dư thật, dữ liệu khách hàng, mã thiết bị hoặc khóa ký. Giữ nguyên tỷ lệ và kích thước pixel, tránh ảnh nén qua ứng dụng nhắn tin.

## Dựng lại ảnh

Chạy từ thư mục gốc. Cờ WRITE_PREVIEWS cho phép ghi lại ảnh PNG đã đưa vào Git. Lệnh test thông thường giữ nguyên các ảnh này.

```sh
./tool/flutterw test --dart-define=WRITE_PREVIEWS=true test/training_test.dart
```

[Hướng dẫn cài và diễn tập](../../../README.md) · [Tiêu chí đo giao diện](../04-thiet-ke.md)
