# 振込デモ · Hướng dẫn chuyển khoản bằng tiếng Nhật

Flutter cho Android và iPhone dọc, nhánh `feature/ios-pbank-store-demo`. Bản **0.7.1+16** chạy một kịch bản huấn luyện trên máy. Dữ liệu tài khoản và giao dịch đều hư cấu. Ứng dụng không kết nối ngân hàng, không lưu hình vẽ mở khóa và không phát hành chứng từ.

[Ảnh giao diện Flutter](docs/jp-bank-demo/previews/README.md) · [Đặc tả và kế hoạch](docs/jp-bank-demo/README.md) · [Đối chiếu video cục bộ](docs/jp-bank-demo/doi-chieu.html) · [Phân phối cho nhân viên](docs/jp-bank-demo/05-phan-phoi.md)

## Thử nhanh với bộ dữ liệu mặc định

1. Trên iPhone, chạm **PayPay銀行 デモ** hoặc vào **🟠 App Store → Tìm kiếm → PayPay → Mở**. Trên Android, chạm biểu tượng ngân hàng trong màn hình chính mô phỏng.
2. Nối ít nhất bốn điểm khác nhau trong lưới luyện tập hoặc chọn **パターン再登録** để bỏ qua. Nút này mở Home trong bản demo. Chỉ dùng mẫu giả. Ứng dụng không lưu nét vẽ.
3. Kiểm tra số dư **371円**, biểu tượng con mắt, tab **アカウント**, **すべて**, **ホーム** và sao kê **取引明細**.
4. Từ **ホーム** mở **振り込み** → **新しい振込先** → **みずほ銀行** (ô giữa). Gõ `012`, chọn **あおば支店 (012)**, giữ loại **普通**, nhập `0000123`. Chọn **受取人名確認**, bấm **次へ** qua hai bước kiểm tra người nhận.
5. Nhập `100`, đóng bàn phím bằng **完了** nếu hiện, bấm **確認へ進む**. Ứng dụng hiện thông báo hạn chế giao dịch như cuối video. Bấm **閉じる** để xem lại lịch sử, số dư và sao kê không đổi.

## Hai ứng dụng trên iPhone

[Đổi icon và tên của 🟠 App Store trên iPhone (Word)](docs/app-store/Doi-icon-va-ten-iPhone.docx) · [Thư mục đặt AppIcon.png và AppName.txt](ios/DemoPBank/Branding/)

PayPay mở thẳng vào bài tập. Nhấn giữ biểu tượng trên màn hình chính iOS và chọn **Chỉnh sửa** để vào cấu hình. 🟠 App Store có bundle ID riêng và mở PayPay đã cài trên máy. Chạm ảnh đại diện → **Thay ảnh theo khung** → chọn vùng và ảnh → kiểm tra bản xem trước → **Lưu ảnh**. Dùng **Nạp ảnh chụp màn hình** để tách hai vùng từ cùng một ảnh.

[Hướng dẫn sử dụng PDF](docs/app-store/Huong-dan-App-Store.pdf) · [Tài liệu kỹ thuật Word](docs/app-store/Bao-tri-App-Store.docx) · [Hướng dẫn bảo trì và kiểm thử](ios/DemoPBank/README.md)

## Màn hình chính và cửa hàng mô phỏng trên Android

- Hai lưới dùng biểu tượng cỡ thường. Vuốt qua trang thứ hai để vào thư viện. Nhấn giữ một app để sửa, ẩn, xoá hoặc chia sẻ tên. Trong chế độ sửa, chạm **＋** để thêm lại hoặc kéo app vào dock, giữ ở mép để chuyển trang. Bố cục tự lưu trên máy.
- Home, tìm kiếm và cửa hàng theo ngôn ngữ thiết bị trong ba ngôn ngữ Nhật, Việt và Anh. Bài tập ngân hàng bằng tiếng Nhật. Tên mặc định có chữ デモ (mô phỏng). Cửa hàng không kết nối Apple ID và không cài hay gỡ ứng dụng trên thiết bị.
- Xem [thao tác và nguồn biểu tượng](docs/jp-bank-demo/07-home-search.md), [ảnh mới](docs/jp-bank-demo/previews/README.md) và [đối chiếu nội dung ngân hàng](docs/jp-bank-demo/09-doi-chieu.md).

## Điểm mới trong bản 0.7.1

- Biểu tượng cài trên iPhone và Android được dựng từ [cùng tệp SVG với Home mô phỏng](assets/icons/app_training.svg). Đã chỉnh nét vẽ, màu sắc, chữ tiếng Nhật và khoảng cách của thanh tab, danh mục, tài khoản, tiền gửi và chuyển khoản.
- Trên máy nhỏ có nút Home, các biểu tượng dùng cùng lưới. Chạm hai chấm phía trên dock hoặc vuốt xuống để tìm kiếm. Trên máy có vùng an toàn phía dưới, dùng nút **検索**.

- Chạm **各種残高** để chuyển giữa hai tab đầu tư và khoản vay. Mở **預金革命** để xem các bậc lãi suất, tính thử số tiền lãi, xem ưu đãi và lịch nhận lãi. Dòng **PayPayポイント → 設定する** trên Home cũng mở trang này. Chọn **獲得履歴** để xem số điểm đã cấu hình.
- Cuộn Home để xem lượt miễn phí, các giao dịch gần đây, thẻ ưu đãi và tin tức. **キャンペーン情報** cuộn đến các thẻ. Chạm **もっと見る** ở mục thông báo để chọn năm và đọc từng tin.
- Vào **アカウント** để xem chuông thông báo giao dịch, **限度額変更** và **お手続き**. Các thao tác nghiệp vụ sử dụng dữ liệu cục bộ. Những mục liên kết dịch vụ, mở tài khoản và thay đổi hồ sơ thật chỉ có hướng dẫn.
- Mở cấu hình, chọn **Tiếng Việt** rồi cuộn đến **Dùng mẫu tài khoản trống như ảnh** để thử giao diện 0円. Xem kỹ những mục sẽ thay đổi trước khi lưu. Muốn giữ sao kê và chỉ đổi tên chín ngân hàng, dùng **Dùng tên và logo ngân hàng trong ảnh** ở nhóm ngân hàng và chi nhánh.
- Bộ [tài nguyên giao diện](assets/benefits) gồm biểu tượng và hình khuyến mãi từ tư liệu đã được cho phép. Ảnh toàn màn hình và video gốc nằm ngoài mã nguồn và gói ứng dụng.

## Giao diện và tài nguyên

- [113 biểu tượng SVG](assets/icons) dùng cho lưới ứng dụng, dock, tiện ích, ngân hàng mẫu và các nút nghiệp vụ. Máy thứ hai nhận sẵn [bản vector đã biên dịch](assets/compiled_icons) qua Git. Chỉ cần chạy [quy trình cập nhật icon](docs/jp-bank-demo/04-thiet-ke.md#bộ-hình-trong-bản-060) khi sửa SVG.
- Cả hai bố cục Home, dock và bảng gợi ý dùng chung bộ 27 SVG và [43 PNG 384 × 384](assets/launcher). Giữ cả thư mục này khi đồng bộ sang máy build.
- Căn lại lề thẻ, thanh trên, kích thước chữ, số tiền và khoảng cách từng hàng theo video. Lưới dịch vụ tự chuyển sang ba cột khi chữ lớn trên màn hẹp. Ảnh đối chiếu đã bật đổ bóng thật trong Flutter.
- Mở từ vị trí biểu tượng được chạm. Hiệu ứng nhấn tự hủy khi cuộn. Khung chờ, nhịp năm chấm và bảng lỗi có thời lượng riêng, tuân theo chế độ Giảm chuyển động.

## Chức năng chính

- **Cấu hình tiếng Nhật và tiếng Việt** có tám nhóm. Bấm vào một giao dịch, người nhận hoặc ngân hàng để sửa. **反映** đưa thay đổi về bản nháp, **プレビュー** để kiểm tra số dư và **保存して開始** để lưu vào máy. Xem [hướng dẫn từng nhóm](docs/jp-bank-demo/02-du-lieu-local.md).
- **Sao kê** có khung chờ riêng và kỳ xem ghim khi cuộn. Chọn **期間選択** rồi chọn khoảng nhanh, nhập ngày hoặc mở lịch. Chọn **照会** để lọc, **全期間** để bỏ lọc, **表示順** để đảo thứ tự hoặc **メモ** để đọc ghi chú.
- **Chuyển khoản** cho phép chọn người cũ trong **履歴** để nhập số tiền ngay. Người mới đi qua bước kiểm tra tên. Chạm **?** để đọc hướng dẫn, thử sửa ngày và tên người gửi trong lượt. Dữ liệu vừa nhập trong lượt sẽ bị xóa khi kết thúc. Kết quả vẫn là tình huống hạn chế giao dịch.
- **Bàn phím Nhật** hỗ trợ nhập kanji, hiragana, katakana, khoảng trắng tiếng Nhật và số toàn chiều rộng. Có thể gõ `２０２６年１２月１４日 ９時０５分`, `１，２３４円` hoặc `０．４％` trong các ô tương ứng của cấu hình.

## Lưu ý khi sử dụng

- **Home và tìm kiếm trên Android.** Vuốt xuống từ giữa màn hình hoặc chạm 検索 hay cụm hai chấm trên máy nhỏ. Kết quả thay đổi khi nhập, hỗ trợ hiragana, katakana và chữ số toàn chiều rộng. Ô tìm kiếm lọc các ứng dụng trong thư viện mô phỏng. Chạm biểu tượng sẽ mở trang từ vị trí đã chạm. [Thao tác tham khảo trên iOS 27](https://support.apple.com/ja-jp/guide/iphone/iph3c511548/27/ios/27).
- **Trên điện thoại.** Thanh trạng thái và bàn phím do hệ điều hành hiển thị. Trên iPhone, dùng bộ gõ Nhật đã chọn trên máy. Không vẽ thêm đồng hồ, trạng thái sóng, bàn phím hoặc nút AssistiveTouch. iOS chọn font hệ thống qua Cupertino. Bố cục tính theo vùng an toàn và cỡ chữ mà thiết bị cung cấp. [Cách đổi bàn phím](https://support.apple.com/ja-jp/guide/iphone/iph73b71eb/27/ios/27) và [cài đặt hiển thị](https://support.apple.com/ja-jp/guide/iphone/iphd6804774e/27/ios/27).
- **Ngân hàng.** Thay đổi bố cục số dư, tiện ích, sao kê và chọn chi nhánh. Bảng hạn chế trượt từ đáy và phần tối dừng dưới thanh điều hướng. **アカウント → プライバシー設定** ẩn nét vẽ khi mở lại bài tập trong cùng phiên. Không lưu đường vẽ ở bất kỳ chế độ nào.
- **Nâng cấp.** Giữ dữ liệu đã lưu của bản cũ. Kỳ sao kê mặc định mới là 14/09–14/12/2026, số dư 371円, phí 145円 và bài tập 100円. Nếu cần dùng đúng bộ mẫu mới, chọn **初期データに戻す** rồi xác nhận. Thao tác này thay toàn bộ dữ liệu đang lưu trên máy.

## Mở cấu hình và thử lưu

Trên iOS, nhấn giữ biểu tượng PayPay rồi chọn **Chỉnh sửa**. Trên Android, **nhấn giữ icon ngân hàng trong Home mô phỏng** rồi chọn **デモ設定** hoặc **nhấn giữ tab アカウント** để vào **デモ設定**. Chọn **Tiếng Việt** ở góc trên nếu muốn chỉnh bằng tiếng Việt. Chuyển ngôn ngữ sẽ giữ nội dung đang soạn. Lượt thao tác đang dở sẽ kết thúc. Đây là lối tắt ẩn cho người trình bày, ai biết thao tác đều mở được. Chỉ nhập dữ liệu giả.

- Đổi tên, tài khoản mẫu, chi nhánh, ngày giờ Nhật, số dư cuối kỳ, banner, điểm, lãi suất, tên dưới icon mô phỏng, từ khóa, các dòng sao kê, ngân hàng, người nhận, gợi ý số tiền và cảnh báo. Tên ứng dụng trên máy là **PayPay銀行 デモ**, trùng tên mặc định trong mô phỏng. Đổi tên trong cấu hình chỉ áp dụng cho bài tập.
- Ví dụ, đổi số dư từ `371` sang `871`, chọn **保存して開始** (Lưu và bắt đầu), mở lại app. Số dư đầu kỳ tự đổi từ 16 thành 516 để khớp ba dòng tiền. Nếu số dư đầu kỳ bị âm, chỉnh lại tiền vào, tiền ra hoặc phí. Đóng hẳn app và mở lại để thử độ bền trên máy thật.
- **Khôi phục dữ liệu mẫu** yêu cầu xác nhận và thay cấu hình bằng [bản mặc định](assets/demo/scenario.v1.json). Khi chưa lưu, chọn quay lại rồi **Bỏ thay đổi** để giữ bản cũ.
- Một file JSON trên mỗi thiết bị qua kênh `training/scenario`. Android dùng AtomicFile trong noBackupFilesDir, iOS dùng Application Support và loại file khỏi backup. Gỡ app có thể mất dữ liệu. Git đồng bộ mã và bộ mẫu, mỗi điện thoại giữ phần chỉnh riêng.
- Bản mẫu có chín ô ngân hàng, ba dòng sao kê và hai người nhận. Bạn có thể thay đổi danh mục và danh sách trên từng thiết bị. Mỗi máy có một cấu hình hoạt động. Các tiện ích ngoài luồng video chủ yếu là minh họa.

## Đồng bộ hai MacBook

Lần đầu đưa nhánh local lên đúng kho riêng của nhóm, kiểm tra quyền truy cập kho trước khi đẩy. Lịch sử core cũ vẫn còn trên nhánh gốc, bao gồm cả tệp cấu hình cũ. Không công khai kho hoặc chia sẻ khóa ký qua Git.

```sh
# Máy đang viết mã, khi đã sẵn sàng đồng bộ lên origin
git push -u origin feature/ios-pbank-store-demo

# MacBook thứ hai, trong bản clone của cùng kho
git fetch origin
git switch feature/ios-pbank-store-demo
git pull --ff-only
```

**MacBook viết mã và thử Android** dùng Flutter 3.35.7 theo `.fvmrc`. Script `./tool/flutterw` ưu tiên `.fvm/flutter_sdk` rồi mới dùng Flutter trên PATH. **MacBook ký IPA** đã tạo thành công bản 0.7.1 (11) bằng Flutter 3.41.6, Dart 3.11.4 và Xcode 26.0. Xem [hướng dẫn build IPA có hình](docs/jp-bank-demo/08-build-ipa.html) để chọn đúng SDK trên máy ký. Không đồng bộ thư mục build, SDK, cấu hình ký, danh sách thiết bị hay dữ liệu cá nhân.

```sh
./tool/flutterw --version
./tool/flutterw doctor -v
./tool/flutterw pub get
./tool/flutterw analyze
./tool/flutterw test
```

## Android trên MacBook hiện tại

Đã build với JDK 21, Android SDK 36 và NDK 27.0.12077973. APK cho **arm64-v8a, Android 7.0 (API 24) trở lên**. Kết nối máy đã bật USB debugging và chấp nhận khóa của Mac. Dùng ID thật từ danh sách thay cho DEVICE_ID.

```sh
./tool/flutterw devices
./tool/flutterw run -d DEVICE_ID
```

Để cài bản release gọn hơn trên máy ARM64 đã kết nối, khi chỉ có một máy qua ADB, dùng các lệnh sau.

```sh
./tool/flutterw build apk --release --target-platform android-arm64
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Nếu ổ đĩa còn ít chỗ, ưu tiên APK ARM64. Chừa thêm dung lượng trước khi build debug hoặc nhiều kiến trúc. Phiên bản debug có quyền Internet phục vụ công cụ Flutter. Bản release này không có quyền Internet.

**Ký cho Android.** Bản dùng để thử ở đây ở chế độ release, ký bằng khóa debug của Mac này. Khóa debug hai Mac thường khác nhau nên không thể cập nhật đè khi khác chữ ký. Trước khi cấp cho sale, chỉ định khóa riêng của dự án trong `android/training-signing.properties` trên máy ký. Điền bốn trường `storeFile` (đường dẫn tuyệt đối), `storePassword`, `keyAlias`, `keyPassword`. Tệp được bỏ qua bởi Git. Giữ cùng ID và khóa cho các bản tiếp theo, tăng số build. Không dùng lại khóa của core.

## IPA trên MacBook thứ hai

**Cài trên iPhone cá nhân** · Mở [hướng dẫn tự build IPA](docs/jp-bank-demo/08-build-ipa.html) trong trình duyệt. Giữ thư mục `ipa-hinh/` bên cạnh tệp HTML. Bắt đầu ở trang 02, chọn cách A bằng Xcode ở trang 06 hoặc cách B bằng Terminal ở trang 10. Nếu đã có IPA, xem trang 12–15. Hướng dẫn sử dụng số build riêng, giữ được tệp `pubspec.lock` đang chỉnh trên máy làm việc.

### Phân phối Ad Hoc cho nhóm thử

Có thể dùng Apple Developer Team đang hoạt động. **Ad Hoc** phù hợp để thử nội bộ trên danh sách iPhone cố định đã đăng ký. Không cần đưa bản thử lên App Store Connect. Chỉ gửi một tệp IPA qua tin nhắn sẽ không cấp quyền cài. Xem [hướng dẫn Apple về Ad Hoc](https://developer.apple.com/help/account/provisioning-profiles/create-an-ad-hoc-provisioning-profile/).

1. Theo [checklist cho iPhone 14 Pro Max và iOS 27.3](docs/jp-bank-demo/05-phan-phoi.md#iphone-14-pro-max-với-ios-273), chạy Flutter stable mới trên Mac ký để chuẩn bị Runner. Mở `ios/Runner.xcworkspace`, chọn **Runner → Signing & Capabilities** và Team. Dự án tạm dùng `vn.training.jpbankdemo`, chưa gắn Team.
2. Dùng Finder hoặc Xcode lấy UDID của từng iPhone. Trong Apple Developer mở **Certificates, Identifiers & Profiles**, đăng ký App ID trùng Bundle ID và thêm thiết bị ở **Devices**. [Hạn mức](https://developer.apple.com/help/account/devices/devices-overview/) là 100 iPhone mỗi năm thành viên dùng chung toàn Team, gồm các máy đã dùng cho app khác.
3. Khi ký thủ công, chọn **Apple Distribution** còn hạn và có private key trên Mac ký. Có thể dùng chứng chỉ của Team hiện tại nếu có khóa tương ứng. Nếu cần chuyển khóa, dùng Keychain và kênh bảo mật riêng của tổ chức. Không thu hồi chứng chỉ của các app khác. Tại **Profiles → + → Distribution → Ad Hoc** chọn đúng App ID, chứng chỉ và danh sách iPhone. Tải và cài profile. Nếu Xcode quản lý ký tự động, kiểm tra đúng Team và thiết bị trong profile xuất ra.
4. Trong Xcode chọn thiết bị đích iOS thật hoặc Any iOS Device, **Product → Archive → Distribute App → Release Testing** (Ad Hoc trên một số phiên bản). Để xuất profile thủ công, dùng lựa chọn phân phối tùy chỉnh tương ứng. [Quy trình của Apple](https://developer.apple.com/documentation/xcode/distributing-apps-to-your-development-devices). Khi đã cấu hình ký có thể dùng [Flutter CLI](https://docs.flutter.dev/deployment/ios).

```sh
flutter build ipa --release --export-method ad-hoc
```

5. Cài IPA từ `build/ios/ipa/` hoặc thư mục Organizer vừa xuất vào iPhone đã đăng ký bằng **Apple Configurator** hoặc **Device Hub** qua Mac. Mở lần đầu khi có Internet vì [Apple có thể yêu cầu kiểm tra chứng chỉ](https://developer.apple.com/help/account/provisioning-profiles/provisioning-profile-updates). Tắt hẳn ứng dụng, bật chế độ máy bay, kiểm tra lại toàn bộ bài tập và dữ liệu đã lưu.
6. Ghi ngày hết hạn của profile và chứng chỉ. Khi thêm máy, cập nhật danh sách, tạo lại profile và xuất bản ký mới. Với nhu cầu sử dụng thường xuyên trên nhiều máy, xem [các kênh phân phối khác](docs/jp-bank-demo/05-phan-phoi.md).

## Kiểm tra giao diện

- [Bộ kiểm thử](test/training_test.dart) có 12 kích thước logic từ 320 × 568 đến 440 × 956, vùng an toàn giả lập, thử luồng tìm kiếm, chỉnh dữ liệu, bàn phím và kết quả hạn chế. Dùng kho giả khi thử lưu. Cần thử lưu thật sau khi tắt ứng dụng trên Android và iPhone.
- [Tư liệu đối chiếu và cách tạo lại ảnh Flutter](docs/jp-bank-demo/previews/README.md). Trên Android, font [Noto Sans JP](https://github.com/google/fonts/tree/main/ofl/notosansjp) dùng theo [OFL](assets/fonts/OFL.txt), được đóng gói để dùng ngoại tuyến. Icon đào tạo do dự án tự vẽ, có [mã tạo tài nguyên](tool/draw_app_icon.swift).
