# Knowledge Base: Google Sheets `INDIRECT()`, Locale `vi_VN` (`;` vs `,`) & Bẫy Serial Date

> **Nguồn đúc kết:** `build_realtime_sheet_hub.mjs`, `sync_shopify_orders_cdp.mjs`, `build_hourly_audit_tab.mjs` và bộ kiểm thử bất biến `test_unified_pnl_and_bot.mjs`.

---

## 1. Bẫy Trượt Công Thức Khi Chèn Dòng Mới Ở Đầu Bảng (`insertDimension`)

### Nguyên nhân & hậu quả
- Trên tab dữ liệu thô `'Đơn hàng'`, script đồng bộ đơn (`sync_shopify_orders_cdp.mjs`) chèn đơn hàng mới nhất vào **đầu bảng tại `Row 3`** (`insertDimension` với `startIndex: 2`) để đơn mới hiện ngay trên cùng cho dễ theo dõi.
- **Hành vi mặc định của Google Sheets:** Khi bạn chèn thêm `N` dòng vào `Row 3` của `'Đơn hàng'`, Google Sheets **tự động tịnh tiến (shift)** toàn bộ công thức ở các tab khác đang tham chiếu trực tiếp vào dải `'Đơn hàng'!$A$3:$A` thành `'Đơn hàng'!$A$(3+N):$A`!
- **Hậu quả:** Chỉ sau vài lần sync đơn mới, mọi công thức trên `'📊 Tổng Quan'`, `'🔑 Hiệu Quả Từ Khóa'` và `'⏱️ Quy Đổi Ads GMT+7'` **bỏ sót hoàn toàn các đơn mới vừa chèn ở đầu bảng**, làm Doanh thu & Số đơn bị đóng băng!

### Giải pháp "Công Thức Bất Tử" bằng `INDIRECT()`
- Bọc **100% mọi tham chiếu tới tab `'Đơn hàng'`** bên trong chuỗi tĩnh của hàm `INDIRECT(...)` thông qua helper chuẩn:
  ```javascript
  function ordersRef(colRange) {
    return `INDIRECT("'Đơn hàng'!${colRange}")`;
  }
  ```
- **Ví dụ thực tế:**
  - `COUNTIF(INDIRECT("'Đơn hàng'!$B$3:$B"); "*"&TEXT(TODAY(); "yyyy-mm-dd"))`
  - `IFERROR(QUERY(INDIRECT("'Đơn hàng'!A3:V"); "select Col19, count(Col1)..."; 0); "")`
- Vì `'Đơn hàng'!$B$3:$B` là **chuỗi văn bản (string literal)** bên trong `INDIRECT()`, Google Sheets không bao giờ tự động dịch dải ô khi `insertDimension` chèn dòng mới tại Row 3.

### Cổng kiểm thử bảo vệ bất biến (`verifyRealtimeSheetHub` & `T0/T2`)
- Đọc toàn bộ công thức trên các tab tổng hợp qua Sheets API với `valueRenderOption=FORMULA`.
- Với mỗi ô bắt đầu bằng `=`, xóa tạm các cụm hợp lệ `INDIRECT("'Đơn hàng'!...")`; nếu vẫn còn sót bất kỳ chuỗi `'Đơn hàng'!` trần nào -> **ném lỗi thất bại ngay lập tức**.
- *Lưu ý bổ sung:* Khi mở rộng thêm cột mới trên `'Đơn hàng'` (ví dụ thêm cột trạng thái giao hàng/hoàn tiền `X`, `Y`, `Z`), luôn **nối vào sau cột cuối cùng (`W`)**, tuyệt đối không chèn cột giữa `A:W` kẻo làm lệch chỉ số `Col1..Col22` trong câu lệnh `QUERY`!

---

## 2. Bẫy Locale `vi_VN` (Dấu `;` vs `,`) & Định Dạng Số Thập Phân

- Spreadsheet cấu hình **`locale: 'vi_VN'`** (`timeZone: 'Asia/Bangkok'`).
- Khi ghi công thức qua Sheets API với `valueInputOption=USER_ENTERED`, quy chuẩn cú pháp của `vi_VN` khác hoàn toàn `en_US`:

| Thành phần công thức | `en_US` | `vi_VN` (Bắt buộc) | Lỗi nếu viết sai |
| :--- | :--- | :--- | :--- |
| Dấu phân tách tham số hàm | `,` (`IF(A1="", "", B1)`) | **`;`** (`=IF(A1=""; ""; B1)`) | **`#ERROR!`** (Formula parse error) |
| Dấu thập phân trong hằng số | `.` (`0.742`) | **`,` (`0,742`)** (`=IFERROR(GOOGLEFINANCE("CURRENCY:SGDUSD"); 0,742)`) | **`#ERROR!`** hoặc hiểu sai giá trị |
| Phân cách hàng nghìn/thập phân khi parse chuỗi UI | `1,234.56` | `1.234,56` | Lệch hệ số `1000x` nếu strip dấu sai |

- **Chuẩn hàm parse số an toàn (`parseSheetNum` / `parseMoneyCell`):** Phải nhận diện được cả định dạng `vi_VN` (`1.234,56` -> bỏ `.`, đổi `,` thành `.`) lẫn `en_US` (`1,234.56` -> bỏ `,`).

---

## 3. Bẫy Google Sheets Tự Biến Chuỗi Ngày/Giờ Thành Serial Number (`46361`)

- **Hiện tượng:** Khi ghi chuỗi `'2026-12-03` hoặc `'00:00–00:59` với `USER_ENTERED` vào ô đang có format mặc định `Automatic`, Google Sheets tự động ép kiểu thành số serial ngày/giờ (`46361` hoặc `46154.04`), làm hàm `SUMIF`/`VLOOKUP` theo chuỗi ngày hoặc kiểm tra ngày ISO bị gãy hàng loạt.
- **Cách phòng tránh 2 lớp (`build_hourly_audit_tab.mjs` & `build_realtime_sheet_hub.mjs`):**
  1. Gửi `:batchUpdate` gán `repeatCell` -> `numberFormat: { type: 'TEXT', pattern: '@' }` cho toàn bộ cột chứa chuỗi ngày (`YYYY-MM-DD`), mã Campaign ID, CID và khung giờ **trước** khi ghi giá trị.
  2. Khi ghi giá trị chuỗi ngày/ID qua `USER_ENTERED`, luôn gắn tiền tố dấu nháy đơn `'` (ví dụ `'${dateIso}`, `'${campaignId}`), đồng thời trong công thức đối chiếu dùng `"*"&TO_TEXT(A10)` và trong code JS phòng thủ thêm nhánh chuyển ngược số serial Excel/Sheets (`40000 < val < 80000` -> `new Date(Math.round((val - 25569) * 86400 * 1000))`) khi đọc dữ liệu cũ.
