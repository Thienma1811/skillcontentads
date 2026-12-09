# Tổng Quan Kiến Trúc Dự Án Dropshipping & Google Ads (`<PRODUCT_SLUG>` — Anonymized)

> **Phân loại:** `06_PROJECT_SPECIFIC` (Tài liệu tham chiếu kiến trúc dự án, đã **ẩn danh hóa 100%** CID, Google Sheet ID, store slug, domain thật, conversion tag và email).  
> **Nguồn audit:** `D:\7. Nghiên cứu + chạy GG Drop\README.md`, `adamshistory_us.md`, `tools/gadskit.py`, `products/_template/product.json`.

---

## 1. Mục Tiêu & Mô Hình Kinh Doanh Cốt Lõi

- **Mô hình**: D2C E-commerce trên Shopify (`https://<STORE_DOMAIN>`), tập trung vào sản phẩm vật lý biên lợi nhuận cao dạng sưu tầm / giáo dục / quà tặng (single unit + multi-pack combo 2–3 units để kéo AOV vượt ngưỡng freeship).
- **Chiến lược thu hút nhu cầu (Demand Capture)**:
  - Hớt lại lượng tìm kiếm chủ động trên Google Search phát sinh từ nhận diện thị trường / video ads của đối thủ (`<COMPETITOR_1_DOMAIN>`, `<COMPETITOR_2_DOMAIN>`).
  - Tập trung chiếm vị trí **Absolute Top (#1)** với thông điệp nhấn mạnh quy cách vật lý thật (bìa cứng, gấp mở, chất lượng in) và giao hàng nội địa rõ ràng.

---

## 2. Kiến Trúc Bộ Công Cụ `Google Ads Dropship Kit`

Thư mục dự án tổ chức theo chuẩn **"Single Source of Truth"** tại `products/<PRODUCT_SLUG>/product.json`:

```text
<PROJECT_WORKSPACE_ROOT>/
├── .claude/skills/                  # 5 skill vận hành Google Search Ads
│   ├── gads-keyword-research/
│   ├── gads-campaign-builder/
│   ├── gads-account-audit/
│   ├── gads-guardian-script/
│   └── gads-14day-optimizer/
├── tools/
│   └── gadskit.py                   # CLI Python 3.10+ thuần (chỉ dùng stdlib)
└── products/
    ├── _template/product.json       # Hồ sơ mẫu cho sản phẩm mới
    └── <PRODUCT_SLUG>/
        ├── product.json             # Nguồn sự thật duy nhất (economics, research, negatives, campaigns, ads, guardian, optimizer)
        ├── gkp/*.csv                # Dữ liệu export từ Google Keyword Planner (UTF-16 TSV / CSV)
        └── out/                     # Đầu ra tự sinh (không sửa tay):
            ├── keywords.json
            ├── research.md
            ├── editor_import.csv
            ├── ads_preview.md
            ├── guardian.js
            ├── terms_review.md
            └── negatives_to_add.txt
```

### Luồng Xử Lý Chuẩn 5 Bước (`gadskit.py`)

```text
research  -->  conflicts  -->  build  -->  guardian  -->  (bật camp tay)  -->  terms (mỗi 1–2 ngày)
```

1. `python -I tools/gadskit.py research products/<PRODUCT_SLUG> products/<PRODUCT_SLUG>/gkp`: Gom bucket trùng lặp của Keyword Planner (khử trùng volume), phân tầng `tier1` / `tier2` / `competitor` / `negative` / `review`, tính CPA hòa vốn theo từng mức combo.
2. `python -I tools/gadskit.py conflicts products/<PRODUCT_SLUG> --negatives <file>`: Kiểm tra danh sách từ khóa phủ định hiện hữu xem có chặn nhầm từ khóa mục tiêu hay không (`exit 1` nếu phát hiện xung đột).
3. `python -I tools/gadskit.py build products/<PRODUCT_SLUG>`: Sinh mẫu RSA (kiểm tra giới hạn ký tự Headline `<=30`, Description `<=90`, Path `<=15`, từ cấm chính sách) và xuất `editor_import.csv` (trạng thái camp mặc định `Paused`).
4. `python -I tools/gadskit.py guardian products/<PRODUCT_SLUG>`: Sinh Google Ads Script GAQL (`DRY_RUN=true` mặc định) với 3 khối: cảnh báo thẻ conversion, tự phủ định `[exact]` search terms rác/tốn tiền, và giữ Top 1 cho Manual CPC.
5. `python -I tools/gadskit.py terms products/<PRODUCT_SLUG> <search_terms.csv>`: Phân tích báo cáo Search Terms thực tế, đề xuất từ phủ định `[exact]`, ứng viên từ khóa mới và pha bidding tiếp theo.

---

## 3. Kiến Trúc Chiến Dịch & Lộ Trình Tối Ưu Thuật Toán Google Ads

### 3.1. Phân Tách Chiến Dịch Theo Ý Định (Intent-Based + Hagakure)
- **Chiến dịch 1 — High-Intent Core (`~70–80%` ngân sách)**: Nhắm thẳng tên sản phẩm, biến thể lịch sử và quy cách vật lý (`Exact` + `Phrase` chọn lọc), gộp ít Ad Group để dồn tín hiệu chuyển đổi cho Smart Bidding (`30–50 conversions/tháng`).
- **Chiến dịch 2 — Audience Discovery / Niche (`~20–30%` ngân sách)**: Nhắm các tệp nhu cầu ngách (giáo dục tại nhà, nghiên cứu, quà tặng theo mùa).
- **Lá chắn phủ định ngày 1**: Chặn nhóm truy vấn miễn phí/file số (`free`, `pdf`, `download`, `printable`, `online`), nhầm tên riêng/địa danh, và đồ cũ/wiki; tuyệt đối không dùng phủ định `phrase` cắt vào cụm tên sản phẩm.

### 3.2. Chuẩn Tín Hiệu Chuyển Đổi & An Toàn Chính Sách
- **Primary Conversion**: Chỉ giữ duy nhất `Purchase` kèm giá trị đơn hàng động và `transaction_id` khử trùng (tích hợp Shopify Custom Pixel `checkout_completed` với `<GOOGLE_ADS_CONVERSION_ID>` hoặc 1 nguồn tracking duy nhất tránh đếm lặp).
- **Secondary Conversion**: `Add to Cart`, `Begin Checkout`, `Page View` chỉ để quan sát.
- **Enhanced Conversions**: Bắt buộc hash thông tin khách hàng cấp độ first-party để khôi phục tín hiệu mất do chặn cookie.
- **Mạng & Vị trí**: Tắt *Search Partners* và *Display Network*; mục tiêu vị trí dùng *Presence* (hiện diện thực tế).

### 3.3. Lộ Trình 3 Pha Dựa Trên Dữ Liệu (Data-Gated)
1. **Pha 1 — Khởi động (`< 15` conversions)**: `Maximize Clicks` có trần `Max CPC Limit` (`~1.2–1.5x` top-of-page bid high), điều chỉnh theo `Impr. (Abs. Top) %` và lọc Search Terms hằng ngày.
2. **Pha 2 — Máy học (`15–30` conversions)**: Chuyển `Maximize Conversions` (không đặt Target cứng trong `48h` đầu), giữ ổn định để thuật toán học tín hiệu thật.
3. **Pha 3 — Scale (`>= 30` conversions & CPA đạt ngưỡng)**: Đặt `Target CPA` hoặc `Target ROAS` sát hiệu suất 7 ngày (`±10–15%`), tăng ngân sách tối đa `+20%` mỗi `48h` khi biên lãi ròng dương.

---

## 4. Hệ Sinh Thái Đa Kênh & Tối Ưu AOV/CRO

- **Google Shopping & Free Listings (GMC)**: Song song hóa Search Text + Shopping ("gọng kìm SERP"), tối ưu Product Title theo cấu trúc `[Tên sản phẩm] + [Đặc tính vật lý] + [Quy cách] + [Đối tượng]`.
- **Microsoft Ads (Bing Search & Shopping)**: Import cấu trúc từ Google Ads để khai thác tệp khách hàng tuổi trung niên/desktop Windows với CPC thường thấp hơn.
- **Meta Ads (Retargeting + ASC)**: Bám đuổi tệp `View Content` / `Add to Cart` 7–14 ngày từ traffic Google để nâng ROAS tổng thể.
- **Email/SMS & Post-Purchase Upsell**: Thu email qua ưu đãi đầu phễu, khôi phục Abandoned Checkout (1h / 12h / 24h) và upsell 1-click sau thanh toán.
- **Order Bumps & Bundle Ladder**: Đưa phụ kiện biên cao và gói combo 3 cuốn để đẩy AOV lên mức đủ thắng đấu giá Top 1.

---

## 5. Kiến Trúc Tracking Live & Báo Cáo `GMT+7 · USD` (Read-Only)

- **Nguyên tắc Zero-Touch**: Mọi script giám sát chỉ đọc dữ liệu qua Chrome CDP (`127.0.0.1:19222`), tuyệt đối không thay đổi cấu hình camp đang chạy.
- **Chuẩn hóa múi giờ & tiền tệ**: Quy đổi phân đoạn giờ từng tài khoản (`<CID_TK_1>`, `<CID_TK_2>`, `<CID_TK_3>`) về đúng khung `00:00–23:59 GMT+7` và đồng `USD`, tách riêng đơn `Organic` (`Chi Ads = $0.00`, `CPA = $0.00`).
- **Google Sheet Hub (`<GOOGLE_SHEET_ID>`)**: Gồm 3 tab hiển thị (`Tổng Quan`, `Hiệu Quả Từ Khóa`, `Đơn hàng`) dùng công thức `INDIRECT()` chống trượt dòng + 2 tab ẩn hạch toán giờ & campaign.
- **Telegram Bot (`<TELEGRAM_BOT_HANDLE>`)**: Thông báo nổ đơn tức thời 4 dòng + tổng hợp định kỳ qua cấu hình `.env.dropship` cục bộ (bị chặn khỏi Git).
- **Thông tin liên hệ vận hành**: `<CONTACT_EMAIL>` *(lưu cục bộ, không đưa vào kho tri thức công khai)*.
