# Kế hoạch đăng nhập bằng sinh trắc học cho My THP

**Phạm vi đề xuất** là đăng nhập lại vào tài khoản nhân viên trên iOS và Android. Tính năng mặc định tắt, mỗi thiết bị chỉ nhớ một tài khoản cho mỗi môi trường. Người dùng luôn có thể nhập mã số nhân viên và mật khẩu. THP Festival có tài khoản riêng nên giữ nguyên ở đợt này.

## 1. Trải nghiệm người dùng

1. Lần đầu, nhân viên đăng nhập bằng mã số nhân viên và mật khẩu. Sau khi máy chủ cấp phiên hợp lệ, app có thể mời bật đăng nhập nhanh trên thiết bị đủ điều kiện. Có nút **Để sau**. Việc hủy hoặc bật thất bại không làm mất phiên vừa đăng nhập.
2. Trong **Cài đặt → Bảo mật**, người dùng có thể bật, tắt hoặc xem lý do chưa dùng được. Khi bật từ một phiên đã có, yêu cầu xác minh lại mật khẩu của đúng tài khoản trước khi liên kết. Giải thích rằng người có sinh trắc học đã đăng ký trên máy cũng có thể đăng nhập tài khoản này.
3. Khi cần đăng nhập lại, đặt nút **Đăng nhập bằng Face ID**, **Đăng nhập bằng Touch ID** hoặc **Đăng nhập bằng sinh trắc học** dưới nút đăng nhập hiện tại. Hiện mã nhân viên đã che một phần. Chỉ mở hộp thoại hệ thống khi người dùng bấm nút. Nếu nhập mã nhân viên khác, ẩn nút của tài khoản cũ.
4. Sau khi hệ điều hành cho phép mở thông tin đăng nhập, app gọi máy chủ để xin phiên mới. Chỉ vào màn hình chính khi máy chủ chấp nhận, trả token hợp lệ và xác định đúng tài khoản. Không đưa mật khẩu đã lưu vào ô nhập. App không thu ảnh khuôn mặt hay mẫu vân tay.

**Khi nào người dùng thấy nút?** Đề xuất giữ hành vi mở thẳng trang chính khi còn phiên sử dụng được. Nút xuất hiện khi cần đăng nhập lại, ví dụ sau khi hết phiên. Xác thực mỗi lần mở app là tính năng khóa ứng dụng riêng, cần thêm quy tắc khi chạy nền và quay lại.

**Ví dụ sau khi hết phiên**

Nhân viên bấm **Đăng nhập lại** → chọn **Đăng nhập bằng Face ID** → nhìn vào máy → app xin phiên mới → vào trang chính. Nếu nhân viên hủy Face ID, con trỏ trở về ô mật khẩu.

| Trạng thái thiết bị hoặc tài khoản | Hành vi |
| --- | --- |
| Không hỗ trợ, Android API 21–22, hoặc chỉ có nhận diện khuôn mặt không đủ mạnh | Giữ đăng nhập bằng mật khẩu. Ẩn nút sinh trắc học. |
| Có cảm biến nhưng chưa đăng ký, hoặc từ chối quyền Face ID | Trong Cài đặt, giải thích cách thiết lập trên máy. Kiểm tra lại khi quay về. Không tự hỏi quyền lúc khởi động. |
| Đủ điều kiện nhưng chưa bật | Cho phép bật sau khi xác minh tài khoản. Không tự kích hoạt từ mật khẩu cũ. |
| Đã bật, người dùng hủy, xác thực thất bại hoặc bị khóa tạm | Không gọi API đăng nhập. Giữ nguyên form. Cho thử lại khi hệ điều hành cho phép hoặc nhập mật khẩu ngay. |
| Mất mạng, hết thời gian chờ hoặc lỗi 5xx | Giữ liên kết. Không tự thử lại và không tạo phiên ngoại tuyến. |
| Khóa bị vô hiệu, bí mật bị mất, máy chủ xác nhận tài khoản bị khóa, mật khẩu lưu đã sai hoặc quyền đăng nhập nhanh bị thu hồi | Hủy liên kết cục bộ và hướng dẫn đăng nhập thủ công hoặc liên hệ hỗ trợ. Không thử lặp gây khóa tài khoản. |

## 2. Những điểm cần thay đổi trong mã hiện tại

| Vị trí | Kết quả kiểm tra và tác động |
| --- | --- |
| [SigninPage](../lib/presentation/auth/pages/sign_in.dart) | `_restoreCredentials()` tự điền cả mật khẩu, có nút xem mật khẩu. `_rememberCredentials()` lưu sau mỗi lần thành công. Nếu chỉ thêm nút sinh trắc học, người khác vẫn có thể dùng mật khẩu app đã điền. |
| [Kho thông tin đăng nhập](../lib/services/login_credential_store.dart) | `flutter_secure_storage` 9.2.4 đang tách khóa My THP và Festival. Cách đọc hiện tại không yêu cầu xác thực sinh trắc học từng lần. |
| [API](../lib/data/data_sources/remote/login_api_service.dart) và [mô hình phản hồi](../lib/data/models/auth/login_model.dart) | `POST /api/account/internallogin` nhận `UserName` và `Password`. App chỉ đọc `token`, chưa thấy luồng cấp lại phiên bằng refresh token. Đang ghi cả phản hồi có thể chứa token vào log. |
| [AuthService](../lib/services/auth_service.dart) và [Dio](../lib/injection_container.dart) | `auth_token` và `is_logged_in` nằm trong SharedPreferences. Hàm lưu có thể đặt cờ trước khi có token. Dio đang tự gắn Bearer, kể cả cho yêu cầu đăng nhập. Có luồng xử lý 401 đưa về form sau khi người dùng chọn đăng nhập lại. |
| [main](../lib/main.dart), [dev](../lib/main_dev.dart), [prod](../lib/main_prod.dart) | Cả ba điểm khởi động quyết định màn hình từ cờ đăng nhập và gọi đăng ký thiết bị FCM khi cờ bật. Chỉ đổi [SplashPage](../lib/presentation/pages/splash/splash.dart) sẽ bỏ sót các luồng thực tế. |
| [Hồ sơ và SettingsPage](../lib/presentation/pages/profile/profile_page.dart), [menu trang chủ](../lib/presentation/pages/home/widgets/home_all_menu_sheet.dart) | Cả hai nơi đăng xuất đều gọi `AuthService.logout()` rồi đi qua `GetStartedPage` về form. Hiện vẫn giữ thông tin đăng nhập đã lưu. Cần dùng chung quy tắc dọn dữ liệu. |

## 3. Chọn cách lấy phiên mới

**Ưu tiên cho bản phát hành** là xin máy chủ cấp một thông tin đăng nhập có thời hạn, thu hồi được theo thiết bị, ví dụ refresh token. Sinh trắc học cho phép sử dụng thông tin đó trên máy. Máy chủ vẫn kiểm tra trạng thái tài khoản và cấp access token mới. Cách này tránh giữ mật khẩu nhân viên lâu dài, phù hợp với [khuyến nghị bảo mật của Android](https://developer.android.com/privacy-and-security/security-tips).

Việc đầu tiên là đối chiếu hợp đồng API với backend. Cần biết cách cấp, đổi và thu hồi token, hạn sử dụng, mã lỗi phân biệt hết phiên với thu hồi quyền, quy tắc khi đổi mật khẩu và đăng xuất. Chưa có đủ dữ liệu trong repo để kết luận backend đã hỗ trợ hay chưa. Nếu dùng OAuth, áp dụng [RFC 9700, mục 4.14](https://www.rfc-editor.org/rfc/rfc9700.html#section-4.14) về ràng buộc hoặc luân chuyển refresh token.

**Nếu chỉ dùng API hiện có**, có thể hỗ trợ đăng nhập lại bằng cách lưu riêng thông tin vừa xác minh dưới khóa cần sinh trắc học, rồi gọi lại `internallogin` sau khi mở khóa. Phương án này không cần API mới nhưng vẫn lưu mật khẩu có thể giải mã trên thiết bị. Chỉ triển khai nếu chính sách tài khoản nhân viên cho phép và người dùng đồng ý rõ ràng. Khi không được phép lưu mật khẩu và chưa có API cấp lại phiên, tiếp tục dùng mật khẩu nhập tay. Mở khóa một access token đã hết hạn không tạo được phiên mới.

## 4. Thiết kế trên thiết bị

- **Flutter** hiện dùng 3.19.0 và Dart 3.3.0. Tạo một dịch vụ có thể giả lập trong test, với các thao tác kiểm tra khả năng, liên kết, đọc sau xác thực và xóa. Đăng ký qua GetIt. Ưu tiên một cầu nối `MethodChannel` tới Kotlin và Swift nếu plugin không đáp ứng cả yêu cầu bảo vệ khóa và phiên bản hệ điều hành. Không mở hai hộp thoại cho cùng một lần đăng nhập.
- **Android** giữ [minSdk 21](../android/app/build.gradle), thử nghiệm sinh trắc học từ API 23. Kiểm tra `BiometricManager.canAuthenticate(BIOMETRIC_STRONG)`, dùng cùng mức khi gọi [BiometricPrompt với CryptoObject](https://developer.android.com/identity/sign-in/biometric-auth). Dùng khóa Android Keystore yêu cầu xác thực mỗi lần, mã hóa có kiểm tra tính toàn vẹn và lưu bản mã ngoài vùng sao lưu. Áp dụng [vô hiệu hóa khóa khi đăng ký thêm sinh trắc học](https://developer.android.com/reference/android/security/keystore/KeyGenParameterSpec.Builder#setInvalidatedByBiometricEnrollment(boolean)) theo mức API. Không suy đoán loại cảm biến từ camera hay tên máy.
- **Cấu hình Android** thêm AndroidX Biometric tương thích với minSdk, `USE_BIOMETRIC` trong [manifest](../android/app/src/main/AndroidManifest.xml), đổi [MainActivity của my_thp](../android/app/src/main/kotlin/com/digital/thp/my_thp/MainActivity.kt) sang `FlutterFragmentActivity`. Kiểm tra theme AppCompat ngày, đêm và splash trên máy cũ. Repo còn một `MainActivity` trong `mythpapp`, cần kiểm tra manifest đã hợp nhất của cả dev và prod.
- **iOS** hiện đặt [iOS 16](../ios/Podfile). Thêm `NSFaceIDUsageDescription` vào [Info.plist](../ios/Runner/Info.plist). Dùng [LocalAuthentication](https://developer.apple.com/documentation/LocalAuthentication/logging-a-user-into-your-app-with-face-id-or-touch-id) để kiểm tra chính sách chỉ dùng sinh trắc học và xác định Face ID hoặc Touch ID. Bảo vệ mục Keychain bằng [kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly](https://developer.apple.com/documentation/security/ksecattraccessiblewhenpasscodesetthisdeviceonly) và [biometryCurrentSet](https://developer.apple.com/documentation/security/secaccesscontrolcreateflags/biometrycurrentset). Khi khóa mất hiệu lực, yêu cầu liên kết lại.
- **Về thư viện**, [local_auth 2.3.0](https://pub.dev/packages/local_auth/versions/2.3.0) có thể dùng để kiểm tra khả năng của máy. [Dòng 3.x yêu cầu Dart mới hơn](https://pub.dev/packages/local_auth/versions). Chỉ nhận kết quả đúng/sai rồi đọc kho hiện có chưa bảo vệ được thao tác giải mã theo [hướng dẫn OWASP](https://mas.owasp.org/MASTG/best-practices/MASTG-BEST-0036/). [biometric_storage 5.0.1](https://pub.dev/packages/biometric_storage/versions/5.0.1) yêu cầu minSdk 23 nên không chọn làm mặc định. Cần kiểm chứng bản build trước khi chốt thư viện.

## 5. Thứ tự triển khai

1. **Xác nhận API và thử trên máy thật.** Chọn một trong hai cách lấy phiên ở mục 3. Làm thử ghi, đọc và xóa dữ liệu giả trên iOS, Android. Xác nhận hủy xác thực không đọc được dữ liệu, PIN máy không thay cho sinh trắc học, đổi đăng ký làm khóa mất hiệu lực theo quy tắc từng hệ điều hành. Kiểm tra cả trường hợp máy chủ trả refresh token mới để tránh hỏi sinh trắc học lần hai khi lưu.
2. **Chuẩn hóa phiên.** Tách phần hoàn tất đăng nhập dùng chung cho cả hai cách. Kiểm tra thành công, token không rỗng và đúng tài khoản trước khi ghi phiên, cập nhật hồ sơ, điều hướng và đăng ký FCM một lần. Không gắn Bearer cũ vào yêu cầu đăng nhập. Bỏ log phản hồi đăng nhập, mật khẩu, token và mã đăng ký thiết bị, kể cả log lỗi.
3. **Chuyển dữ liệu cũ.** Đưa access token đang dùng sang kho an toàn riêng, tách khỏi bí mật đăng nhập nhanh. Chỉ bỏ bản cũ sau khi xác minh ghi thành công, nếu không khôi phục được phiên thì yêu cầu đăng nhập lại. Cả ba điểm khởi động phải kiểm tra có token và hạn dùng nếu biết. Máy chủ quyết định hiệu lực cuối cùng. Dừng tự lưu và điền mật khẩu của app chính, chỉ giữ mã nhân viên nếu cần. Xóa riêng `main_app_login_credentials` cũ, không tự chuyển thành liên kết sinh trắc học và không gọi `deleteAll()`. Thông báo trước việc người dùng cũ có thể cần nhập lại mật khẩu.
4. **Thêm giao diện và vòng đời tài khoản.** Cập nhật `SigninPage`, `SettingsPage`, [tiếng Việt](../lib/l10n/vi.json) và [tiếng Anh](../lib/l10n/en.json). Chặn bấm liên tiếp và bỏ kết quả trả về muộn nếu đã đổi màn hình hoặc tài khoản. Khi 401 do hết phiên, xóa phiên cũ, giữ liên kết còn hiệu lực, không tự mở hộp thoại. Phân biệt lỗi đăng nhập với 401 của API nghiệp vụ.
5. **Áp dụng cùng chính sách ở cả hai nơi đăng xuất.** Mặc định xóa phiên, xóa liên kết trên máy và thu hồi quyền tương ứng trên máy chủ nếu có. Nếu muốn cho đăng nhập nhanh cả sau khi đăng xuất, cần tùy chọn rõ ràng **Giữ đăng nhập nhanh trên máy này** và backend cho phép giữ quyền đó riêng với phiên vừa kết thúc. Khi tắt tính năng, chỉ xóa liên kết, giữ phiên hiện tại. Khi đăng nhập thành công bằng tài khoản khác, xóa liên kết cũ trước khi vào trang chính. Tách dữ liệu dev và prod, dùng dấu nhận biết lần cài đặt để bỏ liên kết cũ sau cài lại hoặc khôi phục bản sao lưu.
6. **Phát hành từng bước.** Thử ở dev, sau đó bật cho nhóm nội bộ. Đo tỷ lệ thành công, hủy và quay về mật khẩu bằng sự kiện không chứa dữ liệu cá nhân. Có thể ẩn tính năng nếu phát sinh lỗi, vẫn cho phép xóa liên kết và đăng nhập thủ công.

## 6. Tiêu chí nghiệm thu

- [ ] Kiểm thử dịch vụ bằng kho giả và API giả. Hủy xác thực tạo 0 yêu cầu đăng nhập. Bấm nhiều lần chỉ mở 1 hộp thoại và gửi tối đa 1 yêu cầu. Phản hồi thiếu token hoặc sai tài khoản không tạo phiên.
- [ ] Cập nhật [test form](../test/sign_in_page_test.dart) đang kỳ vọng khôi phục cả mật khẩu. Kiểm tra mật khẩu trống khi mở form, nút hiển thị theo từng trạng thái, dữ liệu đang nhập không bị ghi đè, chuyển màn hình và FCM chạy đúng một lần.
- [ ] Kiểm tra nâng cấp từ bản cũ, hết phiên, đăng xuất từ cả hai menu, tắt tính năng, đổi người dùng, đổi mật khẩu, mất mạng, khóa tạm, đưa app xuống nền khi đang xác thực và thay đổi sinh trắc học trong cài đặt máy.
- [ ] Thử trên iPhone có Face ID, iPhone có Touch ID, Android có vân tay, Android có khuôn mặt đủ mạnh và máy chỉ có khuôn mặt mức yếu. Kiểm tra thêm máy không hỗ trợ, chưa đăng ký và Android API 21–22. Đăng nhập bằng mật khẩu luôn sử dụng được.
- [ ] Chạy lại test đăng nhập và Festival, build dev/prod. Xác nhận log và SharedPreferences không chứa bí mật, dữ liệu Festival không bị thay đổi. Không yêu cầu quyền camera cho đăng nhập.

**Trước khi triển khai**, cả 9 test hiện có trong `login_model_test.dart`, `login_credential_store_test.dart`, `sign_in_page_test.dart`, `festival_auth_service_test.dart` và `festival_login_sheet_test.dart` đã qua bằng `flutter_tester` với trình chạy tạm. Các test này chỉ kiểm tra hành vi hiện tại. Chưa có mã tích hợp hoặc kết quả thử sinh trắc học trên thiết bị thật.
