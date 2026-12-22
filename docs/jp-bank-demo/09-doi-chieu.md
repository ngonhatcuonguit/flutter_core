# Đối chiếu nội dung ngân hàng

[Ảnh Flutter](previews/README.md) · [Chỉnh tài khoản](02-du-lieu-local.md) · [Màn hình chính](07-home-search.md)

Các số dưới đây theo 27 ảnh từ IMG_0002 đến IMG_0028 trong [thư mục tham chiếu](https://drive.google.com/drive/folders/1tLMQyAQx28m0vYuCj7juatyUcfFzSnd8). Liên kết ở cột trái mở ảnh do Flutter kết xuất với dữ liệu thực hành. Bảng ghi các nhãn và trạng thái đã đối chiếu bằng mắt. Chưa có phép so từng điểm ảnh trên thiết bị thật.

| Ảnh Flutter | Nội dung đối chiếu | Cách tái hiện |
|---|---|---|
| [02](previews/ref/02-splash.png) · [03](previews/ref/03-login.png) | Logo, năm chấm, ログイン, 登録したパターンを描いてください, パターン再登録 | Mở biểu tượng trên Home hoặc từ App Store. Bản demo giữ dòng nhắc dùng mẫu giả bên dưới lưới. |
| [04](previews/ref/04-home-loading.png) · [05](previews/ref/05-home.png) · [06](previews/ref/06-home-scroll.png) | 円普通預金, 各種残高, 預金革命, 金利, PayPayポイント, 設定する, これまでの獲得額, 今月の無料特典, 他行振込, ATM入金, ATM出金, 取引明細 | Mẫu tài khoản trống hiển thị nút thiết lập điểm và lịch sử trống. Có điểm sẽ hiển thị số điểm. |
| [07](previews/ref/07-campaign.png) · [08](previews/ref/08-feed.png) | おすすめ, お知らせ, もっと見る, tên ưu đãi và tiêu đề tin | Cuộn Home. Bản mẫu trống dùng ngày hiển thị theo ảnh. Nội dung tin vẫn chỉnh được. |
| [09](previews/ref/09-all.png) · [10](previews/ref/10-all-middle.png) · [11](previews/ref/11-all-end.png) | すべて, 取引, 資産運用, ローン, おトク情報, その他, 関連アプリ | Chọn tab thứ hai rồi cuộn. Kiểm tra cả ペイジー, URL入金 và Welcome Page. |
| [12](previews/ref/12-account.png) · [13](previews/ref/13-account-scroll.png) · [14](previews/ref/14-account-end.png) | アカウント, 銀行コード, 支店名 (店番号), 口座番号, 前回ログイン日時, 口座管理, 設定, サポート, このアプリについて | Tab cuối. Họ tên, chi nhánh, mã, số tài khoản, thời gian và phiên bản dùng cấu hình nội bộ. |
| [15](previews/ref/15-savings-loading.png) · [16](previews/ref/16-savings.png) · [17](previews/ref/17-savings-return.png) | 預金革命, 利息シミュレーター, 獲得履歴, ステップアップ円預金, 条件達成で金利アップ | Mở từ Home, kiểm tra các bậc và thẻ điểm. |
| [18](previews/ref/18-savings-middle.png) · [19](previews/ref/19-savings-end.png) | ドル＆円2%預金, 外貨預金口座を開設, 米ドルを預け入れ, 金利・ポイントが適用される残高, 今月・来月の付与スケジュール | Cuộn đến cụm hai lá cờ, rồi đến lịch ngày 1, 8, 15, 20. Tỷ lệ các ô theo khung 72 × 82 điểm. |
| [20](previews/ref/20-procedures.png) · [21](previews/ref/21-procedures-end.png) | お手続き, カード・トークン, 再発行, キャッシュカードトークン, 口座自動振替, お客さま情報 | Giữ dấu giữa trong tiêu đề nhóm, bỏ dấu giữa trong dòng mô tả tái cấp. |
| [22](previews/ref/22-limits.png) | 限度額変更, Visaデビット利用限度額変更, 振込限度額変更, ATM出金限度額変更 | Mở từ アカウント. |
| [23](previews/ref/23-transfer-loading.png) · [24](previews/ref/24-empty-transfer.png) | 振り込み, 振込明細, 振込限度額, 予約取消, 振込先の削除, 新しい振込先 | Mở chuyển khoản với lịch sử trống để xem khung chờ và thanh tác vụ. |
| [25](previews/ref/25-banks.png) · [26](previews/ref/26-banks-scroll.png) | 金融機関名で検索, 主な金融機関, chín tên và logo, 戻る | Mở danh mục rồi cuộn hết. Trên khung 375 × 667, mỗi ô rộng khoảng 103,7 điểm. Hai hàng đầu cao 109 điểm và hàng cuối cao 124 điểm. |
| [27](previews/ref/27-branches.png) · [28](previews/ref/28-branches-keyboard.png) | 金融機関名, 支店名または支店番号で検索, 戻る, 完了 | Chọn GMOあおぞらネット銀行. Tên hiển thị hai dòng trong lưới, một dòng trên thẻ chi tiết ở kích thước chuẩn. Ảnh 28 chỉ chụp phần Flutter phía trên bàn phím. |

## Dữ liệu và nhãn riêng của bản thực hành

- Tên dưới biểu tượng mặc định là **PayPay銀行 デモ**. Tên đã tự đặt được giữ lại. Logo và chấm chuyển tiếp theo [video mở ứng dụng](https://drive.google.com/file/d/1A754G6CAuWzzN6SeqbDg8gNbJC6Jx2sW/view). Tên ngoài màn hình thiết bị vẫn là **振込デモ**.
- Cài mới dùng chín tên ngân hàng theo [ảnh 26](https://drive.google.com/file/d/1XT8WGDvRh8W0Z0nAKguKNWoErSmE4KCR/view). Với cấu hình cũ, chọn **デモ設定 → 金融機関・支店 → 見本の銀行名とロゴを使う → 反映 → 保存して開始** để đổi riêng tên và logo. Dữ liệu chi nhánh và số tài khoản vẫn là dữ liệu thực hành.
- Nhấn giữ biểu tượng ngân hàng, chọn **デモ設定 → 口座と残高**. Sửa **口座名義** và **練習用の口座番号** rồi lưu bằng **保存して開始**. Số tài khoản có bảy chữ số. Ví dụ nhập `００００９８７` sẽ lưu `0000987` và giữ các số 0 khi mở lại.
- Muốn thử trạng thái 0円 như ảnh, chuyển cấu hình sang tiếng Việt rồi chọn **Dùng mẫu tài khoản trống như ảnh**. Thao tác này thay số dư, giao dịch, lịch sử, ưu đãi và tin tức trong bản nháp. Xem trước khi lưu. Không cần dùng mẫu này để sửa riêng tên hoặc số tài khoản.
- Không đưa tên, số tài khoản, mẫu mở khoá hay ảnh riêng tư từ Drive vào gói ứng dụng. Các thông báo nghiệp vụ, số liệu và phiên bản là nội dung minh hoạ. Màn hình ngoài phạm vi ảnh và các thao tác hệ thống chưa được đối chiếu đầy đủ.
