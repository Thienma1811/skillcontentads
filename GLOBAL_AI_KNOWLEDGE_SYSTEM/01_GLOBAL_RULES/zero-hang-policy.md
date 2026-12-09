---
trigger: always_on
description: Zero Hang Policy cấp hệ thống chống treo lệnh terminal, PowerShell Start-Process, Electron/Playwright, Sub-Agent và nhãn 1 task running.
---

# Zero Hang Policy — Quy Chuẩn Chống Treo Lệnh, Electron & Sub-Agent

> **Nguồn tổng hợp:** `C:\Users\Admin\.gemini\GEMINI.md` & `C:\Users\Admin\.gemini\config\rules\workflow-collab-policy.md`  
> **Phạm vi:** Cấp hệ thống — chống treo terminal, treo tiến trình Electron/Browser, treo Sub-Agent và treo nhãn `1 task running`.

---

## 1. Phạm Vi Áp Dụng (Không Chặn Nhầm Sản Phẩm)

- **Chỉ áp dụng** cho các script `test`/`probe` nháp và các lệnh chạy qua terminal (`run_command`).
- **Không** gắn hard timeout vào mã nguồn sản phẩm (production code).
- **Không** cắt nhầm các tiến trình `build` hoặc cài đặt gói đang chạy bình thường.
- **Không** gắn hard timeout kiểu hủy ngang cho các daemon chạy đúng mục đích.

---

## 2. Quy Định `run_command` & Giám Sát Log

- Mọi lệnh gọi `run_command` **bắt buộc** khai báo `NotificationTimeoutSeconds`:
  - `30–60s` cho lệnh `probe` hoặc test nhanh.
  - `120–180s` cho `build`, `npm install`, hoặc `full test`.
- **Xử lý khi nhận cảnh báo quá hạn**:
  1. Đọc log ngay lập tức.
  2. Nếu log vẫn đang chạy đều (tiến trình còn tiến triển) → giữ nguyên để chạy tiếp.
  3. Nếu log đứng im hoàn toàn `> 60s` → dùng `manage_task` (`Action: kill`) ngay lập tức kết hợp `taskkill /PID <id> /T /F` và báo rõ nguyên nhân; **tuyệt đối không ngủ chờ vô hạn**.

---

## 3. Quy Định PowerShell 5.1 Trên Windows

- **Cấm tuyệt đối** dùng `Start-Process ... -Wait` mà không có cơ chế timeout.
- **Mẫu chuẩn bắt buộc**:

```powershell
$p = Start-Process $exe -ArgumentList $args -PassThru
if (-not $p.WaitForExit(30000)) {
    taskkill /PID $p.Id /T /F 2>$null
    exit 124
}
```

---

## 4. Quy Định Script Test / Probe (Electron / Playwright / Node / Python)

Mọi script kiểm thử/probe nháp phải đảm bảo tự thoát an toàn trong mọi tình huống:

1. **Hard timeout tự thoát ở đầu file**:
   - Node.js / Electron / Playwright:
     ```js
     setTimeout(() => process.exit(1), 35000).unref();
     ```
   - Python: đặt timer/timeout tương đương để không treo tiến trình vô hạn.
2. **Bọc `try / catch / finally`**:
   - Toàn bộ luồng `async` phải nằm trong `try / catch / finally` để luôn đóng `window` / `browser` và gọi `process.exit()` sạch sẽ ở nhánh `finally`.
3. **Bắt lỗi bất đồng bộ không được xử lý**:
   - Đăng ký `process.on('unhandledRejection', ...)` để log lỗi và thoát ngay lập tức khi có exception.

---

## 5. Cấm Treo `1 task running` Khi Bật Server Chạy Nền

- **Tuyệt đối không** dùng `IsDaemon: true` làm treo nhãn `1 task running` dưới khung chat sau khi AI đã trả lời xong.
- Mọi dev server hoặc background service cần tồn tại độc lập sau lượt trả lời **phải được khởi chạy tách luồng** qua `Win32_Process.Create` (ví dụ `Invoke-CimMethod -ClassName Win32_Process -MethodName Create ...`), đảm bảo khung chat luôn trở về trạng thái `0 task running` ngay khi hoàn tất.

---

## 6. Trách Nhiệm Khi Giao Việc Cho Sub-Agent

- Khi giao tác vụ kiểm thử runtime (Electron / Browser / Server) cho Sub-Agent, **bắt buộc ghi rõ yêu cầu tuân thủ Zero Hang Policy** ngay trong prompt giao việc.
- Nếu phát hiện Sub-Agent bị kẹt lệnh quá hạn, AI Lead thực hiện kill ngay thay vì chờ dây chuyền gây nghẽn toàn đội hình.
