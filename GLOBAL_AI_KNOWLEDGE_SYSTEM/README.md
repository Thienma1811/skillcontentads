# Hướng Dẫn Kiến Trúc & Sử Dụng `GLOBAL_AI_KNOWLEDGE_SYSTEM`

Tài liệu này dành cho **Anh Dũng iu** và bất kỳ **AI Agent** nào đọc repository trên một máy Windows Antigravity mới để hiểu rõ cấu trúc 6 phân hệ, thứ tự ưu tiên nạp ngữ cảnh và quy trình cài đặt/kiểm chứng an toàn.

---

## 1. Kiến Trúc 6 Phân Hệ

| Phân hệ | Phạm vi | Đích cài đặt khi đồng bộ máy mới | Vai trò |
|---|---|---|---|
| `01_GLOBAL_RULES/` | **Global** | `~\.gemini\config\rules\` | Quy chuẩn luôn áp dụng: xưng hô `[Cô Ngốk]` / `Anh Dũng iu`, điều phối đa tác tử `MEPS v1.0`, đội hình `7-Agent`, quy trình 2 chế độ, `Zero Hang Policy`, chuẩn đồng bộ file mobile. |
| `02_GLOBAL_SKILLS/` | **Global** | `~\.gemini\config\skills\` | Đóng gói đầy đủ Custom Global Skills (`kiem-thu-toan-dien`, `squad-7-agent`), bộ 5 skills nền tảng `gads-suite` và **bộ 4 skills thực chiến tiên phong `gads-pioneer-playbook`** (đúc kết từ hành trình 1,000+ đơn thật) kèm `global-skills-catalog.md`. |
| `03_WORKFLOWS_SOP/` | **Global Reference** | Đọc tham chiếu theo tác vụ | Các quy trình thao tác chuẩn (SOP) dùng chung, bao gồm `continuous-pioneer-skill-sync.md` (quy trình cập nhật liên tục từ phiên tiên phong dẫn đường). |
| `04_KNOWLEDGE_BASE/` | **Global Reference** | Đọc tham chiếu khi tra cứu | Bài học kỹ thuật Windows/CDP/GAQL/Sheets/Bot & **Sổ tay chiến trường sống `pioneer-field-log-1000-orders.md`**. |
| `05_USER_PREFERENCES/` | **Global** | Đọc cùng Global Rules | Ràng buộc môi trường Windows PowerShell 5.1, quy chuẩn báo cáo 4 mục (chỉ dùng cho task lớn) và tác phong làm việc trung thực. |
| `06_PROJECT_SPECIFIC/` | **Project-Only** | **KHÔNG cài vào Global** (chỉ đặt trong `<project>/.agent/` khi làm đúng dự án) | Mẫu & quy tắc riêng từng dự án (`adamshistory-us`, `lythor-marketing`) đã ẩn danh hóa 100%. |

---

## 2. Cơ Chế Nạp & Thứ Tự Ưu Tiên Trong Antigravity

1. **Ngân sách `GEMINI.md < 24KB (24,576 bytes)`**:
   - File `~\.gemini\GEMINI.md` và `~\.gemini\config\GEMINI.md` chỉ nên chứa hợp đồng cốt lõi ngắn gọn để không bị cắt bớt khi nạp đầu phiên.
   - Các quy chuẩn chi tiết tách sang `~\.gemini\config\rules\*.md`.
2. **Thứ tự ưu tiên Skills**:
   - `1 (Cao nhất)`: `<workspace>\.agent\skills\` (Project Skills)
   - `2`: `<workspace>\.agent\skills.json`
   - `3`: `~\.gemini\config\skills\` (Global Skills — nơi cài `kiem-thu-toan-dien` và `squad-7-agent`)
   - `4`: `~\.gemini\antigravity\builtin\skills\` (Builtin Antigravity Skills)
3. **Cách AI Agent sử dụng kho này**:
   - Khi khởi tạo máy mới: kiểm tra bằng `verify-knowledge-system.ps1`, chạy `install-antigravity-global.ps1` (`-DryRun` mặc định) rồi mới `-Apply`.
   - Khi làm việc trên một dự án cụ thể (ví dụ Dropshipping Google Ads hoặc Lythor Marketing): chỉ tham chiếu thư mục con tương ứng trong `06_PROJECT_SPECIFIC/`, tuyệt đối không trộn rule dự án vào `~\.gemini\config\rules\`.

---

## 3. Tham Chiếu Bộ 6 Script Quản Trị (`scripts/`, Windows PowerShell 5.1)

Toàn bộ script tương thích nghiêm ngặt với **Windows PowerShell 5.1** (không dùng cú pháp PowerShell 7+ như `&&`, `||`, `? :`, `??`, `ConvertFrom-Json -AsHashtable`) và đều hỗ trợ cờ `-DryRun`:

| Script | Chức năng | Cờ tham số chính |
|---|---|---|
| `backup-antigravity-global.ps1` | Sao lưu `~\.gemini\GEMINI.md`, `~\.gemini\config\GEMINI.md`, `~\.gemini\config\rules\`, và toàn bộ Custom Global Skills (`kiem-thu-toan-dien`, `squad-7-agent`, `gads-suite`, `gads-pioneer-playbook`) vào `backup-yyyyMMdd-HHmmss`. | `-GeminiRoot`, `-BackupRoot`, `-DryRun`, `-PassThru` |
| `install-antigravity-global.ps1` | Tự động gọi backup trước, rồi cài `01_GLOBAL_RULES\*.md` và toàn bộ skills trong `02_GLOBAL_SKILLS\` (`kiem-thu-toan-dien`, `squad-7-agent`, 5 skills `gads-suite`, 4 skills `gads-pioneer-playbook`). **Mặc định bật `-DryRun` an toàn**. | `-GeminiRoot`, `-TargetRoot`, `-BackupRoot`, `-Apply`, `-DryRun`, `-IncludeGeminiMd`, `-GeminiMdSource` |
| `sync-pioneer-skills.ps1` | Đồng bộ nhanh các bài học/skill mới từ Phiên Tiên Phong sang `~\.gemini\config\skills\`, chạy kiểm định frontmatter + `secret-scan.ps1`, và tùy chọn commit & push thẳng lên GitHub. | `-GeminiRoot`, `-WorkspaceSkillsDir`, `-Apply`, `-DryRun`, `-CommitAndPush`, `-Message` |
| `rollback-antigravity-global.ps1` | Khôi phục cấu hình từ snapshot `backup-*` mới nhất trong `-BackupRoot` hoặc theo đường dẫn chỉ định. | `-GeminiRoot`, `-TargetRoot`, `-BackupRoot`, `-BackupPath`, `-DryRun` |
| `verify-knowledge-system.ps1` | Kiểm tra đủ 6 phân hệ & file lõi, parse `MANIFEST.json`, kiểm tra YAML frontmatter (`name:`, `description:`) của mọi `SKILL.md`, chạy `py_compile` cho `do_bo_test.py`, parse toàn bộ `.ps1` qua `[System.Management.Automation.Language.Parser]::ParseFile`, và chạy `secret-scan.ps1`. | `-RepoRoot`, `-DryRun` |
| `secret-scan.ps1` | Quét toàn bộ repo tìm API keys, Telegram bot tokens, header khóa riêng tư, tham số auth và Google Sheet ID thật. Trả về exit code `1` nếu có vi phạm, `0` nếu sạch 100%. | `-RootPath`, `-DryRun` |

---

## 4. Quy Trình Cài Đặt & Kiểm Chứng Khuyến Nghị

```powershell
# 1. Xác minh toàn vẹn gói tri thức và quét bí mật
.\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\verify-knowledge-system.ps1

# 2. Xem trước kế hoạch cài đặt (mặc định -DryRun, an toàn 100%)
.\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\install-antigravity-global.ps1

# 3. Thực thi cài đặt thật (tự backup trước khi ghi)
.\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\install-antigravity-global.ps1 -Apply

# 4. (Nếu cần hoàn tác) Xem trước rồi rollback từ snapshot mới nhất
.\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\rollback-antigravity-global.ps1 -DryRun
.\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\rollback-antigravity-global.ps1
```
