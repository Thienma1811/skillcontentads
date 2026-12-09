# Google Ads Dropship Suite (`gads-suite`)

Bộ 5 Skills chuyên sâu cho Google Search Ads (Dropship / E-commerce) kèm công cụ CLI `tools/gadskit.py` và hồ sơ mẫu `products/_template/product.json` đã ẩn danh hóa 100%.

## Thành Phần Đóng Gói

| Thành phần | Đường dẫn | Vai trò |
|---|---|---|
| `gads-keyword-research` | `gads-keyword-research/SKILL.md` | Nghiên cứu từ khóa từ CSV Keyword Planner, phân tầng Tier1/Tier2/Negative, tính CPA hòa vốn |
| `gads-campaign-builder` | `gads-campaign-builder/SKILL.md` | Dựng cấu trúc camp, RSA 15H/4D, kiểm tra độ dài & chính sách, xuất `editor_import.csv` (`Paused`) |
| `gads-account-audit` | `gads-account-audit/SKILL.md` | Kiểm toán 5 lớp: Conversion tracking (Shopify Custom Pixel), Phủ định chặn nhầm, Bid, Cấu trúc, Landing |
| `gads-guardian-script` | `gads-guardian-script/SKILL.md` | Sinh Google Ads Script (GAQL `AdsApp.search`, `DRY_RUN=true`) canh thẻ, lọc `[exact]`, giữ Top 1 |
| `gads-14day-optimizer` | `gads-14day-optimizer/SKILL.md` | Tối ưu 3 pha theo dữ liệu thật: Max Clicks → Max Conversions → tCPA & Scale |
| `tools/gadskit.py` | `tools/gadskit.py` | Bộ công cụ Python chuẩn (chỉ dùng stdlib Python 3.10+) chạy `research`, `conflicts`, `build`, `guardian`, `terms` |
| `products/_template/product.json` | `products/_template/product.json` | Hồ sơ sản phẩm mẫu trống (đã ẩn danh 100%) |

## Cài Đặt Global Trên Máy Windows Mới

Khi chạy `install-antigravity-global.ps1 -Apply`:
- 5 thư mục skill `gads-*` được cài trực tiếp vào `~\.gemini\config\skills\gads-*\` để Antigravity tự động nhận diện trong mọi phiên chat.
- Thư mục `tools/` và `products/_template/` được sao chép vào `~\.gemini\config\skills\gads-suite\` để dùng làm nguồn gốc khi khởi tạo dự án mới.

## Phối Hợp Thống Nhất Với Bộ 4 Skills Tiên Phong Nâng Cao (`../gads-pioneer-playbook/`)

Bộ 5 Skills `gads-suite` (từ Ngày 0 → Ngày 14 trên 1 tài khoản) đã được đồng bộ 100% tư duy với **Bộ 4 Skills Tiên Phong 1,000+ Đơn (`gads-pioneer-playbook`)**:
1. `gads-competitor-trademark-intel` — Khám đối thủ 3 lớp, đấu thầu hợp pháp `[Exact]` thương hiệu viral đối thủ 0% gậy USPTO & săn 4 mỏ từ khóa bỏ sót.
2. `gads-multi-account-waterfall-scale` — Điều phối Tam giác 3 Tài khoản Waterfall, tách Ad Group `Exact Cross-Negatives`, Sitelinks vs RSA2 & xử lý cạn ngân sách giờ vàng.
3. `gads-shopping-pmax-expansion` — Mở rộng GMC sạch → `Standard Shopping` 2 mặt tiền → `PMax` khóa 4 hàng rào thép không ăn cắp đơn Search.
4. `gads-forensic-realtime-pnl-bot` — Đối soát Lãi ròng tiền thật `GMT+7`, chống ảo giác CPA trễ Pixel 3–6h trên Google Ads UI & 22 bẫy số liệu pháp y.
