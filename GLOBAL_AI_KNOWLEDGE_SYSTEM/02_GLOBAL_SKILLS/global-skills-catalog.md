# Danh Mục Global Skills (`global-skills-catalog.md`)

Tài liệu kiểm kê đầy đủ toàn bộ **73 thư mục skills** hiện có tại `C:\Users\Admin\.gemini\config\skills\` (tương đương `~/.gemini/config/skills/`), đồng thời phân định rõ phần **Custom Global Skills** được đóng gói nguyên vẹn tại đây, **Project-Specific Skill** được tách sang `06_PROJECT_SPECIFIC`, và nhóm **Builtin / ClaudeKit / Superpowers Skills**.

---

## Tổng Quan Kiểm Kê

| Phân loại | Số lượng | Trạng thái trong `GLOBAL_AI_KNOWLEDGE_SYSTEM` |
|---|---:|---|
| **(a) Custom Global Skills** (đóng gói đầy đủ) | `11` | Đóng gói nguyên vẹn trong `02_GLOBAL_SKILLS/` (`kiem-thu-toan-dien/`, `squad-7-agent/`, `gads-suite/` [5 skills], `gads-pioneer-playbook/` [4 skills]) |
| **(b) Project-Specific Skill** (tách riêng) | `1` | Nằm ở `d:\2. Antigravity\.agent\skills\bao-cao-camp-2h\` (không nằm trong `~/.gemini/config/skills/`), tách sang `06_PROJECT_SPECIFIC/` |
| **(c) Builtin / ClaudeKit / Superpowers Skills** | `71` | Liệt kê & phân nhóm theo chức năng bên dưới |
| **Tổng số thư mục trong `C:\Users\Admin\.gemini\config\skills\`** | **`73`** | `2 (Custom Global) + 71 (ClaudeKit/Superpowers/Library) = 73` |

> *Ghi chú*: Ngoài 73 thư mục trong `~/.gemini/config/skills/`, Antigravity còn có `17` **Builtin App Skills** đóng gói sẵn tại `C:\Users\Admin\.gemini\antigravity\builtin\skills\` (`agy-customizations`, `antigravity_guide`, `automation`, `conversations`, `generative_ui`, `mcp-app-development`, `migrate-agent-settings`, `migrate-workflows`, `native_swarm`, `native_swarm_coordination`, `permissioned-github`, `plugin`, `run-workflow`, `swarm_monitor`, `swarm_narrator`, `swarm_pane`, `ui-plugin-navigation`).

---

## (a) Custom Global Skills Được Đóng Gói Đầy Đủ (`2` skills)

Hai skill tùy biến cốt lõi áp dụng chung cho mọi dự án, đồng bộ giữa `d:\2. Antigravity\.agent\skills\` và `C:\Users\Admin\.gemini\config\skills\`:

| # | Tên Skill | Thành phần đóng gói trong `02_GLOBAL_SKILLS/` | Mô tả chức năng |
|---:|---|---|---|
| 1 | `kiem-thu-toan-dien` | `SKILL.md`, `references/` (`chap-chon-va-cham.md`, `differential.md`, `e2e.md`, `mau-bao-cao.md`, `property.md`), `scripts/do_bo_test.py` | Quy trình kiểm thử toàn diện 7 bước cho AI agent: chọn đúng loại test (E2E, Property, Differential, Unit), chia tầng `T0 -> T1 -> T2 -> T3`, chống test chập chờn/chậm, điều kiện hoàn thành và mẫu báo cáo chuẩn. |
| 2 | `squad-7-agent` | `SKILL.md` | Quy trình điều phối đội hình 7 Agent cấp hệ thống: `1 AI Lead` (Argon 4 High) + `5 Execution Workers` chạy song song theo chuẩn `MEPS v1.0` + `1 Continuous Monitor` giám sát liên tục và QA chéo. |
| 3 | `gads-keyword-research` | `gads-suite/gads-keyword-research/SKILL.md`, `tools/gadskit.py` | Nghiên cứu từ khóa từ CSV Keyword Planner, phân tầng Tier1/Tier2/Negative và tính CPA hòa vốn. |
| 4 | `gads-campaign-builder` | `gads-suite/gads-campaign-builder/SKILL.md`, `tools/gadskit.py` | Thiết kế cấu trúc chiến dịch Search, RSA 15H/4D sạch chính sách và xuất file Google Ads Editor CSV. |
| 5 | `gads-account-audit` | `gads-suite/gads-account-audit/SKILL.md`, `tools/gadskit.py` | Kiểm toán 5 lớp tài khoản Google Ads: Conversion Pixel, Phủ định xung đột, Thầu, Cấu trúc, Trang đích. |
| 6 | `gads-guardian-script` | `gads-suite/gads-guardian-script/SKILL.md`, `tools/gadskit.py` | Sinh Google Ads Script GAQL canh sức khỏe camp, lọc cụm từ tìm kiếm và bảo vệ vị trí Top 1. |
| 7 | `gads-14day-optimizer` | `gads-suite/gads-14day-optimizer/SKILL.md`, `tools/gadskit.py` | Lộ trình tối ưu hóa 14 ngày đầu theo 3 pha: Max Clicks → Max Conversions → Target CPA & Scale. |
| 8 | `gads-competitor-trademark-intel` | `gads-pioneer-playbook/gads-competitor-trademark-intel/SKILL.md` + `references/` | **[Pioneer 1,000+ Đơn]** Khám đối thủ qua Ads Transparency/SimilarWeb, kiểm tra nhãn hiệu USPTO, đấu thầu hợp pháp từ khóa thương hiệu đối thủ viral 0% gậy bản quyền & khai phá 4 mỏ từ khóa bỏ sót. |
| 9 | `gads-multi-account-waterfall-scale` | `gads-pioneer-playbook/gads-multi-account-waterfall-scale/SKILL.md` + `references/` | **[Pioneer 1,000+ Đơn]** Chiến thuật Tam giác 3 Tài khoản `Waterfall Bidding`, tách nhóm `Exact Cross-Negatives` hưởng ké máy học 400+ đơn, Sitelinks vs RSA, mở van cạn ngân sách giờ vàng & kỷ luật giờ ngủ Mỹ. |
| 10 | `gads-shopping-pmax-expansion` | `gads-pioneer-playbook/gads-shopping-pmax-expansion/SKILL.md` + `references/` | **[Pioneer 1,000+ Đơn]** Lộ trình mở rộng hệ sinh thái Google không đốt tiền: GMC sạch chống `Misrepresentation` → `Standard Shopping` chiếm 2 mặt tiền CPC rẻ bằng 1/2 Search → `PMax` khóa rào chống ăn cắp đơn Search. |
| 11 | `gads-forensic-realtime-pnl-bot` | `gads-pioneer-playbook/gads-forensic-realtime-pnl-bot/SKILL.md` + `references/` | **[Pioneer 1,000+ Đơn]** Đo lường lãi ròng tiền thật `GMT+7` & Telegram Bot, chống ảo giác CPA trễ Pixel trên Google Ads UI (`$37.83` ảo vs `$12.61` thật) & checklist 22 bẫy số liệu pháp y. |

---

## (b) Project-Specific Skill Tách Riêng Sang `06_PROJECT_SPECIFIC` (`1` skill)

| # | Tên Skill | Nguồn gốc | Lý do tách riêng |
|---:|---|---|---|
| 1 | `bao-cao-camp-2h` | `d:\2. Antigravity\.agent\skills\bao-cao-camp-2h\SKILL.md` | Skill đặc thù cho dự án **Google Ads & Shopify Dropshipping (`Adamshistory.us`)**: quy chuẩn đồng bộ chi Ads qua Chrome CDP (`00:00–23:59 GMT+7`, quy đổi USD), cấu trúc Google Sheet 5 tab, và xuất báo cáo Telegram `@Dropship22_Bot` với nguyên tắc 100% Zero-Touch Google Ads. Chỉ thuộc phạm vi dự án nên được tách riêng sang `06_PROJECT_SPECIFIC`. |

---

## (c) Builtin / ClaudeKit / Superpowers Skills Trong `~/.gemini/config/skills/` (`71` skills)

Danh sách đầy đủ 71 thư mục skills còn lại trong `C:\Users\Admin\.gemini\config\skills\`, phân loại theo 5 nhóm chức năng chính:

### 1. Dev / Architecture (`25` skills)
| # | Tên Skill | Vai trò chính |
|---:|---|---|
| 1 | `backend-development` | Thiết kế & xây dựng hệ thống backend (Node.js, Python, Go, Rust, NestJS, FastAPI, Django), API, auth, bảo mật OWASP, caching, Docker/K8s. |
| 2 | `better-auth` | Tích hợp xác thực và phân quyền bằng Better Auth (OAuth, 2FA/TOTP, passkeys/WebAuthn, session, RBAC). |
| 3 | `brainstorming` | Quy trình động não, phân tích phương án trước khi thiết kế tính năng hoặc kiến trúc mới. |
| 4 | `claude-api` | Tài liệu tham chiếu chuẩn cho Claude API / Anthropic SDK (model IDs, pricing, streaming, tool use, caching, token counting). |
| 5 | `claude-code` | Hướng dẫn sử dụng, cấu hình slash commands, skills, MCP, hooks, plugins và CI/CD với Claude Code. |
| 6 | `context-engineering` | Thiết kế ngữ cảnh cho hệ thống AI agent: compaction, masking, caching, memory architecture, multi-agent & evaluation. |
| 7 | `databases` | Thiết kế schema, viết truy vấn, tối ưu index, migration, replication/sharding và vận hành MongoDB & PostgreSQL. |
| 8 | `dispatching-parallel-agents` | Điều phối nhiều tác tử chạy song song cho 2+ đầu việc độc lập không chung trạng thái. |
| 9 | `executing-plans` | Quy trình thực thi kế hoạch triển khai theo từng bước trong phiên làm việc hiện tại. |
| 10 | `finishing-a-development-branch` | Checklist hoàn tất nhánh phát triển, xác minh test và quyết định phương án merge/PR. |
| 11 | `frontend-development` | Chuẩn phát triển React/TypeScript hiện đại (Suspense, lazy loading, TanStack Router/Query, MUI v7, tổ chức `features/`). |
| 12 | `google-adk-python` | Xây dựng, đánh giá và triển khai AI agent đa tác tử bằng Google Agent Development Kit (ADK) Python. |
| 13 | `mcp-builder` | Hướng dẫn thiết kế và lập trình MCP server chất lượng cao bằng Python (FastMCP) hoặc Node/TypeScript (MCP SDK). |
| 14 | `mcp-management` | Khám phá, lọc, quản lý và gọi tools/prompts/resources từ các MCP server đã cấu hình. |
| 15 | `planning-with-files` | Lập kế hoạch bền vững qua file trên đĩa (`task_plan.md`, `findings.md`, `progress.md`) cho tác vụ nhiều bước. |
| 16 | `problem-solving` | Bộ kỹ thuật giải quyết điểm nghẽn: collision-zone thinking, inversion, nhận diện mẫu, đơn giản hóa. |
| 17 | `repomix` | Đóng gói toàn bộ mã nguồn repo thành file tối ưu ngữ cảnh AI (XML/Markdown/Text) để phân tích và audit. |
| 18 | `sequential-thinking` | Tư duy từng bước có kiểm soát, rẽ nhánh và tự hiệu chỉnh cho bài toán thiết kế phức tạp. |
| 19 | `skill-creator` | Tạo mới, tối ưu mô tả kích hoạt (`trigger`) và chạy benchmark/eval đánh giá hiệu năng skill. |
| 20 | `subagent-driven-development` | Thực thi kế hoạch có nhiều tác vụ độc lập bằng mô hình điều phối subagent. |
| 21 | `using-git-worktrees` | Tạo workspace cô lập bằng worktree trước khi triển khai tính năng hoặc kế hoạch lớn. |
| 22 | `using-superpowers` | Quy tắc khởi động phiên, tìm và kích hoạt đúng skill trước khi phản hồi. |
| 23 | `web-frameworks` | Xây dựng ứng dụng full-stack với Next.js (App Router, RSC, SSR/ISR), Turborepo và RemixIcon. |
| 24 | `writing-plans` | Viết đặc tả kế hoạch triển khai chi tiết từng bước trước khi đụng vào mã nguồn. |
| 25 | `writing-skills` | Áp dụng tư duy TDD vào viết, kiểm thử và đóng gói tài liệu skill mới. |

### 2. Testing / Debugging (`14` skills)
| # | Tên Skill | Vai trò chính |
|---:|---|---|
| 1 | `chrome-devtools` | Tự động hóa trình duyệt, chụp màn hình, phân tích hiệu năng và debug mạng/JS bằng Puppeteer/Chrome DevTools. |
| 2 | `code-review` | Quy trình review code có kiểm chứng kỹ thuật, tiếp nhận phản hồi và chặn báo cáo hoàn thành ảo. |
| 3 | `craft-anything` | Điều tra phần mềm đã đóng gói (apps, firmware, web bundles) bằng chứng cứ qua Craft Anything MCP. |
| 4 | `debugging` | Khung gỡ lỗi hệ thống: tìm nguyên nhân gốc (RCA), defense-in-depth và xác minh sau sửa. |
| 5 | `diagnosing-superpowers` | Chẩn đoán nguyên nhân khi một phiên làm việc bị lặp, tốn chi phí hoặc skill không kích hoạt đúng. |
| 6 | `ghidra` | Phân tích và dịch ngược nhị phân native (`.exe`, `.dll`, `.so`, ELF, Mach-O) bằng NSA Ghidra headless. |
| 7 | `receiving-code-review` | Tiếp nhận và xác minh kỹ thuật các góp ý review code trước khi sửa theo một cách mù quáng. |
| 8 | `requesting-code-review` | Chuẩn bị ngữ cảnh và yêu cầu review code trước khi merge hoặc chốt hoàn thành tính năng. |
| 9 | `reverse-engineer-anything` | Dịch ngược ứng dụng native/Electron/JS/mobile/firmware bằng bộ công cụ REA MCP. |
| 10 | `systematic-debugging` | Quy trình điều tra có hệ thống khi gặp bug, test fail hoặc hành vi bất thường trước khi đề xuất bản vá. |
| 11 | `test-driven-development` | Thực hành Red-Green-Refactor: viết test thất bại trước khi viết code tính năng hoặc sửa lỗi. |
| 12 | `verification-before-completion` | Cổng xác minh bắt buộc chạy lệnh kiểm tra thực tế và đọc output trước khi tuyên bố hoàn thành. |
| 13 | `webapp-testing` | Bộ công cụ Playwright kiểm thử ứng dụng web cục bộ, quản lý server (`with_server.py`) và đọc log trình duyệt. |
| 14 | `web-testing` | Chiến lược kiểm thử web toàn diện với Playwright, Vitest, k6 (E2E, unit, load, security, visual, a11y). |

### 3. UI / Design (`14` skills)
| # | Tên Skill | Vai trò chính |
|---:|---|---|
| 1 | `aesthetic` | Thiết kế giao diện thẩm mỹ theo 4 tầng (BEAUTIFUL, RIGHT, SATISFYING, PEAK) và phân tích mẫu thiết kế. |
| 2 | `algorithmic-art` | Tạo nghệ thuật sinh học/thuật toán (flow fields, particle systems) bằng p5.js với seed tái lập được. |
| 3 | `banner-design` | Thiết kế banner cho mạng xã hội, quảng cáo Google Display, hero website và ấn phẩm in ấn. |
| 4 | `brand` | Xây dựng bản sắc thương hiệu, giọng văn, khung thông điệp và chuẩn hóa tài sản truyền thông. |
| 5 | `brand-guidelines` | Áp dụng bảng màu và typography chuẩn thương hiệu Anthropic cho tài liệu và artifact. |
| 6 | `canvas-design` | Thiết kế poster, tác phẩm đồ họa tĩnh chất lượng cao xuất ra `.png` và `.pdf`. |
| 7 | `design` | Bộ công cụ thiết kế tổng hợp: logo, CIP, mockup, icon SVG, ảnh mạng xã hội và slide HTML. |
| 8 | `design-system` | Kiến trúc design token 3 lớp (`primitive -> semantic -> component`), CSS variables và spec thành phần UI. |
| 9 | `frontend-design` | Định hướng thẩm mỹ có chủ đích cho UI mới hoặc tái thiết kế giao diện tránh lối mòn mặc định. |
| 10 | `theme-factory` | Bộ sưu tập 10 theme màu/font dựng sẵn hoặc tạo theme động cho slide, tài liệu, landing page. |
| 11 | `threejs` | Phát triển ứng dụng web 3D bằng Three.js (WebGL/WebGPU, shader, PBR, animation, VR/XR). |
| 12 | `ui-styling` | Xây dựng UI chuẩn truy cập với shadcn/ui (Radix UI + Tailwind CSS), dark mode và hệ thống component. |
| 13 | `ui-ux-pro-max` | CSDL trí tuệ UI/UX tra cứu cục bộ (80 styles, 194 bảng màu, 74 cặp font, 141 quy tắc UX, 22 stacks). |
| 14 | `web-artifacts-builder` | Tạo HTML artifact đa thành phần phức tạp với React, Tailwind CSS và shadcn/ui. |

### 4. Documents / Media (`14` skills)
| # | Tên Skill | Vai trò chính |
|---:|---|---|
| 1 | `academy-guide` | Gợi ý khóa học và tài liệu phù hợp từ Claude Academy khi người dùng hỏi cách học/sử dụng sản phẩm Claude. |
| 2 | `ai-multimodal` | Xử lý & sinh nội dung đa phương tiện (audio, ảnh, video, PDF) qua Google Gemini API. |
| 3 | `discernment-nudge` | Gắn 2–3 câu hỏi phản biện ngắn cuối câu trả lời tư vấn quan trọng để giúp kiểm tra giả định và dữ kiện. |
| 4 | `doc-coauthoring` | Quy trình đồng soạn thảo tài liệu kỹ thuật, đề xuất, spec có cấu trúc qua nhiều vòng tinh chỉnh. |
| 5 | `docs-seeker` | Tìm kiếm tài liệu kỹ thuật mới nhất qua chuẩn `llms.txt`, Repomix và tra cứu song song. |
| 6 | `docx` | Tạo, đọc, chỉnh sửa tài liệu Word (`.docx`, `.dotx`) giữ chuẩn định dạng, bảng biểu, comment/tracked changes. |
| 7 | `internal-comms` | Soạn thảo truyền thông nội bộ (báo cáo trạng thái, bản tin, FAQ, báo cáo sự cố, cập nhật lãnh đạo). |
| 8 | `media-processing` | Xử lý video/audio/ảnh hàng loạt bằng FFmpeg và ImageMagick (encode, resize, filter, HLS/DASH, thumbnail). |
| 9 | `mermaidjs-v11` | Tạo biểu đồ bằng Mermaid.js v11 (flowchart, sequence, ER, state, timeline, architecture) và xuất SVG/PNG/PDF. |
| 10 | `pdf` | Đọc, trích xuất bảng/text, gộp/tách trang, xoay, watermark, điền form, mã hóa và OCR cho file PDF. |
| 11 | `pptx` | Tạo mới, trích xuất nội dung và chỉnh sửa bài thuyết trình PowerPoint (`.pptx`, `.potx`). |
| 12 | `slack-gif-creator` | Tạo ảnh GIF động tối ưu dung lượng và kích thước theo chuẩn Slack. |
| 13 | `slides` | Tạo bộ slide thuyết trình chiến lược dạng HTML tích hợp Chart.js và design tokens. |
| 14 | `xlsx` | Đọc, làm sạch, xử lý công thức, định dạng và tạo file bảng tính (`.xlsx`, `.xlsm`, `.csv`, `.tsv`). |

### 5. Cloud / Payment / Platform (`4` skills)
| # | Tên Skill | Vai trò chính |
|---:|---|---|
| 1 | `bunny` | Tích hợp dịch vụ Bunny.net (CDN, Edge Storage, Stream, DNS, Edge Scripting, Shield, Optimizer). |
| 2 | `devops` | Triển khai hạ tầng lên Cloudflare (Workers, R2, D1), Docker, GCP (Cloud Run, GKE) và Kubernetes. |
| 3 | `payment-integration` | Tích hợp thanh toán đa cổng: SePay (VietQR), Polar, Stripe, Paddle và Creem.io (checkout, webhook, subscription). |
| 4 | `shopify` | Phát triển ứng dụng, theme Liquid, Checkout/Admin/POS extensions và API GraphQL/REST cho Shopify. |
