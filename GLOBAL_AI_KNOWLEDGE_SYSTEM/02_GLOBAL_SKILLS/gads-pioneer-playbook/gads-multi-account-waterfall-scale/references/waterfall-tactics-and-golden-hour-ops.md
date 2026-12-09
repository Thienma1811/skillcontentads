# Waterfall Tactics, Golden-Hour Math & Incident Runbooks

Tài liệu tham chiếu chuyên sâu cho skill `gads-multi-account-waterfall-scale`: chi tiết cơ chế đấu giá nội bộ `Single-Display-URL`, công thức phân bổ Tam Giác 3 Tài khoản, bảng quy đổi múi giờ ngân sách ngày (kèm lưu ý DST), kịch bản xử lý sự cố giờ vàng và các case study thực chứng đã ẩn danh 100%.

---

## 1. Cơ chế Đấu giá `Single-Display-URL` & Mô hình Toán học Tam Giác

### Cơ chế 2 vòng đấu giá khi nhiều tài khoản chạy chung 1 domain

Khi người dùng tìm kiếm một truy vấn trên Google Search, hệ thống thực hiện lần lượt 2 vòng lọc:

1. **Vòng 1 — Lọc nội bộ cùng Display URL (`Domain Deduplication`):**
   - Google gom mọi mẫu quảng cáo đủ điều kiện trỏ về cùng một domain gốc (`example-store.com`) từ tất cả các tài khoản đang bật.
   - Chỉ duy nhất **1 ứng viên có `Ad Rank` nội bộ cao nhất** (`Effective Bid × Quality Score × Expected Asset Impact`) được giữ lại; mọi tài khoản khác bị loại khỏi phiên đấu giá đó ngay trước khi bước ra SERP.
2. **Vòng 2 — Đấu giá ngoài SERP (`External Auction`):**
   - Đại diện duy nhất thắng Vòng 1 bước ra đấu giá trực diện với các đối thủ bên ngoài (sàn TMĐT, thương hiệu gốc, đối thủ dropship khác).

### So sánh trực diện: Tự dẫm chân vs Tam Giác Thác Nước

| Thông số vận hành | Mô hình Lỗi (`3 TK trùng 90% từ khóa, cùng tCPA`) | Mô hình Tam Giác Thác Nước (`3-Account Waterfall`) |
|---|---|---|
| **Mũi 1**<br>`Account_Primary_US_PST` | Hút toàn bộ phiên tín hiệu cao nhưng phải gồng giá trần liên tục | Giữ `tCPA` chuẩn theo máy học `400+` đơn; đánh bộ Vua + hớt đối thủ lớn ở các phiên mua hàng nóng nhất |
| **Mũi 2**<br>`Account_Floor_HKT` | Bị loại ở phiên ngon, dạt sang phiên ít chuyển đổi → CPA vọt | Đặt `tCPA` thấp hơn `15–20%` hoặc `Max CPC Cap` chặt → chỉ vợt phiên mềm (**CPA rẻ hơn `25–35%`**) và tự tràn lên đỡ đơn trong `10–20 phút` khi Mũi 1 cạn/bóp van |
| **Mũi 3**<br>`Account_Expansion_AST` | Tranh giành trực diện với Mũi 1 & 2 trên cùng từ khóa | Chạy **Disjoint Keyword Ponds** (`+ amazon`, creator viral, thông số vật lý, `homeschool`/quà tặng) → **0% đụng độ Display-URL**, mở rộng **`+20–30%` đơn ròng** |

### Cấu trúc 4 Ao Từ khóa Tách rời (`Disjoint Keyword Ponds`) cho Mũi 3

Để Mũi 3 (`Account_Expansion_AST`) thực sự "một mình một chợ", tuyệt đối loại bỏ các từ khóa lõi của Mũi 1 & 2 khỏi Mũi 3 và tập trung khai thác 4 mỏ ngách:
1. **Mỏ sàn TMĐT (`+ amazon`):** `[tên sản phẩm + amazon]`, `[tên ngách + amazon]` — bắt nhóm khách đang so sánh giá hoặc tìm mua lại sản phẩm từng thấy trên sàn.
2. **Mỏ creator / kênh viral:** tên kênh YouTube / TikTok / creator đang kéo trend tìm kiếm tự nhiên (chiến dịch tìm kiếm theo nhu cầu phát sinh từ video).
3. **Mỏ thông số vật lý:** kích thước, chất liệu, số trang, phiên bản đóng gói, tính năng cơ học đặc thù của sản phẩm.
4. **Mỏ đối tượng & dịp tặng (`homeschool` / `gift`):** `[sản phẩm + homeschool]`, `[quà tặng cho đối tượng cụ thể]`, `[classroom / bulk bundle]`.

### Giao thức kiểm toán chồng chéo hàng tuần (`Weekly Overlap Audit`)

1. Xuất báo cáo *Search terms* `7` ngày của `Account_Primary_US_PST` và `Account_Floor_HKT`.
2. Lọc các truy vấn trùng nhau có `Spend > 0` trên cả 2 tài khoản để tính tỷ lệ `Avg. CPC (Mũi 2) / Avg. CPC (Mũi 1)`:
   - Nếu tỷ lệ `>= 0.90` → Mũi 2 đang bid quá sát Mũi 1 và bắt đầu tranh phiên nóng. **Xử lý:** hạ `tCPA` hoặc `Max CPC Cap` của `Account_Floor_HKT` xuống thêm `15–20%`.
   - Nếu tỷ lệ nằm trong vùng `0.60 – 0.78` và CPA Mũi 2 thấp hơn Mũi 1 `25–35%` → cấu trúc Tam Giác đang ở trạng thái tối ưu.
3. Rà báo cáo *Search terms* của `Account_Expansion_AST`: nếu phát hiện `Phrase/Broad Match` tự mở rộng dẫm vào cụm từ khóa Vua của Mũi 1 → gắn ngay `[Exact]` phủ định tại `Account_Expansion_AST` để giữ ranh giới `Disjoint Ponds` sạch `100%`.

---

## 2. Công thức `Sweet-Spot Unthrottling` & Bảng Quy Đổi Múi Giờ

### Bảng quy đổi giờ reset ngân sách ngày sang giờ Việt Nam (`GMT+7`)

| Tài khoản (Ẩn danh) | Múi giờ gốc | Giờ Reset ngày (`GMT+7`) | Lưu ý DST (Giờ mùa hè Mỹ) | Ý nghĩa vận hành giờ vàng |
|---|---|---|---|---|
| `Account_Primary_US_PST` | `PST (UTC-8)` / `PDT (UTC-7)` | **`15:00`** (mùa đông)<br>**`14:00`** (mùa hè) | Đổi 2 lần/năm theo lịch DST Mỹ | Lúc `03:00` sáng `GMT+7` mới là **`12:00` trưa `PST`** — vẫn còn nguyên **`11.5 – 12` tiếng** cao điểm trước giờ reset! |
| `Account_Expansion_AST` | `AST (UTC-4)` | **`11:00`** trưa `GMT+7` | Không đổi DST ở vùng Atlantic chuẩn | Reset sớm hơn `PST` `4` tiếng; cần rà room trước `05:00` sáng `GMT+7`. |
| `Account_Floor_HKT` | `HKT (UTC+8)` | **`23:00`** đêm `GMT+7` | Không đổi DST | Reset ngay **giữa giờ vàng tối VN (`23:00 GMT+7`)** → có ngân sách ngày mới toanh đúng lúc Mũi 1 dễ chạm trần nhất! |

### Công thức tính Ngân sách Điểm Ngọt (`Sweet-Spot Budget Formula`)

$$\text{New\_Daily\_Budget} = \text{Spent\_Today\_Account\_TZ} + \left(\text{Remaining\_Peak\_Hours} \times \text{Target\_Hourly\_Spend}\right) + \text{Buffer}_{10\%}$$

### 3 Kịch bản tính toán thực tế

1. **Kịch bản A — Cạn ngân sách giữa trưa Mỹ (`03:00` sáng `GMT+7` = `12:00` trưa `PST`):**
   - Ngân sách cũ: `$700/ngày`. Chi tiêu hiện tại theo ngày `PST`: **`$793`** (Google đã siết van hiển thị).
   - Số giờ cao điểm còn lại (`12:00 PST` → `23:30 PST`): **`~11.5` tiếng**. Tốc độ tiêu chuẩn hiệu quả: `~$25/giờ`.
   - **Sai lầm hay gặp:** Nhích nhẹ `$700 -> $800` → Room trống thực tế chỉ còn `$800 - $793 = $7` cho `11.5` tiếng (`$0.60/giờ` → tài khoản tiếp tục tắt thở).
   - **Hành động Điểm Ngọt chuẩn:** Nâng dứt khoát **1 lần duy nhất** lên **`$1,100`** (mở ngay **`+$307` room thực tế** = `11.5 × $25 + buffer`).
2. **Kịch bản B — Sóng đơn bùng sớm đầu tối VN (`22:00 GMT+7` = `07:00 PST`):**
   - Chi tiêu đã đạt `75%` ngân sách chỉ sau `7` tiếng đầu ngày `PST`; trước mắt còn `16` tiếng cao điểm chính.
   - Áp dụng công thức với tốc độ tiêu giờ vàng tối Mỹ (thường gấp `1.5x` buổi sáng) để nâng 1 lần trước khi `Account_Primary_US_PST` chạm `90%` ngưỡng pacing brake.
3. **Kịch bản C — Cuối ngày Mỹ (`11:30 GMT+7` = `20:30 PST`, chỉ còn `~2.5–3` tiếng tới giờ reset):**
   - Không nhân dư thừa như buổi trưa; chỉ mở đúng `3h × tốc độ giờ cuối` để tránh thuật toán xả ngân sách gấp vào các phiên chất lượng thấp sát giờ reset.

### Đường cong phục hồi sau khi mở van (`Ad Pacer Unthrottling Delay`)

- **`0 – 15 phút` đầu:** Giao diện có thể vẫn báo `Limited by budget` hoặc tốc độ impression chưa bật lại ngay. **TUYỆT ĐỐI KHÔNG bấm sửa ngân sách thêm lần nữa** (mỗi lần sửa là một lần bộ đếm pacing bị reset). Trong khoảng trống này, `Account_Floor_HKT` tự động nhận tín hiệu mất Ad Rank của Mũi 1 để hứng đơn.
- **`15 – 30 phút`:** `Ad Pacer` hoàn tất tính toán lại nhịp phân phối, Mũi 1 mở van trở lại mượt mà.
- **`30 – 60 phút`:** Lưu lượng và tốc độ đơn trên Mũi 1 hồi phục về nhịp chuẩn.

---

## 3. Playbook Tách Nhóm Quảng Cáo & `Exact Cross-Negatives`

### Sơ đồ phân luồng lưu lượng 1 chiều / 2 chiều

```text
Truy vấn người dùng khớp [tu khoa muc tieu]
   ├──► Ad Group 1 (có [Exact Cross-Negative: tu khoa muc tieu]) ──► CHẶN (0% vào AG1)
   └──► Ad Group 2 (chứa [Exact Match: tu khoa muc tieu] + RSA chuyên biệt) ──► NHẬN 100%

Truy vấn biến thể dài "mua tu khoa muc tieu gia re cho be"
   └──► Ad Group 1 (KHÔNG có phủ định Phrase/Broad) ──► NHẬN BÌNH THƯỜNG (0% mất traffic)
```

### Quy trình 5 bước thao tác chuẩn (trong khung `12:00 – 16:00 GMT+7`)

1. **Chọn đúng Chiến dịch nguồn:** Phải là chiến dịch đang thắng ổn định (ưu tiên lịch sử `400+` conversions để kế thừa Smart Bidding cấp chiến dịch).
2. **Tạo Ad Group 2 ngay trong Chiến dịch đó:** Đặt tên rõ ràng theo cụm/ngách mới. **Không** đổi chiến lược bidding hay chỉnh `tCPA` cấp Chiến dịch trong ngày tách nhóm.
3. **Nạp từ khóa `[Exact Match]` vào Ad Group 2:** Chỉ đưa danh sách `[Exact]` mục tiêu + 1 RSA thiết kế riêng khớp tuyệt đối với ý định tìm kiếm đó + URL/`#anchor` phù hợp nhất.
4. **Gắn `Exact Cross-Negatives` vào Ad Group 1:**
   - Mở tab *Negative keywords* của **Ad Group 1** (bắt buộc chọn **Ad Group level**, cấm chọn Campaign level).
   - Dán chính xác danh sách `[Exact Match]` của Ad Group 2 vào Ad Group 1.
   - Kiểm tra lại: **0 từ khóa `"Phrase"` hoặc `Broad`** trong danh sách cross-negative vừa gắn.
5. **Nghiệm thu sau `3–5 tiếng` chạy giờ vàng:** So sánh lượng hiển thị biến thể dài của Ad Group 1 (giữ nguyên) và hiệu suất Ad Group 2 (`CVR`, `CPA thật` trên sổ đơn).

### 3 Lỗi sai kinh điển cần tránh tuyệt đối

- **Lỗi 1 — Phủ định `"Phrase Match"` ở Ad Group 1:** Giết chết toàn bộ đuôi dài chuyển đổi cao mà Ad Group 2 chưa liệt kê.
- **Lỗi 2 — Phủ định nhầm ở cấp Chiến dịch (`Campaign level`):** Tự bóp chết cả Ad Group 1 lẫn Ad Group 2 vừa tạo.
- **Lỗi 3 — Dựng Chiến dịch mới thay vì tách Ad Group:** Mất toàn bộ `400+` điểm dữ liệu máy học, gánh `3–7` ngày cold-start và dễ kích hoạt bot rà soát tự động.

---

## 4. Playbook `Sitelinks`, `RSA2` & Chốt Chặn `5-Click Micro-Gate`

### Checklist gắn `4 Sitelinks` tối đa hóa Mobile SERP

| Vị trí Sitelink | Đích trỏ (`URL / #anchor`) | Yêu cầu nội dung | Mục tiêu SERP |
|---|---|---|---|
| **SL1 — Offer / Bundles** | `.../product#bundles` | Headline `<= 25` ký tự + 2 dòng Description `<= 35` ký tự | Đánh thẳng vào AOV & gói tiết kiệm |
| **SL2 — Social Proof** | `.../product#reviews` | Nêu bật số lượng đánh giá / uy tín thực tế | Tăng CTR và niềm tin trước khi click |
| **SL3 — Product Specs** | `.../product#whats-inside` | Liệt kê điểm khác biệt vật lý / giá trị lõi | Lọc khách đúng nhu cầu ngay từ SERP |
| **SL4 — Guarantee / FAQ** | `.../product#shipping-faq` | Chính sách giao hàng & đổi trả minh bạch | Giảm tỷ lệ thoát trang đích |

- **Kiểm tra sau khi lưu:** Xác nhận trạng thái **RSA1 vẫn `Eligible`**, tuyệt đối không nhảy sang `Under review`.

### Quy trình tạo `RSA2` song song khi `RSA1` đang thắng (`CTR > 20%`)

- **Quy tắc cấm:** Không bấm `Edit` trực tiếp vào `RSA1` đang có `CTR > 20%` và ra đơn đều.
- **Thao tác chuẩn:** Bấm *Add Responsive Search Ad* → tạo **RSA2** song song trong cùng Ad Group → tối ưu `15` tiêu đề + `4` mô tả đạt `Ad Strength: Excellent` (xoay quanh góc tiếp cận mới: combo giá trị, giao nhanh, chứng thực người mua).
- Để Google xoay vòng tự động; chỉ tắt RSA1 khi RSA2 chứng minh `CPA thật` và `CTR` vượt trội sau ít nhất `50–100` clicks hoặc `7` ngày chạy.

### Ma trận kiểm chứng từ khóa mới (`5-Click / 1.0x tCPA Micro-Gate`)

| Trạng thái từ khóa mới (`[Exact Match]`) | Chi phí tích lũy | Đơn thật (Shopify / Sổ tiền mặt) | Quyết định |
|---|---|---|---|
| **Đạt `>= 1` đơn trước `5 clicks`** | `< 1.0x tCPA` | `>= 1` đơn xác thực | **GIỮ & NUÔI** — theo dõi tiếp tới mốc `15–20 clicks` |
| **Chạm `1.0x tCPA` (`~5 clicks`) & `0` đơn** | `>= 1.0x tCPA` | `0` đơn (đã check độ trễ pixel `3–6h`) | **CẮT NGAY** — Pause từ khóa để khóa lỗ tuyệt đối |
| **CPC rất rẻ (`< 0.5x tCPA` tại 5 clicks)** | `< 0.5x tCPA` | `0` đơn tại click thứ `5` | Cho chạy tiếp tới đúng trần **`1.0x tCPA`**, chạm ngưỡng là cắt |

> **Chống ảo giác UI:** Google Ads UI thường trễ ghi nhận conversion `3–6 tiếng`. Luôn đối chiếu đơn hàng thời gian thực từ Shopify/ledger trước khi cắt ở mốc `1.0x tCPA` để không giết nhầm từ khóa vừa ra đơn nhưng chưa kịp lên số UI.

---

## 5. Kịch bản Xử lý Sự cố Khẩn Cấp (`Golden-Hour Incident Runbooks`)

### Runbook A — Mất hiển thị / chậm đơn đột ngột khung `20:00 – 05:00 GMT+7`
1. Kiểm tra `Cost Today` theo **múi giờ gốc của `Account_Primary_US_PST`** so với `Daily Budget`.
2. Nếu chạm `90–105%+` ngân sách khi vẫn còn giờ cao điểm Mỹ → tính ngân sách **Điểm Ngọt**, nâng **1 lần duy nhất**, rồi **khóa tay `15–30 phút`**.
3. Xác nhận `Account_Floor_HKT` đang tự tràn lên đỡ đơn (không nâng trần `Account_Floor_HKT` quá cao làm đè ngược Mũi 1 sau khi mở van).

### Runbook B — Lỡ tay sửa RSA đang thắng làm nhảy `Under review` giữa giờ vàng
1. Tạo ngay `1` RSA dự phòng sạch `100%` ngôn từ trung tính, không chứa thuật ngữ nhạy cảm để đẩy nhanh tốc độ duyệt tự động.
2. Khóa quy trình: mọi thử nghiệm copywriting mới từ hôm sau chỉ được làm bằng **RSA2 song song** trong khung **`12:00 – 16:00 GMT+7`**.

### Runbook C — Tự dẫm chân giữa Mũi 1 và Mũi 2 (`Cannibalization Spike`)
1. Đối chiếu *Search terms* cùng ngày giữa `Account_Primary_US_PST` và `Account_Floor_HKT`.
2. Hạ ngay `tCPA` hoặc `Max CPC Cap` của `Account_Floor_HKT` xuống thêm **`15–20%`** để trả Mũi 2 về đúng tầng Lưới Đáy Giá Rẻ.

### Runbook D — CPA của `Account_Expansion_AST` tăng vọt bất thường
1. Kiểm tra xem *Search Partners* hoặc *Broad Match* có tự mở rộng làm Mũi 3 chui ngược vào ao từ khóa cạnh tranh của Mũi 1 không.
2. Tắt Search Partners nếu CPA tệ, siết lại `[Exact]` / `"Phrase"` trong `4` nhóm `Disjoint Keyword Ponds`.

---

## 6. Case Study Thực Chứng (Đã Ẩn Danh 100%)

### Case 1: Tách Ad Group + `Exact Cross-Negatives` hưởng máy học `400+` đơn
- **Bối cảnh:** Chiến dịch chủ lực trên `Account_Primary_US_PST` đã tích lũy `400+` đơn hàng thật. Cần tách riêng một cụm từ khóa ngách chuyển đổi cao sang Ad Group mới với mẫu RSA thiết kế riêng.
- **Thao tác:** Tạo Ad Group 2 ngay trong Chiến dịch đang thắng, nạp `[Exact Match]` mục tiêu vào Ad Group 2 và gắn chính danh sách `[Exact Match]` đó làm **Phủ định cấp Ad Group 1** (tuyệt đối không dùng Phrase/Broad).
- **Kết quả thực chứng:** Ngay trong **`5` tiếng đầu tiên** chạy giờ vàng, Ad Group 2 nổ **`12` đơn trên `48` clicks (`25% CVR`), đạt `CPA thật $12.61`** — trong khi Ad Group 1 vẫn giữ nguyên lưu lượng biến thể dài.

### Case 2: Giải cứu cạn ngân sách giữa đêm VN theo múi giờ `PST`
- **Bối cảnh:** Lúc `03:00` sáng `GMT+7` (`12:00` trưa `PST`), `Account_Primary_US_PST` đã tiêu **`$793` trên ngân sách `$700/ngày`**, hệ thống siết phân phối dù trước mắt còn **`~11.5` tiếng** cao điểm Mỹ.
- **Thao tác:** Tránh lỗi nhích nhẹ lên `$800` (chỉ dư `$7`), nâng dứt khoát **1 lần duy nhất** theo công thức Điểm Ngọt lên **`$1,100`** (mở `+$307` room), khóa tay chờ **`15–30` phút** để `Ad Pacer` mở van, đồng thời để `Account_Floor_HKT` (reset ngày mới lúc `23:00 GMT+7`) đỡ trọn sóng đơn chuyển tiếp.
- **Kết quả thực chứng:** Không mất nhịp đơn hàng trong giai đoạn chờ mở van, Mũi 1 phục hồi phân phối đều suốt nửa ngày mua sắm Mỹ còn lại.

### Case 3: Phân tầng Tam Giác 3 Tài khoản trên cùng Domain
- **Bối cảnh:** Vận hành đồng thời 3 tài khoản chung domain (`Account_Primary_US_PST`, `Account_Floor_HKT`, `Account_Expansion_AST`). Trước khi phân tầng, các tài khoản tự triệt tiêu Ad Rank qua quy luật `Single-Display-URL`.
- **Thao tác:** Khóa vai Mũi 1 (`tCPA` chuẩn `400+` đơn), Mũi 2 (`tCPA` thấp hơn `15–20%` / `Max CPC Cap` chặt để làm lưới đáy & đỡ sóng `10–20 phút`), Mũi 3 (chuyển hoàn toàn sang `Disjoint Keyword Ponds`: `+ amazon`, creator viral, thông số vật lý, `homeschool`/quà tặng).
- **Kết quả thực chứng:** Mũi 2 vợt được các phiên đấu giá mềm với **`CPA` rẻ hơn `25–35%`**, Mũi 3 mang lại **`+20–30%` đơn ròng mới** với CPC thấp do triệt tiêu 100% xung đột Display-URL nội bộ.

---

## 7. Quy trình Kiểm toán Hàng ngày (`Daily Golden-Hour Ops Cadence`)

| Thời điểm (`GMT+7`) | Hạng mục kiểm tra | Tài khoản trọng tâm | Ngưỡng hành động nhanh |
|---|---|---|---|
| **`11:00`** | Chốt số ngày cũ của `Account_Expansion_AST` | `Account_Expansion_AST` | Kiểm tra `5-Click / 1.0x tCPA` cho các từ khóa ngách mới bật |
| **`12:00 – 16:00`** | **Cửa sổ sửa cấu trúc duy nhất trong ngày** | Cả `3` tài khoản | Thêm từ khóa `[Exact]`, gắn `4 Sitelinks`, tạo `RSA2`, tách Ad Group + `Exact Cross-Negatives` |
| **`15:00`** *(mùa đông)* / **`14:00`** *(mùa hè)* | Reset ngân sách ngày của Mũi 1 | `Account_Primary_US_PST` | Xác nhận room ngân sách ngày mới đã sẵn sàng trước cao điểm tối |
| **`19:00`** | Pre-Flight trước giờ vàng Mỹ | Cả `3` tài khoản | Đảm bảo không có RSA nào kẹt `Under review`; check Ad Strength `Excellent` |
| **`23:00`** | Reset ngân sách ngày của Mũi 2 | `Account_Floor_HKT` | Xác nhận Mũi 2 có đủ room để sẵn sàng đỡ sóng cho Mũi 1 nếu cần |
| **`02:00 – 04:00`** | Kiểm tra điểm gãy pacing giữa trưa Mỹ | `Account_Primary_US_PST` | Nếu tiêu chạm trần sớm khi còn nhiều giờ cao điểm → chạy **Sweet-Spot Unthrottling** + khóa tay `15–30 phút` |

### Quy tắc Bảo mật & Ẩn danh khi ghi Log / Chia sẻ Case Study

- Luôn dùng mã định danh vai trò (`Account_Primary_US_PST`, `Account_Floor_HKT`, `Account_Expansion_AST`) thay cho CID `10` chữ số thật.
- Tuyệt đối không lưu URL chứa tham số định danh phiên tài khoản hoặc token truy cập vào tài liệu, prompt hay Git repository.
- Mọi ảnh chụp hoặc số liệu báo cáo phải tách bạch rõ: **CPA hiển thị UI** (có thể trễ `3–6` tiếng) vs **CPA tiền mặt thật** đối chiếu từ sổ đơn thực tế.
