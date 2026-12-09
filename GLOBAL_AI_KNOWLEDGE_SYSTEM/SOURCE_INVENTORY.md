# Kiểm Kê Nguồn Tri Thức (`SOURCE_INVENTORY.md`)

> **Ngày kiểm kê:** `2026-12-09`  
> **Mục đích:** Ghi nhận minh bạch mọi nguồn dữ liệu đã kiểm tra, nguồn bị loại trừ vì lý do bảo mật, nguồn ngoài phạm vi, và phân định rõ **Verified** vs **Assumption** vs **Recommendation**.

---

## 1. Nguồn Đã Audit & Trích Xuất (`Verified`)

| Nhóm nguồn | Đường dẫn đã kiểm tra thực tế | Đích trích xuất trong repo | Trạng thái |
|---|---|---|---|
| **Global Entry Contracts** | `C:\Users\Admin\.gemini\GEMINI.md`, `C:\Users\Admin\.gemini\config\GEMINI.md`, `d:\2. Antigravity\GEMINI.md` | `01_GLOBAL_RULES/`, `05_USER_PREFERENCES/` | **Verified** |
| **Global Rules (`always_on`)** | `C:\Users\Admin\.gemini\config\rules\multi-agent-orchestrator.md`, `squad-7-agent-template.md`, `workflow-collab-policy.md` | `01_GLOBAL_RULES/` | **Verified** |
| **Workspace Persona & Plans** | `d:\2. Antigravity\.agent\rules\co-ngoc-tieu-thien.md`, `MASTER_PLAN_MEPS_V1.md`, `PLAN-global-ai-knowledge-system.md` | `01_GLOBAL_RULES/`, `03_WORKFLOWS_SOP/`, `MANIFEST.json` | **Verified** |
| **Custom Global Skills** | `C:\Users\Admin\.gemini\config\skills\kiem-thu-toan-dien\*`, `squad-7-agent\*` (đối chiếu đồng bộ với `d:\2. Antigravity\.agent\skills\`) | `02_GLOBAL_SKILLS/kiem-thu-toan-dien/`, `02_GLOBAL_SKILLS/squad-7-agent/` | **Verified** |
| **Skill Directory Catalog** | Danh sách `73` thư mục trong `C:\Users\Admin\.gemini\config\skills\` + `17` builtin skills tại `C:\Users\Admin\.gemini\antigravity\builtin\skills\` | `02_GLOBAL_SKILLS/global-skills-catalog.md` | **Verified** |
| **Mobile Bridge Blueprint** | `d:\2. Antigravity\PLAN_XAY_DUNG_TRO_LY_CO_NGOC_MOBILE_CHO_DONG_NGHIEP.md` | Bài học kỹ thuật chuẩn hóa (`01_GLOBAL_RULES/mobile-sync-standard.md`, `04_KNOWLEDGE_BASE/`) — đã ẩn danh URL tunnel | **Verified** |
| **Dropship & Google Ads Docs** | `D:\7. Nghiên cứu + chạy GG Drop\README.md`, `adamshistory_us.md`, `tools\gadskit.py`, `products\_template\product.json`, `.gitignore`, `.env.dropship.example` | `06_PROJECT_SPECIFIC/adamshistory-us/project-overview.md` (ẩn danh hóa 100%) | **Verified** |
| **Dropship Skills (`.claude` & `.agent`)** | `D:\7. Nghiên cứu + chạy GG Drop\.claude\skills\*` (5 skills) và `d:\2. Antigravity\.agent\skills\bao-cao-camp-2h\SKILL.md` | `02_GLOBAL_SKILLS/gads-suite/*`, `06_PROJECT_SPECIFIC/adamshistory-us/gads-dropship-skills-index.md`, `06_PROJECT_SPECIFIC/adamshistory-us/bao-cao-camp-2h/SKILL.md` | **Verified** |
| **Pioneer 1,000+ Orders Field Knowledge** | Nhật ký thực chiến 10 ngày (`0 -> 1,018+ đơn`), Kiểm toán cụm tìm kiếm 3 TK (`799` dòng), Đặc tả tách nhóm đối thủ sạch USPTO, Kế hoạch GMC/Shopping/PMax & Báo cáo Kiểm toán Pháp y 7-Agent (22 bẫy số liệu) | `02_GLOBAL_SKILLS/gads-pioneer-playbook/*` (4 skills + 4 references), `04_KNOWLEDGE_BASE/pioneer-field-log-1000-orders.md`, `03_WORKFLOWS_SOP/continuous-pioneer-skill-sync.md`, `scripts/sync-pioneer-skills.ps1` (ẩn danh hóa 100%) | **Verified** |
| **Lythor Git Team Policy** | `d:\2. Antigravity\.agent\rules\git-team-policy.md` | `06_PROJECT_SPECIFIC/lythor-marketing/git-team-policy.md` | **Verified** |

---

## 2. Nguồn Loại Trừ Vì Bảo Mật (`Excluded for Security`)

Các tệp và giá trị nhạy cảm sau **tuyệt đối không được trích xuất nguyên văn, không lưu vào repo và bị `.gitignore` + `secret-scan.ps1` chặn**:

1. **Biến môi trường & Khóa xác thực**:
   - `D:\7. Nghiên cứu + chạy GG Drop\.env.dropship` (chứa Telegram bot token, chat ID, Google Sheet ID thật).
   - Bất kỳ thư mục `secrets/`, file `gcp-*.json`, `*.pem`, `*.key`, `*credentials*`, `*secret*`.
2. **Trạng thái phiên & Cache runtime**:
   - `D:\7. Nghiên cứu + chạy GG Drop\.hourly_cache.json`, `.last_notified_order.json`, `backups/`, `logs\*.log` (`cdp_bridge_19222.log`, `watch_new_orders.log`).
   - `C:\Users\Admin\.gemini\antigravity\antigravity_state.pbtxt`, `conversation_summaries.db*`, `daemon\hub_*.json`, `brain\`, `config.json`, `mcp_config.json*`.
3. **Định danh thật được ẩn danh hóa trong `06_PROJECT_SPECIFIC/` & `01_GLOBAL_RULES/`**:
   - CID tài khoản Google Ads 10 số, Google Ads Conversion Tag/Label, Google Sheet ID thật, tên miền shop/đối thủ khi xuất bản mẫu kiến trúc, địa chỉ email, Telegram Bot handle/token/chat ID, URL Ngrok cố định và tham số xác thực (`euid=<id>`, `__u=<id>`, `ocid=<id>`).

---

## 3. Nguồn Không Truy Cập / Ngoài Phạm Vi (`Out of Scope / Not Audited`)

| Nguồn | Lý do ngoài phạm vi | Ghi chú |
|---|---|---|
| **Hệ thống chạy thật bên ngoài (Live SaaS)** | Google Ads UI, Shopify Admin, Google Sheets workbook thật, Telegram group live | Tuân thủ nguyên tắc Zero-Touch trong quá trình đóng gói; không đọc/ghi trạng thái live khi tạo kho tri thức. |
| **Ứng dụng Mobile (`tro-ly-co-ngoc-mobile`)** | Mã nguồn server/PWA & tiến trình runtime riêng trên máy | Không đóng gói source app điện thoại vào repo `GLOBAL_AI_KNOWLEDGE_SYSTEM`; chỉ giữ quy chuẩn gắn link đồng bộ và các bài học kỹ thuật không chứa secret. |
| **Toàn bộ codebase `lythor-marketing` & `lythor-dev-sandbox`** | Repo sản phẩm riêng biệt | Chỉ tách duy nhất quy tắc phối hợp Git `git-team-policy.md` vào `06_PROJECT_SPECIFIC/lythor-marketing/`. |
| **Thư viện 71 skills ngoài & 17 builtin skills** | Quản lý bởi ClaudeKit / Superpowers / Antigravity core | Chỉ lập chỉ mục tóm tắt trong `02_GLOBAL_SKILLS/global-skills-catalog.md`, không nhân bản mã nguồn thừa vào repo. |
| **Dữ liệu export thô & báo cáo đơn hàng** | `REVIEWS_*.csv`, `AmazonReviewsExtractor-*.xlsx`, `products/adams-history/gkp/*.csv`, `out/*` | Dữ liệu tác nghiệp riêng của dự án, không đưa vào kho tri thức chung. |

---

## 4. Phân Định Rõ: `Verified` vs `Assumption` vs `Recommendation`

### A. `Verified` (Đã kiểm chứng trực tiếp từ tệp & công cụ)
- Cấu trúc `~\.gemini\config\rules\` hiện chứa đúng `3` file rule (`multi-agent-orchestrator.md`, `squad-7-agent-template.md`, `workflow-collab-policy.md`), và `~\.gemini\config\skills\` chứa `73` thư mục trong đó có `2` Custom Global Skills (`kiem-thu-toan-dien`, `squad-7-agent`).
- `bao-cao-camp-2h` chỉ tồn tại ở phạm vi workspace (`d:\2. Antigravity\.agent\skills\bao-cao-camp-2h\SKILL.md`) nên thuộc `06_PROJECT_SPECIFIC`.
- Toàn bộ 5 script PowerShell trong `scripts/` đã được kiểm tra cú pháp chuẩn Windows PowerShell 5.1 qua `[System.Management.Automation.Language.Parser]::ParseFile` với `0` lỗi, và `secret-scan.ps1` quét sạch `0` vi phạm.
- Cấu hình hiện tại trong `C:\Users\Admin\.gemini\` chưa bị ghi đè trong suốt quá trình đóng gói.

### B. `Assumption` (Giả định môi trường khi triển khai sang máy mới)
- Máy Windows đích có sẵn **Windows PowerShell 5.1** và quyền chạy script (`-ExecutionPolicy Bypass`).
- Nếu sử dụng kiểm thử `do_bo_test.py` hoặc chạy `verify-knowledge-system.ps1`, máy đích có cài đặt **Python 3.10+** trong `PATH`.
- Antigravity trên máy đích tiếp tục đọc cấu hình toàn cục tại `%USERPROFILE%\.gemini\GEMINI.md`, `%USERPROFILE%\.gemini\config\rules\` và `%USERPROFILE%\.gemini\config\skills\`.

### C. `Recommendation` (Khuyến nghị vận hành an toàn)
1. Luôn chạy `verify-knowledge-system.ps1` trước khi commit/push lên Git và trước khi cài sang máy mới.
2. Luôn chạy `install-antigravity-global.ps1` ở chế độ `-DryRun` mặc định để rà soát danh sách file, sau đó mới truyền `-Apply`; chỉ truyền `-IncludeGeminiMd` khi thực sự cần cập nhật `GEMINI.md` và luôn kiểm tra dung lượng `< 24KB` (`24,576 bytes`).
3. Không bao giờ sao chép nội dung `06_PROJECT_SPECIFIC/` vào `~\.gemini\config\rules\` hoặc `~\.gemini\config\skills\`.
4. Luôn cấu hình thông tin nhạy cảm (Bot token, Sheet ID, Service Account JSON, Ngrok Authtoken) qua biến môi trường cục bộ nằm ngoài Git.
