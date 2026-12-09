---
name: gads-forensic-realtime-pnl-bot
description: "Kỹ năng kiểm toán pháp y số liệu & xây dựng hệ thống P&L dòng tiền thật (Cash-Basis) Google Ads + Shopify/E-commerce, Google Sheets dashboard và Telegram Bot báo đơn. BẮT BUỘC kích hoạt bất cứ khi nào người dùng xây dựng hoặc kiểm toán hệ thống báo cáo lãi lỗ P&L, đối soát CPA/CPC/ROAS/tiền nạp Billing, quy đổi múi giờ GMT+7 & USD, tách phí cổng thanh toán/giá vốn thật, sửa bot Telegram mất tin, hoặc nghi ngờ số liệu bị lệch, trễ hay 'bịa' (ví dụ Google Ads UI báo CPA cao bất thường)."
---

# Forensic Realtime P&L & Telegram Bot (`gads-forensic-realtime-pnl-bot`)

> **Triết lý cốt lõi:** Tuyệt đối không dùng công thức ước tính cứng (`2.9% + $0.30`, bảng giá vốn nháp, tỷ giá live làm trôi ngày cũ) và không bao giờ phán quyết nhóm quảng cáo trong ngày dựa vào cột `CPA` trên giao diện Google Ads. Mọi quyết định scale hay cắt lỗ phải dựa trên **Dòng tiền mặt thật (`Cash-Basis Net Profit`)** quy chuẩn về **`GMT+7` & `USD`**, đối soát theo **`ad_id / ad_group_id / keyword` trên đơn hàng đã thu tiền thật**.

---

## 1. Bài Học Sống Còn #1: "Ảo Giác CPA Cao Trên Giao Diện Google Ads"

### Cơ chế lệch pha thời gian thực
- **Chi phí & Click (`cost_micros`, `clicks`)**: Google Ads trừ tiền và ghi click gần như tức thời (độ trễ **15–30 phút**).
- **Chuyển đổi (`conversions`)**: Đi trễ **3–6 tiếng** (độ trễ gán attribution & xử lý tín hiệu) VÀ bị hụt vĩnh viễn **`~18%–20%`** do Safari ITP, trình chặn quảng cáo (AdBlock) và ví thanh toán nhanh (Shop Pay, Apple Pay, PayPal Express).
- **Hệ quả nguy hiểm**: Trong 2–6 giờ đầu của một nhóm quảng cáo đang thắng lớn, tử số (`Spend`) nhảy trước còn mẫu số (`Conversions`) đứng yên → giao diện Google Ads hiển thị `CPA` cao vọt giả tạo, khiến người vận hành tắt nhầm đúng nhóm quảng cáo đang đẻ ra tiền.

### Dẫn Chứng Thực Tế Đã Kiểm Chứng (Ẩn Danh)
- Một nhóm quảng cáo mới lên tiêu **`$151.31`** (`48 clicks`).
- Trên giao diện Google Ads tại thời điểm kiểm tra chỉ hiển thị **`4.00 chuyển đổi`** → báo **`CPA = $37.83`** (tưởng đắt sắp lỗ so với ngưỡng mục tiêu).
- Khi đối soát mã mẫu quảng cáo (`ad_id`) trên các đơn Shopify **đã thu tiền thật** cùng khung giờ: hệ thống ghi nhận đã nổ **`12 đơn thật`** (`CVR = 25.0%`), **`CPA thật = $12.61`**, mang lại lãi ròng đút túi **`+$396.52`** chỉ sau 5 tiếng!

### Quy Tắc Sắt Đá Khi Vận Hành Intraday
1. **Cấm** phán xét hoặc tắt nhóm quảng cáo trong ngày chỉ dựa vào cột `CPA` trên Google Ads UI.
2. Luôn đối soát **`Real Paid Orders`** theo cặp khóa **`ad_id / ad_group_id / keyword (utm_term)`** trên đơn đã thu tiền thật (`financial_status: paid / partially_paid`).
3. Luôn đặt bảng đối soát song song **`Đơn thật (Cash)` vs `Pixel Conv`** (`Pixel Capture Rate = Pixel_Conv / Real_Paid_Orders`) để nhận diện sớm nhóm bị hụt Pixel ~20% nhưng vẫn sinh lời cao.

---

## 2. Kiến Trúc Đồng Bộ Chi Phí Ads Chuẩn `GMT+7` & `USD` (Zero-CDP)

### 2.1. GAQL Cloud-to-Cloud 12 Phút/Lần (Tắt Máy / Tắt Chrome Vẫn Chạy)
- Cài **`5` bản Google Ads Script** chạy so le nhau **12 phút/lần** trên mỗi tài khoản, truy vấn GAQL theo `segments.hour` và đẩy trực tiếp về Google Sheet (`YOUR_SPREADSHEET_ID_PLACEHOLDER`).
- Watcher / Bot đọc lại từ Sheet **3 phút/lần** → **100% Zero-CDP** (không phụ thuộc trình duyệt Chrome mở tay, không bị văng phiên đăng nhập).
- Truy vấn bắt buộc **4 cấp độ chi tiết** + `TODAY` Competitive Metrics:
  1. **Campaign (`campaign` + `segments.hour`)**: Tổng chi, Clicks, Impressions từng giờ.
  2. **Ad Group (`ad_group` + `segments.hour`)**: Kèm bảng map ngược **`ad_id -> ad_group`** để gán chính xác các đơn chỉ có `ad_id` mà thiếu tên nhóm.
  3. **Từ khóa (`keyword_view`)**: Xuất `CPA thật` từng từ khóa & cảnh báo **Từ khóa đốt tiền (`0` đơn)** vượt ngưỡng `1.5x tCPA`.
  4. **Hiển thị & Cạnh tranh (`TODAY`)**: Kéo `% Top` (`metrics.search_top_impression_share`) và `% Abs Top 1` (`metrics.search_absolute_top_impression_share`) trong ngày + dùng **Scheduled Google Sheet cho `Auction Insights`** để theo dõi đối thủ đè giá mỗi ngày.

```sql
-- Mẫu GAQL Ad Group & Ad ID map ngược (chạy trong Google Ads Script)
SELECT
  campaign.id, campaign.name,
  ad_group.id, ad_group.name,
  ad_group_ad.ad.id,
  segments.date, segments.hour,
  metrics.cost_micros, metrics.clicks, metrics.impressions, metrics.conversions
FROM ad_group_ad
WHERE segments.date DURING LAST_7_DAYS
  AND metrics.impressions > 0

-- Mẫu GAQL Keyword + % Top / % Abs Top 1 trong ngày (TODAY)
SELECT
  campaign.id, ad_group.id,
  ad_group_criterion.keyword.text, ad_group_criterion.keyword.match_type,
  metrics.cost_micros, metrics.clicks, metrics.conversions,
  metrics.search_top_impression_share, metrics.search_absolute_top_impression_share
FROM keyword_view
WHERE segments.date DURING TODAY
  AND metrics.impressions > 0
```

### 2.2. Quy Đổi Múi Giờ Động Qua IANA Timezone (`Intl.DateTimeFormat`)
- **Cấm tuyệt đối** hardcode offset tĩnh như `-8` cho `America/Los_Angeles`. Vào mùa Hè Mỹ (**DST / `PDT UTC-7`**, từ tháng 3 đến tháng 11), offset tĩnh sẽ làm lệch **1 giờ biên ngày `00:00 GMT+7`**, đẩy chi phí giờ vàng sang sai ngày.
- Dùng `Intl.DateTimeFormat` kết hợp IANA Timezone động của từng tài khoản:

```js
// Quy đổi chuẩn bucket (date_tk, hour_tk) -> (date_gmt7, hour_gmt7), tự xử lý DST
function toGmt7Bucket(accountDate, accountHour, accountIanaTz) {
  const probeUtc = Date.parse(`${accountDate}T${String(accountHour).padStart(2, '0')}:30:00Z`);
  const parts = new Intl.DateTimeFormat('en-CA', {
    timeZone: accountIanaTz,
    hourCycle: 'h23',
    year: 'numeric', month: '2-digit', day: '2-digit', hour: '2-digit'
  }).formatToParts(new Date(probeUtc));
  const map = Object.fromEntries(parts.map((p) => [p.type, p.value]));
  const tzMinutesOffset = (Date.parse(`${map.year}-${map.month}-${map.day}T${map.hour}:30:00Z`) - probeUtc) / 60000;
  const realUtcMs = Date.parse(`${accountDate}T${String(accountHour).padStart(2, '0')}:00:00Z`) - tzMinutesOffset * 60000;
  const gmt7 = new Date(realUtcMs + 7 * 3600 * 1000);
  return {
    dateGmt7: gmt7.toISOString().slice(0, 10),
    hourGmt7: Number(gmt7.toISOString().slice(11, 13))
  };
}
```

### 2.3. Chốt Sổ Giao Thừa 2 Tầng (`Two-Stage Midnight Seal`)
1. **`00:05 GMT+7` — Soft Seal FX (Đóng Băng Tỷ Giá):**
   - Khóa ngay tỷ giá ngoại tệ của ngày hôm qua (ví dụ `SGD -> USD`) thành **giá trị số tĩnh** (cấm để công thức sống `=$B$2` làm nhảy toàn bộ chi phí các ngày cũ mỗi khi tỷ giá hôm nay đổi).
   - Cộng tùy chọn **`BANK_FX_MARKUP` (`~1.5%–3.0%`)** phản ánh đúng phí chuyển đổi ngoại tệ thực tế của thẻ ngân hàng.
2. **`06:00 GMT+7` — Hard Seal Cost (Khóa Cứng Chi Phí):**
   - Chờ Google Ads cập nhật xong click trễ khung `21:00–23:59` và trừ xong **hoàn tiền Click ảo (`Invalid Clicks`)** rồi mới khóa cứng vĩnh viễn.
   - **Cấm khóa non lúc `01:30 GMT+7`**: khóa quá sớm sẽ ghi nhận chi phí thô, bỏ lỡ khoản tiền Google hoàn lại do click không hợp lệ.

### 2.4. Kiểm Toán Ví Billing, Nợ Ngưỡng (`Threshold`) & Bẫy Sổ Cái Sheet
- **Chống bẫy cào UI cộng dồn & lẫn nợ ngưỡng**: Luôn đối soát bất biến mỗi ngày:
  `Tổng chi Sổ cái <= Tổng tiền nạp Billing - Số dư ví còn lại`
  *(tách riêng khoản nợ ngưỡng `Threshold` chưa xuất tiền mặt khỏi chi phí thực chi trên thẻ)*.
- **Chống bẫy trần dòng Sheet (`Ledger is full`)**: Thiết kế dải dòng mở **`2,500+` dòng** (tránh khóa cứng `A10:L40`) để sổ cái không bị đầy sau vài tuần chạy scale.
- **Bảo toàn `Clicks` GMT+7**: Lưu bền vững `Clicks` GMT+7 xuống Sheet (vì cache phân đoạn giờ chỉ giữ ngắn ngày — nếu cụt cache `3.5` ngày sẽ làm `CPC` ngày biên vọt ảo **gấp `9.5` lần**). Cấm chia `Spend 1 Campaign` cho `Clicks cả Tài khoản`.
- **Chống trượt dòng công thức (`Row Shift`)**: Mọi công thức đọc từ tab `'Đơn hàng'` bắt buộc bọc qua **`INDIRECT(...)`** khi chèn đơn mới ở đầu bảng.

---

## 3. Đối Soát Dòng Tiền Thật 100% (`Cash-Basis Net Profit`)

Loại bỏ toàn bộ các công thức "bịa" ước tính cứng ở cả 2 tầng **Thanh Toán** và **Nhà Cung Cấp**:

### 3.1. Tầng Thanh Toán (`Shopify Payments Balance Transactions`)
- **Dùng `Shopify Read-Only Admin API Token` (Zero-CDP)** thay cho đọc ké tab Chrome (dễ "chết im lặng" khi hết phiên hoặc đóng tab).
- **Xóa bỏ hoàn toàn công thức cứng `2.9% + $0.30`**: Thực tế **`~23%` đơn Mỹ** bị trừ phí cao hơn mức này:
  | Phương thức / Loại thẻ | Mức phí thực tế | Ghi chú hạch toán |
  |---|---|---|
  | Thẻ nội địa Mỹ chuẩn | `2.9% + $0.30` | Chỉ chiếm ~77% đơn |
  | **PayPal Wallet** | `3.49% + $0.49` | Cao hơn đáng kể |
  | **Amex / Commercial Card** | `3.5% + $0.30` | Phí thẻ doanh nghiệp |
  | **Shop Pay Installments / Affirm** | **`5.9% + $0.30`** | **Gấp đôi mức chuẩn!** |
  | **Thẻ quốc tế (`CA / AU / UK`)** | **`+1.0%` Cross-border** | Cộng chồng lên phí gốc |
  | **Shop Cash (`shop_cash`)** | Tách dòng riêng | Không gộp lẫn doanh thu thẻ |
  → Luôn kéo `fee` & `net` thật từ endpoint `shopify_payments/balance/transactions.json`.
- **Thuế tiểu bang Mỹ ẩn (`tax_adjustment` debits)**: Đơn mua qua **Shop App** thường gộp thuế bang ẩn bên trong `total_price`, sau đó bị Shopify khấu trừ thẳng khỏi Payout — bắt buộc trừ dòng `tax_adjustment` ra để không cộng khống doanh thu.
- **Hoàn tiền (`Refund`), Hủy đơn & `Chargeback`**:
  - Trừ thẳng `refund` (kể cả trạng thái **`pending / deferred refund`**) vào Doanh thu ròng, **giữ lại phí cổng thanh toán không được hoàn**.
  - Khi bị **`Chargeback / Dispute`**: trừ tiền đơn + **`$15.00` phí phạt dispute**.
  - Quét sự kiện **`payout_failure`** để bắn cảnh báo Telegram ngay lập tức.

### 3.2. Tầng Giá Vốn Nhà Cung Cấp (Fulfillment / Supplier Basecost)
1. **Ghi hóa đơn giá vốn thật + Số dư ví NCC**: Thay thế hoàn toàn bảng giá ước tính cứng (tránh sai nặng ở combo 4 món, phí ship quốc tế `CA/AU`, phụ kiện nhỏ).
2. **Lọc đúng tên Store (`store_name`)**: Khi 1 tài khoản NCC nối nhiều shop, bắt buộc lọc theo đúng `store_name` để tránh đụng trùng mã đơn `#1001` của shop khác.
3. **Bật phân trang hết 100% đơn**: Lặp qua mọi trang API (`while (hasNextPage)`) — cấm cắt cụt `pageSize: 200` làm kẹt hàng trăm đơn đã gửi ở trạng thái đang xử lý.
4. **Công thức động & Khóa quyền ghi cột**: Cột Lãi ròng luôn dùng công thức động `=ROUND(G-H-I; 2)` và thống nhất 1 chuỗi trạng thái duy nhất (`Single Writer per Column`) để 2 script không ghi đè kéo co nhau.

---

## 4. Chuẩn Hóa UTM, `Paid CPA vs Blended CPA` & Độ Tin Cậy Bot Telegram

### 4.1. ValueTrack, `srsltid` Organic & First-Touch Persistence
- **Tracking Template chuẩn trên Google Ads**:
  `{lpurl}?utm_source=google&utm_medium=cpc&utm_campaign={campaignid}&adgroup={adgroupid}&ad_id={creative}&utm_term={keyword}&matchtype={matchtype}&device={device}`
- **Parser phía Backend**: Đọc đủ `matchtype`, `device`, `adgroup`, `utm_campaign || gad_campaignid`, `gclid / gbraid / wbraid`, `ad_id`.
- **Tách nguồn `$0` Ads**: Tham số **`srsltid`** là **Google Organic SEO (`$0` Ads)**; đơn từ **`Shop App`** tự nhiên cũng có **`$0` Ads** — tuyệt đối không gộp vào chi phí hoặc đơn Paid Ads.
- **First-Touch UTM Persistence**: Cài script storefront lưu UTM chạm đầu vào `localStorage` và đồng bộ lên **Shopify Cart `note_attributes`** (`/cart/update.js`) để chống mất UTM qua Safari ITP hoặc khách quay lại ở phiên khác:

```js
// First-Touch UTM Persistence (chạy trên storefront, giữ nguyên chạm đầu trong 30 ngày)
(function persistFirstTouchUtm() {
  const keys = ['utm_source', 'utm_medium', 'utm_campaign', 'gad_campaignid', 'adgroup', 'ad_id', 'utm_term', 'matchtype', 'device', 'gclid', 'gbraid', 'wbraid', 'srsltid'];
  const qs = new URLSearchParams(window.location.search);
  const incoming = {};
  keys.forEach((k) => { if (qs.get(k)) incoming[k] = qs.get(k); });
  if (Object.keys(incoming).length > 0 && !localStorage.getItem('ft_utm_v1')) {
    localStorage.setItem('ft_utm_v1', JSON.stringify({ ...incoming, landing_ts: Date.now() }));
  }
  const saved = localStorage.getItem('ft_utm_v1');
  if (saved) {
    fetch('/cart/update.js', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ attributes: { _ft_utm: saved } })
    }).catch(() => {});
  }
})();
```

- **Hiển thị song song `Paid CPA` vs `Blended CPA`**:
  - `Paid CPA` = `Chi Ads / Đơn nguồn Paid Ads` → căn cứ duy nhất để chỉnh thầu `tCPA`.
  - `Blended CPA` = `Chi Ads / (Đơn Paid + Đơn Organic)` → theo dõi sức khỏe tổng, cấm dùng để hạ `tCPA`.

### 4.2. Chống Mất Tin Nổ Đơn Telegram (`2-Phase Outbox + Retry`)
- Tách **đồng bộ Google Sheet** độc lập hoàn toàn với **luồng gửi Telegram** (lỗi 1 bên không bao giờ kéo chết bên còn lại).
- Dùng **Outbox 2 pha + Retry lỗi mạng 3 lần**:
  1. Ghi hàng đợi trạng thái `pending` theo khóa duy nhất `order_id`.
  2. Gửi Telegram (tối đa **3 lần retry** với backoff `1s -> 3s -> 7s` khi lỗi mạng hoặc HTTP `429`).
  3. **CHỈ đánh dấu `notified / sent` SAU KHI nhận được `message_id` hợp lệ** từ Telegram Bot API.
- **Mẫu tin nổ đơn 4 dòng chuẩn trên Mobile**:
  - Dòng 1: `🛒 Đơn #<MaDon> | $<DoanhThu> | [<QuocGia>] | TK <RutGon|Organic>`
  - Dòng 2: `🔑 Key: <utm_term> (<matchtype>/<device>) | Nhóm: <adgroup>`
  - Dòng 3: `📉 Paid CPA: $<PaidCPA> (Blended: $<BlendedCPA>) | 💰 Lãi thật: +$<LaiRong>`
  - Dòng 4: `📊 Hôm nay: <SoDon>đ | Paid CPA: $<PaidCPA_HN> | Ròng: +$<LaiRong_HN>`
- Cấu hình bảo mật: Toàn bộ `BOT_TOKEN`, `CHAT_ID`, Shopify Token và Spreadsheet ID (`YOUR_SPREADSHEET_ID_PLACEHOLDER`) lưu trong `.env` ngoài repo.

---

## 5. Quy Trình Kiểm Toán P&L 5 Bước & Tài Liệu Tham Chiếu Đầy Đủ

1. **Bước 1 — Nguồn Ads & Múi giờ**: Xác minh IANA timezone, lịch 2 tầng (`00:05` FX + `06:00` Hard Seal), dải dòng `2,500+`, `Clicks` lưu cứng và bất biến `Sổ cái <= Billing Top-up - Ví còn lại`.
2. **Bước 2 — Thanh toán thật**: Xác minh `balance/transactions.json`, `tax_adjustment`, `refund/pending`, `chargeback ($15)`, `payout_failure`.
3. **Bước 3 — Giá vốn NCC**: Xác minh `store_name` filter, phân trang 100%, số dư ví NCC, công thức `=ROUND(...)` & Single Writer per Column.
4. **Bước 4 — Attribution & CPA**: Tách `Paid CPA` vs `Blended CPA`, tách `srsltid` (`$0`), đối chiếu `Real Paid Orders` vs `Pixel Conv` theo `ad_id` (tránh bẫy `$37.83 vs $12.61`).
5. **Bước 5 — Rà soát 22 Bẫy Pháp Y**: Mở tài liệu tham chiếu chi tiết kèm công thức khắc phục từng xu cho toàn bộ 22 bẫy đã bắt sống trên hệ thống 1,000+ đơn:
   - [references/22-forensic-pitfalls-and-cash-pnl.md](references/22-forensic-pitfalls-and-cash-pnl.md)
