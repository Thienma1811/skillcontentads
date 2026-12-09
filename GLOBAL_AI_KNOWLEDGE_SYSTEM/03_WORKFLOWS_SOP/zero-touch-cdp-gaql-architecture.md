# SOP Kiến Trúc Đọc Dữ Liệu Quảng Cáo & TMĐT 100% Zero-Touch (`Chrome CDP` + `GAQL`)

> **Nguyên tắc sống còn:** **100% Zero-Touch Google Ads** — mọi luồng đồng bộ báo cáo, kiểm toán và cảnh báo tuyệt đối **chỉ đọc (Read-Only)**, không thay đổi bid, budget, từ khóa, mẫu quảng cáo hay cấu hình máy học đang chạy.  
> **Thành phần cốt lõi:** Google Ads Scripts (`GAQL` server-side) làm nguồn ưu tiên + Chrome CDP (`http://127.0.0.1:19222/cdp`) làm kênh dự phòng và kéo đơn Shopify Admin.

---

## 1. Sơ Đồ Kiến Trúc Hai Tầng (`GAQL Primary` + `CDP Fallback & Shopify`)

```text
┌─────────────────────────────────────────────────────────────────────────┐
│ TẦNG 1 — SERVER-SIDE GOOGLE ADS SCRIPTS (GAQL · 5 bản lệch pha 12 phút) │
│  • Chạy trên máy chủ Google (0% phụ thuộc trình duyệt/IP máy local)     │
│  • Query GAQL: segments.date, segments.hour, campaign.*, metrics.*      │
│  • Ghi vào block dòng riêng biệt: '<TAB_HOURLY>'!N1:U360               │
└───────────────────────────────┬─────────────────────────────────────────┘
                                │ Đọc & kiểm tra freshness <= 90 phút
                                ▼
┌─────────────────────────────────────────────────────────────────────────┐
│ TẦNG 2A — LOCAL ORCHESTRATOR & CDP FALLBACK (127.0.0.1:19222/cdp)       │
│  • Nếu block GAQL tươi (<= 90m): dùng trực tiếp source=GAQL             │
│  • Nếu block GAQL cũ/thiếu (--force-cdp): attach tab Ads qua CDP        │
│    bật Segment "Giờ trong ngày", cuộn bảng lấy đủ 0..23h, lưu cache     │
└───────────────────────────────┬─────────────────────────────────────────┘
                                │ Kết hợp đơn hàng Shopify Admin qua CDP
                                ▼
┌─────────────────────────────────────────────────────────────────────────┐
│ TẦNG 2B — SHOPIFY ADMIN CDP READER & REALTIME WATCHER                   │
│  • Attach tab admin.shopify.com/store/<REDACTED_STORE>                  │
│  • Fetch nội bộ credentials:'include' -> orders.json & disputes.json    │
│  • Chuẩn hóa GMT+7 · USD -> Google Sheets Hub -> Telegram Bot           │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 2. Cơ Chế Đọc Google Ads Ưu Tiên `GAQL` (`parseGaqlBlockForAccount`)

1. **Ưu tiên nguồn GAQL trong Sheet ẩn (`N1:U360`):**
   - Pipeline đọc dữ liệu Ads trước tiên gọi Google Sheets API đọc dải `'⏰ Chi Tiết Giờ GMT+7'!N1:U360` (`valueRenderOption=UNFORMATTED_VALUE`).
   - Mỗi tài khoản sở hữu cố định một block `120` dòng (`1` dòng header `GAQL_SYNC` + tối đa `119` dòng dữ liệu giờ):
     - Dòng header chứa marker `GAQL_SYNC`, `<REDACTED_CID>`, tiền tệ, múi giờ, độ lệch giờ, timestamp ISO cập nhật (`updatedIso`), số dòng, trạng thái `OK`.
2. **Kiểm tra độ tươi (`maxAgeMs = 90 * 60 * 1000`):**
   - `parseGaqlBlockForAccount` kiểm tra `Date.now() - Date.parse(updatedIso) <= 90 phút`.
   - Nếu hợp lệ: đánh dấu `source: 'GAQL'`, `segOk: true`, bỏ qua bước mở/chạm tab Chrome Ads (tốc độ nhanh, không chiếm chuột/focus trình duyệt).
   - Nếu quá hạn hoặc chưa có (`GAQL_MISS`): chỉ khi không gắn cờ `--gaql-only` mới rơi xuống fallback Chrome CDP (`collectAccountHourly`).

---

## 3. Cơ Chế Fallback & Đọc Shopify Qua Chrome CDP (`127.0.0.1:19222/cdp`)

### A. Đọc Google Ads UI Chế Độ Read-Only (Fallback)
- Liệt kê target qua `Target.getTargets`, tìm tab đang mở sẵn tài khoản đích (theo `ocid=<REDACTED_OCID>` trên `ads.google.com/aw/campaigns`), hoặc mở tab mới và đóng lại ở khối `finally`.
- **Chỉ thao tác đọc hiển thị:** chọn khoảng ngày (`Today` + `prev` chevron lùi `2–3` ngày), bật phân đoạn `Thời gian -> Giờ trong ngày` (`ensureHourlySegment`), cuộn vùng `div.main` (`scrollTop += 480`) để nạp đủ toàn bộ hàng bị virtualize, đối chiếu tổng dòng giờ (`sumHours`) với dòng Tổng UI (`uiTotal`).
- **Bảo vệ chống ghi đè dữ liệu thiếu:** Nếu tài khoản không ở chế độ `hourly` hoặc không phủ đủ cả 2 ngày local giao thoa của `00:00–23:59 GMT+7`, hệ thống đánh dấu bỏ qua thay vì ghi đè số `0` hoặc số thiếu vào sổ cái.

### B. Kéo Đơn Hàng, Tracking & Chargeback Từ Shopify Admin Qua CDP
- Tìm tab `admin.shopify.com/store/<REDACTED_STORE>` (hoặc tạo tab nền `Target.createTarget` trong `defaultBrowserContextId` và đợi tối đa `12s`).
- Dùng `Runtime.evaluate` (`awaitPromise: true, returnByValue: true`) chạy `fetch` nội bộ với `{ credentials: 'include' }`:
  1. Kéo đơn hàng: `/store/<REDACTED_STORE>/orders.json?status=any&limit=<50|250>` (phân trang theo header `Link: <...>; rel="next"` lấy `page_info` khi cần quét toàn bộ `--sync-status` / `--backfill-country`).
  2. Kéo tranh chấp/Chargeback: `/store/<REDACTED_STORE>/shopify_payments/disputes.json?limit=50` để map `disputeByOrderId`.
- Dữ liệu trích xuất gồm: giá trị đơn, mã giảm/hoàn tiền (`refunds[].transactions`), trạng thái vận chuyển (`fulfillments[].shipment_status`, `tracking_number`), mã quốc gia (`shipping_address`/`billing_address`/`customer`), và tham số UTM (`utm_campaign`, `utm_term`, `utm_matchtype`, `utm_device`, `adgroupid`, `creative`, `tk`) từ `landing_site` / `referring_site`.

---

## 4. Quy Chuẩn An Toàn, Chống Treo & Ẩn Danh Cấu Hình

1. **Zero Hang Trên Mọi Lệnh CDP:**
   - Wrapper `cdp()` bắt buộc gắn `AbortController` (`10–15s`) + `.unref?.()` + `clearTimeout` trong `finally`.
   - Luôn gọi `Target.detachFromTarget` (và `Target.closeTarget` nếu là tab tạm) trong `finally`.
   - Mọi script CLI phải có hard timeout tự thoát ở cấp tiến trình (`35s–120s`) và bắt `unhandledRejection`.
2. **Bảo Vệ Vùng Dữ Liệu (Protected Tabs & Range Guard):**
   - Tách rạch ròi quyền ghi theo script: script đồng bộ Ads chỉ được ghi vào vùng sổ cái Ads (`assertSafeRange`), tuyệt đối ném lỗi `INVARIANT_VIOLATION` nếu chạm nhầm tab `'Đơn hàng'` hoặc tab hiển thị.
   - Chèn đơn mới ở đầu bảng `'Đơn hàng'` (`insertDimension` tại Row 3) nhưng nối cột trạng thái mở rộng (`X:Z`) sau cùng để không phá vỡ chỉ số cột `A:W`.
3. **Cooldown Đa Tầng Trong Daemon Realtime:**
   - Poll đơn Shopify mới: `5s` (`POLL_INTERVAL_MS = 5000`), không bị chặn bởi các tác vụ nặng.
   - Làm mới cache metrics Sheet: `60s`.
   - Đồng bộ tồn/thanh toán đối tác fulfillment: cooldown `5 phút`.
   - Làm mới chi phí Ads GMT+7: cooldown `15 phút` (`ADS_STEP_TIMEOUT_MS = 35000`).
   - Đồng bộ trạng thái giao hàng & chargeback Shopify: cooldown `30 phút` (`ORDER_STATUS_SYNC_TIMEOUT_MS = 45000`).
4. **Ẩn Danh Hóa Tuyệt Đối:**
   - Mọi `<REDACTED_SHEET_ID>`, `<REDACTED_STORE>`, `<REDACTED_CID>`, tham số phiên/auth URL (`ocid`, `ascid`, `euid`, `__u`, `__c`, `uscid`) và key Service Account luôn nằm trong file cấu hình/biến môi trường cục bộ (`.env.*` bị `.gitignore` chặn), không xuất hiện trong log hay tài liệu chia sẻ.
