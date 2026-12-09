# Chỉ Mục Bộ 5 Skills Google Ads Dropship (`.claude/skills/`)

> **Nguồn audit:** `D:\7. Nghiên cứu + chạy GG Drop\.claude\skills\`  
> **Phạm vi:** `06_PROJECT_SPECIFIC` — Chỉ dùng trong workspace dự án Google Ads Dropship (`tools/gadskit.py` + `products/<PRODUCT_SLUG>/product.json`).  
> **Lưu ý ẩn danh:** Các tham chiếu pixel/CID cụ thể được ký hiệu bằng `<CID>`.

---

## Bảng Tổng Hợp 5 Skills Chuyên Sâu

| STT | Tên Skill | Trigger chính | Lệnh CLI (`tools/gadskit.py`) | Đầu ra / Mục tiêu |
|---:|---|---|---|---|
| **1** | `gads-keyword-research` | Khi có CSV Keyword Planner mới, bắt đầu sản phẩm mới, *"nghiên cứu từ khoá"* | `python -I tools/gadskit.py research products/<slug> products/<slug>/gkp` | `out/keywords.json`, `out/research.md` — khử trùng bucket, phân tầng từ khóa, tính CPA hòa vốn, kiểm tra xung đột phủ định |
| **2** | `gads-campaign-builder` | *"lên camp"*, *"tạo chiến dịch"*, *"viết quảng cáo RSA"*, *"xuất CSV Ads Editor"* | `python -I tools/gadskit.py build products/<slug>` | `out/editor_import.csv` (`Paused`), `out/ads_preview.md` — kiểm tra độ dài RSA, từ cấm chính sách & checklist trang đích |
| **3** | `gads-account-audit` | *"audit tài khoản"*, *"kiểm tra camp"*, *"sao 0 conversion"*, *"sao CPC đắt"* | `python -I tools/gadskit.py conflicts products/<slug> --negatives <file>` | Bảng audit 5 lớp: Tracking/Conversion → Phủ định chặn nhầm → Bid/Ngân sách → Cấu trúc camp → Landing page |
| **4** | `gads-guardian-script` | *"script canh top 1"*, *"tự động lọc search terms"*, *"guardian"*, *"Google Ads Script"* | `python -I tools/gadskit.py guardian products/<slug>` | `out/guardian.js` (GAQL `AdsApp.search`, `DRY_RUN=true`) — cảnh báo thẻ hỏng, tự phủ định `[exact]`, canh Abs. Top IS |
| **5** | `gads-14day-optimizer` | Gửi báo cáo search terms, *"tối ưu camp"*, *"chuyển smart bidding"*, *"scale"* | `python -I tools/gadskit.py terms products/<slug> <search_terms.csv>` | `out/terms_review.md`, `out/negatives_to_add.txt` — đề xuất phủ định `[exact]`, từ khóa mới, chuyển pha bidding theo dữ liệu |

---

## Tóm Tắt Chi Tiết Từng Skill

### 1. `gads-keyword-research`
- **Đầu vào**: File export Keyword Planner (`UTF-16 TSV` hoặc `CSV`, đặt theo từng quốc gia `products/<slug>/gkp/<cc>.csv`) + cấu hình `research.*` trong `product.json`.
- **Quy tắc phân tầng**: `tier1` (brand+product / exclusive) · `tier2` (niche+format) · `competitor` (không tự đưa vào camp) · `negative` (chứa toxic tokens) · `review` (người quyết định qua `research.overrides`).
- **Ràng buộc cứng**: Không bịa volume/CPC; không cộng trùng các từ có `same_bucket_as`; không dùng phủ định `phrase` trùng một phần tên sản phẩm; không chặn `review`/`reviews`.

### 2. `gads-campaign-builder`
- **Cấu trúc mặc định**: `Tier1_Core` (~80% ngân sách, tối đa `<=3` Ad Groups để gom tín hiệu Smart Bidding) và `Tier2_Niche` (~20% ngân sách). Chỉ bật Google Search Network, ngôn ngữ English, `Purchase` là Primary Conversion.
- **Kiểm soát RSA & Chính sách**: Headline `<=30`, Description `<=90`, Path `<=15`, tối đa `1` dấu `!`, chặn từ vi phạm (`official`, `fast shipping` khi ship chậm, `#1`, `best`, `authentic`, IN HOA sai quy cách).
- **An toàn vận hành**: Camp xuất ra luôn ở trạng thái `Paused` để người dùng rà soát trên Google Ads Editor trước khi bật tay.

### 3. `gads-account-audit`
- **Thứ tự kiểm toán bắt buộc** (lỗi tầng trên quyết định tầng dưới):
  1. **Conversion tracking**: `Purchase` phải là `Primary` & *Recording conversions*; `Add to Cart`/`Begin Checkout`/`Page View` để `Secondary`; trên Shopify Checkout Extensibility dùng Customer Events Custom Pixel (`analytics.subscribe('checkout_completed', ...)` — tham chiếu mẫu `shopify_purchase_pixel_<CID>.js`) và **chỉ giữ 1 nguồn bắn** để tránh đếm đúp; bật Enhanced Conversions + gửi `transaction_id`.
  2. **Từ phủ định chặn nhầm**: Chạy `conflicts` để phát hiện cụm phủ định chặn từ khóa chạy chính.
  3. **Bid & ngân sách**: So CPC trung bình thực tế với Top of page bid high (`1.2–1.5x`).
  4. **Cấu trúc & chính sách**: Tắt Search Partners & Display, Location đặt *Presence*, kiểm tra mục *Policy* tránh *Misrepresentation*.
  5. **Landing page**: Đối chiếu claim trên quảng cáo, review thật, FAQ, thông tin pháp nhân và chính sách ship/hoàn tiền.

### 4. `gads-guardian-script`
- **3 khối chức năng trong `guardian.js` (dùng GAQL `AdsApp.search`, không dùng AWQL cũ)**:
  - **A. Conversion health**: Log `[!]` + gửi email nếu đạt `tag_alert_clicks` mà có `0` conversion.
  - **B. Search-term shield**: Chỉ thêm phủ định **`[exact]`** (khớp nguyên từ cho `toxic_tokens` hoặc cụm vượt `waste_cost` mà `0` conversion, bỏ qua `protected_phrases` và cụm `>10` từ).
  - **C. Bid guard**: Tự chỉnh CPC theo Abs. Top IS (`+10%` / `-8%` trong biên `[min, max]`) — **chỉ áp dụng cho camp Manual CPC**.
- **An toàn**: `DRY_RUN=true` mặc định; luôn kiểm tra cú pháp bằng `node --check products/<slug>/out/guardian.js` và Preview Logs trước khi chuyển `DRY_RUN` sang `false`.

### 5. `gads-14day-optimizer`
- **3 pha chuyển đổi dựa theo dữ liệu thật (Data-Gated, không theo ngày lịch)**:
  - **Pha 1 — Khởi động (`< maxconv_at`, mặc định `15` conv)**: `Maximize Clicks` + trần CPC; chỉnh trần mỗi `12h` theo Abs. Top % (`<65%` tăng `+10%`, `>88%` giảm `-8%`), dọn search terms mỗi tối.
  - **Pha 2 — Máy học (`15–30` conv)**: Chuyển `Maximize Conversions`, **không đặt Target trong `48h` đầu**, giữ nguyên cấu hình `3–5` ngày.
  - **Pha 3 — Scale (`>= 30` conv & CPA đạt ngưỡng)**: Đặt `Target CPA` (hoặc `tROAS`) sát hiệu suất 7 ngày (`±10–15%`), tăng ngân sách `+20%` mỗi `48h` nếu CPA 7 ngày thấp hơn CPA hòa vốn gói thấp nhất.
- **Ngưỡng dừng khẩn cấp**: Nếu CPA vượt trần hòa vốn 3 ngày liên tiếp → giảm ngân sách `30%` và audit lại search terms / tracking ngay.
