# 04 · Giao diện, tài nguyên và cách đo độ giống

[Tổng quan](README.md) · [Đối chiếu video](doi-chieu.html) · [Luồng chuẩn](01-luong-nghiep-vu.md)

## Kết quả đo

### Ảnh tham chiếu ở 375 × 667 điểm

Các ảnh PNG trong thư mục JP_APP có kích thước 750 × 1.334 px. Chia khoảng cách cho 2 để đối chiếu với bố cục Flutter ở cỡ chữ mặc định.

| Ảnh | Vùng kiểm tra | Mốc đối chiếu |
|---|---|---|
| IMG_0003 | Mở khóa | Một dòng hướng dẫn phía trên lưới. Tâm hàng giữa ở y ≈ 292,5 điểm. Nút **パターン再登録** mở Home trong bản demo. Lời nhắc dùng mẫu giả nằm dưới lưới. |
| IMG_0005 | Home | Nút **キャンペーン情報** rộng 152, cao 30 điểm. Ba mũi tên giảm dần độ đậm. |
| IMG_0006 | Home sau khi cuộn | Thẻ **預金革命** cao 137 điểm. Nút **設定する** vẫn hiện khi kịch bản đã có điểm. Ba cột lượt miễn phí cách nhau bằng vạch cao 40 điểm. |
| IMG_0018 | Điều kiện ngoại tệ | Hai cờ đặt cạnh tiêu đề. Khi chưa gửi ngoại tệ, hai dòng điều kiện có màu `#606060` và `#BABABA`. |
| IMG_0019 | Lịch nhận lãi | Mỗi ô ngày rộng 72, cao 82 điểm, cách ô kế tiếp 10 điểm. Chiều cao tăng theo chiều rộng và có thể tăng thêm để chứa chữ lớn. |

### Video ở 390 × 844 điểm

Ngày 17/12/2026, bản **0.6.0+7** đạt dung sai ±3 px ở 13 vị trí theo chiều dọc. Trong nhóm này, sai lệch lớn nhất ở mức khoảng 1,1 px. Các mốc được ước lượng thủ công từ video. Kết quả chỉ mô tả bố cục tại các mốc đó.

[Kiểm thử Flutter](../../test/training_test.dart) dùng khung 390 × 844 điểm, vùng an toàn 47 điểm trên và 34 điểm dưới, cỡ chữ mặc định. Quy đổi theo công thức `y video = y Flutter × 848 / 844` để so với khung 384 × 848. Tất cả số đo lấy từ cạnh trên. Các dòng có nhiều giá trị giữ nguyên thứ tự từ trên xuống.

| Mốc | Vị trí đo | Video, px | Flutter sau quy đổi, px |
|---|---|---:|---:|
| H0 · 2 giây | Tâm icon đầu, tâm icon mở bài | 101 · 499 | 101,6 · 499,7 |
| H0 | Tâm chữ tìm kiếm, mép trên dock | 714 · 742 | 714,5 · 741,0 |
| L1 · 7 giây | Tâm ba hàng chấm | 231 · 338 · 445 | 231,2 · 338,3 · 445,4 |
| B0 · 14 giây | Tâm nút ẩn số dư, tâm icon dịch vụ đầu tiên | 86 · 228 | 85,4 · 227,6 |
| T0 · 68 giây | Mép trên nút mở người nhận mới | 743 | 742,5 |
| T4 · 118 giây | Tâm nhãn đầu và cuối của thẻ xác nhận | 196 · 300 | 196,4 · 298,9 |
| T4 | Mép trên nút 次へ | 403 | 401,9 |

Để xem trực tiếp, mở [trang đối chiếu](doi-chieu.html) trong trình duyệt, chọn tệp `jp_bank.mp4` trên máy, chọn cảnh và bật **Chồng ảnh**. Ở mức 0% chỉ thấy video, 100% chỉ thấy Flutter. Giữa hai mức này, hai hình cùng hiện để kiểm tra khoảng cách, độ dày nét và vị trí. Ảnh Flutter giãn nhẹ theo hai trục do khung tham chiếu và khung thử khác tỷ lệ. Xem song song để kiểm tra tỷ lệ tự nhiên.

Chưa thể gán điểm phần trăm cho toàn bộ giao diện. Cần kiểm tra lại phông chữ Nhật, bóng, bàn phím, thanh trạng thái và độ mượt trên iPhone thật. Ngân hàng và dữ liệu trong bài tập là hư cấu. Home và Search có thêm [các điểm đo từ hai ảnh bổ sung](07-home-search.md).

## Đọc khung hình

Tọa độ dưới đây là **pixel trên bản video 384 × 848**, gốc trên trái. Đây là số đo khởi đầu, không đồng nhất pixel video với point iOS hay dp Android. Xem trong [bảng đối chiếu](doi-chieu.html) tại giây ghi ở cột đầu. Không dựng bằng ảnh chụp toàn màn có vùng bấm vô hình.

| Giây | Quan sát ước lượng | Cách dựng |
|---|---|---|
| 2 · H0 | Bốn tâm cột x ≈ 58, 148, 238, 327. Tâm hàng đầu y ≈ 101, bước hàng ≈ 99. Icon khoảng 65 × 65. Ô mục tiêu ở (238, 499). Viên tìm kiếm giữa y ≈ 714, dock từ y ≈ 742 | Nền tùy biến xanh lam và ngọc, lưới 4 cột có nhãn, dock mờ 4 mục. Hình nền vẽ bằng Flutter. Bộ icon theo ảnh Home mới, có điều chỉnh khoảng cách khi vùng an toàn phía trên lớn |
| 7 · L1 | Tâm x ≈ 88, 193, 298 và y ≈ 231, 338, 445. Chấm đường kính 16–17. Chân trắng từ y ≈ 743 | Vùng vẽ vuông, tính tâm theo kích thước thực. Vòng sáng và đường kết nối tách khỏi vùng nhận chạm |
| 14 · B0 | Tài khoản ở x ≈ 25, y ≈ 86. Số dư lớn ở y ≈ 145. Tâm lưới x ≈ 60, 148, 237, 325, bốn hàng kết thúc với 2 mục. Khối nền xám từ y ≈ 568 | Header ngắn, lưới không cuộn độc lập, nội dung bên dưới cuộn. Tab bắt đầu y ≈ 764, nút giữa đường kính khoảng 62 nhô lên trên |
| 18 và 23 · B1 | Header kết thúc y ≈ 99, thẻ chính x ≈ 17–370, y ≈ 116–422. Hàng tùy chọn khoảng 59 | Thẻ trắng góc bo, cột nhãn trái và giá trị phải. Header và thanh dưới đứng yên. Chú ý chuyển động khi kéo qua đáy |
| 32 và 40 · B2 | Dải tiêu đề nhóm cao khoảng 40. Icon tròn nền xám nhạt khoảng 58, bước cột 92 | Sliver theo nhóm, cho phép tiêu đề dài hai dòng |
| 48,25 và 54 · S1 | Dải kỳ xem và thứ tự cao khoảng 72, các hàng cao khoảng 141. Huy hiệu vào/ra khoảng 41. Tiền căn phải tại x ≈ 370 | Thanh kỳ ghim dưới khung × và ?. Lượng tiền đậm, 円 nhỏ cùng baseline, mã và số dư phụ ở dưới |
| 68 · T0 | Lề khối nhanh khoảng 25. Thanh thông tin xanh cao 34. Đường gạch dưới tab dài nửa màn. Nút ở x ≈ 17–370, y ≈ 743–789 | Khung cuộn trên thanh hành động có bóng mờ và safe area |
| 72 · T1 | Ô tìm x ≈ 25–361, y ≈ 194–234. Thẻ ngân hàng rộng khoảng 106, cách nhau 9, ba cột và ba hàng | Lưới linh hoạt, tiêu đề dài được xuống dòng. Tách chiều cao minh họa khỏi nhãn. Không ép hàng cuối khuất sau 戻る |
| 88 · T2 | Đường focus tại y ≈ 286. Gợi ý nằm ngay dưới. Bàn phím thay đổi chiều cao theo bộ gõ | Dùng TextField hệ thống, điều chỉnh cuộn theo viewInsets. Không vẽ lại gợi ý hoặc bàn phím |
| 94 và 122 · T3 | Ba chip cao ≈ 33. Ô tài khoản và nút viền cùng hàng. Nút dưới x ≈ 25–101 và 114–361, cao 46 | Tăng vùng nhận chạm, giữ chiều cao thị giác. Tách trạng thái bật nút tra tên và bật 次へ |
| 118 · T4 | Thẻ x ≈ 25–361, y ≈ 169–328. CTA y ≈ 403–449, 戻る ngay bên dưới | CTA ở thân trang, không dùng footer cố định của T3 |
| 126 và 134 · T5 | Thẻ nhận x ≈ 17–370. Số tiền căn phải. Khung số dư cao khoảng 57. Ghi chú sau trường ngày, tên gửi gạch chân | Tự cuộn khi focus và khôi phục sau khi đóng bàn phím. Nút cuối giữ được khi cỡ chữ tăng |
| 140 · T7 | Phần bị làm tối từ dưới header y ≈ 99. Bảng trắng từ y ≈ 537, cao khoảng 37% màn. Góc ≈ 20, tam giác ≈ 51 × 46, nút đóng y ≈ 769 | Bảng trượt từ đáy trong khung nghiệp vụ, cao theo văn bản, có thể cuộn khi cần. Nền là T0, không phải T5 |

Giữ tỷ lệ vị trí theo vùng nội dung sau khi trừ vùng an toàn và bàn phím. Lề chính có thể khởi đầu ở 16 và 24 logical px. Bố cục rộng dùng giới hạn chiều rộng, màn thấp cuộn. Ưu tiên không cắt tên, không chồng nút lên số tiền. Chỉ vẽ một status bar do hệ điều hành cấp. Vòng tròn AssistiveTouch, đồng hồ đỏ khi ghi màn hình, vạch Home, pin, sóng và bàn phím gợi ý trong clip đều ở ngoài giao diện cần dựng.

## Màu lấy mẫu

Đọc giá trị RGB từ khung giải mã trên máy, ưu tiên màu xuất hiện nhiều trong vùng phẳng. Chữ và nét nhỏ dùng trung vị vùng đậm, có sai số do nén, rìa khử răng cưa và chuyển đổi màu. Các mã này dùng để dựng thử, không phải bảng màu do ngân hàng công bố.

| Vai trò | Mã tham chiếu | Vùng kiểm tra |
|---|---|---|
| Nền thẻ và trang trắng | `#FFFFFF` | 14 s, 68 s |
| Nền nhóm | `#F5F5F5` | 14 s tại (12,580), 72 s trong ô tìm |
| Nút chính | `#308AFE` | 68 s tại (41,760) và 134 s bên trong CTA |
| Nút vô hiệu hóa | `#EAEAEA` | 94 s tại (153,752) |
| Nền chú ý | `#E1F0FE` | 108 s, vùng quanh thông báo tra tên |
| Chữ số dư | `#202020` | 14 s, nét đậm trong cụm số |
| Chấm đăng nhập | `#858585` | 7 s tại (88,231) |
| Nút tròn giữa | `#525C75` | 14 s, nền đậm ở giữa thanh dưới |
| Tiền ra / tiền vào | `#FC5153` / `#1F4C9F` | 48,25 s, hai huy hiệu đỏ và xanh |
| Cảnh báo | `#F19C61` | 140 s, nét tam giác. Độ chắc chắn thấp hơn mảng nền |
| Lớp làm tối | Đen khoảng 64% | Nền trắng thành xấp xỉ `#5B5B5B` ở 140 s |

Khi so trung vị từng kênh màu trong ô 3 × 3 px, video và ảnh Flutter trùng nhau ở chấm (88,231), nền (12,580), dải xanh (36,282) và nút (45,760). Dải xanh ở T0 là `#E0EEFD`. Nền nút tròn giữa ở (177,785) có màu `#555B77` trong video và `#545C76` trong ảnh Flutter. Nén video và làm mịn nét có thể thay đổi giá trị từng điểm.

Tách màu nút khỏi màu liên kết. Kiểm tương phản chữ trên thiết bị thật, ưu tiên tăng tương phản nếu chữ xanh nhỏ hoặc chữ trắng khó đọc. Dùng cả nhãn 入金 / 出金 cho chiều tiền.

## Font, biểu tượng và chuyển động

| Hạng mục | Hướng thực hiện | Cần người dùng cung cấp |
|---|---|---|
| Tiếng Nhật trên iOS | Thử font hệ thống với locale ja-JP, so kiểu chữ Nhật hệ thống và chữ số Latin với mẫu. SF và Hiragino là các ứng viên để đối chiếu, không kết luận từ video. Không chép tệp font hệ thống sang Android. [Thông tin font Apple](https://developer.apple.com/fonts/) | Ảnh gốc cùng cỡ chữ nếu cần xác nhận sát hơn |
| Tiếng Nhật trên Android | Dùng [Noto Sans JP](https://github.com/google/fonts/blob/main/ofl/notosansjp/METADATA.pb) đóng gói cục bộ, kiểm các độ đậm 400/500/700 và đính kèm [SIL OFL 1.1](https://github.com/google/fonts/blob/main/ofl/notosansjp/OFL.txt). Thử cùng font trên iPhone nếu ưu tiên đồng nhất | Không cần tải font thủ công nếu chấp nhận phương án này |
| Bảng điều khiển tiếng Việt | Font hệ thống hoặc Be Vietnam Pro sẵn trong dự án sau khi xác nhận giấy phép phân phối. Không dựa riêng vào BeVietnamPro và Satoshi cho kana và kanji | Xác nhận nếu công ty có quy định font |
| Icon hành động | Tự vẽ nét SVG hai tông hoặc dùng [Lucide](https://lucide.dev/license) làm cơ sở, giữ thông báo giấy phép tương ứng. Tạo nhóm Home, lưới, tài khoản, mắt, sao chép, chuông, chuyển, ATM, lịch sử, cờ trợ giúp, đóng, cảnh báo, quay lại, tìm kiếm và nhóm trang trí | Không cần chuẩn bị từng icon chức năng thông dụng |
| Nhận diện và nền | Tự thiết kế icon đào tạo 1024², splash, bản adaptive cho Android, 9 dấu hiệu ngân hàng mẫu, nền hình học và icon trang trí. Tái sử dụng vector giữa Home và T1 | Nếu cần nhận diện thật, cung cấp bản gốc SVG/PDF/PNG và quyền sử dụng. Không tự lấy logo từ app hay cắt ảnh có dữ liệu thật |

### Bộ hình trong bản 0.6.0

Thư mục [assets/icons](../../assets/icons) có **113 tệp SVG**. Flutter đọc `.vec` trên thiết bị. Hệ điều hành dùng từng kích thước PNG dựng từ `app_training.svg`. Khi thay hình này, chạy thêm `swift tool/draw_app_icon.swift` trên macOS và giữ các thay đổi trong AppIcon và mipmap. Logo nhỏ bên cạnh tên chi nhánh dùng `training.svg` với lề riêng.

| Nhóm | Số tệp | Cách nhận biết |
|---|---:|---|
| Lưới ứng dụng và dock | 34 | Tiền tố `app_`, khung 64 × 64. Hai bố cục sử dụng 27 hình vector khác nhau. Xem [18 PNG và nguồn gốc](07-home-search.md) |
| Tổng quan và danh mục | 23 | Tiền tố `svc_`, khung 32 × 32. Dùng chung giữa Home và Tất cả |
| Ngân hàng và biểu tượng đào tạo | 9 | `training.svg` và các tệp `bank_*`. Dùng cùng mã vị trí sau khi lọc tìm kiếm |
| Logo trong danh sách ngân hàng tham chiếu | 8 | `wordmark_*` có khung 80 × 44. Chữ phụ dùng đường nét từ [Noto Sans JP](../../assets/fonts/OFL.txt). Biểu tượng đầu tiên dùng `training.svg` |
| Điều hướng và chức năng | 39 | Thanh dưới, chuông, tài khoản, trợ giúp, lịch, sắp xếp, thông tin, cảnh báo, thao tác chuyển khoản, cờ và dấu kiểm |

Trên Mac thứ hai, đồng bộ `assets/launcher`, `assets/icons` và `assets/compiled_icons` qua Git. App đọc bản vector đã biên dịch sẵn. Khi sửa SVG, chạy lần lượt từ thư mục gốc dự án, giữ các thay đổi của cả hai thư mục trong cùng commit.

```sh
./tool/flutterw pub get
.fvm/flutter_sdk/bin/dart tool/compile_icons.dart
.fvm/flutter_sdk/bin/dart tool/compile_icons.dart --check
./tool/flutterw test --dart-define=WRITE_PREVIEWS=true test/training_test.dart
```

Trình biên dịch xử lý tuần tự trong một tiến trình Dart. Nếu xóa một SVG, xóa cả tệp `.vec` trùng tên. Lệnh `--check` phát hiện tệp thiếu, khác nội dung hoặc còn dư. Widget test kiểm tra việc giải mã và kích thước của từng hình.

**Bố cục và chữ.** Trên iOS dùng phông hệ thống với Hiragino Sans cho tiếng Nhật. Android dùng Noto Sans JP với độ đậm theo từng kiểu chữ. Dùng 4 cột ở kích thước mặc định. Khi tăng cỡ chữ, lưới dịch vụ có thể giảm còn 3 hoặc 2 cột. Danh mục ngân hàng dùng 1–3 cột. Khi thiếu chiều ngang, số tài khoản nằm trên dòng riêng. Thanh công cụ ở luồng sao kê và chuyển khoản cao 44 điểm, cộng đường phân cách 1 điểm. Khi vùng an toàn trên từ 40 đến 52 điểm, app thêm tối đa 8 điểm để căn tiêu đề. Với Dynamic Island, dùng trực tiếp khoảng cách do hệ điều hành cung cấp. Nút giữa rộng 60 điểm. Nhãn ứng dụng khoảng 10–12 điểm, nhãn dịch vụ mặc định 10,25, tiêu đề nghiệp vụ khoảng 18, số tiền 28–30. Đo lại trên iPhone vì bộ chữ và thước đo phông của hệ điều hành có thể khác Android.

**Chuyển động.** Cửa sổ mở từ vị trí chạm trong 275 ms. Màn mở đầu kéo dài khoảng 1.150 ms tính từ lúc trang được tạo. Năm chấm có đường kính từ 6 tới 16 điểm. Chấm lớn nhất dịch một vị trí mỗi 300 ms, cả chu kỳ kéo dài 1.500 ms.

| Thao tác | Thời lượng cài trong Flutter |
|---|---|
| Hoàn thành hoặc bỏ qua bài vẽ | 570 ms trên màn vẽ rồi 1.210 ms trên tổng quan. Trong lúc chờ, số dư tạm hiển thị 0円, các ô thông tin để trống, các nút bên dưới không nhận chạm. Dữ liệu đã lưu xuất hiện khi lớp mờ bắt đầu tan |
| Mở sao kê, mở chuyển khoản | 1.800 ms và 1.900 ms, gồm lớp mờ, khung trượt từ dưới lên và nội dung hiện dần |
| Tra tên đúng trong kịch bản | 500 ms trước khi chuyển sang thẻ kiểm tra |
| Bấm xác nhận cuối | Chờ 1.000 ms nếu chọn người cũ hoặc 460 ms với người mới, sau đó trượt bảng hạn chế lên trong 320 ms |

Đóng sao kê hoặc chuyển khoản từ Home dùng 1.780 ms cho hiệu ứng trượt xuống, khoảng nghỉ và một lượt chờ trên Home. Các thời lượng này được chọn sau khi xem chậm video. Tốc độ khung hình trên thiết bị cần đo riêng. Khi bật Giảm chuyển động, app bỏ phần chuyển động và thời gian chờ mô phỏng.

## Cách nghiệm thu mục tiêu trên 95%

1. Dựng thử **B0, T3 và T7** trước. So trên một máy có model, kích thước, phiên bản hệ điều hành, cỡ chữ và ngôn ngữ đã ghi lại. Dùng ảnh đã ẩn dữ liệu hoặc so cạnh nhau với video cục bộ. Quy đổi vùng nội dung so sánh về cùng chiều rộng 384 px, không kéo giãn độc lập hai trục.
2. Chốt 12 trạng thái để đánh giá phần ngân hàng gồm L1, B0, B1, B2, S1, T0, T1, T2 có kết quả, T3 trước và sau khi tra, T5 có tiền và T7. T4 cùng các trạng thái chờ phải qua kiểm thử luồng riêng. H0, H1 và C0 có nghiệm thu độc lập. Báo riêng từng nền tảng.
3. Mỗi dòng tiêu chí bên dưới tính `điểm tối đa × số phép so đạt / số phép so đã chốt`. Trước khi dựng, QA đánh dấu vùng, điểm neo và trạng thái tương ứng. Mỗi màn có trọng số bằng nhau trong từng nhóm áp dụng. Không tính phần chưa kiểm là đạt. So thứ tự và hình học của hình hiệu dù nội dung dùng hình riêng.
4. Lưu bảng kết quả gồm máy, mã màn, mốc video, phép đo, kỳ vọng, thực tế, sai lệch và người duyệt. **Đạt khi tổng trên 95/100** theo thang này, không màn chính nào dưới 90% các tiêu chí áp dụng và toàn bộ ca bắt buộc đều qua. Đây là điểm nghiệm thu dự án, không phải tỷ lệ pixel giống hệt.

| Nhóm | Điểm tối đa | Phép so đạt |
|---|---:|---|
| Bố cục | 35 | Tối thiểu 5 điểm neo/màn gồm tiêu đề, lề, khối chính, vị trí CTA hoặc tab, hàng dữ liệu. Tâm hoặc cạnh lệch ≤ 4 px quy đổi, kích thước khối lệch ≤ 5% |
| Chữ và số | 20 | So baseline lệch ≤ 2 px, chiều rộng chuỗi tĩnh lệch ≤ 5%, đúng số dòng, độ đậm và đơn vị. Với dữ liệu khác nhau so định dạng và căn lề |
| Màu và nét | 15 | Chênh từng kênh RGB ≤ 8 ở vùng phẳng. Icon cùng chức năng, kích thước lệch ≤ 3 px, độ dày nét và góc được duyệt |
| Thao tác và trạng thái | 20 | Chạm, quay lại, cuộn, ghim, thứ tự xác nhận, nút khóa/mở, bàn phím không che và kết quả đúng với bảng hành vi |
| Chuyển động | 10 | Đúng hướng, đúng lớp nền, thời lượng lệch ≤ 100 ms so với mốc chuyển đã duyệt, không nháy hoặc lặp lớp chờ |

Loại khỏi phép so ảnh phần hệ điều hành, dữ liệu nhận diện và hình hiệu thay thế. Không loại toàn thẻ hay toàn màn chỉ vì có một trường động. Sau khi duyệt, lưu ảnh chuẩn **của bản demo bằng dữ liệu giả** cho golden test Flutter. So khớp với golden chỉ phát hiện hồi quy sau này, không chứng minh độ giống video ban đầu.
