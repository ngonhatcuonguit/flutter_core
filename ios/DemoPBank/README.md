# 🟠 App Store trên iPhone

[PDF dành cho người dùng](../../docs/app-store/Huong-dan-App-Store.pdf) · [Tài liệu kỹ thuật Word](../../docs/app-store/Bao-tri-App-Store.docx)

Ứng dụng SwiftUI này chạy từ iOS 17. Biểu tượng màu xanh có dấu phát video. Tiêu đề trong ứng dụng luôn là **🟠 App Store**, độc lập với tên dưới icon của iOS. Chữ, bàn phím, thẻ điều hướng và bộ chọn ảnh do iOS hiển thị. Ảnh chụp giữ nguyên kiểu chữ trong ảnh. Không có tài khoản, giao dịch hay chức năng tải ứng dụng từ Apple.

| Ứng dụng | Bundle ID | Dự án |
| --- | --- | --- |
| PayPay銀行 デモ | `vn.training.jpbankdemo` | `ios/Runner.xcworkspace` |
| 🟠 App Store | `vn.training.demopbank` | `ios/DemoPBank/DemoPBank.xcodeproj` |

Tên mặc định dưới biểu tượng là **🟠 App Store**. Dấu cam là ký tự của tên hiển thị, độc lập với [dấu beta do TestFlight cấp](https://testflight.apple.com/). Ứng dụng mô phỏng có dấu phát video trên biểu tượng và thông tin nhận diện ở Cấu hình.

## Đổi icon và tên ngoài Màn hình chính

[Hướng dẫn chi tiết bằng Word](../../docs/app-store/Doi-icon-va-ten-iPhone.docx) · [Thư mục đặt thiết kế](Branding/) · [Khung SVG tùy chọn](Branding/Khung-thiet-ke.svg)

1. Trong `ios/DemoPBank/Branding/`, đặt ảnh vuông tên `AppIcon.png` và sửa một dòng trong `AppName.txt` nếu muốn đổi tên. Ưu tiên 1024 × 1024 px, nền kín, sRGB. Ảnh lớn đến 4096 px sẽ được thu nhỏ. Ẩn nhóm GUIDES nếu dùng khung SVG. Không có PNG thì công cụ giữ icon đang chọn.
2. Nhấp đúp `Cap-nhat.command` trên Mac. Đối chiếu bản xem trước rồi trở về Terminal. Gõ **1** và nhấn **Return** để áp dụng, hoặc chỉ nhấn **Return** để hủy.
3. Mở `ios/DemoPBank/DemoPBank.xcodeproj` và build lại scheme **DemoPBank**. Tên và icon chỉ đổi trên máy sau khi cài bản mới. Giữ cùng bundle ID và team ký để cập nhật tại chỗ.

Từ gốc kho, có thể chạy `xcrun swift tool/store_branding.swift` kèm một trong các lựa chọn sau.

| Lựa chọn | Kết quả |
| --- | --- |
| `--preview` | Chỉ tạo `build/ios/store-branding/index.html`. Mở tệp HTML để đối chiếu. |
| `--interactive` | Xem trước và xác nhận như khi nhấp đúp trên Mac. |
| `--apply` | Áp dụng trực tiếp đầu vào đã kiểm tra. |
| `--reset` | Chọn bộ AppIcon gốc và tên 🟠 App Store. Giữ nguyên các tệp thiết kế và bộ icon tùy chỉnh. |

`Launcher.xcconfig` dùng chung cho Debug và Release của riêng target DemoPBank. Công cụ tạo `Assets.xcassets/CustomAppIcon.appiconset` từ ảnh mới theo [chế độ một kích thước của Xcode](https://developer.apple.com/documentation/xcode/configuring-your-app-icon). Khi chia sẻ qua Git, giữ đồng bộ tệp cấu hình, đầu vào và bộ icon tùy chỉnh đã tạo. Bộ `AppIcon.appiconset` gốc, ảnh PayPay lấy từ Runner, tên trong giao diện và tác vụ Phím tắt vẫn độc lập. Đổi tên ngoài màn hình có thể thay nhãn hệ thống ở nơi khác như Siri theo [CFBundleDisplayName](https://developer.apple.com/documentation/bundleresources/information-property-list/cfbundledisplayname).

## Chạy thử

1. Cài cả hai ứng dụng. Trên màn hình chính iPhone, chạm **PayPay銀行 デモ** để vào bài tập. Nhấn giữ biểu tượng rồi chọn **Chỉnh sửa** để đổi dữ liệu mẫu. Khi đang sửa, mở lại bằng phím tắt sẽ giữ bản nháp.
2. Mở **🟠 App Store**. Chạm ô tìm kiếm, gõ `PayPay`, `PayPay銀行` hoặc `PayPay Bank`. Chọn gợi ý hoặc bấm phím tìm kiếm.
3. Chạm tên **PayPay銀行** hoặc biểu tượng để xem chi tiết. Chạm **Mở** để chuyển sang ứng dụng luyện tập **PayPay銀行 デモ** qua `jpbankdemo-training-vn://open`. Dấu **×** bên ngoài ô tìm kiếm đưa bạn về trang ban đầu.

## Ghép ảnh chụp vào giao diện

### Chọn một vùng trước khi chụp

1. Vào **Tìm kiếm** → ảnh đại diện → **Thay ảnh theo khung**. Chọn một trong sáu vùng. Nếu là kết quả tìm kiếm, kiểm tra cả cụm từ khóa. Viền xanh đánh dấu vùng sẽ được thay. Nội dung xung quanh dùng cùng bố cục với màn hình đích.
2. Chạm **Mở App Store** hoặc chuyển sang App Store của Apple bằng tay. Nếu liên kết mở trình duyệt, hãy chuyển ứng dụng bằng tay. Cuộn để thấy đủ phần muốn lấy. [Cửa sổ iOS](https://developer.apple.com/documentation/UIKit/UIWindowScene) thuộc giao diện của từng ứng dụng. Khung chỉ hiện trong bản mô phỏng.
3. Chụp màn hình, lưu vào Ảnh rồi quay lại **Chọn từ thư viện**. Cũng có thể chọn ảnh nhận từ máy khác, kể cả dải đã cắt sẵn. Nếu đã thiết lập Phím tắt, chạy nó khi đang xem nội dung để chuyển thẳng ảnh vào khung đang mở.
4. Ứng dụng gợi ý vùng cắt và mở **Xem trước**. Chọn **Căn ảnh** để kéo ảnh bên dưới viền và chỉnh độ phóng. **Khớp khung** cắt bớt phần thừa theo tỉ lệ khung đo được, có thể mất nội dung sát mép. **Đặt lại** khôi phục vùng lúc bắt đầu căn. Chọn **Xong** để kiểm tra lại. Dùng **Cắt ảnh** để chỉnh từng cạnh rồi quay lại **Xem trước**.
5. Chỉ **Lưu ảnh** mới xác nhận thay toàn bộ các dải trong vùng đó. **Hủy** bỏ bản xem trước. Dùng cách nạp dưới đây để nối dải, tách hai vùng hoặc giữ ảnh cũ.

### Nhập từ thư viện và tách nhiều vùng

1. Chụp màn hình dọc trên iPhone. Với trang tìm kiếm, hãy đóng bàn phím và cuộn lên đầu để nhìn thấy cả **おすすめ** và **閲覧**. Với kết quả, cố gắng giữ trọn hàng tên ứng dụng và các ảnh xem trước. Dùng cùng cỡ chữ, giao diện sáng hoặc tối và kích thước màn hình để ảnh khớp nhất.
2. Trong **🟠 App Store**, chạm ảnh đại diện trên trang tìm kiếm → **Nạp ảnh chụp màn hình**. Chọn ảnh gốc từ ứng dụng Ảnh. App phân tích ảnh trên máy và gợi ý khung cắt.
3. Chọn **Vùng ảnh**. Khi bật **Tách cả おすすめ và 閲覧**, chạm lần lượt từng mục để kiểm tra hai khung lấy từ cùng một ảnh. Tắt công tắc để chỉ cập nhật một danh sách. Tiêu đề, ô tìm kiếm, avatar và thanh tab được vẽ riêng.
4. Với kết quả, chọn cụm từ khóa rồi chọn **Trước hàng PayPay**, **Ảnh xem trước PayPay** hoặc **Sau phần PayPay**. Khung ảnh xem trước bắt đầu dưới hàng tên và nút **Mở**. Nếu có quảng cáo phía trên, có thể lấy cả phần này và ảnh PayPay trong cùng lần nhập. Ảnh của trang **Chi tiết PayPay** được chỉnh riêng.
5. Kéo bốn cạnh hoặc chọn cạnh và dùng nút **−** / **+** để dịch từng pixel. **Cắt tự động** khôi phục gợi ý của khung đang chọn. **Toàn ảnh** dùng cho dải ảnh đã cắt sẵn. Với ảnh cuộn nối tiếp, chọn **Nối ở dưới** và bỏ phần trùng ở đầu ảnh mới. **Thay cả vùng** sẽ thay tất cả dải ảnh của vùng đang chọn.
6. Kiểm tra kích thước và cảnh báo phóng lớn. Bấm **Xem trước** để kiểm tra trên bố cục đích. Chọn **Cắt ảnh** để chỉnh tiếp hoặc **Lưu ảnh** để xác nhận. Với nhiều ảnh, mỗi lần lưu xác nhận một ảnh. Sau ảnh cuối, ứng dụng mở đúng màn hình vừa sửa. **Hủy** bỏ qua ảnh đang chỉnh.

Nếu ảnh chụp bị cuộn, bàn phím che nội dung, icon quá sáng hoặc bố cục App Store thay đổi, khung tự động có thể lệch. Phần bị che cần thêm ảnh chụp. Ảnh giữ tỉ lệ gốc và kiểu chữ trong ảnh. Chữ bên ngoài ảnh dùng phông hệ thống.

### Chụp nhanh qua Phím tắt

Trong ứng dụng **Phím tắt** trên iPhone, tạo một phím tắt gồm **Chụp ảnh màn hình** (Take Screenshot) → **Nạp ảnh vào 🟠 App Store**. Kiểm tra đầu vào **Ảnh chụp** nhận kết quả của tác vụ trước. Có thể [gán cho Chạm vào mặt sau](https://support.apple.com/vi-vn/guide/shortcuts/apd897693606/ios) trong Trợ năng. Khi nội dung muốn chụp đang hiển thị, chạy phím tắt. Nếu khung đang mở, ảnh đi thẳng tới bản xem trước của vùng đó. Khi mở mới ứng dụng, hãy chọn vùng trong trình cắt. Kiểm tra bản xem trước và bấm **Lưu ảnh**. App không theo dõi màn hình nền hay quét thư viện ảnh.

### Sửa lại sau khi lưu

- Trong **Ảnh trang chủ**, chọn **Cắt ảnh** để chỉnh lại khung từ ảnh gốc. Mỗi vùng có nút đổi, xóa và sắp xếp. Banner từ bản cũ chỉ hiện khi hai danh sách đều trống.
- **Tìm kiếm & kết quả** quản lý thời gian chờ, cụm từ khóa và danh sách ảnh tương ứng. Giữ từ khóa `PayPay` trong một cụm. Khi trùng tiền tố, ứng dụng ưu tiên tiền tố dài nhất. **Thêm ảnh kết quả** nhập nhiều ảnh theo thứ tự. Mỗi ảnh đi qua trình cắt. Điều chỉnh **Đặt PayPay sau … ảnh** để di chuyển hàng có nút **Mở**. Chạm ảnh xem trước PayPay để xem chi tiết. Các ảnh khác chỉ dùng để hiển thị.
- **Màn chi tiết** quản lý ảnh minh họa, mô tả và hướng dẫn.
- Ảnh nguồn của các khung được lưu riêng trong Application Support của ứng dụng dưới dạng PNG, chuẩn hóa chiều xoay và giới hạn cạnh dài ở 4096 px. Hai khung dùng cùng ảnh chỉ lưu một bản. Sau khi lưu hoặc hủy, ứng dụng dọn các ảnh không còn được tham chiếu. Gỡ ứng dụng sẽ xóa dữ liệu cục bộ.

### Xem trước, Lưu ảnh và Lưu

- **Xem trước** dùng ảnh trong bộ nhớ, chưa ghi PNG hay thay JSON.
- **Lưu ảnh** ghi vùng ảnh hiện tại, bao gồm cả hai khung nếu đang tách đôi. Nếu sửa phần trước hoặc sau PayPay, app ghi chung thứ tự của hai phần và vị trí hàng nằm giữa. Nếu lưu ảnh vào một cụm mới, tên và từ khóa hợp lệ của cụm cũng được lưu.
- **Lưu** ghi phần còn lại như ảnh đại diện, mô tả, từ khóa, thời gian chờ, sắp xếp và xóa. Khi còn thay đổi, mở lại Cấu hình trong cùng phiên để lưu hoặc hủy. Tắt hẳn app sẽ mất bản nháp chưa lưu.
- **Hủy** ở trình cắt bỏ ảnh đang chỉnh. Trong hàng đợi, ứng dụng chuyển sang ảnh kế tiếp. Ở trang Cấu hình, Hủy bỏ bản nháp và giữ các vùng đã xác nhận.

## Bản đồ bảo trì

| Tệp trong Sources | Phạm vi | Điểm cần kiểm tra khi thay đổi |
| --- | --- | --- |
| StoreApp.swift | Tab, tìm kiếm, trạng thái đang dùng | Chuyển về tab tìm kiếm sau Lưu ảnh, bỏ qua thời gian chờ cho lượt này |
| StoreContent.swift | Browse, Results, BankRow, DetailScreen | Ảnh đúng tỉ lệ, chỉ có một hàng Mở, trang chi tiết đúng cụm |
| Screenshot.swift | Ảnh nguồn, Vision, App Intent, Slice | Chuẩn hóa góc xoay, nhận diện tiêu đề PayPay, phân biệt ảnh mới và cắt lại |
| FrameGuide.swift | Khung, xem trước, kéo ảnh và thu phóng | Đo tỉ lệ vùng, giới hạn tọa độ trong ảnh, giữ nguyên các vùng còn lại |
| CropEditor.swift | Bốn cạnh, nút ±1 px, khung đôi, xem trước | Không cho lưu khi hai khung chồng nhau |
| Configuration.swift | Bản nháp, nhập nhiều ảnh, kiểm tra và ghi | Chỉ chuyển màn hình sau khi ghi thành công, giữ đúng thứ tự hàng đợi |
| Settings.swift | JSON, tệp nguồn, từ khóa, dọn tệp | Đọc được dữ liệu cũ và giữ mọi nguồn còn dùng |

### Dữ liệu và trạng thái

Ba ảnh mặc định của cửa hàng iOS nằm trong `ios/DemoPBank/Previews/`. Khi cập nhật bản cũ, `Settings.load()` chỉ đổi các trường còn khớp chính xác với bộ từ khóa, mô tả hoặc hướng dẫn mặc định trước đây. Văn bản tự nhập và ảnh đã lưu được giữ nguyên.

Thư mục riêng `Application Support/StoreDemo` chứa `settings-v1.json`. Tệp ảnh mới dùng `sourceID.png`. Với ảnh JPEG cũ hoặc ảnh đại diện, đường dẫn dựa trên `id.jpg`. Hai khung độc lập có thể cùng tham chiếu một PNG. Tệp nguồn có thể chứa phần hình đã cắt khỏi giao diện. Dùng dữ liệu mẫu, kiểm tra ảnh trước khi nhập và trước khi ghi hình.

| Đích | Trường dữ liệu | Vị trí hiển thị |
| --- | --- | --- |
| recommended | Settings.recommended | Dưới tiêu đề おすすめ |
| categories | Settings.categories | Dưới tiêu đề 閲覧 |
| before | pictures trước rowIndex | Phía trên hàng PayPay |
| payPay | ResultGroup.payPay | Ảnh minh họa bên dưới hàng PayPay |
| after | pictures từ rowIndex | Dưới phần minh họa |
| detail | Settings.details | Trang chi tiết dùng chung |

Các cạnh lưu phần bị bỏ từ mỗi phía theo tỉ lệ 0 đến 1. Tọa độ cắt tính trên PNG sau khi chuẩn hóa, làm tròn theo pixel và giới hạn trong ảnh. Ví dụ trên màn hình 428 pt ở tỉ lệ 3×, khung có lề 20 pt hai bên rộng 388 pt, tương ứng 1164 px. Chỉ dùng con số này để kiểm tra đúng cấu hình màn hình trên.

`CropEditor.confirm` gọi `Screenshot.writeSource` khi người dùng bấm **Lưu ảnh** với nguồn mới. Nếu ghi cấu hình thất bại, tệp vừa tạo được dọn, người dùng có thể thử lại. `Settings.applying` tạo bản cập nhật từ dữ liệu đã lưu và vùng vừa chỉnh. `persist` kiểm tra từ khóa, ghi JSON nguyên tử, rồi cập nhật trạng thái dùng chung. `ArtworkDestination` mang mã cụm và màn hình đích. `unfinished` giữ phần nháp còn lại trong phiên hiện tại. Dọn tệp sau khi đóng Cấu hình, đối chiếu cả ảnh đang dùng và ảnh còn trong bản nháp. Khi đọc cấu hình cũ lỗi, giữ tệp đến lúc có lần lưu thành công.

## Skill cho lần chỉnh sửa sau

Hai skill nằm trong `.agents/skills` của kho. Mở dự án từ thư mục gốc để dùng đúng ngữ cảnh.

- [`$demopbank-ui`](../../.agents/skills/demopbank-ui/SKILL.md) hướng dẫn sửa giao diện, tên hiển thị, tìm kiếm, liên kết và kiểm thử SwiftUI.
- [`$demopbank-images`](../../.agents/skills/demopbank-images/SKILL.md) hướng dẫn sửa cách nhận diện, cắt ảnh, xem trước, lưu bản nháp và tương thích với cấu hình cũ.

## Build và kiểm thử

Dùng Xcode 26 hoặc mới hơn. Mở `DemoPBank.xcodeproj`, chọn scheme **DemoPBank**, chọn team ký của bạn, sau đó **Product → Archive**. Chọn **Distribute App → Debugging** với hồ sơ phát triển chứa iPhone đích hoặc **Release Testing** nếu có hồ sơ Ad Hoc tương ứng. Build PayPay theo [hướng dẫn Flutter](../../README.md#ipa-trên-macbook-thứ-hai).

Từ thư mục gốc của kho, đặt `SIM` thành UDID của simulator thử nghiệm đã khởi động. Các kiểm thử tích hợp cần máy giả lập riêng vì chúng cài ứng dụng, lưu cấu hình và thêm ảnh mẫu.

```sh
flutter build ios --simulator --debug
xcrun simctl install "$SIM" build/ios/iphonesimulator/Runner.app
xcrun simctl addmedia "$SIM" ios/DemoPBank/Previews/04-overview.png
TEST_RUNNER_BANK_INSTALLED=1 TEST_RUNNER_SAMPLE_PHOTO=1 xcodebuild test \
  -project ios/DemoPBank/DemoPBank.xcodeproj -scheme DemoPBank \
  -destination "id=$SIM" -parallel-testing-enabled NO
```

Các ca nhập ảnh mặc định chọn ảnh đầu tiên trong bộ chọn Ảnh. Dùng `TEST_RUNNER_STORE_SCREENSHOT=1` cho `testGuidedCancel`, `testGuidedSave`, `testSectionImport` và `testApplyKeepsUnrelatedDraft` với ảnh trang tìm kiếm 1284 × 2778 px có ba ứng dụng và danh mục, trên iPhone 13 Pro Max. Dùng `TEST_RUNNER_STORE_RESULT=1` cho `testGuidedPayPay` và `testPayPayImport` với ảnh chụp kết quả PayPay. Nếu có cả hai ảnh trong thư viện, đặt thêm `TEST_RUNNER_STORE_HOME_INDEX=1` khi ảnh trang tìm kiếm đứng thứ hai. Dùng `TEST_RUNNER_STORE_RESULT_INDEX` để chỉ định vị trí ảnh kết quả trong các ca PayPay, chi tiết và nhập nhiều ảnh. Vị trí đầu tiên là 0. Thêm ảnh tương ứng bằng `xcrun simctl addmedia "$SIM" <đường-dẫn-ảnh>` trước mỗi lượt.

Lệnh bảo trì `swift tool/draw_app_icon.swift --store` vẽ lại bộ icon **gốc** từ SVG dùng chung. Dùng quy trình Branding phía trên cho thiết kế mới.

### Kiểm tra ảnh từ máy khác

Dùng ảnh mẫu ở `docs/app-store/anh/sections.png` cho các ca trang chủ và `docs/app-store/anh/payPayResult.png` cho kết quả. Có thể thử riêng `testGuidedSave` trên máy có chiều rộng khác hoặc trên một bản sao của ảnh trang chủ thu nhỏ còn 1179 hay 750 px. Chiều rộng dải hiển thị bằng chiều rộng khung trừ hai lề 20 pt. Chiều cao theo tỉ lệ 218/388 của mẫu, sai số cho phép 3 pt. Đối với ảnh đã cắt sẵn, kiểm tra nút **Toàn ảnh**. Kiểm tra riêng chế độ tối, đặc biệt biểu tượng tối trên nền đen.

### Kiểm tra nhanh từ gốc kho

```sh
xcodebuild -project ios/DemoPBank/DemoPBank.xcodeproj -scheme DemoPBank \
  -configuration Release -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
xcrun swift-format lint --strict ios/DemoPBank/Sources/*.swift ios/DemoPBank/UITests/*.swift
git diff --check
```

Build Release phía trên kiểm tra biên dịch cho thiết bị. Để cài lên iPhone cần bản ký hợp lệ. Kiểm tra tên thật trong Info.plist của sản phẩm Debug và Release, tiêu đề có mã truy cập `storeTitle` và ảnh màn hình chính.

| Ca kiểm tra | Tiêu chí đạt |
| --- | --- |
| testSearchAndCancel | Từ khóa, gợi ý, chi tiết, dấu × và tiêu đề đúng |
| testConfiguration | Mở cụm và bộ chọn ảnh, kể cả khi đã có ảnh |
| testApplyKeepsUnrelatedDraft | Đổi thời gian chờ, lưu ảnh, hủy bản nháp và xác minh ảnh còn sau khi mở lại |
| testGuidedCancel | Chọn khung, chỉnh ảnh, hủy và kiểm tra giao diện sau khi mở lại |
| testGuidedSave | Kiểm tra lưu một vùng và giữ nguyên danh mục |
| testGuidedPayPay | Chọn đúng vùng dưới hàng PayPay, kiểm tra nút Mở sau khi lưu |
| testSectionImport | Tách hai vùng, xem trước và xác nhận, khởi động lại, xóa một khung và kiểm tra khung còn lại |
| testPayPayImport | Nhận ra tiêu đề PayPay, vào thẳng kết quả và mở chi tiết được |
| testImmediateDetail | Từ trình cắt vào thẳng trang chi tiết, thấy ảnh và nút Mở |
| testPhotoPersistence | Ảnh nhập theo danh sách còn sau khi mở lại, đúng vị trí |
| testMissingBank | Khi chưa cài app luyện tập, đặt `TEST_RUNNER_BANK_INSTALLED=0` để kiểm tra thông báo sau khi chạm Mở |
| testOpenBank | Ứng dụng đích chuyển sang tiền cảnh |

Khi chạy `testImmediateDetail`, đặt `TEST_RUNNER_STORE_RESULT=1`. Xem log để phân biệt ca đã chạy và ca bị bỏ qua vì thiếu dữ liệu. Kiểm tra thêm bằng tay khi có iPhone với Phím tắt, cỡ chữ trợ năng, ảnh cuộn và giao diện tối.

## Cập nhật bộ tài liệu

Sửa bản Word tại `docs/app-store/Bao-tri-App-Store.docx` và giữ đồng bộ với README này. Nguồn PDF là `docs/app-store/huong-dan.html`. Khi nhãn hoặc đường đi thay đổi, chụp lại giao diện với dữ liệu mẫu, thay đúng ảnh trong `docs/app-store/anh` rồi xuất PDF từ gốc kho trên macOS.

```sh
PROFILE=$(mktemp -d)
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  --headless --no-first-run --user-data-dir="$PROFILE" --no-pdf-header-footer \
  --print-to-pdf="$PWD/docs/app-store/Huong-dan-App-Store.pdf" \
  "file://$PWD/docs/app-store/huong-dan.html"
```

Kiểm tra liên kết trong mục lục, chữ Nhật, dấu tiếng Việt, ảnh minh họa, số trang và lề dưới. Không dùng ảnh có dữ liệu cá nhân. Có thể xóa thư mục hồ sơ Chrome tạm vừa tạo sau khi xuất.
