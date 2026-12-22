# 02 · Một nơi chỉnh dữ liệu cho toàn bộ lượt demo

[Tổng quan](README.md) · [Kịch bản mẫu](scenario.example.json) · [JSON Schema v1](scenario.schema.json)

## Chỉnh dữ liệu trong bản 0.7.1

1. Nhấn giữ icon ngân hàng trên Home mô phỏng rồi chọn **デモ設定** hoặc nhấn giữ tab **アカウント** ở thanh điều hướng của ứng dụng. Ứng dụng kết thúc lượt hiện tại và mở **デモ設定** bằng tiếng Nhật. Khi bàn phím đã đóng, có thể chuyển sang **Tiếng Việt** mà vẫn giữ nội dung đang soạn.
2. Chạm tên nhóm để mở. Với dòng sao kê, người nhận hoặc ngân hàng, chạm từng dòng để sửa. Chọn **反映** để đưa thay đổi vào bản nháp chung. Khi quay lại mà chưa áp dụng, có thể bỏ thay đổi riêng của dòng đó.
3. Chọn **プレビュー** để kiểm tra tài khoản, số dư từng dòng, người nhận, số tiền gợi ý và thông báo cuối. Đóng bảng để sửa tiếp. Bước này chưa ghi dữ liệu.
4. Chọn **保存して開始** để lưu và bắt đầu lại. Nếu một ô nhập sai, nhóm có ô đó sẽ mở. Nếu việc ghi thất bại, hãy giữ màn hình đang mở và thử lưu lại. **初期データに戻す** yêu cầu xác nhận và thay dữ liệu đã lưu bằng bản mẫu.

| Nhóm | Cách chỉnh |
|---|---|
| **口座と残高** | Sửa chủ tài khoản, tên người chuyển, loại tài khoản, ngân hàng, chi nhánh, số tài khoản và lần đăng nhập gần nhất. Mặc định giữ số dư cuối kỳ. Bật **期首残高を固定する** để nhập số dư đầu kỳ và tính lại số dư cuối theo các dòng sao kê. |
| **ホーム画面** | Tên dưới biểu tượng, từ khóa phân tách bằng `、`, dấu phẩy hoặc xuống dòng, banner, điểm, hai lãi suất và phiên bản hiển thị. Tìm kiếm đối chiếu được `ぎんこう`, `ギンコウ` và `ｷﾞﾝｺｳ`. |
| **預金・無料特典・おすすめ** | Đặt số lãi đã nhận, số dư bình quân, mức gửi tiếp, lượt miễn phí, tỷ lệ điểm và nội dung khuyến mãi. Thẻ có nội dung tùy chỉnh dùng chữ động thay cho hình khuyến mãi gốc. |
| **各種残高・限度額** | Đặt riêng số dư từng sản phẩm, khoản vay và hạn mức. Giới hạn chuyển khoản có hiệu lực khi nhập số tiền trong bài tập. |
| **お知らせ** | Thêm, sửa hoặc xóa tối đa 50 bản tin. Home hiển thị năm tin mới nhất, màn danh sách cho lọc theo năm. |
| **取引明細** | Có thể gắn một người nhận vào dòng tiền ra để hiện trong thông báo giao dịch. Sửa kỳ xem rồi chọn **明細を追加** để thêm giao dịch. Bấm ⋮ để xóa hoặc đẩy dòng lên trước một dòng cùng giây. Tối đa 100 dòng. Nội dung **メモ** hiện tại màn sao kê. |
| **振込先と練習内容** | Dùng **振込先を追加** để thêm người, chọn người cho bài tập và đánh dấu **履歴に表示** để hiện ở lịch sử. Nút mũi tên đưa một người lên đầu lịch sử. Muốn xóa người đang được chọn, chọn người khác trước. Cho phép 1–100 người, tối đa 20 trong lịch sử. Bên dưới có số tiền, ngày hiển thị và hai dòng thông báo lỗi. |
| **金融機関・支店** | Sửa một trong chín ngân hàng, mã và từ khóa tìm kiếm. **支店を追加** thêm chi nhánh. Có thể đổi mã ngay khi chi nhánh đang được dùng. Muốn xóa, chuyển các tài khoản liên quan sang chi nhánh khác trước. |

**Mẫu tài khoản trống.** Chọn **見本の空口座を使う** ở cuối cấu hình để đưa số dư về 0, xóa các dòng sao kê và lịch sử chuyển, đặt lại thông tin tiền gửi, ưu đãi, hạn mức, tin tức và tên chín ngân hàng trong bản nháp. Danh bạ, chi nhánh, mã và thông tin chủ tài khoản vẫn giữ nguyên. Chọn quay lại và bỏ thay đổi để hủy. Sau khi lưu, ứng dụng chỉ giữ cấu hình mới. Để chỉ đổi tên và biểu tượng ngân hàng, chọn **見本の銀行名とロゴを使う** ở nhóm **金融機関・支店**.

**Nâng cấp dữ liệu.** Cấu hình cũ vẫn dùng schema v1. Khi đọc, app chỉ bổ sung các trường còn thiếu trong `home` và danh sách `news`. Danh sách tin trống đã lưu sẽ giữ nguyên. Ngày cuối kỳ sao kê làm mốc cho bộ lọc ngày, ngày chuyển và lịch lãi. Tài khoản trống vẫn giữ được số tiền gợi ý. Nút xác nhận chỉ hoạt động khi đủ số dư và nằm trong hạn mức.

**Nhập tiếng Nhật.** Bàn phím do hệ điều hành cung cấp. Chuỗi đang ghép âm không bị ghi đè trong ô nhập. Ví dụ hợp lệ gồm `研修　花子`, `００００１２３`, `１，２３４円`, `０．４０％` và `２０２６年１２月１４日　９時０５分`. Ô ngày giờ có nút lịch và dùng giờ Nhật. Mã chi nhánh và số tài khoản giữ các số 0 ở đầu. Chỉ dùng tên và số liệu hư cấu.

[Ảnh sửa giao dịch](previews/26-entry.png) · [Ảnh sửa ngân hàng](previews/27-bank.png) · [Ảnh người nhận](previews/28-recipient.png) · [Ảnh xem trước](previews/29-preview.png)

## Thiết kế đầy đủ cho các trường ở C0

| Nhóm | Đường dẫn dữ liệu | Đối tượng sử dụng và hành vi |
|---|---|---|
| Biểu tượng và từ khóa | `launcher.displayName`, `aliases` | Tên dưới icon, Spotlight, thư viện và App Store mô phỏng. Icon thật cài trên thiết bị giữ nhận diện đào tạo cố định |
| Tài khoản nguồn | `owner.displayName`, `senderKana`, `accountLabel`, `bankId`, `branchCode`, `accountNumber`, `lastLogin` | B0, B1, T5. Cho chỉnh tên hiển thị Kanji và tên chuyển kana độc lập. Chọn ngân hàng và chi nhánh từ danh mục |
| Thẻ Home | `home.banner`, `domesticRateBps`, `foreignRateBps`, `points`, `versionLabel` | Nội dung quảng bá, điểm và lãi suất minh họa. Nhãn phiên bản tại B1 độc lập với số build thật trong C0 |
| Số dư và sao kê | `statement.openingYen`, `from`, `to`, `entries[]` | Cho nhập số dư đầu hoặc tính ngược từ số dư muốn trình bày. Thêm, sửa, xóa, đổi thứ tự các dòng cùng thời điểm. Cùng số dư cuối cho B0, S1 và T5 |
| Chi tiết giao dịch | `entries[].at`, `kind`, `amountYen`, `label`, `ref`, `memo`, `recipientId` (tùy chọn cho dòng tiền ra) | Thời điểm, chiều tiền, số tiền, diễn giải, mã và ghi chú. Memo trống hiện liên kết, có chữ hiện nội dung minh họa. Cho phép phí và lệnh dùng chung mã |
| Lưới ứng dụng | `launcher.layout.slots`, `launcher.layout.removed` | Hai trang, dock, các ô trống và app đã xoá. Tự lưu khi thay đổi. |
| Danh mục | `banks[].id/name/code/aliases/branches[]` | Chín ô theo thứ tự mảng. Mỗi chi nhánh có tên và mã. Đổi tên một lần, toàn bộ thẻ liên quan cùng đổi |
| Người nhận | `recipients[]`, `recentIds[]` | Mỗi dòng có ngân hàng, chi nhánh, loại, số tài khoản, tên kana. Đánh dấu và sắp xếp người có trong lịch sử T0. Có thể có người để tra tên nhưng chưa từng nhận |
| Bài tập | `exercise.recipientId`, `suggestedYen`, `dateLabel` | Chọn người để hướng dẫn, số tiền gợi ý ở C0 và ngày trình diễn. T5 luôn bắt đầu rỗng với gợi ý 0円 để nhân viên tự gõ |
| Lỗi | `exercise.result`, `errorTitle`, `errorMessage` | Kết quả v1 cố định `restricted`. Đổi được tiêu đề và giải thích tiếng Nhật ở T7. Nhãn demo do app vẽ riêng, không thể sửa hay tắt |

Phần chữ tĩnh như tên tab, câu hướng dẫn, nút, nhãn đơn vị và tiêu đề màn ở tệp ngôn ngữ Nhật. C0 dùng tiếng Nhật mặc định và có thể chuyển sang tiếng Việt. Font, hình nền, biểu tượng, màu thương hiệu và tên cài đặt thuộc gói ứng dụng. Không nhận HTML, link, đường dẫn hay ảnh từ Internet. Cho xem trước chữ dài và có thể xuống dòng, không cắt mất số tiền.

## Quy tắc miền dữ liệu

[Schema](scenario.schema.json) dùng JSON Schema draft 7, đóng các thuộc tính ngoài danh sách. Kiểm tra cả `format` cho ngày. Mốc độ dài, số lượng và giới hạn dưới đây là ràng buộc của bài tập, không khẳng định quy định ngân hàng Nhật.

- Chuẩn hóa đầu vào trước khi kiểm tra. Chuyển chữ số toàn chiều rộng thành ASCII, bỏ khoảng trắng đầu cuối, giữ khoảng cách hợp lệ giữa các phần tên kana. Cấm trường bắt buộc chỉ toàn khoảng trắng. Tìm kiếm hỗ trợ Latin hoa/thường, dạng toàn chiều rộng, khoảng trắng thường và khoảng trắng tiếng Nhật. Alias giúp tìm bằng romaji, không cần dịch trực tuyến.
- ID nội bộ do ứng dụng tạo và giữ nguyên khi sửa tên. Mã ngân hàng 4 số, mã chi nhánh 3 số, tài khoản 7 số đều là **chuỗi**. Không dùng số thực hoặc ép về số nguyên với các trường này. Tên Nhật trong mẫu dùng dữ liệu hư cấu.
- `ordinary → 普通`, `current → 当座`, `savings → 貯蓄`. Khóa tra tên là bộ bốn `(bankId, branchCode, accountType, accountNumber)`. Mỗi khóa chỉ được có một đáp án và không phân giải ngoài danh mục máy. `exercise.recipientId` dùng hiển thị gợi ý trong C0 và khi nhấn ? tại màn chuyển. Các người nhận đã khai báo khác vẫn tra được và cùng trả kết quả diễn tập.
- ID của từng ngân hàng và mã ngân hàng phải duy nhất. Mã chi nhánh duy nhất trong ngân hàng. ID người nhận duy nhất. Các tham chiếu từ chủ tài khoản, người nhận, lịch sử và bài tập phải tồn tại. Chặn xóa mục đang dùng cho tới khi gán lại. Khi đổi mã của một chi nhánh, cập nhật các tham chiếu trong **cùng bản nháp**.
- Mọi số tiền là số nguyên JPY từ 0 đến 999.999.999, tiền từng dòng và gợi ý phải lớn hơn 0. Nhập số liền hoặc dấu phân nhóm đúng, không tự biến `1.5` thành `15`. Dùng nhóm nghìn và hậu tố 円. C0 hiển thị lãi suất theo phần trăm, lưu bằng điểm cơ bản, 40 tương ứng 0,4% và 200 tương ứng 2,0%. Ở B0 hiển thị `0.4%` và `2.0%`.
- Ngày giờ tham chiếu cố định theo Nhật, ISO 8601 có `+09:00`. Ngày bắt đầu và kết thúc tính cả hai đầu theo ngày tại Nhật. Không chuyển sang giờ Việt Nam khi hiển thị. Với Dart, sau khi parse mốc có múi giờ, lấy UTC cộng 9 giờ để định dạng thành phần lịch Nhật, tránh cộng hai lần. Dải ngày phải bao trùm các dòng, nếu thu hẹp làm rơi dòng thì yêu cầu sửa ở C0.
- Mảng sao kê theo thứ tự phát sinh tăng dần. Dòng có cùng giây giữ thứ tự trong mảng. Sai thứ tự thời gian thì báo lỗi. Cộng dòng `credit`, trừ `debit` và `fee`. Tính số dư từng dòng trước rồi đảo ngược danh sách hiển thị. Cấm số dư âm hoặc vượt trần tại bất kỳ bước nào. Không có giao dịch thì số dư cuối bằng số dư đầu. Gợi ý chuyển không vượt số dư cuối.
- Khi C0 chỉnh trực tiếp **số dư muốn hiện**, suy ra `openingYen = số dư muốn hiện − tổng tiền vào + tổng tiền ra + tổng phí`. Chỉ lưu `openingYen` và các dòng. Khi giữ cố định đầu kỳ, thay đổi một dòng sẽ cập nhật số dư cuối. Không lưu ba bản số dư độc lập.

### Một lượt kiểm thử với mẫu kèm theo

| Trình tự phát sinh | Thay đổi | Số dư sau dòng |
|---|---:|---:|
| Đầu kỳ | | 16円 |
| Nhận tiền mẫu | +50,000円 | 50,016円 |
| Chuyển cho cửa hàng mẫu | −49,500円 | 516円 |
| Phí của lệnh cũ | −145円 | **371円** |
| Thử chuyển 100円 gặp lỗi | 0円 | **371円** |

S1 hiện phí trước, sau đó lệnh đã chuyển và cuối cùng tiền vào. Phí trong bảng thuộc lịch sử. Không áp phí đó cho lệnh thử. Tại H1 nhập `bank`, vào app, mở chuyển mới, chọn ô giữa **みずほ銀行**, gõ `012`, chọn **あおば支店**, nhập `0000123` loại 普通, tra tên và đồng ý. Bấm 次へ, nhập 100, bấm 確認へ進む, đóng lỗi. T0 chỉ còn người cũ. Không sử dụng số tài khoản hoặc tên người trong clip.

## Lưu trữ, lỗi và nâng cấp

- Duy trì một bản cấu hình đang dùng. Mẫu chỉ đọc đóng trong `assets/demo/scenario.v1.json`. Tệp làm việc `training-v1.json` nằm trong thư mục riêng, không ở cache, không dùng thư mục dùng chung. Nháp chỉnh sửa, truy vấn, nét vẽ, trạng thái màn và lệnh chuyển chỉ ở RAM. Không ghi dữ liệu trường vào log, clipboard hay sự kiện phân tích.
- Android dùng `getNoBackupFilesDir()` theo [hướng dẫn Auto Backup](https://developer.android.com/identity/data/autobackup). iOS dùng Application Support và đặt `isExcludedFromBackupKey` sau mỗi lần ghi hoặc thay tệp, kể cả tệp dự phòng, theo [hướng dẫn Apple](https://developer.apple.com/documentation/foundation/urlresourcekey/isexcludedfrombackupkey). Kiểm thử khôi phục bản sao lưu theo chính sách thiết bị. Không hỗ trợ đồng bộ giữa máy.
- App chặn lưu lặp, kiểm tra dữ liệu trước khi ghi và đọc lại để so sánh. Android dùng AtomicFile, iOS ghi tệp nguyên tử. Nếu không đọc được tệp, app mở bộ mẫu và cảnh báo. Bộ mẫu chỉ thay tệp cũ khi người dùng lưu hoặc xác nhận khôi phục.
- Chưa có kho bản sao lưu theo phiên bản hay giao diện khôi phục bản trước. Các ca kiểm tra hỏng tệp và nâng cấp trong tài liệu nghiệm thu vẫn cần chạy trên thiết bị.
- Mỗi lượt dùng một bản dữ liệu bất biến chụp khi bắt đầu. Sau khi C0 lưu thì tạo lượt mới. Không công cụ xuất, chia sẻ, tải kịch bản hoặc lưu ảnh khách ở bản đầu. Gỡ ứng dụng có thể làm mất cấu hình, nên cập nhật đè đúng định danh và chữ ký.

Việc kiểm tra khóa tham chiếu, thứ tự thời gian và tính tiền nằm ở lớp nghiệp vụ. Một tệp hợp lệ theo JSON Schema vẫn có thể sai những điều kiện này.
