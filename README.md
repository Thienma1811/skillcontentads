# GLOBAL AI KNOWLEDGE SYSTEM (`skillcontentads`)

Hệ thống tri thức chuẩn hóa cho **Antigravity trên Windows**, đóng gói tập trung các quy tắc vận hành toàn cục (`Global Rules`), kỹ năng lõi (`Global Skills`), quy trình chuẩn (`Workflows / SOP`), cơ sở tri thức (`Knowledge Base`), tùy chọn cá nhân (`User Preferences`), tài liệu đặc thù dự án (`Project-Specific`) và bộ script quản trị **Windows PowerShell 5.1**.

---

## 1. Cấu Trúc Thư Mục

```text
skillcontentads/
├── .gitignore
├── README.md
├── MANIFEST.json
└── GLOBAL_AI_KNOWLEDGE_SYSTEM/
    ├── README.md                     # Hướng dẫn chi tiết cho người dùng & AI Agent
    ├── SOURCE_INVENTORY.md           # Kiểm kê nguồn audit, loại trừ bảo mật & ngoài phạm vi
    ├── 01_GLOBAL_RULES/              # Quy chuẩn toàn cục (xưng hô, MEPS v1.0, Zero Hang, 2 chế độ)
    ├── 02_GLOBAL_SKILLS/             # Kỹ năng toàn cục (kiem-thu-toan-dien, squad-7-agent, gads-suite, gads-pioneer-playbook)
    ├── 03_WORKFLOWS_SOP/             # Quy trình thao tác chuẩn & SOP cập nhật liên tục từ phiên tiên phong
    ├── 04_KNOWLEDGE_BASE/            # Bài học kỹ thuật, kiến trúc & Sổ tay thực chiến 1,000+ đơn
    ├── 05_USER_PREFERENCES/          # Ràng buộc Windows PS 5.1, chuẩn báo cáo & tác phong làm việc
    ├── 06_PROJECT_SPECIFIC/          # Tài liệu tách riêng theo từng dự án (KHÔNG cài vào Global)
    │   ├── README.md
    │   ├── adamshistory-us/          # Kiến trúc Dropship & Google Ads (đã ẩn danh hóa 100%)
    │   └── lythor-marketing/         # Quy tắc phối hợp Git nhánh coder-dev
    └── scripts/                      # 6 script PowerShell 5.1 (hỗ trợ -DryRun)
        ├── backup-antigravity-global.ps1
        ├── install-antigravity-global.ps1
        ├── rollback-antigravity-global.ps1
        ├── sync-pioneer-skills.ps1
        ├── verify-knowledge-system.ps1
        └── secret-scan.ps1
```

---

## 2. Cài Đặt Nhanh Trên Windows Antigravity (PowerShell 5.1)

> **An toàn mặc định:** `install-antigravity-global.ps1` mặc định chạy ở chế độ **`-DryRun`** (chỉ mô phỏng, không ghi file) và **không tự ý ghi đè `GEMINI.md`** cũng như **không cài `06_PROJECT_SPECIFIC/`**.

1. **Bước 1 — Kiểm tra toàn vẹn & quét bảo mật trước khi cài:**
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\verify-knowledge-system.ps1
   ```

2. **Bước 2 — Chạy thử (`-DryRun` mặc định) để xem trước danh sách file sẽ cài:**
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\install-antigravity-global.ps1
   ```

3. **Bước 3 — Cài đặt thật (tự động backup trước khi ghi):**
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\install-antigravity-global.ps1 -Apply
   ```
   - Script sẽ tự động sao lưu cấu hình hiện tại vào `~\.gemini\backups\antigravity-global\backup-<timestamp>`, sau đó cài `01_GLOBAL_RULES\` sang `~\.gemini\config\rules\` và `02_GLOBAL_SKILLS\` (`kiem-thu-toan-dien`, `squad-7-agent`, `gads-suite` 5 skills + `gads-pioneer-playbook` 4 skills thực chiến 1,000+ đơn) sang `~\.gemini\config\skills\`.
   - Chỉ khi muốn cập nhật cả `GEMINI.md` (với file nguồn `< 24KB`), mới truyền thêm `-IncludeGeminiMd -GeminiMdSource <path>`.

4. **Bước 4 — Đồng bộ liên tục từ Phiên Tiên Phong lên Global Skills & GitHub (`Living Pioneer Sync`):**
   ```powershell
   # Kiểm tra thử (-DryRun mặc định)
   powershell -NoProfile -ExecutionPolicy Bypass -File .\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\sync-pioneer-skills.ps1

   # Đồng bộ vào Global Skills & đẩy bản nâng cấp mới lên GitHub
   powershell -NoProfile -ExecutionPolicy Bypass -File .\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\sync-pioneer-skills.ps1 -Apply -CommitAndPush -Message "feat(pioneer): add new Google Ads insight"
   ```

---

## 3. Sao Lưu & Khôi Phục (`Backup` & `Rollback`)

- **Sao lưu thủ công (hỗ trợ `-BackupRoot`, `-DryRun`):**
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File .\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\backup-antigravity-global.ps1 -DryRun
  powershell -NoProfile -ExecutionPolicy Bypass -File .\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\backup-antigravity-global.ps1
  ```
- **Khôi phục từ bản backup gần nhất hoặc chỉ định `-BackupPath`:**
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File .\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\rollback-antigravity-global.ps1 -DryRun
  powershell -NoProfile -ExecutionPolicy Bypass -File .\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\rollback-antigravity-global.ps1
  ```

---

## 4. Kiểm Tra & Quét Bảo Mật (`Verify` & `Secret Scan`)

- **Kiểm tra tổng hợp 6 bước** (cấu trúc thư mục, `MANIFEST.json`, YAML frontmatter của `SKILL.md`, `py_compile` cho `do_bo_test.py`, AST parser PowerShell 5.1 cho toàn bộ `.ps1`, và `secret-scan.ps1`):
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File .\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\verify-knowledge-system.ps1
  ```
- **Quét lộ lọt bí mật độc lập** (trả về exit code `0` nếu sạch 100%, `1` nếu phát hiện vi phạm):
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File .\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\secret-scan.ps1
  ```

---

## 5. Lưu Ý Bảo Mật & Cách Ly Dự Án

- **Zero Secrets Policy**: Toàn bộ `.env`, `.env.*`, khóa `*.pem` / `*.key`, `*secret*`, `*credentials*`, cache runtime (`.hourly_cache.json`, `.last_notified_order.json`), `*.log` và `backups/` đều bị `.gitignore` chặn tuyệt đối.
- **Các mẫu bị `secret-scan.ps1` chặn**: API key (`AIza...`, `sk-...`, `ghp_...`, `xoxb-...`), Telegram bot token, header khóa riêng tư (`PEM` private key), tham số phiên xác thực (`euid=<id>`, `__u=<id>`, `ocid=<id>`) và Google Sheet ID thật.
- **Tách biệt Global vs Project-Specific**: Các tài liệu đặc thù của từng dự án trong `06_PROJECT_SPECIFIC/` đã được ẩn danh hóa 100% và không bao giờ được cài vào cấu hình Global của máy.
