# Knowledge Base: Quy Đổi Múi Giờ, Tỷ Giá, CPA Theo Campaign & Tách Organic

> **Nguồn đúc kết:** Hệ thống kế toán hiệu suất `build_realtime_sheet_hub.mjs`, `read_live_ads_3tk.mjs`, `sync_sheet_and_ads.mjs`, `dropship_bot_summary.mjs`, `watch_new_orders.mjs` và các kế hoạch sửa lỗi lệch CPA (`PLAN-fix-tk-ids-and-cpa-parity.md`, `PLAN-unified-timezone-currency-pnl.md`).

---

## 1. Bẫy Lệch Ngày/Giờ Khi Gộp Nhiều Tài Khoản Google Ads

- **Hiện tượng:** Tài khoản `TK 352` chạy múi giờ `GMT+8`, `TK 660` chạy `GMT-4`, `TK 474` chạy `GMT-8`, trong khi Shopify lưu đơn theo giờ Việt Nam `GMT+7` (`Asia/Bangkok`).
- **Sai lầm hay gặp:** Kéo trực tiếp số tổng ngày `"Hôm nay"` trên UI của 3 tài khoản rồi cộng vào cột chi phí ngày `GMT+7`. Lúc `12:00 trưa GMT+7` ngày `D`, tài khoản `GMT-8` vẫn đang ở `21:00 tối ngày D-1`! Điều này làm chi phí bị nhảy sai ngày, kéo theo CPA và Lãi ròng theo ngày sai lệch nghiêm trọng.
- **Cách xử lý chuẩn:**
  - Luôn kéo dữ liệu ở cấp **từng giờ (`segments.date`, `segments.hour`)** và dịch từng giờ sang `GMT+7` bằng hàm `shiftAccountHourToVn(localDateIso, localHour, offsetHours)`.
  - Chỉ ghi một ngày `GMT+7` vào sổ cái khi **cả 2 đầu khung giờ `00:00` và `23:00` GMT+7** (tương ứng `2` ngày lịch gốc) đều đã được thu thập ở chế độ `hourly` (`computeCompleteGmt7Dates`), và đảm bảo sai số bảo toàn tổng chi `conservationDelta <= $0.01`.

---

## 2. Bẫy Đa Tiền Tệ (`USD` vs `SGD`) Khi Hợp Nhất Sổ Cái

- **Sai lầm:** Cộng gộp trực tiếp chi phí `SGD` của `TK 660` với `USD` của `TK 352` và `TK 474`, hoặc hardcode một tỷ giá cố định (ví dụ `0.74`) vào code khiến báo cáo lệch so với biến động tỷ giá thực tế (ví dụ `0.742 -> 0.7717`).
- **Quy chuẩn 2 lớp:**
  1. Lưu **nguyên chi phí & mã tiền tệ gốc** ở cột đầu vào của sổ cái (`'⏱️ Quy Đổi Ads GMT+7'`), không ghi đè mất số gốc.
  2. Tỷ giá live đặt tập trung tại **1 ô duy nhất** (`'⏱️ Quy Đổi Ads GMT+7'!$B$2`):
     ```excel
     =IFERROR(GOOGLEFINANCE("CURRENCY:SGDUSD"); 0,742)
     ```
     Mọi cột quy đổi `USD` (cả bảng TK `D10:D40`, bảng Campaign `I48:I95`, lẫn bảng đối chiếu giờ) đều nhân trực tiếp với `$B$2`.

---

## 3. Công Thức Phân Bổ CPA Theo Đúng Campaign / Tài Khoản (Thay Thế Chia Đều)

### Hai bẫy gây lệch số nghiêm trọng đã từng xảy ra
1. **Bẫy chia đều CPA chung:** Chia `Tổng Chi Ads toàn dự án / Tổng Đơn toàn dự án` làm đơn từ Campaign hiệu quả (`CPA $10`) bị gánh hộ phần đốt tiền của Campaign đắt (`CPA $23`), thậm chí đơn **Organic** cũng bị gán CPA ảo!
2. **Bẫy lệch parity giữa Telegram Bot vs Google Sheet (`$15.xx` vs `$11.61`):**
   - `watch_new_orders.mjs` bản cũ đọc `campInfo.cpa` (CPA **lũy kế nhiều ngày**), trong khi cột `K` trên Google Sheet `'Đơn hàng'` tính **CPA riêng của ngày hôm nay theo từng Campaign** (`Chi Ads ngày của Camp / Số đơn ngày của Camp`).
   - Ngoài ra, nếu chi phí Ads chỉ sync mỗi 2 tiếng trong khi đơn nổ liên tục trong giờ cao điểm, tử số Ads bị trễ làm CPA tạm tụt giả.

### Công thức & logic chuẩn đồng nhất 100% (Sheet ↔ Telegram ↔ Realtime Watcher)
1. **Trên Google Sheet (`'Đơn hàng'!K3:K` & `'⏱️ Quy Đổi Ads GMT+7'!A48:K95`):**
   - Mỗi đơn hàng thuộc ngày `B{r}` và Campaign `D{r}` tính CPA phân bổ theo đúng `(Ngày GMT+7, Campaign ID)`:
     $$\text{CPA}_{\text{đơn}} = \frac{\text{SUMIFS(Chi USD Camp theo ngày, Ngày = } B_r, \text{CampID = } D_r)}{\text{COUNTIFS(Đơn hàng theo ngày, Ngày = } B_r, \text{CampID = } D_r)}$$
   - Nếu là đơn từ các chiến dịch lịch sử cũ không nằm trong bảng Campaign active nhưng có nguồn `Google Ads`, mới fallback sang bảng tổng lịch sử (`legacySpend / legacyOrders`).
2. **Trong `watch_new_orders.mjs` (`resolveOrderCpa`):**
   - Ưu tiên lấy **`today.byCampaign[campaignId].adSpend / (today.byCampaign[campaignId].orders + extraOrders)`** (kết hợp tự làm mới chi phí Ads ngầm mỗi `15 phút` qua `build_hourly_audit_tab.mjs`) để **CPA báo đơn trên Telegram khớp tuyệt đối với cột `K` của Google Sheet**, đồng thời hiển thị thêm CPA 7 ngày (`7n: $...`) để tham chiếu xu hướng.

---

## 4. Tách Riêng `Organic = $0.00` & Loại Bỏ Chỉ Số `Lãi Trước Ads`

1. **Nguyên tắc `Organic = $0.00`:**
   - Đơn không có `cid` và nguồn khác `"Google Ads"` (Vào thẳng / Organic / Referring khác) **bắt buộc ép cứng `Chi Ads = $0.00` và `CPA = $0.00`**.
   - Trên Sheet `'📊 Tổng Quan'` Khối 2: tách riêng dòng **`Organic`** (`Chi Ads = 0`, `CPA = 0`, `ROAS = '—'`, `Lãi Ròng = Doanh Thu - Basecost LZ - Phí TT`) để không làm đẹp giả tạo hiệu quả của các tài khoản Paid Ads!
   - Trong code JS (`watch_new_orders.mjs`, `dropship_bot_summary.mjs`): chặn ngay từ dòng đầu tiên `if (!order || order.isOrganic) return 0;`.
2. **Loại bỏ chỉ số nhiễu `Lãi trước Ads` & Chuẩn hóa ID rút gọn:**
   - Chỉ giữ **`Lãi Ròng Thực = Doanh Thu - (Basecost LZ + Phí cổng TT) - CPA Phân Bổ`** để tránh ảo giác lợi nhuận trước khi trừ chi phí quảng cáo.
   - Khi hiển thị báo cáo trên Telegram / bảng tổng hợp, dùng ID rút gọn chuẩn (`TK 352`, `TK 660`, `TK 474`), tuyệt đối không phơi full CID 10 số.
