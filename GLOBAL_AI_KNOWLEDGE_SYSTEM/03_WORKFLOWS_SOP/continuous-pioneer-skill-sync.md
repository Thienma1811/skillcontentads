# SOP Vận Hành: Phiên Tiên Phong Soi Đường — Cập Nhật Liên Tục Cho Các Dự Án Đàn Em

> **Mục tiêu:** Biến phiên làm việc tiên phong chạy Google Ads & Shopify Dropshipping thành **bộ não dẫn đường sống (Living Pioneer Brain)**. Bất cứ khi nào phiên tiên phong phát hiện mỏ từ khóa mới, bẫy Google mới hay công thức tối ưu mới, chỉ cần **1 quy trình chuẩn + 1 lệnh PowerShell** là cả máy hiện tại (`~\.gemini\config\skills\`) lẫn kho GitHub trung tâm (`Thienma1811/skillcontentads`) đều được nâng cấp tức thì cho mọi phiên chat và sản phẩm đàn em.

---

## 1. Sơ Đồ Vòng Lặp Tiên Phong Liên Tục (`Continuous Pioneer Loop`)

```text
  [Phiên Tiên Phong đang chạy chiến dịch thực tế dài hạn]
        │
        ▼ (Phát hiện mỏ từ khóa mới / bẫy Google Ads / công thức P&L / rule Shopping-PMax)
  [1] Cập nhật đúng 1 trong 4 skill thuộc:
      GLOBAL_AI_KNOWLEDGE_SYSTEM/02_GLOBAL_SKILLS/gads-pioneer-playbook/<skill>/SKILL.md
      (hoặc tạo skill chuyên đề mới có YAML frontmatter name: + description:)
        │
        ▼
  [2] Ghi thêm 1 mục [ENTRY-YYYY-MM-DD-XX] (đã ẩn danh 100%) vào cuối:
      GLOBAL_AI_KNOWLEDGE_SYSTEM/04_KNOWLEDGE_BASE/pioneer-field-log-1000-orders.md
        │
        ▼
  [3] Chạy kiểm thử Dry-Run trước:
      powershell -NoProfile -ExecutionPolicy Bypass -File ".\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\sync-pioneer-skills.ps1"
        │  └─ Tự chạy secret-scan.ps1 + kiểm tra YAML frontmatter
        ▼
  [4] Chạy đồng bộ thật + đẩy GitHub:
      powershell -NoProfile -ExecutionPolicy Bypass -File ".\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\sync-pioneer-skills.ps1" -Apply -CommitAndPush -Message "chore(pioneer): <mô tả ngắn>"
        │  ├─ Chặn ngay (exit 1) nếu có secret hoặc lỗi verify-knowledge-system.ps1
        │  ├─ Cập nhật sạch vào ~\.gemini\config\skills\<pioneer-skill>\
        │  └─ git add -> git commit -> git push origin HEAD (không --force, không lộ token)
        ▼
  [Mọi phiên chat mới & sản phẩm đàn em đều thừa hưởng tri thức mới nhất]
```

---

## 2. Quy Trình 4 Bước Khi Phiên Tiên Phong Có Phát Hiện Mới

### Bước 1 — Chọn Đúng Skill Để Cập Nhật (Hoặc Tạo Skill Mới)
- **Từ khóa, đối thủ, Trademark USPTO, Negative Shield:** sửa `gads-pioneer-playbook/gads-competitor-trademark-intel/`.
- **Đa tài khoản, Thác nước, Exact Cross-Negatives, Giờ vàng, 5-Click Gate:** sửa `gads-pioneer-playbook/gads-multi-account-waterfall-scale/`.
- **GMC, Standard Shopping, DemandGen, PMax Guardrails:** sửa `gads-pioneer-playbook/gads-shopping-pmax-expansion/`.
- **Pixel lag, GAQL GMT+7, Shopify Fees, Refund/CB, Telegram Bot, 22 bẫy:** sửa `gads-pioneer-playbook/gads-forensic-realtime-pnl-bot/`.
- **Chủ đề mới chưa thuộc 4 nhóm trên:** tạo thư mục mới `gads-pioneer-playbook/<new-skill-name>/SKILL.md` kèm YAML frontmatter chuẩn (`name:` và `description:`). `sync-pioneer-skills.ps1` sẽ tự động phát hiện và đồng bộ thư mục mới này.

### Bước 2 — Ghi Nối Tiếp Vào Sổ Tay Chiến Trường Sống
1. Mở `GLOBAL_AI_KNOWLEDGE_SYSTEM/04_KNOWLEDGE_BASE/pioneer-field-log-1000-orders.md`.
2. Copy khuôn mẫu `[ENTRY-YYYY-MM-DD-XX]` ở **Phần III**, điền đầy đủ *Bối cảnh*, *Root Cause*, *Quy luật tổng quát*, *Skill đã cập nhật*, rồi dán nối tiếp vào cuối **Phần IV**.
3. **Bắt buộc ẩn danh 100%:** tuyệt đối không đưa tên miền thật, tên sản phẩm thật, CID 10 số, Google Sheet ID 44 ký tự (chỉ dùng `YOUR_SPREADSHEET_ID_PLACEHOLDER`), Bot Token, API Key, hay tham số `euid=` / `__u=` / `ocid=`.

### Bước 3 — Chạy `sync-pioneer-skills.ps1` Chế Độ Dry-Run Kiểm Tra Trước
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "D:\7. Nghiên cứu + chạy GG Drop\_repo_skillcontentads\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\sync-pioneer-skills.ps1"
```
- Nếu muốn kiểm tra đồng bộ thêm vào thư mục `.agent\skills` của một workspace dự án cụ thể, truyền thêm `-WorkspaceSkillsDir "<path>\.agent\skills"`.
- Kiểm tra output đảm bảo `[PASS] Clean 100%` ở `secret-scan.ps1` và toàn bộ `[OK] Valid frontmatter` trước khi áp dụng thật.

### Bước 4 — Áp Dụng Global Skills & Đẩy Lên GitHub (`-Apply -CommitAndPush`)
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "D:\7. Nghiên cứu + chạy GG Drop\_repo_skillcontentads\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\sync-pioneer-skills.ps1" -Apply -CommitAndPush -Message "chore(pioneer): add <tên-phát-hiện>"
```
- Script sẽ thực hiện tuần tự 3 cổng an toàn:
  1. Quét bảo mật (`secret-scan.ps1`) + kiểm tra frontmatter YAML của toàn bộ `SKILL.md` trong `gads-pioneer-playbook/*`.
  2. Chỉ cập nhật đúng các thư mục skill thuộc `gads-pioneer-playbook/*` vào `~\.gemini\config\skills\` (và `-WorkspaceSkillsDir` nếu có) — **tuyệt đối không đụng chạm hoặc xóa bất kỳ skill nào khác của hệ thống**.
  3. Chạy `verify-knowledge-system.ps1` toàn kho trước khi `git commit` và `git push origin HEAD`.

---

## 3. Lệnh & Prompt 1 Dòng Cho Dự Án Đàn Em / Máy Mới (10 Giây Kéo Bản Mới Nhất)

### A. Câu Lệnh 1 Dòng Trên PowerShell (Máy Đang Có Repo Hoặc Máy Mới)
```powershell
git -C "D:\7. Nghiên cứu + chạy GG Drop\_repo_skillcontentads" pull --ff-only; if ($LASTEXITCODE -eq 0) { powershell -NoProfile -ExecutionPolicy Bypass -File "D:\7. Nghiên cứu + chạy GG Drop\_repo_skillcontentads\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\install-antigravity-global.ps1" -Apply }
```
*(Nếu trên máy mới chỉ cần kéo riêng bộ kỹ năng tiên phong sau khi `git pull --ff-only`, có thể thay `install-antigravity-global.ps1 -Apply` bằng `sync-pioneer-skills.ps1 -Apply`.)*

### B. Prompt Mẫu 1 Dòng Dán Vào Bất Kỳ Phiên Chat Sản Phẩm Mới Nào
> *"Trước khi bắt đầu sản phẩm mới này, hãy kéo bản cập nhật mới nhất từ kho `skillcontentads` (`git pull --ff-only` + chạy `install-antigravity-global.ps1 -Apply`), đọc `pioneer-field-log-1000-orders.md` và kích hoạt trọn bộ `gads-suite` + `gads-pioneer-playbook` để làm việc."*

### C. Lệnh Đồng Bộ Riêng Cho Workspace Dự Án Đang Mở (Tùy Chọn)
Nếu dự án mới dùng thư mục `.agent\skills\` cục bộ song song với Global Skills, truyền thêm `-WorkspaceSkillsDir` để đồng bộ cả 2 nơi trong 1 lần chạy:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "D:\7. Nghiên cứu + chạy GG Drop\_repo_skillcontentads\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\sync-pioneer-skills.ps1" -Apply -WorkspaceSkillsDir "<duong-dan-workspace>\.agent\skills"
```

---

## 4. Ràng Buộc An Toàn & Xử Lý Sự Cố Thường Gặp

| Tình huống | Nguyên nhân thường gặp | Cách xử lý chuẩn |
|---|---|---|
| `secret-scan.ps1` báo `FAIL` (`exit 1`) | Dán nhầm API key, token, tham số `euid=`/`ocid=`, hoặc Google Sheet ID 44 ký tự thật vào tài liệu | Thay bằng placeholder (`YOUR_SPREADSHEET_ID_PLACEHOLDER`, `<REDACTED_CID>`) rồi chạy lại Dry-Run |
| `verify-knowledge-system.ps1` báo lỗi `MANIFEST.json` | Tạo mới thư mục skill hoặc file tham chiếu nhưng chưa khai báo trong `MANIFEST.json` | Cập nhật `MANIFEST.json` trước khi chạy `sync-pioneer-skills.ps1 -Apply -CommitAndPush` |
| `git pull --ff-only` bị từ chối ở máy đàn em | Máy đàn em có sửa nháp cục bộ chưa commit | Kiểm tra `git status`; hoàn tác file nháp hoặc stash trước khi kéo bản mới từ `origin/main` |
| Lỗi cú pháp PowerShell trên Windows | Dùng `&&`, `||`, `??` của PowerShell 7+ thay vì `;` và `$LASTEXITCODE` | Luôn viết theo chuẩn Windows PowerShell 5.1 (`; if ($LASTEXITCODE -eq 0) { ... }`) |

### Nguyên Tắc Khóa Cứng
1. **Không bao giờ `--force` push:** Script chỉ chạy `git push origin HEAD` tiêu chuẩn, tuyệt đối không ghi đè lịch sử git.
2. **Bảo vệ `GEMINI.md` và các skill khác:** `sync-pioneer-skills.ps1` chỉ cập nhật các thư mục con có `SKILL.md` bên trong `gads-pioneer-playbook/`, không bao giờ chạm `GEMINI.md` hay xóa skill của người dùng.
3. **100% Windows PowerShell 5.1:** Mọi script kiểm định và đồng bộ phải vượt qua `[System.Management.Automation.Language.Parser]::ParseFile` với `0` lỗi.
4. **Cập nhật đúng Phần IV/V của Field Log:** Khi sửa xong SOP hoặc thêm entry mới ở `pioneer-field-log-1000-orders.md`, luôn chạy lại Dry-Run trước khi `-Apply -CommitAndPush`.
