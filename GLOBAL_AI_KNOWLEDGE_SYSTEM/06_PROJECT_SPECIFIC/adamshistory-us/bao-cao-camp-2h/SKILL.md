---
name: bao-cao-camp-2h
description: "[PROJECT-SPECIFIC TEMPLATE] Quy chuẩn báo cáo định kỳ mỗi 2 tiếng (hoặc khi anh Dũng gọi kiểm tra camp) cho dự án Google Ads & Shopify Dropshipping (<PROJECT_STORE_DOMAIN>). Chuẩn hóa 100% về 1 khung giờ Việt Nam (GMT+7) & đồng USD, KHÔNG ĐỤNG TỚI TÀI KHOẢN GOOGLE ADS."
---

# SKILL & PLAN CHUẨN: BÁO CÁO ĐỊNH KỲ CAMP GOOGLE ADS & SHOPIFY (`bao-cao-camp-2h` · `GMT+7 · USD`)

> **[PROJECT-SPECIFIC TEMPLATE]**  
> Bản tham chiếu đã **ẩn danh hóa 100%** tên shop, CID 10 số, Google Sheet ID và handle Telegram bot thật.  
> **KHÔNG** cài đặt skill này vào Global Skills (`~/.gemini/config/skills/`); chỉ đặt trong `<PROJECT_WORKSPACE_ROOT>/.agent/skills/bao-cao-camp-2h/` khi làm việc trong dự án dropshipping tương ứng.

Bất cứ khi nào đến lịch tự động 2 tiếng/lần hoặc khi Anh Dũng iu yêu cầu *"Báo cáo camp / Check camp"* từ điện thoại, bắt buộc tuân thủ nguyên tắc **100% Zero-Touch Google Ads** (tuyệt đối không chạm vào cài đặt hay tài khoản Ads đang chạy) và thực hiện đúng quy trình 2 bước chuẩn `GMT+7 · USD` dưới đây:

---

## 1. Cấu Trúc Google Sheet Chuẩn Mới (3 Tab Hiển Thị + 2 Tab Ẩn Kỹ Thuật)

- **3 Tab Hiển Thị Chính (cho Anh Dũng theo dõi trực tiếp):**
  1. `'📊 Tổng Quan'`:
     - **Khối 1 (Thời gian):** `Hôm nay` · `Hôm qua` · `7 ngày` · `Lũy kế` (Đơn · DT · AOV · Basecost + Phí TT · Chi Ads GMT+7 · CPA · ROAS · Lãi Ròng · Biên · Trạng Thái).
     - **Khối 2 (Tài khoản rút gọn):** `<TK_A>` · `<TK_B>` · `<TK_C>` · `Organic` (`$0` Ads / `$0` CPA) · `TK Cũ` · `⚡ Cụm 3 TK Live` · `🏆 Tổng Dự Án`.
     - **Khối 3 (Xu hướng 7 ngày):** Doanh thu, Chi Ads GMT+7, CPA, ROAS, Lãi Ròng 7 ngày gần nhất (mới nhất lên đầu).
  2. `'🔑 Hiệu Quả Từ Khóa'`:
     - **Bảng 1:** Top 30 Từ khóa gộp chung toàn dự án (`Từ Khóa · TK · Đơn · DT · AOV · Basecost + TT · CPA Phân Bổ · Lãi Ròng · Biên · Đánh Giá`).
     - **Bảng 2:** Hiệu quả chi tiết `Từ Khóa × TK Live` (hiển thị ID rút gọn 3 số `<TK_A>` / `<TK_B>` / `<TK_C>`).
  3. `'Đơn hàng'`: Dữ liệu thô từng đơn Shopify + nguồn UTM (`sync_shopify_orders_cdp.mjs`).
     - *Quy tắc bất biến:* Mọi công thức trên `'📊 Tổng Quan'`, `'🔑 Hiệu Quả Từ Khóa'` và `'⏱️ Quy Đổi Ads GMT+7'` tham chiếu `'Đơn hàng'` qua **`INDIRECT()`** để không bao giờ trượt dòng khi chèn đơn mới ở đầu bảng.
- **2 Tab Ẩn Kỹ Thuật (chỉ phục vụ hạch toán & đối chiếu):**
  4. `'⏱️ Quy Đổi Ads GMT+7'`: Sổ cái theo TK (`A10:L40`) & theo Campaign (`A47:K95`), tự quy đổi tỷ giá live `GOOGLEFINANCE("CURRENCY:SGDUSD")`.
  5. `'⏰ Chi Tiết Giờ GMT+7'`: Bảng đối chiếu từng giờ `00:00–23:59 GMT+7` giữa 3 TK (`<TK_A>`, `<TK_B>`, `<TK_C>`).

---

## 2. Quy Trình 2 Bước Thu Thập & Báo Cáo Chuẩn `GMT+7 · USD`

1. **Bước 1 — Đồng bộ chi Ads live theo khung `00:00–23:59 GMT+7` (3 TK + Campaign Ledger `A47:K95`)**:
   - Chạy lệnh đồng bộ tự động qua Chrome CDP (`127.0.0.1:19222/cdp`, 100% Read-Only Google Ads):
     - `node "<PROJECT_WORKSPACE_ROOT>/sync_sheet_and_ads.mjs" --sync-cdp` *(thêm `--dry-run` để mô phỏng không ghi Sheet)*.
   - Hệ thống tự kéo phân đoạn **Giờ trong ngày** cho 3 TK đang chạy (`<TK_A>` `GMT+8 USD`, `<TK_B>` `GMT-4 SGD`, `<TK_C>` `GMT-8 USD`), quy đổi chuẩn `00:00–23:59 GMT+7` bảo toàn 100% tổng chi rồi ghi vào sổ cái ẩn `'⏱️ Quy Đổi Ads GMT+7'` (bảng TK `A10:L40` & Campaign Ledger `A47:K95`), tự cập nhật sang `'📊 Tổng Quan'` và `'🔑 Hiệu Quả Từ Khóa'`.
   - Khi cần nhập tay số chốt mới: `node "<PROJECT_WORKSPACE_ROOT>/sync_sheet_and_ads.mjs" --set-tk <YYYY-MM-DD> <CID_TK_A>=<usd> <CID_TK_B>=<sgd> <CID_TK_C>=<usd>` (Sheet tự nhân tỷ giá live `GOOGLEFINANCE("CURRENCY:SGDUSD")`).

2. **Bước 2 — Xuất & gửi báo cáo Telegram qua `<TELEGRAM_BOT_HANDLE>`**:
   - Chạy preview kiểm tra trước khi gửi:
     - `node "<PROJECT_WORKSPACE_ROOT>/dropship_bot_summary.mjs" --preview --section all`
   - Hỗ trợ đầy đủ các section: `all` (`baocao`) · `gon` · `chotngay` · `homnay` · `camp` · `don` · `tk` · `tukhoa` · `ngay` · `lz`.
   - Chuẩn hiển thị Telegram: **dùng ID rút gọn chuẩn (`TK <TK_A>`, `TK <TK_B>`, `TK <TK_C>`), KHÔNG hiển thị CID 10 số, KHÔNG hiển thị `Lãi trc Ads`**.
   - Chuẩn hạch toán: **CPA & Lãi ròng thực tính riêng theo từng Campaign / từng TK** (`A48:K95` & `A10:L40`); đơn **Organic / Vào thẳng** luôn tách riêng với **`Chi Ads = $0.00` & `CPA = $0.00`**.
   - Cấu hình `<TELEGRAM_BOT_HANDLE>` (`DROPSHIP_BOT_TOKEN`, `DROPSHIP_CHAT_ID`) lưu tại `<PROJECT_WORKSPACE_ROOT>/.env.dropship` (kiểm tra kết nối: `telegram_bot_client.mjs --check-env --check-bot`; dò `chat_id` nhóm: `dropship_bot_summary.mjs --discover-chat`; gửi thật lên group: thêm `--send`).
   - Kiểm tra Sheet hub & chạy bộ test toàn diện 3 tầng `T0 -> T1 -> T2` (100% Read-Only):
     - `node "<PROJECT_WORKSPACE_ROOT>/build_realtime_sheet_hub.mjs" --verify`
     - `node "<PROJECT_WORKSPACE_ROOT>/tests/test_unified_pnl_and_bot.mjs"`

---

## 3. Mẫu Báo Cáo Chuẩn 5 Khối Trên iPhone & Cảnh Báo Nổ Đơn (`GMT+7 · USD`)

### 🔔 Thông báo nổ đơn tức thời (4 dòng chuẩn Phương án A — `watch_new_orders.mjs`)
- Dòng 1: `🛒 Đơn #<Mã> | $<DoanhThu> | [<QuocGia>] | TK <<TK_A>|<TK_B>|<TK_C>|Organic>`
- Dòng 2: `🔑 Từ khóa: <utm_term>`
- Dòng 3:
  - Đơn Paid: `📉 CPA HN (<TK_A>|<TK_B>|<TK_C>): $<CPA_HN> (7n: $<CPA_7n>) | 💰 Lãi: +$<LaiRongThuc> (<Bien>%)`
  - Đơn Organic: `📉 CPA: $0.00 | 💰 Lãi: +$<LaiRongThuc> (<Bien>%)`
- Dòng 4: `📊 Hôm nay: <SoDon>đ | CPA chung: $<CPA_chung_HN> | Ròng: +$<LaiRong_HN>` *(fallback khi chưa có `adSpend` hôm nay: `📊 Hôm nay: <SoDon>đ | DT $<DT_HN> | Ròng +$<LaiRong_HN>`)*
- *Ghi chú vận hành `watch_new_orders.mjs`:*
  - **CPA đơn theo ngày hôm nay khớp Sheet:** `resolveOrderCpa(order, data)` ưu tiên dùng CPA ngày hôm nay của đúng Campaign (`data.today.byCampaign[campId].cpa`, khớp cột `K` trên Google Sheet `'Đơn hàng'` & `'⏱️ Quy Đổi Ads GMT+7'`); nếu là đơn mới vừa nổ chưa ghi vào Sheet thì tự chia `todayAdSpend / (todayOrders + extraOrders)` để khớp ngay khi đồng bộ; đơn `Organic` luôn `CPA = $0.00`.
  - **Tự làm mới Ads mỗi 15 phút:** Daemon `watch_new_orders.mjs` chạy `refreshHourlyAdsIfStale()` ngầm trong nền với chu kỳ cooldown **15 phút** (`15 * 60 * 1000` ms) qua `build_hourly_audit_tab.mjs` (CDP `19222`, chỉ đọc Ads, không chặn luồng báo đơn 5 giây).

### 📊 KHỐI 1: HIỆU SUẤT HÔM NAY & 3 TÀI KHOẢN ADS (`GMT+7 · USD`)
- **Hôm nay (`YYYY-MM-DD · GMT+7`)**: Số đơn · AOV · Doanh thu (`$`) · Basecost (`Giá LZ + Phí TT`) · Chi Ads `GMT+7` (`$`) · **CPA (`$/đơn`)** · **ROAS (`x`)** · **Lãi ròng thực (`$`)**.
- **Đối soát riêng từng TK rút gọn & từng Campaign (`TK <TK_A>`, `TK <TK_B>`, `TK <TK_C>`) + tách riêng `Organic` (`CPA = $0.00`)**: Số đơn hôm nay / Tổng đơn · Doanh thu · Chi Ads quy đổi `USD` · CPA riêng từng Camp/TK · ROAS · Lãi ròng thực.

### 🔑 KHỐI 2: TOP TỪ KHÓA RA ĐƠN REALTIME (`utm_term`)
- Liệt kê các từ khóa vừa nổ đơn mới nhất & Top từ khóa chủ lực theo `(Key, TK <TK_A>/<TK_B>/<TK_C>, Camp ID)` từ bảng `'🔑 Hiệu Quả Từ Khóa'` (Số đơn · AOV · Doanh thu · Basecost · Chi Ads · **CPA phân bổ** · ROAS · **Lãi ròng thực** · Biên `%`).

### 🛍️ KHỐI 3: ĐƠN HÀNG MỚI & LŨY KẾ TOÀN DỰ ÁN (`<PROJECT_STORE_DOMAIN>`)
- **Đơn mới trong 2h qua (`/don`)**: Mã đơn, giờ nổ (`GMT+7`), tài khoản rút gọn (`TK <TK_A>`/`<TK_B>`/`<TK_C>` hoặc `Organic`), `Camp ID`, sản phẩm, **Từ khóa (`Key`)**, giá bán, Basecost, **CPA riêng theo Camp/TK** (Organic = `$0.00`), **Lãi ròng thực**.
- **Lũy kế toàn dự án**: Tổng đơn · AOV · Tổng Doanh thu · Tổng Basecost (`LZ + Phí TT`) · Tổng Chi Ads (`USD`) · **CPA TB** · **ROAS TB** · **Tổng Lãi Ròng Thực Tế (`$`)**.

### 💳 KHỐI 4: SỨC KHỎE ĐỒNG BỘ & VẬN HÀNH BASECOST LZ
- Trạng thái 5 luồng tự động (`Shopify CDP`, `LZ`, `Chi Ads GMT+7`, `Công thức INDIRECT trên 📊 Tổng Quan & 🔑 Hiệu Quả Từ Khóa`, `Telegram <TELEGRAM_BOT_HANDLE>`).
- Số đơn `Đã trả LZ` vs `Chưa trả LZ` (kèm số vốn LZ đang chờ thanh toán & cảnh báo đơn bất thường / chưa báo giá).

### 💡 KHỐI 5: TƯ VẤN HÀNH ĐỘNG TIẾP THEO CHO ANH DŨNG
- Đánh giá nhanh 1 câu & khuyến nghị vận hành an toàn 100% không làm xáo trộn tài khoản Ads đang chạy.
