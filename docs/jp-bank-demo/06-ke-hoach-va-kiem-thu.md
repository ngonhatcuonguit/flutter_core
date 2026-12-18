# 06 · Kế hoạch triển khai và nghiệm thu

[Tổng quan](README.md) · [Luồng màn hình](01-luong-nghiep-vu.md) · [Phương pháp chấm giao diện](04-thiet-ke.md)

## Kết quả của bản thử 0.6.0+7

| Hạng mục | Đã kiểm tra ngày 17/12/2026 | Việc tiếp theo |
|---|---|---|
| Mã nguồn | Flutter 3.35.7, định dạng Dart và phân tích tĩnh đạt, 42 bài kiểm thử đạt | Kiểm tra lại với SDK Flutter mới trên Mac build iOS |
| Bố cục | Thử mở app, tài khoản, danh mục, sao kê và chọn ngân hàng trên 320 × 568, 360 × 780, 375 × 667, 375 × 812, 390 × 844, 393 × 852, 402 × 874, 414 × 736, 414 × 896, 428 × 926, 430 × 932 và 440 × 956 điểm. Kiểm tra 430 × 932 ở 3× với thay đổi vùng an toàn khi đang mở app. Thử chữ 155% và 200% trên 320 × 568 | Kiểm tra trên máy thật có và không có Dynamic Island, bàn phím Nhật, cỡ chữ và Display Zoom |
| Tài nguyên | Biên dịch tuần tự 110 SVG, kiểm tra từng tệp vector và kích thước khung vẽ, thử nhấn rồi hủy và tọa độ mở từ biểu tượng | So lại độ dày nét trên iPhone thật ở độ phân giải 2× và 3× |
| [Home và tìm kiếm](07-home-search.md) | Đo vị trí hai hàng icon, dock, thẻ gợi ý, ô nhập và khoảng cách tới bàn phím trên 430 × 932 ở 3×. Thử hủy giữa lúc vuốt, mở rộng gợi ý, đóng bằng vuốt lên và mở lại. Giải mã cả 18 PNG và xác nhận kích thước 384 × 384 | So nhịp mở và bàn phím kana trên thiết bị thật |
| Hành vi | Ở 390 × 844 kiểm tra tìm kiếm, vẽ thử, sửa cấu hình rồi dựng lại app với kho giả, nhập chữ số toàn chiều rộng và đóng bảng lỗi. Thử hủy, cỡ chữ 145% và giảm chuyển động trên 375 × 667. Kiểm tra bộ gõ đang ghép chữ, công tắc ẩn nét và chuyển ngôn ngữ cấu hình. Thử chữ 140% ở 320 × 568 trong màn chỉnh. Kiểm tra thêm, sửa, xóa, lọc ngày, đồng bộ mã chi nhánh, chọn lại người nhận, khôi phục và lưu lại sau khi giả lập lỗi ghi. Kiểm tra thêm nhịp năm chấm, số dư trước và sau khi hết chờ, đổi ô nhập từ thanh bàn phím, nút Back khi chờ tra tên và xuống dòng tên phiên bản dài | Thử ghi file thật, buộc dừng, mở lại và cập nhật đè trên cả hai hệ |
| Bố cục tham chiếu | Ở 390 × 844, với vùng an toàn trên 47 điểm, đo đáy thanh điều hướng ở y = 98, khoảng cách hai dòng sao kê 141 ± 3 điểm, nút mở chuyển mới cao 46 ± 2 điểm | Xác nhận lại với safe area thật |
| Giao diện | [38 ảnh Flutter](previews/README.md), [26 mốc so sánh](doi-chieu.html) đã thử với chế độ chồng ảnh trên Chrome ngoại tuyến. Đã kiểm tra thanh trượt ở 8 chiều rộng từ 320 đến 1.440 px. [13 vị trí dọc](04-thiet-ke.md#kết-quả-đo) đạt dung sai ±3 px | Xin ảnh PNG gốc đã che dữ liệu và chấm theo [tiêu chí](04-thiet-ke.md) |
| Android | APK release ARM64 ký debug, chữ ký v2 hợp lệ, đối chiếu đủ 116 tệp tài nguyên với mã nguồn và không có quyền Internet | Chưa có máy kết nối qua ADB. Cài thử trên máy thật, cấu hình khóa phân phối riêng trước khi phát |
| iOS | Kiểm tra cú pháp Swift, plist và danh sách target/scheme Runner | Chưa biên dịch, ký hay thử IPA. Làm theo [hướng dẫn MacBook thứ hai](../../README.md) |

SHA-256 của tệp APK thử cục bộ `artifacts/jp-bank-demo-arm64.apk` là `29c532a9b0b312565a4d3f64aa0f320f976db7ad8f27b7f383f710d11d101ad9`. Tệp APK nằm ngoài Git. Các bản build lại có thể có mã băm khác.

## Lộ trình đề xuất ban đầu

Một lập trình viên Flutter thực hiện tuần tự. Sale duyệt nội dung, IT hỗ trợ ký và người đọc tiếng Nhật duyệt câu chữ trong từng giai đoạn. Ước lượng theo **ngày công lập trình**, không bao gồm thời gian chờ duyệt ngoài nhóm. Dự toán giả định điện thoại dọc, một mẫu đang hoạt động, icon tự thiết kế đơn giản, một nhánh lỗi và chỉ các chức năng đã ghi ở bản đầu.

| Đợt | Công việc và người phối hợp | Ngày công | Điểm kiểm tra trước khi đi tiếp |
|---|---|---:|---|
| P0 · Khả năng cài đặt | IT chốt máy thấp nhất, quyền ký, UDID, thiết bị có thể cài APK. Dựng project trống, thử ký và mở cả hai hệ | 1–2 | Có bằng chứng mở được bản ký trên máy đại diện. Nếu thiếu máy Mac hoặc quyền ký, báo rõ phần iOS đang chờ, vẫn tiếp tục phần Flutter và Android độc lập |
| P1 · Tách core | Thực hiện [kế hoạch kỹ thuật](03-tach-core.md), tạo bootstrap tối thiểu, định danh mới, vùng an toàn của máy, kiểm gói | 2–3 | Mở không cần mạng sau kích hoạt, cài song song app cũ, không xin quyền lạ hoặc gọi dịch vụ cũ |
| P2 · Dựng thử giao diện | Với dữ liệu cố định, dựng B0, T3 và T7. Thử hai phương án font, bật bàn phím thật, so ở cùng kích thước | 2–3 | Sale/thiết kế duyệt ảnh so sánh, nhận diện, typography và cách đo. Nếu lệch nhiều, điều chỉnh dự toán trước khi nhân rộng |
| P3 · Kho và màn chỉnh | Model, validator, tính số dư, seed, lưu/đọc, dự phòng, đặt lại, C0 và xem trước | 3–4 | Sửa một lần thấy thay đổi ở các màn dùng dữ liệu, tắt mở vẫn còn, file lỗi có cách khôi phục |
| P4 · Hướng dẫn và xem thông tin | H0/H1, L0–L2, hoàn thiện B0–B2, S0–S1. Dùng lại widget và asset đã duyệt | 2–3 | Đi được cả đường tìm app và chạm trực tiếp, cuộn đúng, đọc sao kê, trở về đúng tab |
| P5 · Chuyển khoản | T0–T7, tra cứu local, xác nhận hai bước, nhập số và nhánh lỗi. Thử quay lại, nhập sai và chạm nhanh | 3–4 | Chạy đúng đoạn 01:04–02:24, đóng lỗi về lịch sử ban đầu. Không ghi phát sinh |
| P6 · Bản thử cho sale | Hồi quy, chấm giao diện, kiểm traffic, ký hai gói, cài và cập nhật đè, thực hành với sale, bàn giao quy trình | 2–3 | Tất cả ca bắt buộc qua trên máy đại diện, kèm nhật ký phiên bản và ngày kiểm tra lại iOS |
| **Tổng** | Khoảng 3–4,5 tuần làm việc nếu không bị gián đoạn | **15–22** | Ước lượng lại sau P0 và P2 |

### Thứ tự cần ưu tiên

- **Trong ngày đầu**, xác định iPhone có thể cài và mở IPA bằng kênh dự kiến, kiểm tra Android do công ty quản lý và duyệt nhánh lỗi cuối clip. Đây là ba giả định có thể đổi phạm vi.
- **Trước khi dựng hàng loạt**, duyệt ba khung ở giây 14, 122 và 140. Nếu cần bám sát hơn, xin ảnh gốc đã ẩn dữ liệu hoặc video độ phân giải cao. Không cần đợi logo gốc để làm luồng và kho mẫu.
- **Sau khi hoàn tất vòng thử**, chốt danh sách icon cần làm riêng và bản dịch tiếng Nhật. Chỉ mở rộng cho toàn đội sau khi một nhân viên tự cài hoặc được IT cài, tự đổi kịch bản và chạy lại được.

### Những việc cần ước lượng riêng nếu phát sinh

Nhiều kịch bản cùng lúc, sao chép cấu hình giữa các máy, thao tác thực ở tất cả biểu tượng, sửa ghi chú trực tiếp ở sao kê, thêm bài tập thành công, tablet, giao diện tối, nhiều ngôn ngữ trình diễn hoặc phân phối diện rộng. Không đưa những việc này vào cam kết 15–22 ngày.

## Ma trận nghiệm thu bắt buộc

| Mã | Cách thử | Kết quả cần có |
|---|---|---|
| A01 | Cài cạnh app cũ, khởi động lần đầu sau bước xác minh chữ ký của nền tảng | Tên và icon đào tạo riêng. Không hỏi quyền thông báo, danh bạ, camera, vị trí hoặc đăng nhập |
| A02 | Bật chế độ máy bay, tắt Wi-Fi, buộc dừng rồi mở. Đi trọn video hai lần | Không kẹt splash, không banner lỗi mạng. Bài tập vẫn kết thúc bằng đúng lỗi đã cấu hình |
| A03 | Khi máy có mạng, quan sát traffic của tiến trình trong lúc mở, chỉnh/lưu, demo, chạy nền và quay lại. Đối chiếu gói release | Không có DNS, HTTP, socket hoặc SDK đo lường do app tạo. Phân biệt với xác minh chữ ký của hệ điều hành. APK không có INTERNET. Gói không chứa .env, Firebase config, khóa cũ, video, font tải động hay endpoint cũ |
| H01 | Tìm `BANK`, `ｂａｎｋ`, `銀行`, từ khớp nhiều bí danh, rỗng và từ lạ. Hủy và chạm trực tiếp | Truy vấn khớp luôn một icon. Ô rỗng có gợi ý trang trí. Từ lạ không có kết quả. Hai đường mở cùng L0. Không ảnh hưởng tìm kiếm thật |
| L01 | Vuốt thiếu điểm, vẽ đủ hoặc bỏ qua. Xoay vòng mở lại. Kiểm tra tệp và log | Không lưu nét, không nhận bí mật, chỉ tạo một B0. Lớp tải biến mất và không xuất hiện đè màn khác |
| B01 | Chuyển Home → tài khoản → cuộn xuống và lên → tất cả → cuộn → Home | Các tab đúng, không mất vị trí vô cớ. Các mục ngoài bài không mở web hay app khác |
| S01 | Dùng [mẫu](scenario.example.json), xem lịch sử, kéo xuống dưới, đóng | Ba hàng theo thứ tự phí, tiền ra, tiền vào. Số dư sau dòng lần lượt 371, 516, 50.016 yên. Kỳ xem ghim đúng vị trí, đóng về đúng tab |
| C01 | Đổi tên, số tài khoản, tên người nhận, tên chi nhánh, số dư muốn thấy thành 871円 và câu lỗi, lưu rồi buộc dừng | Mở lại vẫn thấy cấu hình mới, đầu kỳ 516円, số dư cuối 871円 ở B0/S1/T5. B1, T3, T4, T5, T7 hiển thị đúng trường đã đổi |
| C02 | Hủy nháp, bắt đầu lại, sau đó khôi phục mặc định | Hủy không ghi. Bắt đầu lại giữ cấu hình. Khôi phục có xác nhận, trả lại mẫu 371円, không hồi sinh backup cũ |
| C03 | Thử số dư âm giữa kỳ, mã trùng, ID thiếu, ngày đảo, khoản thu chi trùng giây và số có 0 đầu | Báo đúng lỗi bị vi phạm. Mã giao dịch lặp cho phí hợp lệ. Thứ tự cùng giây ổn định, số 0 đầu còn đủ |
| C04 | Giả lập hết dung lượng, tệp hỏng, cả hai bản hỏng, schema tương lai, gián đoạn giữa hai bước lưu | Không báo thành công giả. Có thể dùng bản tốt hoặc chủ động nạp mẫu. Không tự ghi đè dữ liệu tương lai |
| T01 | Chọn ô giữa, tra `０１２`, đóng bàn phím, chọn chi nhánh, gõ một số rồi lần lượt gõ thiếu, sai, đúng | Nút tra tên sáng từ số đầu. Chỉ bộ khóa hợp lệ mở T4. 次へ tắt trước khi đồng ý |
| T02 | T4 → 戻る, thử lại rồi 次へ. Thay lần lượt ngân hàng, chi nhánh, loại hoặc số tài khoản | Khi đồng ý quay đúng T3 có tên. Đổi khóa làm mất xác nhận, không tái dùng tên cũ. Nút 次へ lần hai mới mở T5 |
| T03 | Thử rỗng, 0, âm, lẻ, vượt số dư, bằng số dư rồi nhập 100 | Chỉ giá trị hợp lệ bật nút. Tên gửi, ngày, hậu tố và số dư chính xác. Bàn phím không che trường đang sửa |
| T04 | Nhấn liên tiếp nút đi tiếp rồi đóng T7. Xem lại B0, S1, T0 và thử lần nữa | Chỉ có một bảng lỗi trên T0, không biên nhận, không trừ tiền, không thêm dòng hoặc người nhận, nháp mới trống |
| T05 | Back khi mở bàn phím, Back tại T4, × khi đang trong luồng, rời app lúc đang chờ | Đóng đúng lớp. Không timer đưa người dùng ngược tới route cũ. Mở lại sau kill về H0 |
| V01 | Thử trên iPhone chuẩn, Android màn hẹp khoảng 360 dp, màn rộng khoảng 430 và cỡ chữ tăng. Thử tên kana dài và số 9 chữ số | Không ô vuông thiếu glyph, không cắt giá trị hoặc che CTA. Nhãn đào tạo còn thấy ở cả màn chờ, form, sao kê và lỗi |
| V02 | Đối chiếu 12 trạng thái theo [thang chấm](04-thiet-ke.md), ghi các sai khác chủ động | Có biên bản điểm cho từng nền tảng. Nếu chưa đạt thì báo điểm thật, không tuyên bố đạt trên 95% |
| R01 | Cài build N và đổi một trường, cập nhật đè N+1 bằng cùng kênh rồi khởi động lại thiết bị ở chế độ máy bay | Giữ dữ liệu, mở được app, biết người hỗ trợ và hạn kiểm tra tiếp theo. Xác nhận dữ liệu không đồng bộ sang máy thứ hai |

**Cách kiểm tra.** Test Dart thuần cho số dư, khóa tra tên, validator và ổn định thứ tự. Widget test cho trạng thái nút, bàn phím giả, text scale và Back. Golden test trên font đã khóa. Integration test trên hai máy thật cho bài diễn tập, lượt thứ hai và cập nhật. Kiểm tra bản ký bằng công cụ gói và ghi nhận mạng theo ứng dụng khi máy có mạng. Chạy offline một mình chưa chứng minh app không thử gọi API.

## Kịch bản bàn giao ngắn cho sale

1. Trước buổi gặp, mở app ở nơi có mạng để thiết bị hoàn tất xác minh khi cần. Vào Cấu hình, chọn khôi phục mẫu nếu không cần giữ chỉnh sửa riêng. Đọc gợi ý về người nhận và số tiền.
2. Bật chế độ máy bay, mở lại. Giới thiệu rõ đây là bài tập và không phát sinh giao dịch. Tìm `bank` rồi mở biểu tượng đào tạo và vẽ thử.
3. Chỉ ra số dư, thông tin tài khoản, danh sách tiện ích, khoản thu và hai khoản chi. Đóng sao kê.
4. Vào chuyển mới, chọn ô giữa, nhập `012`, chọn chi nhánh, để 普通 và nhập `0000123`. Tra tên, xác nhận tên, nhấn đi tiếp lần nữa, nhập 100円.
5. Đóng thông báo hạn chế. Chỉ ra lịch sử và số dư không đổi. Chọn **Bắt đầu lại** trước khi hướng dẫn người tiếp theo.

## Phiếu ghi kết quả phát hành

| Build và ngày | Máy, OS, cỡ chữ | Kênh và ngày hết hạn nếu có | Các ca đạt / lỗi | Điểm giao diện | Người duyệt và việc còn lại |
|---|---|---|---|---|---|
| Android · 0.6.0+7 · 17/12/2026 | Chưa thử | APK | Chưa thử | Chưa chấm | Chưa duyệt |
| iOS · chưa build | Chưa thử | Ad Hoc dự kiến | Chưa thử | Chưa chấm | Chưa duyệt |

Tạm dừng phát cho sale nếu còn cuộc gọi mạng do app tạo, sai tiền, mất dữ liệu đã báo lưu, dễ bị hiểu là app giao dịch thật hoặc chưa kiểm được trên máy đích. Nếu pilot không đạt, giữ bản ổn định, dùng mã build cao hơn để phát bản sửa tương thích dữ liệu. Không gỡ app khi chưa đánh giá ảnh hưởng đến cấu hình trên máy.
