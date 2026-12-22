# 01 · Kịch bản, màn hình và hành vi

[Tổng quan](README.md) · [Tra mốc video](doi-chieu.html) · [Dữ liệu](02-du-lieu-local.md)

## Bằng chứng từ video

Nguồn `jp_bank.mp4` dài **144,83 giây**, dọc **384 × 848 px**, 3.760 khung hình, tốc độ danh nghĩa khoảng 25,97 hình/giây. Đã xem các mốc xuyên suốt, kiểm tra thêm các đoạn chuyển nhanh và đối chiếu biến đổi giữa các khung hình. Các mốc dưới đây làm tròn. Thời gian người quay ngừng thao tác hoặc gõ bàn phím không phải thời gian chờ cần lập trình.

| Mốc gần đúng | Mã | Quan sát trực tiếp | Hành vi cần dựng cho lượt mẫu |
|---|---|---|---|
| 00:00–00:05,3 | H0 | Trang Home tiếng Nhật, dock, nút 検索. Chạm icon ở hàng 5 cột 3 | Có đường vào trực tiếp và đường tìm kiếm H1 |
| 00:05,3–00:06,9 | L0 | Mở rộng từ icon, nền trắng, biểu tượng mờ và năm chấm xanh | Dùng nhận diện đào tạo, tự sang L1 |
| 00:07–00:10,2 | L1 | ログイン, lưới 3 × 3, vòng tròn và nét nối khi vuốt | Bài tập vẽ theo mẫu minh họa, không kiểm tra danh tính |
| 00:10,2–00:11,4 | L2 | Màn đăng nhập mờ, sau đó thấy khung Home với năm chấm | Chặn tap lặp, kết thúc ở B0, chỉ dùng độ trễ nội bộ |
| 00:11,4–00:16,4 | B0 | Thông tin tài khoản, số dư 371円, 14 tiện ích, banner, lãi suất, thanh dưới 5 mục | Giữ vị trí cụm số dư, lưới 4 cột và nút tròn giữa |
| 00:16,4–00:30,5 | B1 | アカウント, cuộn qua quản lý, thiết lập, hỗ trợ, điều khoản, phiên bản rồi trở lên | Nội dung cuộn dưới tiêu đề và thanh tab cố định. Cùng dữ liệu tài khoản với B0 |
| 00:30,5–00:41,1 | B2 | すべて, cuộn xuống các nhóm chức năng | Sáu nhóm, cuộn dọc, dùng chung nút chuyển và sao kê với B0 |
| 00:41,1–00:45,9 | B0 | Chuyển lại ホーム, chạm 取引明細 | Mở sao kê toàn màn |
| 00:45,9–00:48,1 | S0 | Lớp chờ rồi khung trắng có × và ? | Khung chức năng độc lập, không còn thanh tab |
| 00:48,1–00:59,2 | S1 | 普通預金取引明細照会, kỳ xem, sắp xếp, ba dòng gồm phí, tiền ra, tiền vào. Cuộn qua chú thích | Ghim kỳ xem khi tiêu đề cuộn khỏi màn. Giữ số dư sau mỗi dòng và màu theo chiều tiền |
| 00:59,2–01:04,6 | B0 | Đóng sao kê, chờ năm chấm, về Home, chọn 振り込み | Trở đúng tab, giữ số dư |
| 01:04,6–01:11,1 | T0 | Qua khung chờ, bốn tiện ích, thông tin phí, tab 履歴, một người nhận cũ, nút 新しい振込先 | Danh sách người nhận từng chuyển tách khỏi sao kê. CTA cố định ở đáy |
| 01:11,1–01:14,9 | T1 | Ô 金融機関名で検索 và chín ngân hàng. Chọn みずほ銀行 ở chính giữa | Lưới 3 × 3. Đường mẫu chọn ô thứ năm |
| 01:14,9–01:31,5 | T2 | Hiện tên ngân hàng, nhập mã 636, thấy 広島支店 (636), đóng bàn phím rồi chọn dòng | Tìm theo tên hoặc mã trong ngân hàng đã chọn. Chọn kết quả mới đi tiếp |
| 01:31,5–01:44,4 | T3 | Thẻ ngân hàng và chi nhánh. Ba loại tài khoản 普通 / 当座 / 貯蓄. Tên người nhận trống | Mặc định 普通. Hai nút xác nhận tên và đi tiếp đang tắt |
| 01:44,4–01:56,3 | T3 | Bàn phím số và dải chú ý màu xanh. 受取人名確認 sáng ngay khi đã nhập một số. Nhập đủ 7 số rồi chạm | Phân biệt nút sáng với dữ liệu hợp lệ. Chỉ tra trong bộ mẫu local |
| 01:56,3–02:00,9 | T4 | 受取人名の確認, tóm tắt bốn dòng và tên kana, hai lựa chọn 次へ / 戻る | Bước xác nhận riêng, không tự chuyển sang số tiền |
| 02:00,9–02:04,9 | T3 | Quay lại form đã điền tên, nút 次へ bật | Cần chạm 次へ lần nữa để mở T5 |
| 02:04,9–02:16,5 | T5 | Tên kèm 様, số tiền từ 0 lên 100円, số dư, ngày 最短日 và tên người chuyển. 確認へ進む chuyển xám sang xanh | Cho chỉnh số tiền. Hiển thị số dư trước giao dịch và ngày theo kịch bản |
| 02:16,5–02:17,3 | T6 | Năm chấm, đổi nền về T0, lớp phủ và bảng lỗi trượt lên | Một lần nhấn tạo một kết quả. Không để lộ màn thành công trung gian |
| 02:17,3–02:22,5 | T7 | Biểu tượng tam giác cam, エラーが発生しました。, nội dung 取引制限エラー và nút 閉じる | Lỗi do kịch bản định sẵn. Không suy ra thiếu tiền, mất mạng hay trạng thái tài khoản thật |
| 02:22,5–02:24,8 | T0 | Đóng bảng lỗi về lịch sử chuyển ban đầu | Xóa lệnh nháp. Số dư, sao kê và danh sách người nhận cũ giữ nguyên |

## Điều hướng sau khi đối chiếu hai video bổ sung

```mermaid
flowchart TD
  H0["H0 · Điện thoại mô phỏng"] -->|Tìm kiếm| H1["H1 · Gợi ý và tìm kiếm"]
  H0 -->|Chạm icon| L0
  H1 -->|Chạm kết quả| L0["L0 · Mở app"]
  H0 <-->|Giữ icon| C0["C0 · Dữ liệu mẫu"]
  B0 -->|Giữ tab アカウント| C0
  L0 --> L1["L1 · Vẽ thử"] --> L2["L2 · Đang mở"] --> B0["B0 · Home"]
  B0 <--> B1["B1 · Tài khoản"]
  B0 <--> B2["B2 · Tất cả"]
  B0 --> S0["S0 · Mở sao kê"] --> S1["S1 · Sao kê"]
  S1 -->|Đóng| B0
  B0 --> T0["T0 · Lịch sử chuyển"]
  T0 -->|Chọn người nhận cũ| T5
  T0 --> T1["T1 · Ngân hàng"] --> T2["T2 · Chi nhánh"]
  T2 --> T3["T3 · Tài khoản nhận"]
  T3 -->|Tra tên| T4["T4 · Xác nhận tên"]
  T4 -->|Đồng ý hoặc quay lại| T3
  T3 -->|Đã xác nhận| T5["T5 · Số tiền"]
  T5 --> T6["T6 · Chờ"] --> T7["T7 · Lỗi hạn chế"]
  T7 -->|Đóng| T0
```

### Hai bản ghi bổ sung ngày 22/12/2026

Hai video dùng người nhận có sẵn trong lịch sử. Kiểm tra bằng `flutter test test/video_flows_test.dart`. Bộ kiểm thử dựng tài khoản hư cấu có bốn dòng sao kê và số dư 355円. Dữ liệu mặc định cùng cấu hình đã lưu của người dùng được giữ nguyên.

| Mốc video 1 | Mốc video 2 | Kiểm tra |
|---|---|---|
| — | 00:00–00:07 | Từ lưới luyện tập qua trạng thái chờ đến Home. Dùng cử chỉ thử riêng. |
| 00:03–00:08 | 00:10–00:15 | Chọn người cũ từ 履歴, kiểm tra thông tin, số tiền trống hiển thị 0円 và nút đang tắt. |
| 00:08–00:10 | 00:15–00:18 | Nhập 1 → 10 → 100, kiểm tra số dư và ngày phía trên bàn phím. Chọn 完了 để thấy tên người gửi và nút 確認へ進む. |
| 00:10–00:15 | 00:18–00:22 | Khi chờ, không nhận thêm thao tác. Lỗi hạn chế hiện trên lịch sử. Chọn 閉じる để hạ bảng và xóa nháp. |
| 00:17–00:19 | 00:24–00:27 | Đóng chức năng bằng ×, màn hình trượt xuống rồi Home có một lượt chờ. Số dư không đổi. |
| — | 00:27–00:38 | Mở 取引明細, kiểm tra bốn dòng từ mới đến cũ, phí trước khoản chuyển trùng giờ và mã. Cuộn xuống giữ kỳ xem rồi cuộn về đầu và đóng. |

Các mốc dùng để đối chiếu thứ tự và trạng thái. Không lưu mẫu đăng nhập, thông tin người thật hay video vào kho mã. Thông báo hạn chế trong bài tập vẫn ghi rõ đây là mô phỏng.

## Hành vi bổ sung ngoài phần nhìn thấy

Đây là lựa chọn thiết kế cho bản đầu. Các thao tác chưa xuất hiện trong video không được coi là quy tắc nghiệp vụ của ngân hàng.

### H0, H1, L1 và C0

- Nhân viên mở app đào tạo thật để tới H0. Giao diện dùng vùng an toàn của thiết bị. Không thay launcher, không đọc danh sách app, không can thiệp Spotlight hay vẽ đè lên màn hình hệ điều hành.
- Chạm 検索 hoặc vuốt xuống trong vùng nội dung để mở H1. Làm mờ hình nền, focus ô tìm, dùng bàn phím thiết bị. Chuẩn hóa khoảng trắng, chữ hoa và ký tự Latin toàn chiều rộng. So khớp chuỗi con trên tên hiển thị và bí danh của **một** app. Khi ô tìm rỗng, hiện [bốn gợi ý minh họa có thể mở rộng](07-home-search.md). Khớp nhiều bí danh vẫn chỉ có một icon. Không khớp hiện `該当するアプリはありません`. Xóa đưa về thẻ gợi ý. Chạm khoảng trống hoặc vuốt lên để đóng về H0. Chạm kết quả hoặc Search khi có kết quả đều đóng bàn phím rồi mở L0.
- Chỉ icon demo hoạt động. Các icon trang trí không điều hướng ra hệ điều hành. Home của hệ điều hành vẫn thoát app như bình thường.
- L1 cho người hướng dẫn vuốt qua ít nhất bốn điểm khác nhau hoặc dùng nút bỏ qua bài tập. Nhấc tay sớm thì xóa nét và cho thử lại. Hiện gợi ý dùng mẫu giả, không yêu cầu mật khẩu, không lưu đường vẽ, không sao chép mẫu trong clip. Đây là bài hướng dẫn thao tác, không phải cơ chế bảo mật.
- Nhấn giữ biểu tượng ứng dụng ở H0 hoặc tab **アカウント** ở màn chính để kết thúc lượt đang dở và mở C0. Quay lại H0 để diễn tập tiếp. [Quy tắc lưu và đặt lại](02-du-lieu-local.md).

### B0, B1, B2 và S1

- Thanh dưới lần lượt là ホーム, すべて, 支払う, 預金革命, アカウント. Bản đầu hoạt động ở mục 1, 2, 5. Các mục còn lại và tiện ích không có đường đi trong video hiện thông báo ngắn `デモ対象外`. Không mở web, ứng dụng thật hoặc yêu cầu quyền.
- Hai lối vào sao kê và chuyển khoản trên B2 trỏ cùng màn với B0. Đóng trả về tab đã gọi và giữ vị trí cuộn. B1 có nút đăng xuất về H0, công tắc ẩn nét vẽ cho lượt sau trong cùng phiên. Nút mắt B0 chỉ đổi hiển thị số dư tại B0. Biểu tượng sao chép không ghi số tài khoản ra clipboard.
- B2 chia nhóm 取引, 資産運用, ローン, おトク情報, その他, 関連アプリ. Chỉ cần tái tạo trạng thái hiển thị và cuộn của các nhóm ngoài luồng.
- S0 hiển thị khung chờ riêng có nút đóng và trợ giúp. S1 hiện giao dịch mới nhất trước. **表示順** đảo thứ tự, **期間選択** chọn khoảng ngày trong kỳ và **全期間** xóa bộ lọc. Số dư sau mỗi dòng được tính trước khi lọc hoặc đảo thứ tự. **メモ** mở chi tiết. Người hướng dẫn sửa ghi chú trong C0.

### T0–T7 và trường hợp biên

| Tình huống | Kết quả xác định |
|---|---|
| Chọn T0 → người cũ | Chạm một dòng trong 履歴 mở thẳng T5 với người nhận đã chọn. 戻る quay về T0 và xóa nháp. Chỉ đi qua T3 và T4 khi chọn 新しい振込先 |
| Tìm ngân hàng hoặc chi nhánh | Lọc local theo tên, bí danh hoặc mã. Chuyển `０１２` thành `012`, giữ số 0 đầu. Từ khóa trống ở T1 hiện đủ 9 ô, ở T2 chưa gợi ý. Không khớp thì hiện 該当なし. Chạm ? để xem thông tin người nhận của bài tập |
| Chuyển ngân hàng, chi nhánh, loại hoặc sửa số sau khi tra tên | Xóa mọi lựa chọn phụ thuộc, tên đã xác nhận và số tiền nháp. Không được đi tiếp với tên cũ kể cả khi gõ lại số trước |
| Nút tra tên sáng nhưng số chưa đủ | Khi bấm, giải thích yêu cầu 7 số của bài tập. Đủ số nhưng không có trong kịch bản thì hiện `デモデータにありません` ngay tại form. Không tự tạo tên |
| T4 → 戻る / 次へ | Quay lại giữ số, bỏ xác nhận. Đồng ý trả kết quả về đúng T3, khóa tên chỉ đọc, cho phép 次へ. Không tạo bản sao T3 trên ngăn xếp |
| T5 nhập trống, 0, âm, lẻ, quá số dư hoặc sai định dạng | Chặn đi tiếp, chỉ rõ lỗi. Hợp lệ khi tiền nguyên dương, không quá số dư, ngày và tên gửi có giá trị. Điều kiện này phục vụ diễn tập. Không suy diễn biểu phí |
| Bàn phím ở T2, T3 và T5 | Dùng bộ gõ của máy. Chọn **完了** để đóng bàn phím. Ở T5, **前の項目** và **次の項目** chuyển giữa số tiền và tên người gửi. Các hướng không có ô để chuyển tới được làm mờ |
| Đổi ngày hay tên gửi tại T5 | Dùng giá trị trong C0 khi bắt đầu. Chạm ngày để chọn lịch hoặc sửa tên trực tiếp. Thay đổi này chỉ dùng cho lượt hiện tại |
| T6 → T7 | Khóa nút, xóa nháp, quay về một T0 duy nhất rồi trình bày bảng lỗi một lần. Bấm đóng hoặc Back hạ bảng, không khôi phục T5. Chạm nền không xác nhận gì |
| Back, vuốt lùi, × | Ưu tiên đóng bàn phím. Sau đó Back đi một bước, × đóng toàn bộ luồng về tab đã gọi. Khi đang chờ phải hủy tác vụ trễ nếu route đã đóng. Đi khỏi luồng xóa nháp |
| Mở lại sau khi hệ điều hành kết thúc tiến trình | Về H0 và khôi phục cấu hình đã lưu. Không tự tiếp tục lệnh chuyển, không tự xác nhận. Đang chạy nền rồi quay lại thì duy trì màn hiện tại nếu phiên còn sống |

**Không có bằng chứng trong video** về giao dịch thành công, OTP, xác thực sinh trắc, liên kết tài khoản, phát hành biên nhận, luồng nhập sai hoặc quy tắc đối soát thực tế. Không đưa chúng vào tiêu chí hoàn thành. Nếu cần dạy thêm kết quả khác, dùng kịch bản đào tạo riêng đã duyệt.
