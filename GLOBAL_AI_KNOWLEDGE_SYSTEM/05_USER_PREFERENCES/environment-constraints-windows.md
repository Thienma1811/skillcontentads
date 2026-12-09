# Ràng Buộc Môi Trường Windows & PowerShell 5.1 (`Environment Constraints`)

> **Hệ điều hành:** Microsoft Windows  
> **Shell thực thi mặc định (`run_command`):** Windows PowerShell 5.1 (không phải PowerShell 7+/pwsh và không phải bash).

---

## 1. Cú Pháp Lệnh Trong Windows PowerShell 5.1

- **Không hỗ trợ `&&` và `||`**:
  - PowerShell 5.1 sẽ báo lỗi cú pháp nếu dùng `cmd1 && cmd2` hoặc `cmd1 || cmd2`.
  - **Cách dùng đúng**: Nối lệnh bằng dấu `;` và kiểm tra `$LASTEXITCODE` hoặc `$?`:
    ```powershell
    npm run typecheck; if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    ```
- **Không giả định có công cụ / flag POSIX**:
  - Tránh dùng `head -n`, `tail -n`, `rm -rf`, `grep -rn`, `ls -la` theo kiểu Linux/macOS.
  - Thay bằng PowerShell cmdlets tương ứng:
    - Đếm/cắt dòng: `Get-Content <file> | Select-Object -First 20` hoặc `-Last 20`
    - Xóa đệ quy: `Remove-Item -Path <dir> -Recurse -Force`
    - Tìm chuỗi: `Select-String -Path "*.ts" -Pattern "keyword"`
    - Kiểm tra file/kích thước: `Get-Item <file> | Select-Object FullName, Length`
- **Tính chất cô lập giữa các lần gọi `run_command`**:
  - Mỗi lần gọi `run_command` chạy trong một session mới; các thay đổi về thư mục hiện tại (`cd`) hoặc biến môi trường (`$env:...`) **không** tự giữ lại sang lệnh sau.

---

## 2. Quy Chuẩn Đường Dẫn Windows & Liên Kết `file:///`

- Đường dẫn hệ thống Windows dùng backslash (`D:\...`), nhưng mọi **clickable link Markdown** (`[tên_file](file:///...)`) **bắt buộc dùng forward slash (`/`)**:
  - Đúng: `[persona-co-ngok.md](file:///D:/7.%20Nghiên%20cứu%20+%20chạy%20GG%20Drop/_repo_skillcontentads/GLOBAL_AI_KNOWLEDGE_SYSTEM/01_GLOBAL_RULES/persona-co-ngok.md)` (hoặc URL-encoded khoảng trắng nếu cần).
  - Sai: `[persona-co-ngok.md](file:///D:\...)`

---

## 3. Kiểm Tra Process & Timeout An Toàn Trên Windows

- **Cấm treo `Start-Process -Wait`**: Luôn dùng `$p.WaitForExit(<ms>)` kết hợp `taskkill /PID $p.Id /T /F` khi quá hạn (`exit 124`).
- **Chạy server/service nền không treo khung chat**: Không dùng `IsDaemon: true`; tách process độc lập bằng `Win32_Process.Create` để khung chat về `0 task running`.
- **Luôn đặt `NotificationTimeoutSeconds`** cho `run_command`: `30–60s` với lệnh kiểm tra nhanh, `120–180s` với lệnh build/install dài.
- **Đọc log trước khi kill**: Chỉ kill (`manage_task` + `taskkill /PID <id> /T /F`) khi log đứng im hoàn toàn `> 60s`; nếu tiến trình build/cài đặt đang chạy đều thì để hoàn tất bình thường.
