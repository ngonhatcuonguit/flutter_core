# 07 · Màn hình chính, Thư viện ứng dụng và App Store

[Xem ảnh Flutter](previews/README.md) · [Cấu hình mẫu](02-du-lieu-local.md) · [Đối chiếu ảnh ngân hàng](09-doi-chieu.md)

## Thao tác trên điện thoại mô phỏng

- Vuốt sang trái từ trang đầu để đến trang thứ hai, rồi vuốt tiếp để mở **アプリライブラリ**. Vuốt phải từ trang đầu để xem bảng tiện ích. Hai trang chính đều dùng biểu tượng cỡ thường, bốn cột, sáu hàng. Dock có bốn ô và đứng yên khi chuyển giữa hai trang này. Nhãn tìm kiếm tạm chuyển thành hai chấm khi cuộn.
- Nhấn giữ biểu tượng, chọn **ホーム画面を編集** hoặc nhấn giữ khoảng trống. Kéo đến ô khác để sắp xếp. Giữ ở mép màn hình khoảng 0,4 giây để sang trang. Có thể đổi chỗ với biểu tượng trong dock. Chạm **＋** để thêm ứng dụng còn trong danh mục hoặc khôi phục ứng dụng đã xoá. Chạm **完了** để kết thúc.
- Chọn **アプリを削除** rồi **ホーム画面から取り除く** để ẩn. Ứng dụng vẫn có trong thư viện và Spotlight. Trong thư viện, chạm cụm biểu tượng nhỏ để xem cả nhóm hoặc nhập tên ở ô phía trên. Nhấn giữ một ứng dụng đã ẩn và chọn **ホーム画面に追加**. Chọn **アプリを削除** và xác nhận **削除** để loại khỏi danh sách đã cài trong bản demo. Tham khảo [thư viện](https://support.apple.com/ja-jp/guide/iphone/iph87abad19a/27/ios/27) và [cách gỡ ứng dụng của Apple](https://support.apple.com/ja-jp/guide/iphone/iph248b543ca/27/ios/27).
- **アプリを共有** mở bảng chia sẻ của hệ điều hành với tên công khai kèm nhãn DEMO. Không đưa tên tuỳ chỉnh, số tài khoản hay kịch bản vào bảng này. Chỉ người dùng chọn đích và gửi.
- Vuốt xuống từ lưới, chạm **検索** hoặc cụm hai chấm trên máy nhỏ để mở Spotlight. **さらに表示** mở rộng từ bốn lên tám gợi ý. Vuốt lên hoặc chạm nền để đóng. Tham khảo [Spotlight](https://support.apple.com/ja-jp/guide/iphone/iph3c511548/27/ios/27). Các kết quả chỉ dùng danh mục trong bản demo. Không đọc danh bạ, bộ nhớ tạm hay danh sách ứng dụng trên máy.
- Nhấn giữ **App Store** để vào thẳng **Tìm kiếm** hoặc **Trò chơi**. Các lựa chọn thay đổi theo biểu tượng và trạng thái ẩn. Menu không gọi xác thực Face ID. Tham khảo hình của Apple bằng [tiếng Việt](https://support.apple.com/vi-vn/101550) và [tiếng Nhật](https://support.apple.com/ja-jp/108307).
- Mở **App Store → 検索**, nhập `PayPay銀行`, `PayPay Bank`, `ﾍﾟｲﾍﾟｲ` hoặc từ khoá đã đặt. Chạm tên để xem chi tiết hoặc **開く** để vào bài tập. Vuốt từ mép trái của trang chi tiết để trở lại kết quả. Nút **Hủy** đóng bàn phím và giữ từ khóa. Ẩn khỏi Home vẫn giữ nút mở. Nếu đã xoá, dùng **＋** trong chế độ chỉnh sửa để khôi phục. Các tab và đề xuất trong cửa hàng dùng dữ liệu minh hoạ cục bộ. Tham khảo [các tab của App Store](https://support.apple.com/ja-jp/guide/iphone/iphc90580097/27/ios/27) và [trạng thái mở ứng dụng](https://support.apple.com/ja-jp/102590).
- Nhấn giữ **PayPay銀行 デモ** và chọn **デモ設定** để sửa kịch bản. Cũng có thể nhấn giữ tab **アカウント** trong bài tập. Chỉ dùng dữ liệu hư cấu. Tên cài đặt **PayPay銀行 デモ** trùng với tên mặc định trong bài tập.

## Ngôn ngữ và lưu trữ

Home, Spotlight, thư viện, menu và App Store dùng font hệ thống cho mọi ngôn ngữ. Trên iPhone, Flutter chọn `CupertinoSystemText` cho chữ nhỏ và `CupertinoSystemDisplay` từ 20 điểm. Hệ điều hành chọn font bổ sung cho ký tự còn thiếu. Android dùng font mặc định của máy ở các màn hình này. Phần bài tập ngân hàng có kiểu chữ riêng. [Kiểm thử font và trang chi tiết](../../test/launcher_ui_test.dart).

Thanh dưới cùng của cửa hàng gồm năm tab theo ảnh của Apple bằng [tiếng Việt](https://support.apple.com/vi-vn/102590) và [tiếng Nhật](https://support.apple.com/ja-jp/102590). Một số biểu tượng lấy từ SF Symbols của phiên bản iOS đang chạy. Chuyển động mở ứng dụng và bảng tùy chọn do Flutter mô phỏng.

Ở [trang chi tiết](https://support.apple.com/ja-jp/guide/iphone/iphc90580097/27/ios/27), nút mở nằm dưới tên và mô tả. Vuốt ngang để xem thông tin ứng dụng hoặc ảnh minh họa. Chạm ảnh để xem toàn màn hình và vuốt giữa ba ảnh. Chọn **Xong** để quay lại, chạm mũi tên để về kết quả tìm kiếm hoặc **×** để về Home. Nút chia sẻ chỉ gửi tên công khai kèm nhãn DEMO tới bảng chia sẻ của hệ điều hành.

Home, Spotlight, thư viện và cửa hàng theo ngôn ngữ ưu tiên được máy hỗ trợ trong ba ngôn ngữ Nhật, Việt và Anh. Nếu không có ngôn ngữ phù hợp, dùng tiếng Nhật. Bài tập ngân hàng dùng tiếng Nhật. Cấu hình có nút chuyển Nhật và Việt. Lịch và đồng hồ lấy giờ thiết bị. Các tiện ích thời tiết, nhạc và sự kiện chỉ minh hoạ.

Bố cục lưu vào `launcher.layout` sau mỗi thao tác. Mảng `slots` có 52 vị trí gồm hai trang 24 ô và bốn ô dock. Mỗi phần tử là ID ổn định hoặc `null`. Mảng `removed` chứa các ID đã xoá. Ứng dụng không nằm trong cả hai mảng vẫn xuất hiện trong thư viện. Cấu hình cũ chưa có bố cục sẽ dùng lưới mặc định. Việc gỡ một biểu tượng trong bản demo không động đến ứng dụng trên máy hay dữ liệu bài tập.

## Cách đối chiếu ảnh

Các mốc Home bên dưới được đo trên màn hình chính mặc định của iPhone 14 Pro Max trong Simulator iOS 26.0 ở tỷ lệ 3×. Giữ thứ tự 15 ứng dụng từ ảnh mẫu ở bốn hàng đầu. Bổ sung Files vào ô cuối hàng 4, giữ bài tập ở hàng 5 cột 3 theo video. Dock có bốn icon. Hệ điều hành hiển thị thanh trạng thái.

Ảnh Search rộng 944 px, cao 2.046 px. [Bộ kiểm thử](../../test/training_test.dart) quy đổi sang 430 × 932 điểm, tỷ lệ điểm ảnh 3×, vùng an toàn trên 59 điểm, bàn phím giả lập chiếm 320 điểm. Các số trong bảng tính từ góc trên trái.

| Thành phần | Mốc kiểm tra trên 430 × 932 | Dung sai |
|---|---|---|
| Home, tâm hàng 1, 3 và 4 | y ≈ 118,5 / 331,5 / 438 | 1 điểm |
| Home và dock, tâm bốn cột | x ≈ 67 / 165,5 / 264 / 362,5 | 1 điểm |
| Home, nhãn 検索 và mép trên dock | y ≈ 771 và 812 | 3 và 1 điểm |
| Search, khung gợi ý | x ≈ 20, y ≈ 97, cao 126 | 1–2 điểm |
| Search, icon đầu | x ≈ 40, y ≈ 117, rộng 68 | 1–2 điểm |
| Search, ô nhập | x ≈ 8, y ≈ 556, cao 48, cách bàn phím 8 | 1–2 điểm |

Khi chữ lớn, thẻ gợi ý có thể giảm còn hai cột và cuộn độc lập. Ô nhập bám theo chiều cao bàn phím do hệ điều hành báo. Ảnh kiểm thử chỉ chứa phần Flutter vẽ. Cần so lại trên iPhone khi bật bàn phím tiếng Nhật, đổi bộ gõ và thay cỡ chữ.

## Tài nguyên và nguồn

[Danh sách icon và vị trí](../../lib/features/launcher/artwork.dart) dùng 70 hình dùng chung cho hai trang, dock, thư viện, Spotlight và cửa hàng. 27 hình dùng [SVG](../../assets/icons). Tệp `app_training.svg` dùng chung cho màn hình mô phỏng, kết quả tìm kiếm và công cụ tạo icon cài đặt. 43 hình còn lại dùng PNG 384 × 384. Bộ SVG được biên dịch sang `.vec` theo [quy trình cập nhật](04-thiet-ke.md#bộ-hình-trong-bản-060).

Đã đối chiếu hình dạng với ảnh người dùng, [danh mục Apple](https://www.apple.com/apps/) và [bộ hình tham khảo iOS 26](https://github.com/kkkik/iOS26/tree/700c228ce630c3bca53edbdc3faa7d31fdfaf640). [18 PNG 384 × 384](../../assets/launcher) được lấy từ ảnh ứng dụng trên App Store ngày 17/12/2026 và đóng gói cục bộ. Ngày 22/12/2026 đã bổ sung 25 ảnh PNG gốc từ danh mục App Store Nhật Bản. Các ảnh này giữ định dạng raster để bảo toàn chi tiết. Bản mô phỏng hiển thị TV ở dạng đơn sắc. Nhãn hiệu và hình của từng ứng dụng thuộc chủ sở hữu tương ứng. Các liên kết dưới đây ghi nguồn để đối chiếu khi thay bộ icon. Quyền sử dụng lại cho phân phối chưa được xác minh.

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
| `line.png` | [LINE](https://apps.apple.com/jp/app/id443904275) |
| `youtube.png` | [YouTube](https://apps.apple.com/jp/app/id544007664) |
| `chrome.png` | [Chrome](https://apps.apple.com/jp/app/id535886823) |
| `instagram.png` | [Instagram](https://apps.apple.com/jp/app/id389801252) |
| `x_social.png` | [X](https://apps.apple.com/jp/app/id333903271) |
| `spotify.png` | [Spotify](https://apps.apple.com/jp/app/id324684580) |
| `netflix.png` | [Netflix](https://apps.apple.com/jp/app/id363590051) |
| `google_maps.png` | [Google マップ](https://apps.apple.com/jp/app/id585027354) |
| `google.png` | [Google](https://apps.apple.com/jp/app/id284815942) |
| `google_photos.png` | [Google フォト](https://apps.apple.com/jp/app/id962194608) |
| `amazon.png` | [Amazon](https://apps.apple.com/jp/app/id374254473) |
| `zoom.png` | [Zoom](https://apps.apple.com/jp/app/id546505307) |
| `whatsapp.png` | [WhatsApp](https://apps.apple.com/jp/app/id310633997) |
| `yahoo.png` | [Yahoo! JAPAN](https://apps.apple.com/jp/app/id299147843) |
| `mercari.png` | [メルカリ](https://apps.apple.com/jp/app/id667861049) |
| `drive.png` | [ドライブ](https://apps.apple.com/jp/app/id507874739) |
| `calculator.png` | [計算機](https://apps.apple.com/jp/app/id1069511488) |
| `shortcuts.png` | [ショートカット](https://apps.apple.com/jp/app/id915249334) |
| `voice_memos.png` | [ボイスメモ](https://apps.apple.com/jp/app/id1069512134) |
| `measure.png` | [計測](https://apps.apple.com/jp/app/id1383426740) |
| `messenger.png` | [Messenger](https://apps.apple.com/jp/app/id454638411) |
| `zalo.png` | [Zalo](https://apps.apple.com/jp/app/id579523206) |
| `magnifier.png` | [拡大鏡](https://apps.apple.com/jp/app/id1563316278) |
| `support.png` | [Apple サポート](https://apps.apple.com/jp/app/id1130498044) |
| `garage_band.png` | [GarageBand](https://apps.apple.com/jp/app/id408709785) |
