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

## Ghép ảnh chụp vào giao diện

1. Chụp màn hình dọc trên iPhone. Với trang tìm kiếm, hãy đóng bàn phím và cuộn lên đầu để nhìn thấy cả **おすすめ** và **閲覧**. Với kết quả, cố gắng giữ trọn hàng tên ứng dụng và các ảnh xem trước. Dùng cùng cỡ chữ, giao diện sáng hoặc tối và kích thước màn hình để ảnh khớp nhất.
2. Trong **App Store Demo**, chạm ảnh đại diện trên trang tìm kiếm → **Nạp ảnh chụp màn hình**. Chọn ảnh gốc từ ứng dụng Ảnh. App phân tích ảnh trên máy và gợi ý khung cắt.
3. Chọn **Vùng ảnh**. Khi bật **Tách cả おすすめ và 閲覧**, chạm lần lượt từng mục để kiểm tra hai khung lấy từ cùng một ảnh. Tắt công tắc để chỉ cập nhật một danh sách. Tiêu đề, ô tìm kiếm, avatar và thanh tab được vẽ riêng.
4. Với kết quả, chọn cụm từ khóa rồi chọn **Trước hàng PayPay**, **Ảnh xem trước PayPay** hoặc **Sau phần PayPay**. Khung ảnh xem trước bắt đầu dưới hàng tên và nút **Mở**. Nếu có quảng cáo phía trên, có thể lấy cả phần này và ảnh PayPay trong cùng lần nhập. Ảnh của trang **Chi tiết PayPay** được chỉnh riêng.
5. Kéo bốn cạnh hoặc chọn cạnh và dùng nút **−** / **+** để dịch từng pixel. **Cắt tự động** khôi phục gợi ý của khung đang chọn. **Toàn ảnh** dùng cho dải ảnh đã cắt sẵn. Với ảnh cuộn nối tiếp, chọn **Nối ở dưới** và bỏ phần trùng ở đầu ảnh mới. **Thay cả vùng** sẽ thay tất cả dải ảnh của vùng đang chọn.
6. Kiểm tra kích thước và cảnh báo phóng lớn. **Xem trước khi ghép** mở bố cục đúng chiều rộng thiết bị. Quay lại → **Áp dụng** → **Lưu** ở trang Cấu hình. **Hủy** ở trang Cấu hình bỏ toàn bộ bản nháp.

Nếu ảnh chụp bị cuộn, bàn phím che nội dung, icon quá sáng hoặc bố cục App Store thay đổi, khung tự động có thể lệch. Phần bị che cần thêm ảnh chụp. Ảnh giữ tỉ lệ gốc và kiểu chữ trong ảnh. Chữ bên ngoài ảnh dùng phông hệ thống.

### Chụp nhanh qua Phím tắt

Trong ứng dụng **Phím tắt** trên iPhone, tạo một phím tắt gồm **Chụp ảnh màn hình** (Take Screenshot) → **Nạp ảnh vào App Store Demo**. Kiểm tra đầu vào **Ảnh chụp** nhận kết quả của tác vụ trước. Có thể gán phím tắt cho Chạm vào mặt sau trong phần Trợ năng. Khi nội dung muốn chụp đang hiển thị, chạy phím tắt để vào trình cắt. Người dùng quyết định lúc chụp và lúc lưu. App không theo dõi màn hình nền hay quét thư viện ảnh.

### Sửa lại sau khi lưu

- Trong **Ảnh trang chủ**, chọn **Cắt ảnh** để chỉnh lại khung từ ảnh gốc. Mỗi vùng có nút đổi, xóa và sắp xếp. Banner từ bản cũ chỉ hiện khi hai danh sách đều trống.
- **Tìm kiếm & kết quả** quản lý thời gian chờ, cụm từ khóa và danh sách ảnh tương ứng. Giữ từ khóa `PayPay` trong một cụm. Khi trùng tiền tố, ứng dụng ưu tiên tiền tố dài nhất. **Thêm ảnh kết quả** nhập nhiều ảnh theo thứ tự. Mỗi ảnh đi qua trình cắt. Điều chỉnh **Đặt PayPay sau … ảnh** để di chuyển hàng có nút **Mở**. Chạm ảnh xem trước PayPay để xem chi tiết. Các ảnh khác chỉ dùng để hiển thị.
- **Màn chi tiết** quản lý ảnh minh họa, mô tả và hướng dẫn.
- Ảnh nguồn của các khung được lưu riêng trong Application Support của ứng dụng dưới dạng PNG, chuẩn hóa chiều xoay và giới hạn cạnh dài ở 4096 px. Hai khung dùng cùng ảnh chỉ lưu một bản. Sau khi lưu hoặc hủy, ứng dụng dọn các ảnh không còn được tham chiếu. Gỡ ứng dụng sẽ xóa dữ liệu cục bộ.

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

Hai bài kiểm tra ảnh chụp chạy riêng với ảnh mới nhất trong bộ chọn Ảnh. Dùng `TEST_RUNNER_STORE_SCREENSHOT=1` cho `testSectionImport` với ảnh trang tìm kiếm 1284 × 2778 px có ba ứng dụng và danh mục, trên iPhone 13 Pro Max. Dùng `TEST_RUNNER_STORE_RESULT=1` cho `testPayPayImport` với ảnh chụp kết quả PayPay. Nếu có cả hai ảnh trong thư viện, đặt thêm `TEST_RUNNER_STORE_HOME_INDEX=1` khi ảnh trang tìm kiếm đứng thứ hai. Thêm ảnh tương ứng bằng `xcrun simctl addmedia "$SIM" <đường-dẫn-ảnh>` trước mỗi lượt.

Để tạo lại biểu tượng từ SVG trong kho, chạy `swift tool/draw_app_icon.swift --store` tại thư mục gốc.
