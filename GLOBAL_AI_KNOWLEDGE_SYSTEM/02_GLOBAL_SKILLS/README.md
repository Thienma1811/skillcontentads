# 02_GLOBAL_SKILLS — Hệ Thống Global Skills Của Antigravity

Thư mục này lưu trữ phần **Global Skills** (kỹ năng dùng chung toàn hệ thống máy tính) thuộc hệ thống tri thức `GLOBAL_AI_KNOWLEDGE_SYSTEM`.

---

## 1. Cơ Chế Global Skills Của Antigravity (`~/.gemini/config/skills/`)

Trên máy Windows hiện tại, Antigravity tự động quét và nạp danh mục kỹ năng từ thư mục cấu hình toàn cục:

- **Đường dẫn Global Skills**: `C:\Users\Admin\.gemini\config\skills\<skill-name>\SKILL.md` (tương đương `~/.gemini/config/skills/`).
- **Cấu trúc chuẩn một Skill**:
  - `SKILL.md` (bắt buộc): Gồm YAML frontmatter (`name`, `description`) và nội dung hướng dẫn quy trình thực thi.
  - `references/` (tùy chọn): Tài liệu tham khảo chi tiết, checklist, mẫu báo cáo được tách riêng để tiết kiệm ngữ cảnh.
  - `scripts/` (tùy chọn): Script tự động hóa (Python/Node/Shell) đi kèm để chạy kiểm tra hoặc xử lý dữ liệu.

### Cơ Chế Nạp Theo Ngữ Cảnh (Progressive Disclosure)
Để không làm phình context window của model, Antigravity **không nạp toàn bộ nội dung mọi skill ngay từ đầu**:
1. Ở đầu phiên, hệ thống chỉ đưa danh sách `name` + `description` của từng skill vào `<skills>`.
2. Khi yêu cầu công việc khớp với phạm vi mô tả (`trigger`) của một skill, AI bắt buộc đọc `SKILL.md` (và các file trong `references/` khi cần) trước khi hành động.
3. Các skill trùng đường dẫn thực tế được khử trùng lặp (**deduplication**) để không bị nạp lặp nhiều lần.

---

## 2. Phân Biệt Global Skills vs Project Skills vs Builtin Skills

Antigravity phát hiện và ưu tiên áp dụng skill theo **thứ tự phân tầng từ cao xuống thấp**:

| Thứ tự ưu tiên | Loại Skill | Vị trí lưu trữ | Phạm vi áp dụng & Mục đích |
|---|---|---|---|
| **1 (Cao nhất)** | **Project / Workspace Skills** | `<workspace>/.agent/skills/` (hoặc `.agents/skills/`, `_agent/skills/`, `_agents/skills/`) | Chỉ áp dụng trong workspace/dự án hiện tại; quét ngược từ CWD lên thư mục gốc repo (`.git`). Dùng cho quy trình đặc thù dự án (ví dụ: `bao-cao-camp-2h` cho dự án Google Ads & Shopify `Adamshistory.us`) và có thể commit vào Git để chia sẻ team. |
| **2** | **Workspace Declared Configs** | `<workspace>/.agent/skills.json`, `plugins.json` | Khai báo tường minh các skill/plugin trỏ tới đường dẫn tùy chỉnh trong dự án. |
| **3 (Toàn cục)** | **Global Skills** | `~/.gemini/config/skills/` (`C:\Users\Admin\.gemini\config\skills\`) | Áp dụng cho **mọi workspace và mọi dự án** trên máy tính này. Bao gồm các Custom Global Skills tự xây (`kiem-thu-toan-dien`, `squad-7-agent`) và bộ thư viện kỹ năng ClaudeKit / Superpowers / Anthropic (`73` thư mục). |
| **4** | **Builtin Skills** | `~/.gemini/antigravity/builtin/skills/` (`17` skills) | Bộ kỹ năng lõi đóng gói sẵn cùng ứng dụng Antigravity (ví dụ: `agy-customizations`, `run-workflow`, `swarm_pane`, `plugin`, `automation`, ...). |
| **5 (Thấp nhất)** | **Global Declared Configs** | File JSON cấu hình toàn cục | Các cấu hình khai báo bổ sung ở cấp global. |

### Quy Tắc Ghi Đè Khi Trùng Tên
- Nếu một **Project Skill** trong `<workspace>/.agent/skills/<name>/` trùng tên với **Global Skill** trong `~/.gemini/config/skills/<name>/`, **Project Skill luôn được ưu tiên ghi đè**.
- Hiện tại, hai Custom Global Skills (`kiem-thu-toan-dien` và `squad-7-agent`) tồn tại đồng bộ ở cả `d:\2. Antigravity\.agent\skills\` và `C:\Users\Admin\.gemini\config\skills\` với nội dung giống nhau 100%, đảm bảo dùng xuyên suốt ở mọi workspace.
- Riêng skill `bao-cao-camp-2h` chỉ tồn tại ở `d:\2. Antigravity\.agent\skills\bao-cao-camp-2h\` (Project-Specific) nên được tách riêng sang thư mục `06_PROJECT_SPECIFIC` của hệ thống tri thức này.

---

## 3. Cấu Trúc Thư Mục `02_GLOBAL_SKILLS/`

- `README.md` — Tài liệu giải thích cơ chế Global Skills và phân biệt với Project/Builtin Skills.
- `global-skills-catalog.md` — Danh mục kiểm kê đầy đủ **73 thư mục skills** trong `C:\Users\Admin\.gemini\config\skills\` (kèm phân loại rõ Custom Global Skills, Project-Specific Skill tách sang `06_PROJECT_SPECIFIC`, và các nhóm Builtin/ClaudeKit/Superpowers Skills).
- `kiem-thu-toan-dien/` — Bản đóng gói đầy đủ Custom Global Skill **Kiểm thử toàn diện**:
  - `SKILL.md`
  - `references/chap-chon-va-cham.md`
  - `references/differential.md`
  - `references/e2e.md`
  - `references/mau-bao-cao.md`
  - `references/property.md`
  - `scripts/do_bo_test.py`
- `squad-7-agent/` — Bản đóng gói đầy đủ Custom Global Skill **Điều phối đội hình 7 Agent**:
  - `SKILL.md`
- `gads-suite/` — Bộ 5 Skills cơ bản cho Google Search Ads (`gads-keyword-research`, `gads-campaign-builder`, `gads-account-audit`, `gads-guardian-script`, `gads-14day-optimizer`) kèm CLI `tools/gadskit.py` và `products/_template/product.json`.
- `gads-pioneer-playbook/` — **Bộ 4 Skills Tiên Phong Thực Chiến (`0 -> 1,000+ Đơn`)** được cập nhật liên tục từ phiên tiên phong dẫn đường:
  - `gads-competitor-trademark-intel/` (`SKILL.md` + `references/`) — Khám đối thủ Ads Transparency/SimilarWeb, kiểm tra nhãn hiệu USPTO, đấu thầu hợp pháp từ khóa thương hiệu đối thủ viral 0% gậy bản quyền & săn 4 mỏ từ khóa bỏ sót.
  - `gads-multi-account-waterfall-scale/` (`SKILL.md` + `references/`) — Chiến thuật Tam giác 3 Tài khoản `Waterfall Bidding`, tách nhóm `Exact Cross-Negatives` hưởng ké máy học 400+ đơn, Sitelinks vs RSA, mở van cạn ngân sách giờ vàng & kỷ luật giờ ngủ Mỹ.
  - `gads-shopping-pmax-expansion/` (`SKILL.md` + `references/`) — Lộ trình mở rộng GMC sạch chống `Misrepresentation` -> `Standard Shopping` chiếm 2 mặt tiền CPC rẻ bằng 1/2 Search -> `PMax` khóa hàng rào không ăn cắp đơn Search.
  - `gads-forensic-realtime-pnl-bot/` (`SKILL.md` + `references/`) — Hệ thống đo lường lãi ròng tiền thật `GMT+7` & Telegram Bot, chống ảo giác CPA trễ Pixel trên Google Ads UI (`$37.83` ảo vs `$12.61` thật) và checklist 22 bẫy số liệu pháp y.
