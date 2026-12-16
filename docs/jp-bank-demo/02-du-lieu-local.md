# 02 · Một nơi chỉnh dữ liệu cho toàn bộ lượt demo

[Tổng quan](README.md) · [Kịch bản mẫu](scenario.example.json) · [JSON Schema v1](scenario.schema.json)

**Bản thử 0.2.0.** Đã hỗ trợ sửa dữ liệu trên khung có sẵn gồm ba dòng sao kê và hai người nhận. Các tính năng thêm, xóa, đổi thứ tự, xem trước tại chỗ và tự cuộn tới lỗi là thiết kế cho vòng tiếp theo. [Phạm vi hiện tại](../../README.md).

## Cách nhân viên sử dụng

1. Nhấn giữ nhãn **デモ・送金されません** để mở **デモ設定**. Có thể bấm **Tiếng Việt** để dùng các nhãn trong hướng dẫn này. Lần đầu app đọc bản mẫu đóng gói. C0 nhắc chỉ dùng dữ liệu giả.
2. Chỉnh trong bản nháp. Sửa số dư cuối, ứng dụng tính ngược số dư đầu kỳ. Kiểm tra lỗi ở từng nhóm và thông báo cuối màn hình khi lưu.
3. Chọn **Lưu và bắt đầu**. Kiểm tra toàn bộ, ghi xuống bộ nhớ riêng của ứng dụng, đọc lại để kiểm tra rồi về H0. Không yêu cầu nhân viên sửa JSON, build lại app hay truy cập cài đặt hệ thống.
4. Để về đầu buổi, nhấn giữ nhãn demo rồi quay lại mà không sửa cấu hình. **Khôi phục dữ liệu mẫu** trong C0 yêu cầu xác nhận vì sẽ thay mọi chỉnh sửa đã lưu. Thoát khi chưa lưu có lựa chọn giữ màn sửa hoặc bỏ thay đổi.

## Thiết kế đầy đủ cho các trường ở C0

| Nhóm | Đường dẫn dữ liệu | Đối tượng sử dụng và hành vi |
|---|---|---|
| Biểu tượng và từ khóa | `launcher.displayName`, `aliases` | Tên dưới icon và chỉ mục H1. Icon thật cài trên thiết bị giữ nhận diện đào tạo cố định |
| Tài khoản nguồn | `owner.displayName`, `senderKana`, `accountLabel`, `bankId`, `branchCode`, `accountNumber`, `lastLogin` | B0, B1, T5. Cho chỉnh tên hiển thị Kanji và tên chuyển kana độc lập. Chọn ngân hàng và chi nhánh từ danh mục |
| Thẻ Home | `home.banner`, `domesticRateBps`, `foreignRateBps`, `points`, `versionLabel` | Nội dung quảng bá, điểm và lãi suất minh họa. Nhãn phiên bản tại B1 độc lập với số build thật trong C0 |
| Số dư và sao kê | `statement.openingYen`, `from`, `to`, `entries[]` | Cho nhập số dư đầu hoặc tính ngược từ số dư muốn trình bày. Thêm, sửa, xóa, đổi thứ tự các dòng cùng thời điểm. Cùng số dư cuối cho B0, S1 và T5 |
| Chi tiết giao dịch | `entries[].at`, `kind`, `amountYen`, `label`, `ref`, `memo` | Thời điểm, chiều tiền, số tiền, diễn giải, mã và ghi chú. Memo trống hiện liên kết, có chữ hiện nội dung minh họa. Cho phép phí và lệnh dùng chung mã |
| Danh mục | `banks[].id/name/code/aliases/branches[]` | Chín ô theo thứ tự mảng. Mỗi chi nhánh có tên và mã. Đổi tên một lần, toàn bộ thẻ liên quan cùng đổi |
| Người nhận | `recipients[]`, `recentIds[]` | Mỗi dòng có ngân hàng, chi nhánh, loại, số tài khoản, tên kana. Đánh dấu và sắp xếp người có trong lịch sử T0. Có thể có người để tra tên nhưng chưa từng nhận |
| Bài tập | `exercise.recipientId`, `suggestedYen`, `dateLabel` | Chọn người để hướng dẫn, số tiền gợi ý ở C0 và ngày trình diễn. T5 luôn bắt đầu rỗng với gợi ý 0円 để nhân viên tự gõ |
| Lỗi | `exercise.result`, `errorTitle`, `errorMessage` | Kết quả v1 cố định `restricted`. Đổi được tiêu đề và giải thích tiếng Nhật ở T7. Nhãn demo do app vẽ riêng, không thể sửa hay tắt |

Phần chữ tĩnh như tên tab, câu hướng dẫn, nút, nhãn đơn vị và tiêu đề màn ở tệp ngôn ngữ Nhật. C0 dùng tiếng Nhật mặc định và có thể chuyển sang tiếng Việt. Font, hình nền, biểu tượng, màu thương hiệu và tên cài đặt thuộc gói ứng dụng. Không nhận HTML, link, đường dẫn hay ảnh từ Internet. Cho xem trước chữ dài và có thể xuống dòng, không cắt mất số tiền.

## Quy tắc miền dữ liệu

[Schema](scenario.schema.json) dùng JSON Schema draft 7, đóng các thuộc tính ngoài danh sách. Kiểm tra cả `format` cho ngày. Mốc độ dài, số lượng và giới hạn dưới đây là ràng buộc của bài tập, không khẳng định quy định ngân hàng Nhật.

- Chuẩn hóa đầu vào trước khi kiểm tra. Chuyển chữ số toàn chiều rộng thành ASCII, bỏ khoảng trắng đầu cuối, giữ khoảng cách hợp lệ giữa các phần tên kana. Cấm trường bắt buộc chỉ toàn khoảng trắng. Tìm kiếm hỗ trợ Latin hoa/thường, dạng toàn chiều rộng, khoảng trắng thường và khoảng trắng tiếng Nhật. Alias giúp tìm bằng romaji, không cần dịch trực tuyến.
- ID nội bộ do ứng dụng tạo và giữ nguyên khi sửa tên. Mã ngân hàng 4 số, mã chi nhánh 3 số, tài khoản 7 số đều là **chuỗi**. Không dùng số thực hoặc ép về số nguyên với các trường này. Tên Nhật trong mẫu dùng dữ liệu hư cấu.
- `ordinary → 普通`, `current → 当座`, `savings → 貯蓄`. Khóa tra tên là bộ bốn `(bankId, branchCode, accountType, accountNumber)`. Mỗi khóa chỉ được có một đáp án và không phân giải ngoài danh mục máy. `exercise.recipientId` dùng hiển thị gợi ý trong C0. Các người nhận đã khai báo khác vẫn tra được và cùng trả kết quả diễn tập.
- ID của từng ngân hàng và mã ngân hàng phải duy nhất. Mã chi nhánh duy nhất trong ngân hàng. ID người nhận duy nhất. Các tham chiếu từ chủ tài khoản, người nhận, lịch sử và bài tập phải tồn tại. Chặn xóa mục đang dùng cho tới khi gán lại. Khi đổi mã của một chi nhánh, cập nhật các tham chiếu trong **cùng bản nháp**.
- Mọi số tiền là số nguyên JPY từ 0 đến 999.999.999, tiền từng dòng và gợi ý phải lớn hơn 0. Nhập số liền hoặc dấu phân nhóm đúng, không tự biến `1.5` thành `15`. Dùng nhóm nghìn và hậu tố 円. C0 hiển thị lãi suất theo phần trăm, lưu bằng điểm cơ bản, 40 tương ứng 0,4% và 200 tương ứng 2,0%. Ở B0 hiển thị `0.4%` và `2.0%`.
- Ngày giờ tham chiếu cố định theo Nhật, ISO 8601 có `+09:00`. Ngày bắt đầu và kết thúc tính cả hai đầu theo ngày tại Nhật. Không chuyển sang giờ Việt Nam khi hiển thị. Với Dart, sau khi parse mốc có múi giờ, lấy UTC cộng 9 giờ để định dạng thành phần lịch Nhật, tránh cộng hai lần. Dải ngày phải bao trùm các dòng, nếu thu hẹp làm rơi dòng thì yêu cầu sửa ở C0.
- Mảng sao kê theo thứ tự phát sinh tăng dần. Dòng có cùng giây giữ thứ tự trong mảng. Sai thứ tự thời gian thì báo lỗi. Cộng dòng `credit`, trừ `debit` và `fee`. Tính số dư từng dòng trước rồi đảo ngược danh sách hiển thị. Cấm số dư âm hoặc vượt trần tại bất kỳ bước nào. Không có giao dịch thì số dư cuối bằng số dư đầu. Gợi ý chuyển không vượt số dư cuối.
- Khi C0 chỉnh trực tiếp **số dư muốn hiện**, suy ra `openingYen = số dư muốn hiện − tổng tiền vào + tổng tiền ra + tổng phí`. Nếu không hợp lệ, chỉ dòng gây lỗi. Chỉ lưu `openingYen` và các dòng. Sửa một dòng sau đó sẽ cập nhật lại số dư cuối. Không lưu ba bản số dư độc lập.

### Một lượt kiểm thử với mẫu kèm theo

| Trình tự phát sinh | Thay đổi | Số dư sau dòng |
|---|---:|---:|
| Đầu kỳ | | 16円 |
| Nhận tiền mẫu | +50,000円 | 50,016円 |
| Chuyển cho cửa hàng mẫu | −49,500円 | 516円 |
| Phí của lệnh cũ | −145円 | **371円** |
| Thử chuyển 100円 gặp lỗi | 0円 | **371円** |

S1 hiện phí trước, sau đó lệnh đã chuyển và cuối cùng tiền vào. Phí trong bảng thuộc lịch sử. Không áp phí đó cho lệnh thử. Tại H1 nhập `bank`, vào app, mở chuyển mới, chọn ô giữa **さくらデモ銀行**, gõ `012`, chọn **あおば支店**, nhập `0000123` loại 普通, tra tên và đồng ý. Bấm 次へ, nhập 100, bấm 確認へ進む, đóng lỗi. T0 chỉ còn người cũ. Không sử dụng số tài khoản hoặc tên người trong clip.

## Lưu trữ, lỗi và nâng cấp

- Duy trì một bản cấu hình đang dùng. Mẫu chỉ đọc đóng trong `assets/demo/scenario.v1.json`. Tệp làm việc `training-v1.json` nằm trong thư mục riêng, không ở cache, không dùng thư mục dùng chung. Nháp chỉnh sửa, truy vấn, nét vẽ, trạng thái màn và lệnh chuyển chỉ ở RAM. Không ghi dữ liệu trường vào log, clipboard hay sự kiện phân tích.
- Android dùng `getNoBackupFilesDir()` theo [hướng dẫn Auto Backup](https://developer.android.com/identity/data/autobackup). iOS dùng Application Support và đặt `isExcludedFromBackupKey` sau mỗi lần ghi hoặc thay tệp, kể cả tệp dự phòng, theo [hướng dẫn Apple](https://developer.apple.com/documentation/foundation/urlresourcekey/isexcludedfrombackupkey). Kiểm thử khôi phục bản sao lưu theo chính sách thiết bị. Không hỗ trợ đồng bộ giữa máy.
- Lưu tuần tự, chặn nhấn hai lần. Ghi UTF-8 vào tệp tạm cùng thư mục, flush, đọc lại và kiểm tra, lưu bản tốt trước đó thành `scenario.bak` rồi thay tệp chính bằng thao tác đổi tên nguyên tử trên cùng hệ thống tệp. Kiểm tra lại tệp chính trước khi thông báo thành công. Nếu hết dung lượng hoặc lỗi ghi, giữ nháp, báo chưa lưu, khôi phục bản tốt nếu cần. Không báo đã lưu khi chỉ còn trong RAM.
- Lần đầu dùng mẫu. Nếu tệp chính hỏng, thử backup đã kiểm tra, báo đang dùng dự phòng và cho chọn phục hồi hoặc mẫu. Nếu cả hai hỏng, không âm thầm ghi đè. Khi khôi phục mặc định thành công, xóa cả nháp, backup cũ và tệp tạm. Bản v1 từ chối ghi đè dữ liệu có phiên bản mới hơn. Khi nâng cấp phải chuyển đổi theo từng phiên bản, kiểm tra rồi mới thay.
- Mỗi lượt dùng một bản dữ liệu bất biến chụp khi bắt đầu. Sau khi C0 lưu thì tạo lượt mới. Không công cụ xuất, chia sẻ, tải kịch bản hoặc lưu ảnh khách ở bản đầu. Gỡ ứng dụng có thể làm mất cấu hình, nên cập nhật đè đúng định danh và chữ ký.

Việc kiểm tra khóa tham chiếu, thứ tự thời gian và tính tiền nằm ở lớp nghiệp vụ. Một tệp hợp lệ theo JSON Schema vẫn có thể sai những điều kiện này.
