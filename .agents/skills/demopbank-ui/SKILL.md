---
name: demopbank-ui
description: Bảo trì giao diện SwiftUI, nhãn iOS, điều hướng và kiểm thử của 🟠 App Store (DemoPBank) trong kho flutter_core. Dùng khi thay đổi trang tìm kiếm, hàng PayPay, trang chi tiết hoặc kiểm tra chuyển ứng dụng. Phần sao kê Flutter và trình mô phỏng Android nằm ngoài phạm vi.
---

# Bảo trì giao diện DemoPBank

Đọc [hướng dẫn kỹ thuật](../../../ios/DemoPBank/README.md) và thay đổi đang có trong Git. Thư mục gốc của kho chứa `ios/DemoPBank/DemoPBank.xcodeproj`. Scheme và target là `DemoPBank`. Với yêu cầu xử lý khung ảnh hay vòng đời tệp, đọc thêm [luồng ảnh](../demopbank-images/SKILL.md).

## Chọn đúng lớp

- `StoreApp.swift` quản lý tab, tiêu đề, bàn phím, từ khóa đang nhập và điều hướng sau khi người dùng xác nhận Lưu ảnh. Tên ngoài Màn hình chính và icon do `Launcher.xcconfig` điều khiển. Dùng `Branding/` và `tool/store_branding.swift` theo README. Kiểm tra Debug và Release trên bản sao. Khi chỉ đổi nhận diện bên ngoài, giữ nguyên `StoreName`, tên tác vụ trong `Screenshot.swift`, nhãn trong `FrameGuide.swift` và kiểm thử VoiceOver. Dấu cam là một phần của tên mặc định. Giữ ngữ cảnh ứng dụng mô phỏng và kiểm tra tính dễ phân biệt với cửa hàng hệ thống.
- `StoreContent.swift` vẽ danh sách mặc định, hàng PayPay, nút Mở và chi tiết. Dùng phông hệ thống, kiểm tra tiếng Nhật và tiếng Việt cùng cỡ chữ trợ năng. Khi căn theo ảnh, đổi px sang pt theo tỉ lệ thiết bị. Đo vùng nội dung riêng với thanh trạng thái, tab và bàn phím.
- `FrameGuide.swift` dùng lại Browse, Results và DetailContent. Đối chiếu ảnh hướng dẫn, bản xem trước và màn đã lưu. Kiểm tra người dùng quay lại chỉnh hoặc hủy được, nút Mở ở bản xem trước không chuyển ứng dụng.
- `Settings.swift` chuẩn hóa từ khóa và chọn cụm. Kiểm tra tiền tố khớp dài nhất, trùng giữa các cụm, sự hiện diện của PayPay và hai kiểu nhập gợi ý hoặc nhấn tìm kiếm.
- Nút Mở hiện dùng `jpbankdemo-training-vn://open`. Kiểm tra cả thông báo khi thiếu ứng dụng đích. Chạm tiêu đề hoặc ảnh PayPay đi đến chi tiết. Kiểm tra không vô tình tạo thêm nút tương tác trong phần ảnh ghép.

## Xác minh thay đổi

Từ gốc kho chạy các ca phù hợp trong hướng dẫn kỹ thuật. Với thay đổi giao diện, dùng máy giả lập riêng và xem ảnh đính kèm của `testSearchAndCancel`, `testConfiguration` hoặc ca nạp ảnh liên quan. Khi kiểm tra liên kết, bật `TEST_RUNNER_BANK_INSTALLED` sau khi đã cài đúng bản ngân hàng trên simulator đó. Xác nhận số ca thực chạy và các ca bỏ qua trong log.

Đối chiếu các nhãn đã đổi với bản PDF và tài liệu bảo trì. Ghi rõ thiết bị, cấu hình, màn hình đã kiểm tra và giới hạn còn lại. Tách kết quả build, ký mã và cài máy thật khi báo cáo.
