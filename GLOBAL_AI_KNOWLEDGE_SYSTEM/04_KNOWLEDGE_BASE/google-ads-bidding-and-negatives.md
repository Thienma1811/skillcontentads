# Knowledge Base: Google Ads Bidding, Close Variants & Negative Keywords

> **Nguồn đúc kết:** Kiểm toán thực tế nhiều tài khoản Google Ads Search (`<REDACTED_CID_352>`, `<REDACTED_CID_660>`, `<REDACTED_CID_474>`, `<REDACTED_CID_LEGACY>`), logs Search Terms `All time`, `Top1_Guardian_AutoShield.js`, `gadskit.py` và các kế hoạch tối ưu `MEPS v1.0`.  
> **Mục tiêu:** Tránh các bẫy đốt tiền phổ biến nhất của Google Ads hiện đại (mất 20–50% ngân sách vô ích hoặc tự bóp nghẹt từ khóa chính).

---

## 1. Smart Bidding: `tCPA` vs `Maximize Conversions` & Điều Kiện Chuyển Pha

### Sai lầm thường gặp
- Chuyển thẳng sang `Maximize Conversions` hoặc `Target CPA` khi tài khoản mới có `0–5` chuyển đổi `Purchase`, hoặc đặt nhầm `Add to Cart` / `Begin Checkout` làm hành động chuyển đổi **Primary**.
- Giật giảm `Target CPA` đột ngột (ví dụ hạ thẳng từ `$15` xuống `$6`) khiến Ad Rank tụt dốc không phanh và chiến dịch ngừng phân phối.

### Quy chuẩn thực chiến đã kiểm chứng
1. **Phân tầng hành động chuyển đổi:** Chỉ đặt **`Purchase`** (kèm giá trị động) là **Primary**. Toàn bộ `Page view`, `Add to cart`, `Begin checkout` bắt buộc để **Secondary** (chỉ quan sát), nếu không Smart Bidding sẽ tối ưu vào tệp hay bỏ giỏ hàng không thanh toán.
2. **Lộ trình chuyển pha theo dữ liệu (`gads-14day-optimizer`):**
   - **Pha 1 (`< 15` Purchase / 30 ngày):** Chạy **`Maximize Clicks` có trần `Max CPC`** (hoặc `Manual CPC` / `Target Impression Share`) để thu thập dữ liệu sạch và đo giá thị trường.
   - **Pha 2 (`15–30` Purchase ổn định, Pixel/Tag khớp 100% đơn Shopify):** Chuyển sang **`Maximize Conversions` không đặt Target CPA trong `48–72h` đầu** để máy học tự do định giá theo ngữ cảnh.
   - **Pha 3 (`>= 30` Purchase / 30 ngày):** Bật **`tCPA`** đặt bằng **CPA thực tế 7–14 ngày gần nhất** (chênh lệch trong biên `±10–15%`), sau đó chỉ hạ dần từng nấc `10–15%` mỗi `48–72h`.
3. **Lưu ý cơ chế *Limited by budget* trên `tCPA` / `tROAS`:** Khi chiến dịch bị giới hạn ngân sách, thuật toán Smart Bidding có xu hướng tiêu sát mức Target CPA bạn nhập thay vì săn đơn rẻ hơn — không đặt Target CPA quá lỏng so với CPA hòa vốn thực tế. Với tài khoản nhỏ/đặc thù cần kiểm soát CPC chặt (như `TK 660`), giữ `Manual CPC` / `Target IS` thay vì ép `Maximize Conversions` sớm.

---

## 2. Bẫy Smart Bidding Bỏ Qua `% Bid Adjustment` Thiết Bị & Địa Điểm (Ngoại Trừ `-100%`)

- **Cơ chế ẩn của Google Ads:** Khi một chiến dịch sử dụng **Smart Bidding** (`Maximize Conversions`, `Target CPA`, `Target ROAS`), thuật toán tự tính xác suất chuyển đổi theo từng phiên đấu giá (thiết bị, vị trí, giờ trong ngày, độ tuổi) — do đó **mọi mức điều chỉnh giá thầu theo phần trăm (`+20% Mobile`, `+50% United States`, `-45% Age 18–24`) đều BỊ BỎ QUA**.
- **Ngoại lệ duy nhất có hiệu lực:** Giá trị **`-100%`** (tắt hoàn toàn phân phối cho thiết bị hoặc đối tượng/độ tuổi đó).
- **Hệ quả nếu hiểu nhầm:** Người vận hành đổi chiến dịch sang `tCPA` rồi chỉnh `+20%` Mobile hoặc `-45%` nhóm tuổi `18–24` và tưởng đã tối ưu được, trong khi hệ thống vẫn bỏ qua hoàn toàn.
- **Cách xử lý đúng:**
  - Nếu muốn hệ số `% bid adjustment` có tác dụng thật -> giữ chiến lược **`Manual CPC`** (hoặc các cấu hình bid điều khiển tay).
  - Nếu đang dùng **`tCPA` / `Maximize Conversions`** -> muốn chặn hẳn một thiết bị/địa điểm chỉ có cách đặt **`-100%`** (hoặc loại trừ hẳn địa điểm/tách chiến dịch riêng theo khu vực hoặc dùng Conversion Value Rules).

---

## 3. Bẫy `Max CPC` Cap Trống vs Cap Quá Cao / Quá Thấp

Trong `Maximize Clicks`, đặt sai `Max CPC Bid Limit` tạo ra hai thái cực phá hỏng chiến dịch:

| Tình huống `Max CPC` | Dấu hiệu nhận diện | Hậu quả thực tế | Cách khắc phục |
| :--- | :--- | :--- | :--- |
| **Bỏ trống cap** hoặc đặt **quá cao** (`SGD 3.02` / `$4.00` khi GKP Top high chỉ `$0.53–$0.95`) kết hợp ngân sách lớn & ít từ khóa | Avg CPC dính sát kịch trần mọi phiên đấu giá | Thuật toán đốt sạch tiền bằng cách bid kịch trần để giải ngân ngân sách; trả đắt gấp **3–3.5x** giá thị trường | Chốt trần khởi điểm `= 1.2–1.5 × Top-of-page high range` từ Keyword Planner |
| **Ép cap quá thấp** (`SGD 1.05–1.55` khi đối thủ/thị trường đang clear ở `SGD 2.3–3.0`) | `Search Lost IS (rank)` vọt `44–60%`, từ khóa chính **`0` impressions**, camp báo vàng *"Missing enough relevant keywords"* | Không đủ Ad Rank vượt sàn đấu giá -> mất trắng hiển thị | Nhích trần từ từ `+10%` mỗi `12–24h` nếu `Abs. Top IS < 72%`; cắt `-8%` nếu `Abs. Top IS > 88%` |

---

## 4. Bẫy Exact Match Close Variants & Negative Keyword "Tự Sát"

### A. Bẫy Phủ Định Phrase Tự Sát (`Phrase Negative` vs `[Exact Negative]`)
- Google Ads mở rộng `[Exact Match]` theo **Close Variants / Intent** (từ đồng nghĩa, số ít/nhiều, đảo trật tự từ, gõ thiếu/sai chính tả). Ngược lại, **Negative Keywords KHÔNG tự mở rộng sang Close Variants**.
- **Lỗi chết người đã gặp:** Thêm các cụm tập con của tên sản phẩm vào danh sách **Phrase Negative** (như `"map of history"`, `"chart of history"`, `"synchronological"`, `"book of history"`, `"review"`, `"reviews"`). Hậu quả: chặn đứng toàn bộ từ khóa lõi đang chạy -> tụt về `0` hiển thị và ép thuật toán chui sang biến thể lạ đắt đỏ!
- **Quy tắc bất biến:**
  1. **Cấm tuyệt đối** thêm tập con của từ khóa lõi hoặc cụm ý định chốt đơn cuối phễu (`review`, `reviews`) vào **Phrase Negative**.
  2. Muốn chặn truy vấn cụt/sai đối tượng nằm sát từ khóa lõi (ví dụ `[adams map]`, `[map of adam]`, `[adam book of history]`), **BẮT BUỘC dùng `[Exact Negative]`** — vì `[adam book of history]` sẽ chặn đúng 4 chữ đó mà không giết nhầm `[adams map of history]`!
  3. Trước khi đẩy bất kỳ file negative nào lên tài khoản, chạy `gadskit.py conflicts` để kiểm chứng `0` xung đột (exit `1` nếu có va chạm).

### B. Bẫy Cắt Nhầm Close Variant Theo Dữ Liệu 1 Ngày (Bài Học Cụm `century`)
- Khi soi Search Terms chỉ trong 1 ngày đơn lẻ, các biến thể sai chính tả/nhớ nhầm của khách (ví dụ khách nhớ nhầm `"Synchronological"` thành `"Adams and Century..."`) dễ bị nhìn nhầm là từ khóa đốt tiền nếu hôm đó chưa kịp có chuyển đổi.
- Khi đối chiếu dữ liệu **`All time` (lịch sử đủ mẫu)**, nhóm chứa `century` đạt `CVR 25.21%` với `30` chuyển đổi ở `CPA` rất thấp (`$13.11`, thấp hơn cả trung bình toàn hệ thống).
- **Bài học:** Không bao giờ phủ định một biến thể gần đúng khi mẫu `< 5–8 clicks` hoặc chỉ nhìn `1 ngày`; luôn kiểm tra chéo dữ liệu `All time` và bảng UTM quy đổi trên Google Sheet trước khi chặn.

---

## 5. Hagakure Chống Phân Mảnh Dữ Liệu & Chống Tự Cắn Chéo Đa Tài Khoản

1. **Hagakure / STAG Tinh Gọn:**
   - Khi ngân sách `< $150–$200/ngày`, chia quá nhiều Ad Group nhỏ khiến mỗi nhóm không đạt `30–50 conversions/tháng` cho máy học.
   - Tuy nhiên, nếu gộp các từ khóa khác gốc từ vào cùng 1 Ad Group mà RSA không khớp, điểm **Ad Relevance** sẽ tụt xuống *Dưới trung bình* (Quality Score `8/10` thay vì `10/10`), đẩy `Avg CPC` cao hơn `20–25%` và `Lost IS (rank)` tới `44%`.
   - **Điểm cân bằng tối ưu:** Chia tối đa **2–3 STAG sắc gọn** theo từng gốc chủ đề lớn (ví dụ tách nhóm `Synchronological` riêng để ghim đúng từ khóa ở Headline 1 & Display Path nâng QS `8/10 -> 10/10`, còn nhóm `Time Chart / Map` gom chung vào `AG1`).
2. **Cross-Account Mutual Exclusion (Chống Tự Cắn Khi Nhiều TK Chung 1 Domain):**
   - Trong cùng 1 phiên tìm kiếm, Google chỉ hiển thị tối đa **1 quảng cáo / 1 domain** (luật Double Serving). Nếu `3` tài khoản cùng bid trên cùng bộ từ khóa tại cùng quốc gia/khung giờ, cả 3 tự đẩy giá sàn đấu giá lên `$3.50–$4.63/click` mà tổng hiển thị không tăng.
   - Phải phân vai rạch ròi theo **Từ khóa (`Brand Exact` vs `Non-brand`) / Kênh (`Search` vs `Shopping/DemandGen`) / Địa lý hoặc Khung giờ**, kèm danh sách **Cross-Account Negative Shield**.

---

## 6. Lọc Non-Buyers Bằng Giá & Quy Cách Ngay Trong Mẫu RSA

- Với các sản phẩm vật lý hay bị nhầm với tài liệu PDF miễn phí hoặc hàng giá rẻ, khách tò mò (non-buyers) thường click bừa nếu mẫu quảng cáo viết chung chung -> tụt CVR và đội CPA.
- **Kỹ thuật Price & Format Qualification trong RSA:**
  - Ghim hoặc đưa trực tiếp **mức giá, gói combo và thông số vật lý** vào Headline 2–3 và Description:
    - Ví dụ: `Starting at Just $34.99`, `From $34.99 - Buy 2 & Save`, `2 Copies $69.98 + Free Ship`, `23Ft Fold-Out Hardcover`, `Not a flimsy PDF`.
  - **Tác dụng kép:** Khách tìm bản miễn phí tự lọc bỏ trước khi bấm (giảm click rác ngay trên SERP), chỉ người sẵn sàng chi trả mới click -> nâng **CVR từ ~10% lên 15–20%** và cải thiện điểm **Expected CTR**.
  - **Ràng buộc chính sách:** Loại bỏ tuyệt đối các từ rủi ro khóa tài khoản/từ chối quảng cáo (`official`, `authentic`, `#1`, `best`, `fast shipping` khi ship thực tế 9–12 ngày), và mọi claim giá/ship/hoàn tiền trong RSA phải khớp `100%` với Landing Page.
