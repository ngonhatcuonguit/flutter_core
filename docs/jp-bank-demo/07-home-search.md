# 07 · Màn hình chính và tìm kiếm

[Hướng dẫn chạy](../../README.md) · [Home](previews/iphone/932-launcher.png) · [Phần phía trên bàn phím](previews/iphone/932-search-ime.png) · [Kết quả](previews/02-search.png)

## Thao tác

Màn hình chính có một trang. Máy thấp hơn 750 điểm, không có vùng đệm dưới, dùng bố cục tiện ích trong video. Trên máy 375 × 667 điểm, biểu tượng bài tập rộng 60 điểm, góc trên trái gần (201, 373,5). Chạm cụm hai chấm trên dock, nút **検索** trên màn hình cao hoặc vuốt xuống để mở bảng tìm kiếm. Hai cách mở theo [hướng dẫn Spotlight của Apple](https://support.apple.com/ja-jp/guide/iphone/iph3c511548/27/ios/27). Bảng tìm kiếm trong app chỉ dùng dữ liệu trên máy.

- **Siriからの提案** hiển thị bốn gợi ý minh họa theo ảnh đầu. Chạm **さらに表示** để xem thêm bốn icon. Chạm **表示を減らす** để thu lại. App không gọi Siri hay đọc danh sách ứng dụng trên máy.
- Gõ `銀行`, `ぎんこう`, `bank` hoặc bí danh trong cài đặt để xem một kết quả. Nhấn icon hoặc phím tìm kiếm để mở bài tập. Khi xóa hết nội dung, thẻ gợi ý xuất hiện lại.
- Chạm khoảng trống hoặc vuốt lên để đóng và xóa truy vấn. Vuốt xuống một đoạn ngắn rồi hủy sẽ trả về Home. App dùng bàn phím hệ điều hành với giao diện tối. Bộ gõ Nhật, gợi ý và độ cao bàn phím do máy quyết định.
- Lịch và kim đồng hồ dùng thời gian địa phương trên thiết bị. Các ngày, số tiền và dữ liệu ngân hàng vẫn theo kịch bản đã lưu.

## Cách đối chiếu ảnh

Ảnh Home có viền máy, Dynamic Island và kính lúp minh họa. Chỉ lấy phần màn hình trong viền để ước lượng. Giữ thứ tự 15 ứng dụng từ ảnh thứ hai ở bốn hàng đầu. Bổ sung Files vào ô cuối hàng 4, giữ bài tập ở hàng 5 cột 3 theo video. Dock có bốn icon. Chỉ hiển thị nhãn tìm kiếm ở phía trên dock. Hệ điều hành hiển thị thanh trạng thái.

Ảnh Search rộng 944 px, cao 2.046 px. [Bộ kiểm thử](../../test/training_test.dart) quy đổi sang 430 × 932 điểm, tỷ lệ điểm ảnh 3×, vùng an toàn trên 59 điểm, bàn phím giả lập chiếm 320 điểm. Các số trong bảng tính từ góc trên trái.

| Thành phần | Mốc kiểm tra trên 430 × 932 | Dung sai |
|---|---|---|
| Home, tâm hàng 1 và 4 | y ≈ 130 và 452 | 2 điểm |
| Home, nhãn 検索 và mép trên dock | y ≈ 771 và 806 | 3 và 2 điểm |
| Search, khung gợi ý | x ≈ 20, y ≈ 97, cao 126 | 1–2 điểm |
| Search, icon đầu | x ≈ 40, y ≈ 117, rộng 68 | 1–2 điểm |
| Search, ô nhập | x ≈ 8, y ≈ 556, cao 48, cách bàn phím 8 | 1–2 điểm |

Khi chữ lớn, thẻ gợi ý có thể giảm còn hai cột và cuộn độc lập. Ô nhập bám theo chiều cao bàn phím do hệ điều hành báo. Ảnh kiểm thử chỉ chứa phần Flutter vẽ. Cần so lại trên iPhone khi bật bàn phím tiếng Nhật, đổi bộ gõ và thay cỡ chữ.

## Tài nguyên và nguồn

[Danh sách icon và vị trí](../../lib/features/launcher/artwork.dart) dùng 45 hình cho hai bố cục Home, dock và gợi ý. 27 hình dùng [SVG](../../assets/icons). Tệp `app_training.svg` dùng chung cho màn hình mô phỏng, kết quả tìm kiếm và công cụ tạo icon cài đặt. 18 hình còn lại dùng PNG 384 × 384. Bộ SVG được biên dịch sang `.vec` theo [quy trình cập nhật](04-thiet-ke.md#bộ-hình-trong-bản-060).

Đã đối chiếu hình dạng với ảnh người dùng, [danh mục Apple](https://www.apple.com/apps/) và [bộ hình tham khảo iOS 26](https://github.com/kkkik/iOS26/tree/700c228ce630c3bca53edbdc3faa7d31fdfaf640). [18 PNG 384 × 384](../../assets/launcher) được lấy từ ảnh ứng dụng trên App Store ngày 17/12/2026 và đóng gói cục bộ. Bản mô phỏng hiển thị TV ở dạng đơn sắc. Nhãn hiệu và hình của từng ứng dụng thuộc chủ sở hữu tương ứng. Các liên kết dưới đây ghi nguồn để đối chiếu khi thay bộ icon. Quyền sử dụng lại cho phân phối chưa được xác minh.

| Tệp | Trang nguồn |
|---|---|
| `photos.png` | [Photos](https://apps.apple.com/us/app/photos/id1584215428) |
| `notes.png` | [Notes](https://apps.apple.com/us/app/notes/id1110145109) |
| `tv.png` | [Apple TV](https://apps.apple.com/us/app/apple-tv/id1174078549) |
| `games.png` | [Apple Games](https://apps.apple.com/us/app/apple-games/id6744464675) |
| `maps.png` | [Apple Maps](https://apps.apple.com/us/app/apple-maps/id915056765) |
| `health.png` | [Apple Health](https://apps.apple.com/us/app/apple-health/id1242545199) |
| `wallet.png` | [Apple Wallet](https://apps.apple.com/us/app/apple-wallet/id1160481993) |
| `files.png` | [Files](https://apps.apple.com/us/app/files/id1232058109) |
| `tips.png` | [Tips](https://apps.apple.com/us/app/tips/id1069509450) |
| `gmail.png` | [Gmail - Email by Google](https://apps.apple.com/us/app/gmail-email-by-google/id422689480) |
| `auth.png` | [Google Authenticator](https://apps.apple.com/us/app/google-authenticator/id388497605) |
| `outlook.png` | [Microsoft Outlook](https://apps.apple.com/us/app/microsoft-outlook/id951937596) |
| `phone.png` | [Phone](https://apps.apple.com/us/app/phone/id1146562108) |
| `messages.png` | [Messages](https://apps.apple.com/us/app/messages/id1146560473) |
| `smart.png` | [Sennheiser Smart Control Plus](https://apps.apple.com/us/app/sennheiser-smart-control-plus/id6448098057) |
| `workvivo.png` | [Workvivo](https://apps.apple.com/us/app/workvivo/id1322500684) |
| `tiktok.png` | [TikTok - Videos, Shop & LIVE](https://apps.apple.com/us/app/tiktok-videos-shop-live/id835599320) |
| `facebook.png` | [Facebook](https://apps.apple.com/us/app/facebook/id284882215) |
