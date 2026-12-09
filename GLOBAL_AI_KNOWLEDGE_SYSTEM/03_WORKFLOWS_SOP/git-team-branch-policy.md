# SOP Phối Hợp Git Nhiều Nhánh (`coder-dev` & Chính Sách An Toàn Mã Nguồn)

> **Mục tiêu:** Đảm bảo làm việc song song giữa nhiều thành viên/nhánh phát triển mà không bao giờ gây xung đột merge, không ghi đè nhánh chủ (`main`), không gãy tính năng đang chạy và không lọt secret lên repository.  
> **Nguồn chuẩn hóa:** `d:\2. Antigravity\.agent\rules\git-team-policy.md`, `.gitignore`, `.env.dropship.example`.

---

## 1. Quy Tắc Phân Nhánh Nghiêm Ngặt (`Branch Isolation`)

- **Nhánh được phép làm việc & push:** Chỉ thao tác trên nhánh được phân công (ví dụ `coder-dev`) hoặc các nhánh tính năng `feat/<ten-tinh-nang>` tách từ `coder-dev`.
- **Vùng cấm tuyệt đối:**
  - **TUYỆT ĐỐI CẤM** `git push` trực tiếp lên `main` hoặc nhánh riêng của chủ dự án (ví dụ `be-ha`).
  - **TUYỆT ĐỐI CẤM** chạy `git push --force` hoặc viết lại lịch sử commit trên nhánh chung.

---

## 2. Quy Trình Đồng Bộ Đầu Buổi Làm Việc

Trước khi chỉnh sửa bất kỳ file mã nguồn nào ở đầu phiên làm việc, luôn đồng bộ code mới nhất từ nhánh chính về nhánh phát triển hiện tại (viết theo chuẩn Windows PowerShell 5.1 dùng `;` và kiểm tra `$LASTEXITCODE`):

```powershell
git status
git fetch origin; if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
git merge origin/main; if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
```

- Nếu phát hiện xung đột khi merge `origin/main`: dừng ngay thao tác sửa tính năng mới, giải quyết xung đột theo nguyên tắc bảo toàn logic nhánh `main` của chủ dự án, chạy lại kiểm tra trước khi code tiếp.

---

## 3. Kiến Trúc Tách Module & Hạn Chế Chạm File Dùng Chung

1. **Ưu tiên tách module độc lập:**
   - Khi xây tính năng mới, luôn tạo file module riêng (`src/main/<module>.ts`, `src/renderer/components/<Feature>.tsx`, hoặc script `.mjs` chuyên biệt) rồi mới kết nối điểm gọi tối thiểu.
2. **Giữ sạch các file xương sống dùng chung:**
   - Hạn chế tối đa chỉnh sửa lan man vào `src/main/index.ts`, `src/preload/index.ts`, `src/renderer/App.tsx`, `src/renderer/types.ts`.
   - **Cấm chạy auto-format toàn file** làm thay đổi toàn bộ khoảng trắng / thứ tự import trên các file dùng chung, vì thao tác này sinh ra hàng trăm dòng diff giả gây xung đột Git khi chủ dự án merge.
3. **Bảo toàn bất biến nghiệp vụ lõi khi phát triển song song:**
   - Mọi thay đổi ở tầng bộ lọc/UI không được phá vỡ luồng lõi đã khóa (ví dụ trên hệ thống nhắn tin Zalo: mọi SĐT trong Kho — kể cả Số Thô — phải giữ nguyên khả năng bắn tin trực tiếp; bộ lọc chỉ dùng xếp thứ tự ưu tiên, không chặn thao tác gửi).

---

## 4. Cổng Kiểm Tra Trước Khi `git commit` & `git push`

Mọi lượt `git commit` & `git push origin coder-dev` bắt buộc vượt qua 4 chốt chặn sau:

1. **Kiểm tra kiểu dữ liệu & cú pháp (`0` lỗi):**
   ```powershell
   npm run typecheck; if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
   ```
   (Hoặc chạy bộ kiểm thử `T0 -> T1 -> T2` tương ứng với stack của dự án).
2. **Kiểm tra `.gitignore` & Quét Secrets (`0` rò rỉ):**
   - Các mẫu bắt buộc có trong `.gitignore`:
     ```gitignore
     .env
     .env.*
     !.env.*.example
     *.local.json
     *secret*
     *token*
     gcp-*.json
     ```
   - Chạy kiểm tra trước khi commit (`gitleaks git --staged --redact` hoặc grep kiểm tra `git diff --cached`): bảo đảm không có token Telegram, khóa Service Account JSON, mật khẩu đối tác, Google Sheet ID thật, CID 10 số, URL auth (`euid`, `__u`, `__c`, `ocid`) hay dữ liệu phiên cá nhân.
3. **Rà lại phạm vi thay đổi (`git diff --stat`):**
   - Đảm bảo chỉ stage các file thuộc phạm vi nhiệm vụ (`owned_files`), không kéo nhầm file log/cache tạm (`.hourly_cache.json`, `.last_notified_order.json`, `*.log`).
4. **Push đúng nhánh quy định:**
   ```powershell
   git push origin coder-dev
   ```
