# 06_PROJECT_SPECIFIC — Kiến Thức Đặc Thù Theo Từng Dự Án

> **NGUYÊN TẮC CÁCH LY BẮT BUỘC:**  
> Toàn bộ tài liệu, rule và skill trong `06_PROJECT_SPECIFIC/` chỉ thuộc về **từng dự án cụ thể** (`adamshistory-us`, `lythor-marketing`, ...).  
> **TUYỆT ĐỐI KHÔNG** cài đặt thư mục này vào Global Rules (`~/.gemini/config/rules/`, `~/.gemini/GEMINI.md`) hay Global Skills (`~/.gemini/config/skills/`).

---

## 1. Tại Sao Phải Tách Riêng `06_PROJECT_SPECIFIC/`?

1. **Chống ô nhiễm ngữ cảnh toàn cục (Zero Context Pollution)**:
   - Quy trình báo cáo Google Ads / Shopify (`bao-cao-camp-2h`) hay quy tắc nhánh Git `coder-dev` của Lythor Marketing không liên quan khi Anh Dũng iu làm việc trên các dự án khác.
   - Đưa rule dự án vào Global sẽ làm phình `GEMINI.md` (dễ vượt trần `24KB`), gây nhầm lẫn trigger cho AI ở các workspace khác.
2. **Bảo vệ ranh giới Git & bảo mật dự án**:
   - Toàn bộ dữ liệu tham chiếu trong thư mục này đã được **ẩn danh hóa 100%** (không chứa CID thật, Google Sheet ID thật, tên miền shop thật, email thật, token hay cookie).
   - Khi chạy `install-antigravity-global.ps1`, script tự động **bỏ qua** hoàn toàn `06_PROJECT_SPECIFIC/`.

---

## 2. Cách Sử Dụng Đúng Cho Từng Dự Án

| Dự án | Thư mục nguồn | Vị trí cài đặt đúng (trong workspace dự án) |
|---|---|---|
| **Google Ads & Shopify Dropshipping (`adamshistory-us`)** | `06_PROJECT_SPECIFIC/adamshistory-us/` | `<project-workspace>/.agent/skills/bao-cao-camp-2h/SKILL.md` (chỉ copy khi dùng trong workspace dự án và điền giá trị thực vào biến môi trường `.env.dropship` cục bộ — không commit) |
| **Lythor Marketing (`coder-dev`)** | `06_PROJECT_SPECIFIC/lythor-marketing/` | `<lythor-workspace>/.agent/rules/git-team-policy.md` |

---

## 3. Danh Sách Thành Phần Hiện Có

- `adamshistory-us/project-overview.md` — Tóm tắt kiến trúc bộ Google Ads Dropship Kit (`gadskit.py`), luồng 5 bước, kiến trúc chiến dịch & hệ thống báo cáo GMT+7 USD (đã ẩn danh hóa 100%).
- `adamshistory-us/bao-cao-camp-2h/SKILL.md` — Mẫu tham chiếu skill báo cáo định kỳ mỗi 2 tiếng (`Zero-Touch Google Ads`, `GMT+7 · USD`).
- `adamshistory-us/gads-dropship-skills-index.md` — Chỉ mục và tóm tắt 5 skill chuyên sâu Google Ads trong `.claude/skills/`.
- `lythor-marketing/git-team-policy.md` — Quy chuẩn phân nhánh `coder-dev` và tách module khi phối hợp Git với chủ dự án.
