# Knowledge Base: Shopify Custom Pixel & Chrome CDP Session Traps

> **Nguồn đúc kết:** Thực chiến khắc phục sự cố `Purchase = Awaiting conversions (0.00)` trên Shopify Checkout Extensibility và lỗi treo/lệch phiên đồng bộ đơn hàng qua `sync_shopify_orders_cdp.mjs` & `watch_new_orders.mjs`.

---

## 1. Bẫy Shopify Checkout Extensibility Sandbox Chặn `theme.liquid`

### Triệu chứng thực tế
- Trên Google Ads (`Goals -> Conversions`), 3 sự kiện đầu phễu (`Page view`, `Add to cart`, `Begin checkout`) đều báo xanh **`Success Active`**, nhưng sự kiện **`Purchase` (Primary)** mãi ở trạng thái **`Awaiting conversions` (`0.00`)** dù trên Shopify Admin vẫn ghi nhận hàng chục đơn đã thanh toán thành công!
- Hậu quả dây chuyền: Smart Bidding tưởng chiến dịch có `0` đơn, dẫn tới CPC bị đẩy đắt gấp `2–3x` và không tối ưu được đối tượng mua hàng.

### Nguyên nhân gốc rễ
- Trên kiến trúc **Shopify Checkout Extensibility** mới, toàn bộ trang thanh toán (`/checkouts/...`) và trang Cảm ơn (`/thank_you`) chạy trong **Sandbox tách biệt bảo mật**.
- Mọi đoạn mã `gtag.js` gắn trong `theme.liquid` hoặc các snippet giao diện cũ **bị Shopify chặn thực thi tại `/thank_you`**. Ngoài ra, gắn thủ công dễ phát sinh lệch Conversion Label giữa code theme cũ và thẻ hiện hành trên tài khoản Ads, hoặc trùng lặp nếu vừa bật app *Google & YouTube* vừa chạy Custom Pixel.

### Giải pháp chuẩn: `Customer events -> Add custom pixel`
1. Vào **Shopify Admin -> Settings -> Customer events -> Add custom pixel** (nếu đã có pixel thì sửa trực tiếp, không tạo thêm để tránh bắn trùng).
2. Thiết lập **Customer privacy**: Permission = `Not required`, Data sale = `Data collected does not qualify as data sale`.
3. Nạp `gtag.js` một lần duy nhất trong sandbox, cấu hình **`allow_enhanced_conversions: true`** và **`send_page_view: false`** để pixel chuyên trách sự kiện mua hàng sạch sẽ:
   ```javascript
   gtag('config', '<REDACTED_AW_ID>', {
     allow_enhanced_conversions: true,
     send_page_view: false
   });
   ```
4. Đăng ký sự kiện chuẩn của Shopify Web Pixels API: **`analytics.subscribe('checkout_completed', (event) => { ... })`**:
   - Trích xuất động `value` (`checkout.totalPrice?.amount ?? checkout.subtotalPrice?.amount`), `currency` (`USD`), `items` (`lineItems`), và **`transaction_id`** (`checkout.order?.id || checkout.token || event.id`).
   - **Enhanced Conversions (`user_data`):** Chuẩn hóa email (lowercase, trim), số điện thoại (giữ định dạng chuẩn/E.164 `>= 7` chữ số), và họ tên/địa chỉ (`billingAddress || shippingAddress`) rồi gọi `gtag('set', 'user_data', userData)` *trước* `gtag('event', 'conversion', ...)`.
   - **Chống bắn trùng khi khách F5 trang Thank You:** Dùng cơ chế 2 lớp theo `transaction_id` — kiểm tra `Set` trong RAM kết hợp `sessionStorage`/`localStorage` (bọc `try/catch` đề phòng sandbox trình duyệt chặn storage).
   - **Chống đếm đúp (`2x` conversion):** Tuyệt đối chỉ giữ **1 nguồn bắn** cho mỗi nhãn (`send_to: '<REDACTED_AW_ID>/<REDACTED_CONVERSION_LABEL>'`). Nếu đã dùng Custom Pixel, không để app *Google & YouTube* bắn trùng cùng một mục tiêu Primary.

---

## 2. Bẫy Tab Chrome CDP Bị Logout Về `accounts.shopify.com/lookup` Khi Sync Đơn

### Cơ chế đọc đơn Shopify qua CDP
- Các script đồng bộ (`sync_shopify_orders_cdp.mjs`, `watch_new_orders.mjs`) tìm tab Chrome đang mở `admin.shopify.com/store/<REDACTED_STORE>` qua endpoint `http://127.0.0.1:19222/cdp`, sau đó dùng `Runtime.evaluate` gọi trực tiếp `fetch('/store/<REDACTED_STORE>/orders.json?...', { credentials: 'include' })` và `/shopify_payments/disputes.json` tận dụng cookie phiên hợp lệ sẵn có của trình duyệt.

### Cái bẫy thực tế khi phiên hết hạn (`accounts.shopify.com/lookup`)
1. Khi cookie đăng nhập Shopify hết hạn hoặc chuyển tài khoản, Shopify tự động chuyển hướng tab `admin.shopify.com/store/<REDACTED_STORE>` sang trang đăng nhập **`https://accounts.shopify.com/lookup?rid=...&verify=...`** (`"Đăng nhập — Shopify"`).
2. **Lỗi âm thầm nếu xử lý sơ sài:**
   - `Target.getTargets` không tìm thấy URL `admin.shopify.com/store/<REDACTED_STORE>` (vì tab đã biến thành `accounts.shopify.com/lookup`) hoặc tạo tab mới cũng lập tức redirect sang `accounts.shopify.com/lookup` -> timeout hoặc văng lỗi `No open Shopify Admin tab found`.
   - Trong vòng lặp watcher (`fetchLatestShopifyOrdersFast`), nếu `catch` nuốt lỗi rồi trả về `[]` im lặng, hệ thống tưởng *"không có đơn mới"* trong nhiều giờ liền mà không hề báo động mất kết nối!
   - Hoặc nếu gọi nhầm vào URL đang redirect trả HTML trang login thay vì JSON, lệnh `r.json()` sẽ ném `SyntaxError`.

### Quy tắc xử lý & phòng tránh bắt buộc
1. **Kiểm tra trạng thái phiên tường minh (Fail Loud):**
   - Trong hàm `ensureShopifyAdminTab` / `fetchShopifyOrdersViaCdp`: nếu `Target.getTargets` thấy tab `accounts.shopify.com/lookup` (hoặc `r.url.includes('accounts.shopify.com')`, `HTTP 401/403`, hoặc `Content-Type` không phải `application/json`), phải phát hiện ngay là **`SHOPIFY_SESSION_LOGGED_OUT`**, ghi log cảnh báo rõ ràng (và bắn cảnh báo về Telegram / yêu cầu người vận hành đăng nhập lại trong Chrome Profile).
   - **Tuyệt đối không** tìm cách vượt captcha, giả mạo token, hay tự động điền bypass kiểm tra bảo mật của Shopify.
2. **Tự phục hồi kết nối CDP (`cachedSessionId = null`):**
   - Sau khi người dùng đăng nhập lại trên Chrome, vòng lặp watcher phải tự xóa `cachedSessionId = null` ở nhánh lỗi để lượt poll kế tiếp gọi `Target.getTargets` và `Target.attachToTarget` lại vào tab mới.
3. **Phân trang đầy đủ khi quét lịch sử (`Link: rel="next"`):**
   - Endpoint `orders.json` giới hạn tối đa `250` đơn/request. Khi chạy `--sync-status` hoặc `--backfill-country`, bắt buộc đọc header `link` tách `page_info` (`/<store>/orders.json?limit=250&page_info=...`) thay vì chỉ lấy trang đầu, kèm `Set` khử trùng theo `order.id || order.name`.
