# App Store Demo trên iPhone

Ứng dụng SwiftUI này chạy từ iOS 17. Biểu tượng màu xanh có dấu phát video. Thanh tiêu đề hiển thị tên **App Store Demo** lấy từ cấu hình ứng dụng. Chữ, bàn phím, thẻ điều hướng và bộ chọn ảnh do iOS hiển thị. Ảnh chụp giữ nguyên kiểu chữ trong ảnh. Không có tài khoản, giao dịch hay chức năng tải ứng dụng từ Apple.

| Ứng dụng | Bundle ID | Dự án |
| --- | --- | --- |
| PayPay銀行 デモ | `vn.training.jpbankdemo` | `ios/Runner.xcworkspace` |
| App Store Demo | `vn.training.demopbank` | `ios/DemoPBank/DemoPBank.xcodeproj` |

## Chạy thử

1. Cài cả hai ứng dụng. Trên màn hình chính iPhone, chạm **PayPay銀行 デモ** để vào bài tập. Nhấn giữ biểu tượng rồi chọn **Chỉnh sửa** để đổi dữ liệu mẫu. Khi đang sửa, mở lại bằng phím tắt sẽ giữ bản nháp.
2. Mở **App Store Demo**. Chạm ô tìm kiếm, gõ `PayPay`, `PayPay銀行` hoặc `PayPay Bank`. Chọn gợi ý hoặc bấm phím tìm kiếm.
3. Chạm tên hoặc biểu tượng để xem chi tiết. Chạm **Mở** để chuyển sang ứng dụng PayPay銀行 デモ qua `jpbankdemo-training-vn://open`. Dấu **×** bên ngoài ô tìm kiếm đưa bạn về trang ban đầu.

## Thay ảnh trên thiết bị

Chạm ảnh đại diện ở phía trên bên phải trang tìm kiếm để vào **Cấu hình**.

- **Ảnh trang chủ** dùng để chọn ảnh đại diện và sắp xếp banner. Khi xóa hết banner, ứng dụng hiển thị danh mục mẫu.
- **Tìm kiếm & kết quả** cho phép đặt thời gian chờ, tạo cụm từ khóa và chỉnh danh sách ảnh riêng cho mỗi cụm. Mỗi từ khóa cũng là một gợi ý. Giữ từ khóa `PayPay` trong một cụm. Khi các cụm có tiền tố chung, ứng dụng ưu tiên tiền tố dài nhất khớp với nội dung nhập.
- Trong cụm **PayPay**, chọn **Thêm ảnh**. Dùng **Cắt ảnh** để bỏ thanh trạng thái, thanh tìm kiếm và các tab. Nếu có hàng PayPay trong ảnh, tách phần trên và dưới thành hai ảnh. Dùng các mũi tên để sắp xếp, chọn **Đặt PayPay sau 1 ảnh** để chèn hàng có nút **Mở** vào giữa, rồi **Xem trước kết quả**. Ảnh chỉ dùng để hiển thị. Đích mở luôn là PayPay銀行 デモ.
- **Màn chi tiết** cho phép thay ảnh minh họa, mô tả và hướng dẫn.
- Quay lại **Cấu hình** và bấm **Lưu**. Chọn **Hủy** để bỏ thay đổi. Ảnh và cấu hình được lưu riêng trong Application Support của ứng dụng trên iPhone. Gỡ ứng dụng sẽ xóa dữ liệu cục bộ.

## Build và kiểm thử

Dùng Xcode 26 hoặc mới hơn. Mở `DemoPBank.xcodeproj`, chọn scheme **DemoPBank**, chọn team ký của bạn, sau đó **Product → Archive**. Chọn **Distribute App → Debugging** với hồ sơ phát triển chứa iPhone đích hoặc **Release Testing** nếu có hồ sơ Ad Hoc tương ứng. Build PayPay theo [hướng dẫn Flutter](../../README.md#ipa-trên-macbook-thứ-hai).

Từ thư mục gốc của kho, đặt `SIM` thành UDID của simulator thử nghiệm đã khởi động. Các kiểm thử tích hợp cần máy giả lập riêng vì chúng cài ứng dụng, lưu cấu hình và thêm ảnh mẫu.

```sh
flutter build ios --simulator --debug
xcrun simctl install "$SIM" build/ios/iphonesimulator/Runner.app
xcrun simctl addmedia "$SIM" assets/store/04-overview.png
TEST_RUNNER_BANK_INSTALLED=1 TEST_RUNNER_SAMPLE_PHOTO=1 xcodebuild test \
  -project ios/DemoPBank/DemoPBank.xcodeproj -scheme DemoPBank \
  -destination "id=$SIM" -parallel-testing-enabled NO
```

Để tạo lại biểu tượng từ SVG trong kho, chạy `swift tool/draw_app_icon.swift --store` tại thư mục gốc.
