# 03 · Tách ứng dụng Flutter từ core hiện tại

[Tổng quan](README.md) · [Dữ liệu](02-du-lieu-local.md) · [Điều kiện build](05-phan-phoi.md)

**Điểm xuất phát** là `core_branch@a4fe3d7`. Đã tạo nhánh riêng `feature/jp-bank-demo`. Các bảng sau mô tả core gốc và kế hoạch lúc khảo sát. Nhánh demo dùng Flutter 3.35.7 để thử Android. Runner cho iOS cần Flutter mới hỗ trợ UIScene. Hai hệ dùng chung entrypoint, ScenarioCubit và lưu file qua MethodChannel. [Cấu hình và lệnh hiện tại](../../README.md).

## Kết quả đọc mã nguồn

| Vị trí tại điểm xuất phát | Điều cần biết | Quyết định cho ứng dụng demo |
|---|---|---|
| `.fvmrc`, `pubspec.yaml` | Flutter 3.19.0, Dart cài trên máy 3.3.0. Package `flutter_core_project`, nhiều plugin mạng và mobile | Dựng thử trên Flutter stable phù hợp Xcode đã chọn, khóa phiên bản sau khi build thật thành công. Đổi package thành `jp_bank_training` và cập nhật import |
| `lib/main.dart`, `main_dev.dart`, `main_prod.dart` | Khởi tạo Firebase, DI, kiểm tra tài khoản cũ, đăng ký thiết bị, tạo remote bloc gọi `GetArticles`. Main mặc định còn có mạng và banner. Dev/prod nạp dotenv | Thay bằng một `main.dart`. Chỉ mở kho dữ liệu, nạp ngôn ngữ và chạy app. Tách hẳn khỏi session cũ |
| `lib/injection_container.dart` | `_buildThpDio` cấu hình URL, token, interceptor và nhiều repository remote | Không gọi. Bản đầu truyền repository qua constructor và `RepositoryProvider`. Không cần cả GetIt và provider cho một kho |
| `lib/services/navigation_service.dart`, `lib/presentation/choose_mode/bloc/` | Navigator key thuần Flutter, Cubit theme và locale dùng HydratedBloc | Giữ mẫu Cubit và key khi cần. Dùng Navigator cho luồng toàn màn, IndexedStack cho ba tab hoạt động. Một theme sáng, không khôi phục luồng nháp |
| `lib/services/localization_service.dart`, `lib/l10n/` | Loader JSON hỗ trợ en/vi, phụ thuộc locale của MaterialApp | Tái sử dụng mẫu loader với bộ khóa mới ja/vi. Chính là ja-JP, C0 bọc `Localizations.override` tiếng Việt, không lệ thuộc ngôn ngữ máy |
| `lib/core/configs/theme/`, `lib/common/widgets/button/basic_app_button.dart` | Mặc định BeVietnamPro, button cao 80, callback bắt buộc | Giữ cách tách màu và kiểu chữ, viết lại token, nút chính cao khoảng 46, hỗ trợ disabled và loading, kiểm tra glyph Nhật |
| `lib/services/level_up_local_store.dart`, `test/level_up_local_store_test.dart` | Có ví dụ JSON có phiên bản, tiêm kho, kiểm tra round-trip, xóa bản hỏng | Dùng mẫu test và cách chia lớp. Không dùng key theo email, không xóa thầm dữ liệu. Dùng file riêng theo [quy tắc lưu](02-du-lieu-local.md) |
| `lib/utils/in_memory_storage.dart`, khởi động HydratedBloc | Có thể rơi về temp hoặc RAM | Chỉ dùng kho giả trong test. Cấu hình của sale cần lỗi lưu rõ ràng |
| `lib/presentation/pages/`, `lib/data/`, `lib/domain/`, `lib/services/` | Chứa nghiệp vụ nhân sự, API, auth, analytics, thông báo và tính năng riêng | Chọn từng phần độc lập theo danh sách trên. Không mang theo scanner, chấm công, tin tức, đăng nhập cũ hoặc model máy chủ |
| `pubspec.yaml`, `assets/` | Đóng gói nguyên thư mục ảnh, font, hai tệp môi trường, cấu hình splash cũ | Khai báo danh sách tài nguyên demo riêng. Tạo splash, tên và icon mới, kiểm bản release thực tế |

**Lý do chọn nhánh riêng có cấu hình native mới.** Thêm một file chạy Dart hoặc một cờ offline sẽ vẫn để lại khởi động native, plugin, quyền, định danh và tài sản của dự án cũ. Hai sản phẩm này không cần phát hành cùng quy trình. Để giữ lịch sử và giảm hồi quy, làm thay đổi tách biệt trên nhánh mới, giữ `core_branch` làm mốc. Không hợp nhất ngược toàn bộ nhánh demo vào dự án gốc.

## Trình tự triển khai

1. Ghi phiên bản Flutter, Dart, JDK, Android SDK, Xcode, iOS SDK và deployment target dự kiến. Trên máy build đáp ứng yêu cầu, tạo một dự án Flutter Android/iOS trống trong thư mục tạm để đối chiếu. Chọn định danh của tổ chức đã đăng ký. Cài thử bản trống **cùng tồn tại** với app cũ trên hai máy.
2. Dựa vào mẫu mới, thay khung Android/iOS trên nhánh demo có kiểm soát. Mỗi nền tảng dùng một cấu hình release riêng cho sản phẩm demo. Không chạy lệnh tạo đè toàn bộ workspace, không sửa kho package chung. Thay các tệp tracked và cấu hình launch theo từng thay đổi có thể rà soát. Tách bản sao làm việc nếu cần giữ nguyên tệp cấu hình cá nhân ở thư mục hiện tại.
3. Tạo `pubspec.yaml` tối thiểu, mang từng tiện ích thuần Dart cần thiết sang và đổi import. Chuyển riêng test còn liên quan. Không để mã cũ tham chiếu package đã bỏ trong phạm vi `flutter analyze`. Gỡ tham chiếu script build cũ, cập nhật lệnh CI và hướng dẫn ở README sản phẩm trong giai đoạn thực thi.
4. Chạy smoke test trên bản release offline, kiểm tra gói phát hành và khóa công cụ. Đến đây mới ước lượng chính xác chi phí nâng cấp và triển khai giao diện.

### Android

- `android/app/build.gradle` hiện có namespace và application ID `com.digital.thp.my_thp`, flavor dev/prod, compile SDK 36, target SDK 35 và signing config cũ. `android/settings.gradle` cùng module app khai báo Google Services, Crashlytics. Có hai `MainActivity.kt` trong hai package khác nhau. Giữ một Activity theo namespace mới và cập nhật manifest tương ứng.
- Không đưa `android/app/google-services.json`, `android/app/src/dev/google-services.json`, khóa hoặc đường dẫn ký của dự án cũ vào build. Thay label, adaptive icon và các drawable splash ở tất cả mật độ.
- Manifest main hiện cấp Internet, thông báo, khởi động máy, rung, báo thức chính xác và receiver thông báo. Loại bỏ nhóm đó trong demo. Mẫu debug/profile có Internet cho công cụ Flutter, do đó chỉ kết luận về bản phát hành sau khi kiểm manifest đã hợp nhất và APK ký thật.

### iOS

- `ios/Runner/AppDelegate.swift` đang gọi `FirebaseApp.configure()`, xin quyền và đăng ký APNs. Thay bằng khởi động Flutter chuẩn và cầu nối file cục bộ nếu cần. Bỏ Firebase, FCM, delegate nền, GoogleService plist trong Resources, entitlements push, Background Modes không cần và ngoại lệ mạng của hệ thống cũ trong Info.plist.
- `Runner.xcodeproj` chứa bundle ID `vn.com.thp.payroll`, target test, schemes dev/prod/Runner và nhiều cấu hình. Đồng bộ bundle ID, Team, display name, assets, build settings, test host và scheme mới.
- `ios/Podfile` ép 17.0 và có đoạn sửa header Firebase trong cache package. Project còn có cả 15.6 và 17.0. Loại bỏ các bản vá, thống nhất deployment target trên app, test và phụ thuộc dựa vào thiết bị sale. Không chép Pods, GeneratedPluginRegistrant, build hoặc file generated của dự án cũ.

### Ranh giới kho mã

Kết quả `git ls-files` tại mốc gốc cho thấy **`new-upload-key.jks` và hai tệp .env đang được Git theo dõi**, cùng cấu hình dịch vụ cũ. Chưa đánh giá nội dung hay hiệu lực các khóa. Không tái dùng, không gửi lịch sử repo cho sale hoặc đẩy nhánh sang remote mới chưa được duyệt. Cần người quản lý khóa rà soát quyền truy cập và xử lý theo quy trình của dự án cũ nếu khóa còn dùng. Loại khỏi bản build hoặc bỏ theo dõi ở nhánh mới không xóa lịch sử cũ. Không sửa lịch sử hoặc thay khóa sản phẩm cũ trong phạm vi demo.

## Kiến trúc mục tiêu

```text
lib/
  main.dart
  app/             bootstrap, TrainingApp, routes
  core/            theme, localization, formatters, clock
  domain/          Scenario, Ledger, RecipientKey, ScenarioValidator
  data/            ScenarioRepository, LocalScenarioStore, bundled_seed
  features/
    launcher/      H0, H1
    practice/      L0–L2
    overview/      B0–B2
    statement/     S0–S1
    transfer/      T0–T7
    editor/        C0
assets/demo/       scenario.v1.json, icons, fonts, ja.json, vi.json
test/              domain, storage, widgets, goldens
integration_test/  offline_walkthrough, restart, upgrade
```

| Thành phần | Trách nhiệm |
|---|---|
| `ScenarioRepository` | `load()`, `save(draft)`, `restoreSeed()`. Trả trạng thái thành công, có bản dự phòng hoặc lỗi cần can thiệp. Chỉ có implementation local và fake cho test |
| `ScenarioCubit` và `EditorCubit` | Quản lý bản đang dùng và bản nháp độc lập. Chỉ phát trạng thái cấu hình mới sau khi lưu thành công. Không gọi I/O từ build |
| `SessionCubit` | Giữ snapshot và các tùy chọn hiển thị tạm thời. Bắt đầu lại hủy timer, xóa route và dựng H0 |
| `TransferCubit` | Quản lý chọn ngân hàng, chi nhánh, tài khoản, xác nhận tên và nhập tiền theo đúng thứ tự. Tách việc điều hướng khỏi tính hợp lệ. Không có hàm gửi giao dịch ra ngoài |
| `Ledger` và `ScenarioValidator` | Dart thuần, kiểm tham chiếu, số dư, ngày và kết quả tra tên. Cả Home, sao kê và trang chuyển đều đọc từ cùng phép tính |
| `TrainingApp` | Giữ nguyên vùng an toàn từ hệ điều hành. Mở cấu hình bằng cách giữ icon trên Home hoặc tab tài khoản. |
| `LocalScenarioStore` | Đường dẫn riêng qua path_provider và một platform channel nhỏ cho no-backup nếu cần. Tách codec JSON và thao tác file để test lỗi ghi, bản hỏng và nâng cấp |

**Phụ thuộc khởi điểm.** Flutter, flutter_localizations, flutter_bloc, equatable nếu dùng cho state, intl, path_provider, flutter_svg nếu dùng SVG. Giữ flutter_test, integration_test, flutter_lints. Bỏ Dio, http trực tiếp, Retrofit và generator, Firebase, connectivity, remote image, dotenv, auth, thông báo, webview/URL launcher và database nếu không có nhu cầu. Rà soát đồ thị bắc cầu sau mỗi lần đổi plugin. Không chọn một dependency chỉ vì core đã có sẵn.

**Đường khởi động** là `binding → mở file hoặc mẫu → kiểm tra schema và miền → ScenarioCubit → H0`. Nếu file hỏng thì chuyển sang khôi phục. Không đợi timeout mạng, không dùng thời gian thật để ghi lại giao dịch. Độ trễ minh họa có thể thay bằng đồng hồ giả trong test. [Nghiệm thu bản release](06-ke-hoach-va-kiem-thu.md).
