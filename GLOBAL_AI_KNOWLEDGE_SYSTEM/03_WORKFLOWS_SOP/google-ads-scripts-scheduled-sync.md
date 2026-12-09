# SOP Đồng Bộ Google Ads Scripts Theo Lịch 12 Phút/Lần (`GAQL` + `4-Day Backfill`)

> **Mục tiêu:** Tự động kéo chi phí & chuyển đổi Google Ads theo từng giờ (`segments.date`, `segments.hour`) trực tiếp từ máy chủ Google mà **100% Zero-Touch tài khoản quảng cáo**, cập nhật 24/7 mỗi ~12 phút, tự vá hoàn tiền click ảo 4 ngày và **0% xung đột** khi nhiều tài khoản ghi chung một Google Sheet.  
> **Tham chiếu kỹ thuật:** `google_ads_gaql_sync.gs` & `build_hourly_audit_tab.mjs` (mọi CID, Sheet ID, token đã được ẩn danh hóa).

---

## 1. Tại Sao Dùng 5 Bản Script Lệch Pha `Hourly` (~12 Phút/Lần)?

- Nền tảng Google Ads Scripts mặc định chỉ cho phép đặt lịch tần suất tối đa là **`Hàng giờ` (`Hourly`)** cho mỗi script đơn lẻ.
- Để đạt nhịp cập nhật **~12 phút/lần liên tục 24/7** trực tiếp trên hạ tầng Google (không phụ thuộc Chrome CDP local hay lệch IP):
  1. Dán **cùng một đoạn mã nguồn** (`google_ads_gaql_sync.gs`) thành **5 bản Script riêng biệt** trong tài khoản Google Ads (hoặc trong MCC quản lý).
  2. Đặt lịch chạy **`Hourly` (Hàng giờ)** cho cả 5 bản, nhưng **bấm Lưu / Lên lịch cách nhau mỗi bản ~12 phút** (ví dụ phút `:00`, `:12`, `:24`, `:36`, `:48`).
  3. Nhờ chạy trên server Google nên 0 tốn tài nguyên máy local, 0 rủi ro lộ/lệch IP trình duyệt, và miễn nhiễm với các màn hình pop-up/ad-blocker trên UI Web.

---

## 2. Cơ Chế 4-Day Backfill Tự Vá Click Ảo & Truy Vấn GAQL

- Google Ads thường mất `24–72 giờ` để khấu trừ **click không hợp lệ (hoàn tiền click ảo / invalid clicks)** và cập nhật chuyển đổi trễ.
- Nếu chỉ đọc ngày hôm nay (`Today`), số liệu chi phí ngày hôm qua/hôm kia trên sổ cái sẽ bị vênh vĩnh viễn với hóa đơn thực tế.
- **Cấu hình chuẩn (`LOOKBACK_DAYS = 3`):**
  - Khoảng truy vấn gồm **Hôm nay + 3 ngày trước = `4 ngày` gần nhất** tính theo đúng múi giờ gốc của từng tài khoản (`account.getTimeZone()`).
  - Câu truy vấn GAQL chuẩn:
    ```sql
    SELECT
      segments.date,
      segments.hour,
      campaign.id,
      campaign.name,
      metrics.cost_micros,
      metrics.clicks,
      metrics.impressions,
      metrics.conversions
    FROM campaign
    WHERE segments.date BETWEEN '<startStr>' AND '<todayStr>'
      AND metrics.impressions >= 0
    ORDER BY segments.date DESC, segments.hour ASC
    ```
  - Quy đổi đơn vị tiền tệ chuẩn từ `cost_micros`: `Math.round((costMicros / 1000000) * 100) / 100`.
  - Sắp xếp mới nhất lên đầu và cắt gọn tối đa `MAX_DATA_ROWS = 119` dòng để vừa khít block `120` dòng (`1` header + `119` data) — đủ chứa toàn bộ các giờ có chi tiêu trong 4 ngày gần nhất.

---

## 3. Phân Vùng Block Dòng Cố Định (`0%` Xung Đột Đa Tài Khoản)

Để nhiều tài khoản cùng ghi về **1 tab ẩn duy nhất** (`'⏰ Chi Tiết Giờ GMT+7'`, dải cột `N:U` — tức cột `14..21`) mà **không ghi đè lẫn nhau** và **không chạm vùng `A:L`**:

| Tài khoản (Ẩn danh) | Vùng dòng cố định trên `N:U` | Dòng Header Metadata | Dải dòng Dữ liệu (`<= 119` dòng) |
| :--- | :--- | :--- | :--- |
| `<REDACTED_CID_352>` (`TK 352`) | `N1:U120` | `N1:U1` (`startRow: 1`) | `N2:U120` |
| `<REDACTED_CID_660>` (`TK 660`) | `N121:U240` | `N121:U121` (`startRow: 121`) | `N122:U240` |
| `<REDACTED_CID_474>` (`TK 474`) | `N241:U360` | `N241:U241` (`startRow: 241`) | `N242:U360` |

### Quy Tắc An Toàn Khi Ghi Sheet
1. **Hỗ trợ cả MCC lẫn Single Account:** Nếu tồn tại `AdsManagerApp`, script lặp qua danh sách `Object.keys(ROW_BLOCK_BY_CID)` và gọi `AdsManagerApp.select(acc)`; nếu chạy đơn lẻ trên từng tài khoản, gọi trực tiếp `AdsApp.currentAccount()`.
2. **Bảo vệ kích thước lưới không đụng `A:L`:** Kiểm tra `getMaxColumns() < 22` -> `insertColumnsAfter`; `getMaxRows() < 365` -> `insertRowsAfter`.
3. **Ghi cô lập từng block:** Chỉ `clearContent()` đúng hình chữ nhật `(block.startRow, 14, MAX_DATA_ROWS + 1, 8)` của chính tài khoản đó rồi `setValues(output)` ngay lập tức.
4. **Header Metadata chuẩn để Pipeline Node đọc (`parseGaqlBlockForAccount`):**
   - `['GAQL_SYNC', "'<REDACTED_CID>", currency, tz, offsetHours, "'<updatedIso>", items.length, 'OK']`.
   - Phía đọc (`build_hourly_audit_tab.mjs`) kiểm tra ô đầu tiên bằng `'GAQL_SYNC'` và tuổi dữ liệu `Date.now() - Date.parse(updatedIso) <= 90 phút` mới chấp nhận dùng nguồn `GAQL`.

---

## 4. Tích Hợp Guard Cảnh Báo Quảng Cáo Bị Từ Chối (`checkDisapprovedAdsGuard`)

- Cuối mỗi lượt chạy 12 phút, script chạy thêm một truy vấn GAQL Read-Only nhẹ trên `FROM ad_group_ad`:
  - Lọc `ad_group_ad.status = 'ENABLED' AND campaign.status = 'ENABLED' AND ad_group_ad.policy_summary.approval_status = 'DISAPPROVED'`.
- Nếu phát hiện `> 0` quảng cáo bị từ chối: gửi cảnh báo khẩn qua `UrlFetchApp.fetch` tới Telegram Bot (lấy `TELEGRAM_BOT_TOKEN` và `TELEGRAM_CHAT_ID` từ cấu hình cục bộ khi triển khai; **tuyệt đối để rỗng trong code mẫu / repo**).

---

## 5. Checklist Triển Khai & Bảo Mật

- [ ] Thay `<REDACTED_SHEET_ID>` bằng ID Google Sheet thật chỉ ở bản script dán trực tiếp trên server Google Ads; không commit Sheet ID thật hoặc Token/Chat ID lên Git.
- [ ] Khai báo đầy đủ `ROW_BLOCK_BY_CID` với `startRow` cách nhau `120` dòng (`1`, `121`, `241`...) và ánh xạ khớp `GAQL_BLOCK_START_ROW_IDX` (`0`, `120`, `240`...) bên script Node đọc Sheet.
- [ ] Chạy **Preview** 1 lần trên từng tài khoản để cấp quyền Google Sheets + kiểm tra log `[GAQL_SYNC] cid=... rows=... range=N...:U...` trước khi bật lịch cho cả 5 bản lệch pha 12 phút.
