# Knowledge Base: Chrome CDP (`19222`), Bẫy Treo `fetch`, Bẫy `scrollIntoView` & Zero Hang Policy

> **Nguồn đúc kết:** Thực chiến vận hành `read_live_ads_3tk.mjs`, `sync_shopify_orders_cdp.mjs`, `watch_new_orders.mjs`, `build_hourly_audit_tab.mjs`, cùng quy chuẩn cấp hệ thống `Zero Hang Policy`.

---

## 1. Bẫy Treo Vô Hạn Khi Gọi `fetch` Tới Chrome CDP (`127.0.0.1:19222/cdp`)

### Triệu chứng & nguyên nhân
- Trong các bản script đầu tiên (hoặc viết tay nhanh), lệnh gọi cầu CDP thường viết trần:
  ```javascript
  const res = await fetch('http://127.0.0.1:19222/cdp', { method: 'POST', body: ... });
  ```
- **Tại sao bị treo chết cứng (`hang`)?**
  1. Tab Chrome bị đóng băng, mất kết nối hoặc vừa bị người dùng đóng đúng lúc lệnh `Runtime.evaluate` (`awaitPromise: true`) đang đợi.
  2. Node.js `fetch` không có timeout mặc định ngắn; tiến trình sẽ treo vô hạn, kéo theo **daemon watcher dừng báo đơn** hoặc **Sub-Agent bị kẹt lệnh terminal**.

### Mẫu `cdp()` chuẩn bắt buộc (`AbortController` + `finally`)
```javascript
export async function cdp(method, params = {}, sessionId = undefined, timeoutMs = 15000) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  timer.unref?.();
  try {
    const res = await fetch('http://127.0.0.1:19222/cdp', {
      method: 'POST',
      body: JSON.stringify({ method, params, sessionId }),
      signal: controller.signal
    });
    const json = await res.json();
    if (!json.ok) throw new Error(json.error || 'CDP_ERR');
    return json.result;
  } finally {
    clearTimeout(timer);
  }
}
```
- **Điểm cốt lõi:** Luôn gọi `timer.unref?.()` để timer không giữ event loop sống thừa, và luôn `clearTimeout(timer)` trong `finally`. Ngoài ra luôn bọc phần attach tab bằng `try / finally` để gọi `Target.detachFromTarget` (và `Target.closeTarget` với tab tạm).

---

## 2. Bẫy `scrollIntoView({ inline: 'center' })` Bị Sidebar / Header Che Khi Click UI

### Hiện tượng thực tế
- Các giao diện web phức tạp (Google Ads UI, Shopify Admin, app đa cột) luôn có **thanh Sidebar điều hướng cố định bên trái** và **Sticky Header / Toolbar ở trên**.
- Khi tự động hóa cuộn tới một ô/nút nằm trong bảng rộng hoặc gần mép khung cuộn bằng `el.scrollIntoView({ inline: 'center', block: 'center' })`:
  1. Trình duyệt căn phần tử vào giữa vùng nhìn thấy của container, nhưng nếu container nằm dưới lớp phủ cố định (`position: fixed` / `sticky` sidebar hoặc header), phần tử bị **lọt ngay bên dưới sidebar trái hoặc header trên**!
  2. Tệ hơn, `el.getBoundingClientRect()` vẫn trả về tọa độ `(x, y)` dương, nhưng khi CDP bắn `Input.dispatchMouseEvent` vào `(x, y)` thì cú click lại **đập trúng thanh sidebar / thanh công cụ** thay vì nút mục tiêu (hoặc mở nhầm menu điều hướng khác!).

### Giải pháp an toàn khi đọc & click UI qua CDP
1. **Ưu tiên cuộn chính container danh sách (`div.main`) theo bước cố định (`scrollTop += 480`)** thay vì ép `scrollIntoView({ inline: 'center' })` lên từng dòng bảng (áp dụng thành công trong `scrollAndCollectHours`).
2. **Nếu bắt buộc phải scroll tới nút để click:**
   - Dùng `{ block: 'nearest', inline: 'nearest' }` thay cho `{ inline: 'center' }`, sau đó tính toán lại bounding box và kiểm tra điều kiện an toàn viewport:
     - `rect.width > 0 && rect.height > 0`
     - `rect.left >= safeViewportLeft` (nằm hẳn bên phải sidebar) và `rect.top >= safeViewportTop` (dưới sticky header).
   - **Xác minh lớp trên cùng (`Hit-test`) trước khi bắn chuột:** Gọi `const topEl = document.elementFromPoint(x, y)` kiểm tra `el === topEl || el.contains(topEl)` — nếu bị sidebar hoặc modal che, scroll bù lại trước khi click.
3. **Đánh thức tab trước thao tác:** Luôn chạy tuần tự `Target.activateTarget` -> `Page.bringToFront` -> `Emulation.setFocusEmulationEnabled({ enabled: true })` để các component Angular/React (Material menu, Date picker) chịu render dropdown thật.

---

## 3. Áp Dụng `Zero Hang Policy` Cho Mọi Script CDP & Sub-Agent Runtime

| Bối cảnh | Quy tắc bắt buộc | Giá trị / Cơ chế chuẩn |
| :--- | :--- | :--- |
| **Script test / probe nháp (Node/Playwright/Electron)** | Hard timeout tự thoát ngay đầu file | `setTimeout(() => process.exit(1), 35000).unref();` |
| **Script CLI vận hành (`read_live_ads`, `sync_shopify`)** | Hard timeout + bắt lỗi Promise | `65s–120s` + `process.on('unhandledRejection', ...)` + `try/catch/finally` đóng browser/target |
| **Lệnh con trong Daemon (`execFileAsync`)** | Timeout từng bước tránh nghẽn vòng lặp | `ADS_STEP_TIMEOUT_MS = 35000`, `ORDER_STATUS_SYNC_TIMEOUT_MS = 45000` |
| **Lệnh terminal `run_command`** | Luôn đặt `NotificationTimeoutSeconds` | `30–60s` (probe/test nhanh), `120–180s` (build/full test); log đứng im `> 60s` -> `manage_task kill` + `taskkill /PID <id> /T /F` |
| **PowerShell 5.1 chạy file ngoài** | Cấm `Start-Process -Wait` không timeout | Dùng `$p.WaitForExit(30000)` + `taskkill /PID $p.Id /T /F` (`exit 124`) |
| **Khởi chạy Daemon / Server nền** | Cấm `IsDaemon: true` làm treo `1 task running` | Tách luồng bằng `Win32_Process.Create` để khung chat về `0 task running` |
