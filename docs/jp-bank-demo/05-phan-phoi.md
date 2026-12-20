# 05 · APK, IPA và cách đưa lên máy của sale

[Tổng quan](README.md) · [Tách core](03-tach-core.md) · [Kiểm thử](06-ke-hoach-va-kiem-thu.md)

**Đánh giá tại 16/12/2026.** Phát APK ký riêng khả thi nếu chính sách thiết bị cho phép cài ngoài cửa hàng. Với iPhone, có thể xuất IPA để cài trên **những máy đủ điều kiện ký**. Gửi một file IPA qua chat không tự cấp quyền chạy trên iPhone bất kỳ. Đã build APK ARM64 chế độ release, ký bằng khóa debug để thử trên máy. Chưa xác minh tài khoản Apple, số suất thiết bị còn lại, quyền cài của công ty hoặc build IPA. [Quy trình hai MacBook](../../README.md).

## iPhone 14 Pro Max với iOS 27.3

**Cập nhật ngày 20/12/2026** · Để tự cài lên iPhone cá nhân, xem [19 trang hướng dẫn xuất IPA có hình](08-build-ipa.html). Máy ký đã xuất bản Development 0.7.1 (11) trên macOS 15.6 với Xcode 26.0 và Flutter 3.41.6. Đã xác nhận cài và mở được trên iPhone 14 Pro Max đang ghép đôi. Phần sau dành cho phương án Ad Hoc và các cấu hình SDK khác.

**Có thể cài trực tiếp bằng Ad Hoc** nếu Team Apple Developer còn hoạt động và profile của IPA chứa đúng UDID máy. [Apple liệt kê iPhone 14 Pro Max trong các máy dùng iOS 27](https://support.apple.com/guide/iphone/iphone-models-compatible-with-ios-27-iphe3fa5df43/27/ios/27). Đối chiếu ngày và mã build hệ điều hành tại [Apple Developer Releases](https://developer.apple.com/news/releases/). Trên điện thoại, kiểm tra **Cài đặt → Cài đặt chung → Giới thiệu → Phiên bản iOS**.

### Chuẩn bị máy Mac ký

1. Ví dụ phù hợp là Xcode 27.3 trên macOS Tahoe 26.6 trở lên. Bản này có SDK 27.3 và hỗ trợ deployment target iOS 15–27 theo [bảng Xcode của Apple](https://developer.apple.com/support/xcode/). Đó là cấu hình cho Mac build. iPhone nhận IPA không cần cài Xcode.
2. Dùng một bản [Flutter stable mới hỗ trợ Xcode 27](https://docs.flutter.dev/platform-integration/ios/setup) trên Mac ký. Từ SDK iOS 27, UIKit [yêu cầu ứng dụng dùng vòng đời scene](https://developer.apple.com/documentation/uikit/transitioning-to-the-uikit-scene-based-life-cycle). Runner đã có `UIApplicationSceneManifest`, dùng `FlutterSceneDelegate` và đăng ký kênh lưu dữ liệu khi engine khởi tạo theo [hướng dẫn Flutter](https://docs.flutter.dev/release/breaking-changes/uiscenedelegate). Bản 3.35.7 trong `.fvmrc` để chạy Android trên Mac cũ thiếu API mới này.
3. Trên Mac ký, kiểm tra `flutter --version` trỏ đến SDK mới. Nếu dùng FVM, có thể gọi `fvm spawn stable` thay cho `flutter` trong các lệnh dưới để tránh thay đổi phiên bản trong `.fvmrc`. Ghi lại bản Flutter và Xcode thực sự dùng khi ký. Kiểm tra thay đổi lockfile và project do Flutter sinh ra trước khi đồng bộ Git.

```sh
xcodebuild -version
xcodebuild -showsdks
flutter --version
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter build ios --release --no-codesign
open ios/Runner.xcworkspace
```

Lệnh `--no-codesign` ở đây chỉ kiểm tra biên dịch và chuẩn bị workspace. Để cài, tiếp tục ký và xuất IPA theo các bước dưới.

### Ghép đôi, ký và cài

1. Mở khóa iPhone, cắm cáp dữ liệu, chọn **Tin cậy** nếu có lời nhắc. Mở Device Hub trên Mac, chọn iPhone để ghép đôi. Trong Finder, chọn iPhone và bấm vào số sê-ri để hiện UDID. Đăng ký máy trong **Apple Developer → Certificates, Identifiers & Profiles → Devices** nếu chưa có trong Team.
2. Chọn Team trong **Runner → Signing & Capabilities**. Xác nhận App ID khớp Bundle ID (hiện là `vn.training.jpbankdemo`). Dùng ký tự động của Xcode hoặc chọn chứng chỉ Apple Distribution có khóa riêng và [profile Ad Hoc](https://developer.apple.com/help/account/provisioning-profiles/create-an-ad-hoc-provisioning-profile/) chứa máy này. Nếu chỉ vừa thêm UDID sau khi xuất IPA, cập nhật profile và xuất lại bản ký.
3. Chọn thiết bị đích iOS trong Xcode, chạy **Product → Archive**. Trong Organizer chọn **Distribute App → Release Testing → Distribute → Export**. [Hướng dẫn phân phối cho thiết bị đã đăng ký](https://developer.apple.com/documentation/xcode/distributing-apps-to-your-development-devices).
4. Trong **Device Hub → iPhone → Apps → +**, chọn IPA đã ký và bấm Open. Có thể dùng Apple Configurator trên Mac. [Hướng dẫn cài IPA của Apple](https://developer.apple.com/documentation/xcode/managing-apps-on-devices).
5. **Developer Mode** cần khi chạy trực tiếp bằng Xcode. Khi cài IPA qua Mac, làm theo yêu cầu của iOS hoặc Device Hub. Nếu được yêu cầu, mở **Cài đặt → Quyền riêng tư & Bảo mật → Chế độ nhà phát triển** (tiếng Nhật **設定 → プライバシーとセキュリティ → デベロッパモード**), bật, khởi động lại, xác nhận bật và nhập mật mã. Nếu chưa thấy mục này, bắt đầu ghép đôi với Mac trước. Apple cảnh báo việc bật chế độ này làm giảm bảo mật. [Hướng dẫn Developer Mode](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device).
6. Mở lần đầu với Internet để iOS xác minh chữ ký khi cần. Sau đó bật chế độ máy bay, tắt Wi-Fi, lưu thử tên tiếng Nhật, đóng hẳn rồi mở lại. Kiểm tra dữ liệu còn nguyên. Với nhóm tham gia chương trình sau ngày 06/06/2021, Apple yêu cầu xác minh lần đầu qua [dịch vụ PPQ](https://developer.apple.com/help/account/provisioning-profiles/provisioning-profile-updates/).

**Nếu không cài được**, đối chiếu UDID trong profile nhúng, Bundle ID, hạn chứng chỉ và hạn profile. Nếu app cài được nhưng thoát ngay, đọc log khởi động trong Device Hub, kiểm tra vòng đời scene và kênh `training/scenario`. Nếu iOS báo không xác minh được, thử kết nối Internet và kiểm tra mạng có chặn `ppq.apple.com` hay không.

## Chọn kênh theo tình huống

| Tình huống | Kênh phù hợp | Điều kiện và chi phí vận hành |
|---|---|---|
| Nhóm iPhone nội bộ cố định, IT có thể đăng ký từng máy | **Ad Hoc** là lựa chọn thử đầu tiên | Tài khoản chương trình có quyền phân phối, App ID, chứng chỉ phân phối, máy có UDID trong profile. Apple giới hạn 100 thiết bị **mỗi họ sản phẩm, mỗi năm thành viên**, dùng chung trong team. Đừng tính đủ 100 chỗ nếu team đã đăng ký máy cho dự án khác. [Giới hạn Apple](https://developer.apple.com/help/account/devices/devices-overview/) và [điều 7.3 của thỏa thuận](https://developer.apple.com/support/downloads/terms/apple-developer-program/Apple-Developer-Program-License-Agreement-English.pdf) |
| Đội sale biến động hoặc sử dụng lâu dài, công ty có Apple Business | **Custom App** phân phối riêng cho Organization ID | Chọn Private trước phê duyệt, qua App Review, rồi cấp qua MDM hoặc mã đổi. Cần một sản phẩm đào tạo hoàn chỉnh có giá trị sử dụng nội bộ. Không bảo đảm được duyệt. [Phân phối riêng của Apple](https://developer.apple.com/support/volume-purchase-and-custom-apps/) |
| Có chương trình kiểm thử beta thực sự, dự kiến phân phối công khai | **TestFlight** để thử trước phát hành | Mỗi build tối đa 90 ngày. Tối đa 100 tester nội bộ có quyền App Store Connect phù hợp hoặc 10.000 bên ngoài, build ngoài đầu tiên cần xét duyệt. Không cấp quyền App Store Connect hàng loạt cho sale chỉ để cài. [Điều kiện kiểm thử](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/) và [mục 2.2](https://developer.apple.com/app-store/review/guidelines/#beta-testing) |
| Tổ chức lớn có nhu cầu nội bộ đặc thù | **Apple Developer Enterprise Program** nếu đủ tiêu chí | Có ít nhất 100 nhân viên là một điều kiện. Apple đánh giá pháp nhân, phân phối nội bộ an toàn và lý do các kênh khác không đáp ứng. Không mặc định công ty đủ điều kiện. [Điều kiện Enterprise](https://developer.apple.com/programs/enterprise/) |

Nếu cần hàng chục máy cá nhân đổi liên tục, không có IT quản lý và chỉ muốn gửi một link tải, chưa nên hứa quy trình iOS đơn giản. Thử trước một máy đúng loại của sale. Sale cầm thiết bị để trình bày, không cấp app nội bộ cho khách.

## Máy build và thay đổi so với core gốc

| Kiểm tra local | Thực trạng | Hành động |
|---|---|---|
| `sw_vers`, `xcodebuild -version`, `xcodebuild -showsdks` | macOS 12.7.6, Xcode 14.1, iPhoneOS SDK 16.1 | Không dùng cấu hình này để cam kết phát hành iOS. Chọn Mac hoặc CI phù hợp. Xcode 26.0 yêu cầu tối thiểu macOS Sequoia 15.6 theo [bảng tương thích Xcode](https://developer.apple.com/xcode/system-requirements) |
| Runner | Chỉ iPhone. Cấu hình mặc định là iOS 13. Khi dùng SDK iOS 27.x, Runner đặt mức tối thiểu iOS 15 cho cả máy thật và Simulator | Xác nhận phiên bản tối thiểu trên gói đã ký trước khi gửi |
| Flutter | Android dùng 3.35.7. iOS dùng SDK mới có `FlutterImplicitEngineDelegate` | Chạy lại bộ kiểm thử và xác nhận mở app, lưu cục bộ trên iPhone |

Từ 28/04/2026, bản iOS **tải lên App Store Connect** phải dùng Xcode 26 trở lên và SDK iOS 26 trở lên theo [yêu cầu Apple](https://developer.apple.com/support/upcoming-requirements/). Áp dụng cho đường tải lên, bao gồm TestFlight và Custom Apps. Không dùng quy định upload đó để kết luận mọi bản Ad Hoc đều phải dùng Xcode 26. Kế hoạch hiện tại dành việc archive và ký IPA cho MacBook thứ hai.

## Thử IPA Ad Hoc từ đầu đến cuối

1. IT xác nhận nhân viên thuộc tổ chức, Apple Developer team đang hoạt động, người giữ quyền ký và hạn mức máy. Lấy UDID qua Finder hoặc công cụ Apple. Lưu danh sách trong hệ thống quản lý thiết bị nội bộ, không đưa vào Git.
2. Đăng ký App ID riêng đúng bundle ID của demo, đăng ký iPhone, tạo hoặc dùng chứng chỉ Apple Distribution có private key trên máy ký và profile Ad Hoc chứa đúng máy. Nếu ký tự động, vẫn kiểm tra team, profile và thiết bị sau khi xuất. [Hướng dẫn profile Ad Hoc](https://developer.apple.com/help/account/provisioning-profiles/create-an-ad-hoc-provisioning-profile/).
3. Archive bản Release, chọn Release Testing hoặc Ad Hoc tùy Xcode. Dùng Xcode hoặc lệnh Flutter ở cuối trang. Kiểm tra ID, ngày hết hạn, loại chữ ký và danh sách máy của profile nhúng trước khi gửi.
4. Cài thử bằng Apple Configurator hoặc công cụ thiết bị của Xcode trên Mac. Nếu máy yêu cầu Developer Mode thì để IT kiểm tra chính sách trước khi tiếp tục. Không coi Developer Mode là yêu cầu chung cho mọi kênh. [Cài app trên máy đã đăng ký](https://developer.apple.com/documentation/xcode/distributing-apps-to-your-development-devices) và [Developer Mode](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device).
5. **Mở lần đầu ở nơi có Internet.** Với membership mới sau 06/06/2021, Apple yêu cầu app development và Ad Hoc kiểm tra chứng chỉ qua PPQ lần khởi động đầu. Thiết bị có thể không mở được nếu bị chặn. Apple mô tả profile ngoại tuyến ngắn hạn 7 ngày và lưu ý riêng cho môi trường cần hơn 30 ngày offline. Không cam kết dùng IPA vô thời hạn khi không có kết nối. [Cập nhật provisioning profile](https://developer.apple.com/help/account/provisioning-profiles/provisioning-profile-updates).
6. Tắt hẳn app, bật chế độ máy bay và tắt Wi-Fi. Mở lại, chạy hết lượt mẫu và sửa một trường. Khởi động lại máy và kiểm tra còn dữ liệu. Sau đó thử cập nhật đè bằng build kế tiếp.
7. Ghi người quản lý, số build, máy được hỗ trợ, ngày hết hạn thực tế của profile và chứng chỉ. Đề xuất kiểm tra trước hạn 30 ngày. Khi đổi máy, bổ sung UDID, cấp lại profile và ký lại bản phù hợp. Kiểm tra trước khi đi gặp khách, nhất là khi đi xa lâu ngày.

## APK cho Android

1. Chọn application ID riêng và khóa release riêng do công ty giữ. Không dùng debug key hoặc keystore đang có trong lịch sử core. Cất khóa, mật khẩu và bản sao khôi phục ngoài Git. Giữ chuỗi ký tương thích, cùng ID và tăng versionCode cho lần cập nhật. [Hướng dẫn ký Android](https://developer.android.com/studio/publish/app-signing).
2. Ban đầu build một APK chung để sale không phải chọn kiến trúc CPU. Kiểm tra fingerprint, SHA-256 và manifest release. Bản này không có quyền `android.permission.INTERNET`, receiver thông báo hay cấu hình dịch vụ cũ. Lưu kết quả theo từng build.
3. Cấp APK qua kênh nội bộ được kiểm soát hoặc MDM của công ty. Trên Android 8 trở lên, khi cài trực tiếp người dùng có thể phải cho phép **nguồn cài đặt cụ thể**. Nếu chính sách công ty chặn, nhờ IT phân phối qua kênh được phép. [Phân phối APK ngoài cửa hàng](https://developer.android.com/distribute/marketing-tools/alternative-distribution).
4. Kiểm tra yêu cầu xác minh nhà phát triển theo quốc gia, nguồn cài và thời điểm triển khai. Google công bố giai đoạn đầu từ 30/09/2026 ở Brazil, Indonesia, Singapore, Thái Lan với các cửa hàng tham gia và dự kiến mở rộng năm 2027. Không suy rộng sang mọi máy tại Việt Nam hoặc Nhật. [Lộ trình xác minh Android](https://developer.android.com/developer-verification).
5. Chạy cùng kịch bản offline và thử cập nhật giữ dữ liệu như iPhone. Không gỡ bản trước trong quy trình nâng cấp thông thường.

## Lệnh tham chiếu cho cấu hình đích

Dự án dùng một entrypoint `lib/main.dart`, không flavor. Cấu hình khóa trước khi phát cho sale. Trên Mac thử Android có thể dùng `./tool/flutterw` thay cho `flutter`. Trên Mac ký iOS dùng SDK mới như hướng dẫn ở đầu trang. Bản thử đã build với tùy chọn Android `--target-platform android-arm64`.

```sh
flutter doctor -v
flutter pub get
flutter analyze
flutter test

flutter build apk --release --target-platform android-arm64
apk=build/app/outputs/flutter-apk/app-release.apk
apksigner verify --verbose --print-certs "$apk"
apkanalyzer manifest permissions "$apk"
shasum -a 256 "$apk"

flutter build ipa --release --export-method ad-hoc
```

Cần Android SDK Build Tools và Command-line Tools trên PATH. IPA ở `build/ios/ipa/` và archive ở `build/ios/archive/` khi export thành công. Nếu tổ hợp Flutter/Xcode không nhận tùy chọn xuất, dùng Organizer xuất thử đúng đội ký rồi tái dùng `ExportOptions.plist` phù hợp qua `flutter build ipa --release --export-options-plist=...`. Không dùng `--no-codesign` để phát cho sale. [Tài liệu Flutter cho iOS](https://docs.flutter.dev/deployment/ios) và [Android](https://docs.flutter.dev/deployment/android).

## Rủi ro giao diện và xét duyệt

- [Apple mục 2.5.8](https://developer.apple.com/app-store/review/guidelines/#software-requirements) quy định từ chối môi trường Home thay thế. Mục [4.1](https://developer.apple.com/app-store/review/guidelines/#copycats) và [5.2](https://developer.apple.com/app-store/review/guidelines/#intellectual-property) nêu rủi ro sao chép, mạo danh, quyền đối với icon và giao diện dễ gây nhầm lẫn. Một bài tập Home nằm trong khung hướng dẫn vẫn cần đánh giá theo bản dựng thực tế.
- Với bản cần review, nên thể hiện ngay mục tiêu đào tạo, hướng dẫn thao tác và đặt lại lượt, tên công ty, icon riêng và thông tin mẫu dễ nhận biết. Cân nhắc biến H0 thành trang bài học có minh họa điện thoại và tìm kiếm nội bộ. Thiết kế này vẫn giữ thao tác cần dạy. Không ẩn tính năng để qua duyệt.
- Không trình bày app là dịch vụ ngân hàng, không mời khách nhập thông tin thật, không dùng tên và logo ngân hàng làm nhận diện app khi chưa được phép. Ad Hoc không cấp quyền dùng tài sản của bên thứ ba. Nếu phải giữ thương hiệu thật, cần chủ sở hữu xác nhận quyền và tổ chức rà soát điều kiện phân phối trước khi dùng với khách.
