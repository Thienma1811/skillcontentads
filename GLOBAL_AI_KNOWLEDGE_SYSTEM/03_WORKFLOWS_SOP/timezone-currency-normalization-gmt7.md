# SOP Chuẩn Hóa Đa Múi Giờ (`00:00–23:59 GMT+7`) & Đa Tiền Tệ Live (`GOOGLEFINANCE`)

> **Mục tiêu:** Hợp nhất chi phí quảng cáo từ nhiều tài khoản chạy ở các múi giờ khác nhau (`GMT+8`, `GMT-4`, `GMT-8`) và nhiều loại tiền tệ (`USD`, `SGD`) về một hệ quy chiếu duy nhất: **ngày Việt Nam `00:00–23:59 GMT+7` & đồng `USD`**, khớp 100% với thời gian tạo đơn của Shopify (`Asia/Bangkok`).  
> **Tham chiếu kỹ thuật:** `build_hourly_audit_tab.mjs`, `read_live_ads_3tk.mjs`, `sync_sheet_and_ads.mjs`, `build_realtime_sheet_hub.mjs`.

---

## 1. Tại Sao Phải Quy Đổi Theo Từng Giờ (`segments.hour`)?

- Nếu tài khoản chạy ở `GMT-8` (Mỹ) và tài khoản khác chạy ở `GMT+8` (Hồng Kông), khái niệm `"Hôm nay"` trên UI Google Ads của hai tài khoản lệch nhau tới **16 tiếng** (ví dụ `12:56 GMT+7` ngày `D` mới là `21:56 GMT-8` ngày `D-1`!).
- Cộng ngang con số tổng ngày UI của 3 tài khoản vào ngày `D GMT+7` chắc chắn gây sai lệch chi phí, dẫn đến tính sai **CPA ngày** và **Lãi ròng ngày**.
- **Giải pháp bắt buộc:** Kéo dữ liệu chi tiết theo từng giờ (`localDateIso`, `localHour` từ `0..23`) rồi dịch từng giờ về trục `GMT+7` trước khi cộng tổng ngày và tổng từng Campaign.

---

## 2. Công Thức Toán Học Dịch Múi Giờ & Bảng Độ Lệch Chuẩn

### Công Thức Chuyển Đổi Hai Chiều (`read_live_ads_3tk.mjs`)
1. **Từ giờ gốc tài khoản (`offsetHours`) sang giờ Việt Nam (`GMT+7`):**
   $$\text{vnMs} = \text{Date.UTC}(y, m-1, d, \text{localHour}, 0, 0) + (7 - \text{offsetHours}) \times 3600 \times 1000$$
2. **Ngược lại, từ giờ Việt Nam (`vnHour`) sang giờ gốc tài khoản (để kiểm tra độ phủ):**
   $$\text{localMs} = \text{Date.UTC}(y, m-1, d, \text{vnHour}, 0, 0) + (\text{offsetHours} - 7) \times 3600 \times 1000$$

### Bảng Quy Chiếu Cửa Sổ `00:00–23:59 GMT+7` Cho 3 Tài Khoản
| Tài khoản (Ẩn danh) | Múi giờ gốc | Tiền tệ gốc | Độ lệch so với `GMT+7` | Khung giờ gốc hợp thành ngày `D (00:00–23:59 GMT+7)` |
| :--- | :---: | :---: | :---: | :--- |
| `TK 352` (`<REDACTED_CID_352>`) | `GMT+8` | `USD` | `-1 giờ` | `01:00 ngày D` → `00:59 ngày D+1` (giữ nguyên USD) |
| `TK 660` (`<REDACTED_CID_660>`) | `GMT-4` | `SGD` | `+11 giờ` | `13:00 ngày D-1` → `12:59 ngày D` (nhân FX `SGD→USD`) |
| `TK 474` (`<REDACTED_CID_474>`) | `GMT-8` | `USD` | `+15 giờ` | `09:00 ngày D-1` → `08:59 ngày D` (giữ nguyên USD) |

---

## 3. Hai Bất Biến Toán Học Bảo Toàn Dữ Liệu (`Invariants`)

1. **Bất biến Bảo Toàn Tổng Chi (`Conservation Delta <= $0.01`):**
   - Trong `aggregateHourlyRowsToGmt7`, tổng chi phí sau khi quy đổi và nhóm theo ngày `GMT+7` phải bảo toàn `100%` tổng chi phí thô theo giờ gốc:
     `Math.abs(round2(sumByDate) - round2(rawSumLocal)) <= 0.01`.
2. **Bất biến Đủ Hai Đầu Ngày (`computeCompleteGmt7Dates`):**
   - Một ngày `D (GMT+7)` luôn giao thoa trên tối đa `2` ngày lịch gốc (`startLocal` ứng với `00:00 GMT+7` và `endLocal` ứng với `23:00 GMT+7`).
   - Hệ thống chỉ được phép đánh dấu ngày `D` hoàn chỉnh (`completeGmt7Dates`) và ghi vào Google Sheet khi:
     - `mode === 'hourly'` (từ chối ghi đè nếu chỉ có `daily_fallback`), VÀ
     - Cả `startLocal` lẫn `endLocal` đều nằm trong `fetchedLocalDates` (hoặc `ld > accountTodayIso` khi ngày đó chưa tới bên múi giờ gốc).
   - Quy tắc này ngăn tuyệt đối việc ghi nhầm `0` hoặc ghi thiếu nửa ngày chi phí vào sổ cái.

---

## 4. Quy Đổi Đa Tiền Tệ Live Qua `GOOGLEFINANCE("CURRENCY:SGDUSD")`

1. **Ô Tỷ Giá Trung Tâm (`'⏱️ Quy Đổi Ads GMT+7'!$B$2`):**
   - Đặt công thức tỷ giá thời gian thực kèm giá trị dự phòng chuẩn locale `vi_VN`:
     ```excel
     =IFERROR(GOOGLEFINANCE("CURRENCY:SGDUSD"); 0,742)
     ```
2. **Tách Cột Đầu Vào Gốc & Cột Quy Đổi `USD`:**
   - **Sổ cái theo TK (`A10:L40`):** Cột `C` lưu số gốc `SGD` do pipeline đồng bộ ghi vào; cột `D` giữ công thức động `=IF(C10=""; ""; ROUND(C10*$B$2; 2))`. Khi sync tự động, chỉ ghi vùng `A10:F40` / từng ô đầu vào, **không ghi đè công thức ở cột `D` và `G:K`**.
   - **Sổ cái theo Campaign (`A48:K95`):** Cột `F` ghi mã tiền tệ (`USD` / `SGD`), cột `G` ghi chi phí gốc, cột `H` lấy hệ số FX `=IF(F48=""; ""; IF(UPPER(TRIM(F48))="SGD"; $B$2; 1))`, cột `I` tính `USD` quy đổi `=IF(OR(B48=""; G48=""); ""; ROUND(IF(UPPER(TRIM(F48))="SGD"; G48*$B$2; G48); 2))`.
   - **Bảng Đối Chiếu Giờ (`⏰ Chi Tiết Giờ GMT+7`):** Cột `G` quy đổi từng giờ `=ROUND(F10*$B$2; 2)` và cột đối khớp ngày dùng `=ROUND(F5-G5; 2)` để chứng minh chênh lệch giữa Bảng Giờ (`N:U` / `A10:K`) và Sổ Cái Tổng bằng `$0.00`.

---

## 5. Bắt Buộc Format Plain Text (`@`) Trước Khi Ghi Lịch Giờ (`Chống Serial 46361`)

- Google Sheets API với `valueInputOption=USER_ENTERED` sẽ tự động chuyển chuỗi ngày (`2026-12-03`) hoặc nhãn giờ (`00:00–00:59`) thành số serial (`46361` / `46154.04`), làm hỏng toàn bộ hàm `SUMIF` / `VLOOKUP` theo chuỗi ngày.
- **Quy trình 3 bước bắt buộc trong `build_hourly_audit_tab.mjs`:**
  1. Clear vùng dữ liệu cũ.
  2. Gửi `:batchUpdate` với `repeatCell` gán `numberFormat: { type: 'TEXT', pattern: '@' }` cho mọi cột chứa ngày/nhãn giờ (`buildPreWriteFormattingRequests`) và format `0.0000` cho ô FX, `#,##0.00` cho cột tiền tệ.
  3. Ghi giá trị kèm tiền tố dấu nháy đơn (`'${d}`, `'${vnToLocalLabel(...)}`) khi `PUT` bằng `USER_ENTERED`, cuối cùng mới chạy `autoResizeDimensions` và giữ thuộc tính `hidden: true` cho 2 tab kỹ thuật.
