---
name: demopbank-images
description: Sửa và kiểm thử việc nạp, tự nhận diện, cắt ghép ảnh màn hình, Phím tắt và xem trước và xác nhận Lưu ảnh trong DemoPBank trên iPhone. Dùng cho các vùng おすすめ, 閲覧, ảnh PayPay, dữ liệu cũ và lưu cấu hình cục bộ.
---

# Bảo trì ảnh và trạng thái chỉnh sửa

Đọc [tài liệu DemoPBank](../../../ios/DemoPBank/README.md). Bắt đầu từ `ios/DemoPBank/Sources`. Xác định ảnh đầu vào đến từ bộ chọn, hàng đợi, Phím tắt hay thao tác cắt lại trước khi sửa.

## Theo dõi đường đi của dữ liệu

Trong `FrameGuide.swift`, kiểm tra bộ chọn vùng, cụm từ khóa, khung trống và bản xem trước. Đo khung trên chính bố cục đích. Ảnh từ Phím tắt trong lúc mở khung và ảnh từ thư viện đều mang theo `FrameTarget`. Kiểm tra ảnh khác tỉ lệ, cảnh báo sai màn hình, giới hạn kéo và thu phóng. Khung chỉ thuộc bản mô phỏng. Xác minh lại hành vi khi mở mới ứng dụng từ Phím tắt.

1. Trong `Screenshot.swift`, kiểm tra `ImportRequest`, chiều ảnh sau chuẩn hóa, tỉ lệ điểm ảnh, vùng sáng tối và kết quả nhận diện. Tọa độ Vision bắt đầu ở cạnh dưới. Khung giao diện bắt đầu ở cạnh trên. Giữ khả năng sửa tay khi không nhận diện được. Không dùng thư viện ảnh cá nhân làm bộ kiểm thử.
2. Trong `CropEditor.swift`, phân biệt thay cả vùng, nối bên dưới, thay một ảnh và cắt lại. Chỉ ghi PNG mới qua `confirm` sau khi người dùng bấm Lưu ảnh trên bản xem trước. Khi lỗi ghi JSON, dọn riêng nguồn mới. Theo dõi `targets` khi chọn hai khung. Bảo đảm hai vùng có thứ tự, không chồng lấn và mỗi khung có ID riêng. Ảnh bù trước hoặc sau không chứa lại hàng PayPay tương tác.
3. Trong `Configuration.swift`, theo dõi `applyArtwork` và `persist`. Giữ thao tác ghi nguyên tử trước khi cập nhật giao diện. Lỗi ghi hoặc từ khóa phải để người dùng sửa, không trả về thành công. Kiểm tra bản nháp không liên quan. Lưu ý phần trước và sau cùng dùng `pictures` và `rowIndex`. Cụm mới cần từ khóa hợp lệ.
4. Trong `StoreApp.swift`, kiểm tra trang đích sau ảnh cuối và độ trễ ở lần tìm kiếm tiếp theo. Với nhập nhiều ảnh, thử hủy một ảnh giữa chừng, giữ các ảnh đã xác nhận và xử lý phần còn lại.
5. Trong `Settings.swift`, kiểm tra `sourceID` và `id` khi dọn tệp. Một PNG có thể phục vụ hai khung. Bảo toàn JPEG và JSON phiên bản cũ, ảnh còn được bản nháp giữ, dữ liệu đã lưu khi hủy và các tệp chưa đọc được. Không thay đổi khóa lưu trữ nếu chưa có đường đọc dữ liệu cũ.

## Kiểm tra kết quả

Chạy các ca phù hợp từ hướng dẫn kỹ thuật trên simulator riêng. Chọn đúng chỉ số ảnh trong lưới hệ thống. Chạy testGuidedCancel, testGuidedSave và testGuidedPayPay. Kiểm tra nút Lưu ảnh chỉ xuất hiện ở bản xem trước. Hủy phải giữ nội dung cũ, xác nhận phải mở đúng trang và giữ bản nháp không liên quan. Thử mở lại ứng dụng, xóa một vùng dùng chung ảnh và cắt lại vùng còn lại. Với Phím tắt, phân biệt việc gọi trực tiếp App Intent với chạy đủ chuỗi tác vụ trên iPhone. Nếu hành vi thay đổi, cập nhật các bước tương ứng trong tài liệu người dùng.
