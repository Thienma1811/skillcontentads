---
name: gads-multi-account-waterfall-scale
description: Kiến trúc vận hành và scale nhiều tài khoản Google Ads cùng 1 domain theo mô hình Tam Giác Thác Nước (3-Account Waterfall), tách Ad Group kế thừa máy học 400+ đơn bằng Exact Cross-Negatives, gắn 4 Sitelinks không reset RSA, xử lý khẩn cấp cạn ngân sách giờ vàng theo múi giờ gốc tài khoản, và kiểm chứng từ khóa mới bằng Micro-Gate 5-Click. Kích hoạt NGAY khi user chạy hoặc tối ưu nhiều tài khoản Google Ads, muốn tăng mạnh số đơn mà vẫn giữ CPC/CPA rẻ, muốn tách nhóm quảng cáo mới, thêm Sitelinks/RSA2, hỏi về giờ chỉnh camp an toàn, hoặc gặp sự cố cạn ngân sách / tụt hiển thị đột ngột giữa giờ vàng.
---

# Multi-Account Waterfall & Golden-Hour Ops

Skill này chuẩn hóa quy trình scale đa tài khoản Google Search Ads trên cùng một domain bán hàng mà không tự đạp giá lẫn nhau, không làm mất máy học `400+` đơn, và xử lý sự cố ngân sách giữa giờ vàng đúng theo múi giờ gốc của từng tài khoản.

> Chi tiết công thức tính toán, bảng quy đổi múi giờ, runbook xử lý sự cố và case study thực chứng ẩn danh xem tại: [waterfall-tactics-and-golden-hour-ops.md](references/waterfall-tactics-and-golden-hour-ops.md).

## Khi nào kích hoạt Skill này

- Chạy `2–3+` tài khoản Google Ads trỏ về cùng một domain hoặc cùng bộ sản phẩm.
- Muốn tách một cụm từ khóa thắng lớn hoặc ngách mới ra Ad Group riêng mà **không làm mất máy học** của chiến dịch đang chạy ngon.
- Muốn tăng diện tích hiển thị mobile bằng **Sitelink Assets** hoặc thử nghiệm mẫu quảng cáo mới (**RSA2**) mà **không đẩy mẫu RSA1 đang thắng vào `Under review`**.
- Tài khoản bỗng dưng mất hiển thị / chậm đơn giữa đêm VN (`20:00 – 06:00 GMT+7`) dù ngân sách ngày tưởng như vẫn còn hoặc mới tăng nhẹ.
- Muốn test từ khóa mới an toàn với ngân sách thử sai gần bằng `0`.

## Bản đồ quyết định nhanh (`Quick Action Matrix`)

| Tình huống gặp phải | Hành động chuẩn | Quy tắc không được vi phạm |
|---|---|---|
| Chạy 3 TK cùng domain bị đắt CPA | Phân tầng **Tam Giác Thác Nước** (`Mũi 1 – Mũi 2 – Mũi 3`) | Cấm để cả 3 TK đánh trùng `90%` từ khóa ở cùng mức `tCPA` cao |
| Muốn tách cụm từ khóa hot ra riêng | Tạo **Ad Group 2 trong Camp đang thắng** + `Exact Cross-Negative` | Cấm lập Camp mới mất máy học; cấm phủ định `Phrase/Broad` ở Camp/AG1 |
| Muốn tăng CTR & ép đối thủ xuống | Gắn **4 Sitelinks** (`4` URL/`#anchor` khác nhau) + tạo **RSA2** song song | Cấm sửa ruột **RSA1** đang thắng (`CTR > 20%`) để tránh `Under review` |
| Cạn tiền / đứng hình giữa giờ vàng | Tính **Sweet-Spot Budget** theo **TZ gốc của TK**, nâng **1 lần** | Cấm nhích nhỏ giọt liên tục; phải **khóa tay `15–30 phút`** chờ mở van |
| Muốn sửa cấu trúc / thêm keyword mới | Làm trong khung **`12:00 – 16:00 GMT+7`** + bật `[Exact]` test `5-Click` | Cấm sửa cấu trúc giữa giờ vàng; chạm `1.0x tCPA` với `0` đơn là cắt |

---

## 1. Quy luật `Single-Display-URL` & Kiến trúc Tam Giác 3 Tài Khoản

### Bản chất đấu giá khi nhiều tài khoản dùng chung domain

Google Ads áp dụng cơ chế chống hiển thị trùng lặp theo **Display URL domain** (*Unfair Advantage / Double-Serving Policy*):
- Trong **1 phiên tìm kiếm**, dù bạn có `3` hay `5` tài khoản cùng nhắm vào một từ khóa trỏ về cùng domain gốc, **chỉ duy nhất 1 đại diện có `Ad Rank` nội bộ cao nhất** (`Bid × Quality Score × Asset Impact`) được phép bước ra đấu giá bên ngoài trên SERP.
- Các tài khoản còn lại bị Google loại ngay ở vòng lọc nội bộ trước khi chạm tới đối thủ bên ngoài.

**Sai lầm chí mạng (`Self-Cannibalization`):** Nếu cả 3 tài khoản đánh trùng `90%` bộ từ khóa với cùng mức bid / `tCPA` cao ngang nhau:
1. Tài khoản mạnh nhất (lịch sử `400+` đơn, Quality Score cao, trần ngân sách lớn) sẽ hút trọn mọi phiên đấu giá ngon.
2. Các tài khoản yếu hơn bị đẩy dạt sang các phiên đấu giá "xương xẩu" (CPC bị đẩy cao, ý định mua thấp, ít đơn).
3. Tổng CPA toàn hệ thống phình to vô ích dù tổng chi tiêu tăng lên.

### Phân vai Tam Giác Thác Nước (`3-Account Waterfall Architecture`)

| Vai trò & Mã tài khoản (Ẩn danh) | Chiến lược Bid | Phạm vi Từ khóa | Nhiệm vụ chiến lược & Cơ chế đỡ sóng |
|---|---|---|---|
| **Mũi 1 — Chủ Công Giờ Vàng**<br>`Account_Primary_US_PST` | `tCPA` chuẩn theo dữ liệu máy học `400+` đơn | Bộ từ khóa **Vua** chuyển đổi cao nhất + nhóm hớt trực diện đối thủ lớn ở các phiên tín hiệu mua cao nhất | Cày sản lượng đơn chủ lực giờ vàng; gánh những phiên đấu giá cạnh tranh khốc liệt nhất một cách có lãi. |
| **Mũi 2 — Lưới Đáy Giá Rẻ**<br>`Account_Floor_HKT` | `Max CPC Cap` chặt **hoặc** `tCPA` thấp hơn Mũi 1 `15–20%` | Bộ từ khóa cốt lõi trùng có kiểm soát nhưng bid thấp tầng đáy | Không đua giá đỉnh với Mũi 1; chuyên vợt phiên đấu giá mềm (**CPA rẻ hơn `25–35%`**) và **tự động tràn lên đỡ trọn sóng đơn trong `10–20 phút`** ngay khi Mũi 1 chạm trần ngân sách hoặc chuyển nhịp pacing. |
| **Mũi 3 — Đánh Ngách Mở Rộng**<br>`Account_Expansion_AST` | `Max Clicks` có trần hoặc `tCPA` riêng cho ngách | **Disjoint Keyword Ponds** (tách rời 100% khỏi Mũi 1 & 2): `+ amazon`, tên creator viral, thông số vật lý sản phẩm, đối tượng ngách (`homeschool`, `gift for ...`) | "Một mình một chợ", không đụng độ Display-URL với Mũi 1 & 2 → CPC rẻ, mở rộng thêm **`+20–30%` đơn ròng mới**. |

### Nguyên tắc vận hành & chống tự dẫm chân

1. **Tách tầng giá dứt khoát:** Không bao giờ cho Mũi 2 và Mũi 3 chạy cùng mức `tCPA` với Mũi 1 trên cùng bộ từ khóa.
2. **Giữ vai trò Lưới Đáy cho Mũi 2:** Giữ `tCPA` của `Account_Floor_HKT` thấp hơn `Account_Primary_US_PST` đúng `15–20%` (hoặc khóa `Max CPC Cap` chặt). Khi Mũi 1 chạm trần ngân sách hoặc reset ngày, Ad Rank của Mũi 1 tụt xuống `0`, Mũi 2 tự động thắng vòng nội bộ trong `10–20 phút` để giữ nguyên vị trí SERP.
3. **Giữ ao riêng tuyệt đối cho Mũi 3:** Mọi từ khóa lõi của Mũi 1 đều bị loại khỏi `Account_Expansion_AST`. Nếu một từ khóa ngách trên Mũi 3 chứng minh được sản lượng cực lớn cần scale ở bid cao, cân nhắc nhân bản lên Mũi 1 (kèm phủ định ngược tại Mũi 3 nếu chuyển giao hoàn toàn).
4. **Kiểm toán tuần:** So sánh `Avg. CPC` giữa Mũi 1 và Mũi 2 trên nhóm từ khóa giao nhau; nếu Mũi 2 có CPC đạt `>= 90%` Mũi 1 → hạ ngay `tCPA`/`Max CPC` Mũi 2 xuống thêm `15%`.
5. **Tắt Search Partners khi cần siết biên độ:** Nếu Mũi 2 hoặc Mũi 3 có dấu hiệu kéo traffic rác hoặc CPA vọt bất thường, ưu tiên tắt *Search Partners* trước khi hạ mạnh ngân sách.

### Khi nào KHÔNG nên thêm tài khoản thứ 2 hoặc thứ 3?

- Tài khoản Mũi 1 chưa vượt qua mốc **`50–100` conversions** hoặc vẫn đang trong pha `Maximize Clicks` / máy học chưa ổn định.
- Ngân sách ngày của Mũi 1 còn dư lớn (chưa bao giờ chạm trần hoặc `Limited by budget` trong khung giờ vàng Mỹ).
- Chưa có hệ thống đối chiếu đơn thật theo từng tài khoản (dễ dẫn tới cộng nhầm đơn hoặc tự đẩy CPC khi hai tài khoản cùng bid trên một phiên tìm kiếm).

---

## 2. Tách Nhóm Quảng Cáo Kế thừa Máy Học (`In-Campaign AdGroup Split`)

### Tại sao tách Ad Group trong Chiến dịch đang thắng vượt trội hơn tạo Chiến dịch mới?

Khi phát hiện một cụm từ khóa có tỷ lệ chuyển đổi vượt trội hoặc cần mẫu RSA thiết kế riêng, luôn **tạo Ad Group 2 ngay bên trong Chiến dịch đang thắng** thay vì lập Chiến dịch mới:
1. **Hưởng ngay `100%` máy học cấp Chiến dịch (`400+` đơn):** Thuật toán Smart Bidding đã hiểu rõ chân dung người mua, khung giờ vàng, thiết bị và độ co giãn giá thầu.
2. **0 Cold-Start:** Không mất `3–7` ngày học lại từ đầu, không bị sốc CPC ngày đầu.
3. **An toàn tài khoản:** Không kích hoạt làn sóng bot rà soát tự động vốn hay xảy ra khi dựng chiến dịch mới kèm từ khóa nhạy cảm hoặc ngân sách lớn.

### Quy tắc `Exact Cross-Negative` (Phân luồng lưu lượng không mất đuôi dài)

Để chuyển `100%` traffic của bộ từ khóa mục tiêu sang **Ad Group 2** mà **không làm nghẽn traffic biến thể dài** của **Ad Group 1**:

1. **Tạo Ad Group 2 trong Chiến dịch đang thắng:** Đưa các từ khóa mục tiêu vào Ad Group 2 ở dạng **`[Exact Match]`**, kèm 1 mẫu RSA viết sát nhất với cụm đó và URL/`#anchor` tối ưu nhất.
2. **Gắn phủ định 1 chiều vào Ad Group 1:** Lấy chính danh sách từ khóa của Ad Group 2, dán làm **Từ khóa phủ định dạng `[Exact Match]` ở cấp Nhóm Quảng Cáo 1** (`Ad Group 1 Negatives`).
3. **TUYỆT ĐỐI CẤM phủ định `"Phrase Match"` hoặc `Broad Match`:**
   - Không gắn Phrase/Broad Negative ở **cấp Chiến dịch** (sẽ giết luôn cả Ad Group 2).
   - Không gắn Phrase/Broad Negative ở **cấp Ad Group 1** (sẽ chặn nhầm toàn bộ truy vấn biến thể đuôi dài mà Ad Group 2 chưa khai báo).
   - Chỉ `[Exact Cross-Negative]` ở cấp Ad Group 1 mới bảo đảm **0% mất traffic biến thể dài ở Nhóm 1**, đồng thời ép `100%` truy vấn mục tiêu chảy thẳng về Nhóm 2.
4. **Phủ định 2 chiều có điều kiện:** Chỉ gắn ngược `[Exact]` của Nhóm 1 vào **Ad Group 2 Negatives** nếu Nhóm 2 có chạy thêm `"Phrase Match"` và có nguy cơ ăn lẹm từ khóa Vua của Nhóm 1.
5. **Giữ nguyên `tCPA` cấp Chiến dịch:** Không điều chỉnh `tCPA` hoặc ngân sách đột ngột trong `24–48 giờ` đầu sau khi tách nhóm.

---

## 3. Tối ưu RSA `Excellent` & Thành phần Mở rộng (`Sitelinks` vs `RSA Edit`)

Phân biệt ranh giới sống còn giữa thao tác **gắn ngoài** và thao tác **sửa ruột** mẫu quảng cáo:

| Thao tác | Tác động lên RSA đang chạy | Quy tắc thực chiến bắt buộc |
|---|---|---|
| **Thêm `4 Sitelink Assets`** (cấp Chiến dịch hoặc Ad Group) | Thành phần gắn ngoài → **KHÔNG reset, KHÔNG đẩy RSA vào duyệt lại** | Gắn đủ **4 Sitelinks trỏ 4 URL hoặc 4 `#anchor` nội dung khác nhau** kèm mô tả đầy đủ 2 dòng để nhân đôi diện tích chiếm màn hình mobile, đè đối thủ tụt xuống dưới. |
| **Sửa tiêu đề / mô tả bên trong RSA đang chạy** | **Đẩy ngay RSA đó về `Under review`**, đứt mạch phân phối | Khi **RSA1 đang thắng lớn (`CTR > 20%`, `Ad Strength: Excellent`)**, **TUYỆT ĐỐI KHÔNG sửa đè RSA1**. Luôn tạo mới **RSA2 chạy A/B song song** trong cùng Ad Group để RSA1 tiếp tục ra đơn không gián đoạn. |

### Chuẩn cấu trúc 4 Sitelinks tối đa hóa diện tích Mobile

Mỗi Sitelink bắt buộc trỏ về một đích nội dung riêng (URL riêng hoặc `#anchor` khác nhau trên landing page) để Google chấp nhận hiển thị đủ bộ `4` link:
- **Sitelink 1:** Ưu đãi combo / gói tiết kiệm (`.../product#bundles`) — Headline `<= 25` ký tự + 2 dòng Description.
- **Sitelink 2:** Đánh giá thực tế từ khách hàng (`.../product#reviews`) — tăng độ tin cậy ngay trên SERP.
- **Sitelink 3:** Chi tiết bên trong sản phẩm (`.../product#whats-inside`) — trả lời trước thắc mắc của người mua.
- **Sitelink 4:** Chính sách giao nhanh & bảo hành (`.../product#shipping-faq`) — giảm rào cản ra quyết định.

### Quy tắc A/B giữa `RSA1` và `RSA2`

- Giữ nguyên **RSA1** ở trạng thái `Enabled` suốt quá trình test.
- Thiết kế **RSA2** đủ `15` tiêu đề + `4` mô tả để đạt `Ad Strength: Excellent`, kiểm tra kỹ không chứa từ khóa trademark bị cấm.
- Chỉ xem xét tắt RSA1 khi RSA2 chứng minh được `CTR` và `CPA thật` tốt hơn sau ít nhất `50–100` clicks hoặc `7` ngày chạy ổn định.

---

## 4. Cấp cứu Cạn Ngân Sách Giữa Giờ Vàng (`Sweet-Spot Unthrottling`)

### Bẫy lệch múi giờ ngân sách ngày (`Account Timezone Trap`)

Ngân sách ngày của Google Ads **KHÔNG tính theo giờ Việt Nam (`GMT+7`)** và cũng **KHÔNG tính theo giờ Shopify** nếu khác múi giờ cài đặt của từng CID:
- Ví dụ: `Account_Primary_US_PST` (`PST UTC-8`) chỉ kết thúc ngày tính tiền lúc **`15:00` chiều `GMT+7` hôm sau** (`14:00` vào mùa hè `PDT`).
- Lúc **`03:00` sáng `GMT+7`** mới là **`12:00` trưa `PST`** — trước mắt vẫn còn **`~11.5 – 12` tiếng cao điểm mua sắm Mỹ**!
- Nếu lúc `03:00` sáng `GMT+7` tài khoản đã tiêu `$793` trên ngân sách `$700/ngày`, Google đã bóp hoặc khóa van hiển thị. Nếu chỉ nhích nhẹ `$700 -> $800`, số room còn lại chỉ là `$7` — tài khoản tiếp tục chết nghẹt suốt `11.5` tiếng Mỹ còn lại!

### Công thức nâng ngân sách "Điểm Ngọt" & Khóa tay chờ mở van

$$\text{Ngân sách ngày mới} = \text{Tiền đã tiêu theo ngày TK} + \left(\text{Số giờ cao điểm còn lại} \times \text{Tốc độ tiêu chuẩn/giờ}\right)$$

**Quy trình cấp cứu 3 bước:**
1. **Đọc đúng `Cost Today` theo múi giờ gốc của CID đó** (ví dụ `PST`, `AST`, `HKT`) và tính chính xác số giờ cao điểm Mỹ còn lại tới giờ reset.
2. **Nâng dứt khoát 1 lần duy nhất** lên mức Điểm Ngọt (ví dụ từ **`$700 -> $1,100`** khi đã tiêu `$793`, mở thêm **`+$307` room** thực tế).
3. **Khóa tay chờ `15–30 phút` (`Ad Pacer Unthrottling Delay`):** Tuyệt đối không chỉnh đi chỉnh lại nhiều lần trong `15` phút đầu (làm Google reset bộ đếm pacing). Trong lúc chờ Mũi 1 mở van, **Mũi 2 (`Account_Floor_HKT`)** tự động hứng trọn sóng đơn để không đứt mạch doanh thu.

---

## 5. Kỷ Luật Giờ Chỉnh Camp & Chốt Chặn 5-Click (`Micro-Gate`)

### Nhịp vận hành 24h theo giờ Việt Nam (`GMT+7`)

| Khung giờ (`GMT+7`) | Trạng thái thị trường Mỹ | Việc được phép làm |
|---|---|---|
| **`12:00 – 16:00`** *(Off-Peak Edit Window)* | Đêm khuya Mỹ vắng khách (`21:00 – 01:00 PST`) | **Khung chuẩn để sửa cấu trúc:** thêm từ khóa mới, gắn `4 Sitelinks`, tạo `RSA2`, tách Ad Group. Đảm bảo Google duyệt xong trước **`19:00 GMT+7`**. |
| **`19:00 – 20:00`** | Bờ Đông Mỹ thức dậy | Kiểm tra toàn bộ RSA/Assets đã chuyển `Eligible`, rà room ngân sách trước giờ vàng. |
| **`20:00 – 06:00`** *(Golden Hour)* | Giờ vàng mua sắm Mỹ | **Chỉ giám sát & cấp cứu ngân sách** theo công thức Điểm Ngọt. Cấm sửa RSA hoặc đổi cấu trúc gây `Under review`. |
| **`06:00 – 11:00`** | Cuối ngày Mỹ & chốt số | Rà Search Terms, kiểm tra `5-Click Micro-Gate` với đối chiếu đơn thật Shopify. |

### Chốt chặn kiểm chứng từ khóa mới (`5-Click / 1.0x tCPA Micro-Gate`)

- Mọi từ khóa mới chưa kiểm chứng chỉ được phép chạy dạng **`[Exact Match]`** trong nhóm test hoặc nhánh tách riêng (không thả Phrase/Broad ngay).
- **Ngưỡng cắt lỗ sắt đá:** Khi từ khóa mới chạm mức chi tiêu **`1.0x` CPA mục tiêu (thường tương đương `~5 clicks` Search Mỹ)** mà ghi nhận **`0` đơn thật**:
  - Bắt buộc đối chiếu sổ đơn thời gian thực trên Shopify / ledger trước khi bấm tắt (tránh bị đánh lừa bởi độ trễ ghi nhận pixel `3–6` tiếng của Google Ads UI).
  - Nếu sổ đơn thật xác nhận `0` conversion tại ngưỡng `1.0x tCPA` → **cắt/pause ngay lập tức**, giữ rủi ro thử sai gần bằng `0`.

---

## 6. Checklist Kiểm Tra Trước & Sau Khi Thao Tác

### Pre-Flight (Trước khi bấm lưu thay đổi)
- [ ] Đã tách rõ vai trò **3 tài khoản** (`Account_Primary_US_PST` chủ công, `Account_Floor_HKT` lưới đáy thấp hơn `15–20%`, `Account_Expansion_AST` ao ngách tách rời `Disjoint Ponds`) chưa?
- [ ] Khi tách Ad Group mới: đã tạo bên trong **Chiến dịch đang thắng** và gắn **`[Exact Match]` Cross-Negative ở cấp Ad Group 1** (KHÔNG dùng Phrase/Broad ở cấp Camp hay Nhóm 1) chưa?
- [ ] Khi tối ưu hiển thị: có giữ nguyên **RSA1** đang `CTR > 20%` và chỉ gắn thêm **4 Sitelinks** (`4` URL/`#anchor` khác nhau) hoặc tạo **RSA2 song song** không?
- [ ] Khi tăng ngân sách giờ vàng: đã quy đổi đúng **múi giờ gốc của tài khoản**, áp dụng công thức **Điểm Ngọt**, nâng **1 lần duy nhất** và **khóa tay đủ `15–30 phút`** chưa?
- [ ] Đã khóa lịch sửa cấu trúc vào **`12:00 – 16:00 GMT+7`** và áp dụng **`5-Click / 1.0x tCPA Micro-Gate`** (kèm check đơn thật Shopify) cho mọi từ khóa test mới chưa?

### Post-Flight (Nghiệm thu sau `30 phút` đến `5 tiếng`)
- [ ] **Sau `15–30 phút` mở van ngân sách:** Trạng thái phân phối hết nghẹt, `Account_Floor_HKT` vẫn giữ tầng đáy mà không đè CPC của Mũi 1.
- [ ] **Sau `3–5 tiếng` tách Ad Group:** Ad Group 2 nhận đúng `100%` truy vấn `[Exact]` mục tiêu; Ad Group 1 giữ nguyên lượng click biến thể dài.
- [ ] **Sau `24 giờ` gắn Sitelinks / RSA2:** RSA1 không bị nhảy `Under review`, tỷ lệ hiển thị Sitelinks tăng đều trên thiết bị di động.

## 7. Quy tắc Thăng hạng Từ khóa giữa 3 Tài khoản (`Keyword Promotion`)

Khi một từ khóa ngách trên **Mũi 3 (`Account_Expansion_AST`)** hoặc một cụm test trên **Mũi 2 (`Account_Floor_HKT`)** đạt thành tích vượt trội (`>= 10` đơn thật, CPA tốt hơn `25%` mục tiêu) và muốn đẩy sản lượng lớn vào giờ vàng:

1. **Giữ nguyên cấu trúc nếu Mũi 3 đang ăn trọn thị phần ngách (`Impr. Share > 80%`, `CPC` rẻ):** Không cần chuyển lên Mũi 1 nếu chưa bị thiếu traffic.
2. **Chỉ thăng hạng lên Mũi 1 khi bị giới hạn bởi trần bid hoặc cần máy học `400+` đơn để tranh giờ vàng:**
   - Thêm từ khóa đó dạng `[Exact Match]` vào **Ad Group chuyên biệt** (kèm `Exact Cross-Negative` vào AG1 nếu cần) trên `Account_Primary_US_PST`.
   - Sau khi Mũi 1 cắn traffic ổn định `24–48 giờ`, gắn phủ định `[Exact]` tại `Account_Expansion_AST` (nếu chuyển giao hoàn toàn) hoặc giữ tại `Account_Floor_HKT` với `tCPA` thấp hơn `15–20%` để làm lưới đỡ giá rẻ.

## 8. Tiêu chuẩn bàn giao khi tư vấn / vận hành

Mỗi lần hỗ trợ user tối ưu hoặc cứu hộ chiến dịch bằng skill này, luôn trình bày rõ `4` thông tin:
1. **Tài khoản & Múi giờ đang xét** (`PST` / `HKT` / `AST` quy đổi sang `GMT+7`).
2. **Trạng thái Tam Giác & Luồng hiển thị** (Mũi 1 có đang cạn van hay tự dẫm chân với Mũi 2/3 không).
3. **Con số thao tác cụ thể** (mức ngân sách Điểm Ngọt, danh sách `[Exact Cross-Negative]`, hoặc từ khóa chạm `5-Click / 1.0x tCPA`).
4. **Thời gian khóa tay chờ nghiệm thu** (`15–30 phút` cho mở van ngân sách, `3–5 tiếng` cho tách Ad Group, `12:00–16:00 GMT+7` cho sửa cấu trúc).
