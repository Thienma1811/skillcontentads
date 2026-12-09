---
name: gads-keyword-research
description: Nghiên cứu từ khóa Google Ads cho sản phẩm dropship từ file export Keyword Planner — gộp bucket, chấm điểm ý định mua, chia tầng (tên sản phẩm / ngách / phủ định), tính CPA hòa vốn, kiểm tra phủ định chặn nhầm. Dùng khi có file CSV Keyword Planner mới, khi bắt đầu sản phẩm mới, hoặc khi user nói "nghiên cứu từ khóa", "nghiên cứu từ khoá", "keyword research", "GKP".
---

# Nghiên cứu từ khoá (Keyword Planner → tầng từ khoá)

Công cụ: `python -I tools/gadskit.py research products/<slug> <file|thư mục gkp>` → `products/<slug>/out/keywords.json` + `research.md`.
Hồ sơ sản phẩm: `products/<slug>/product.json` (mẫu trống: `products/_template/product.json`).

## Quy trình

1. **Có hồ sơ chưa?** Nếu chưa, copy `products/_template/product.json` → `products/<slug>/product.json`, điền `research.*` trước (brand_terms, product_terms, niche_terms, format_terms, toxic_tokens). Hỏi user giá bán / giá vốn nếu thiếu `economics`.
2. **Lấy dữ liệu Keyword Planner** (user làm tay, hoặc đã có file):
   - Google Ads → *Công cụ (Tools)* → *Công cụ lập kế hoạch từ khoá (Keyword Planner)* → *Khám phá từ khoá mới (Discover new keywords)* → nhập 5–10 từ gốc (tên sản phẩm + biến thể + tên gốc lịch sử) → chọn **đúng quốc gia & ngôn ngữ** → *Tải xuống ý tưởng từ khoá (Download keyword ideas)*.
   - Mỗi quốc gia 1 file, đặt vào `products/<slug>/gkp/<cc>.csv`. File export gốc là UTF-16 TSV — tool đọc được, không cần chuyển.
3. **Chạy**: `python -I tools/gadskit.py research products/<slug> products/<slug>/gkp` (thêm `--sum` nếu muốn cộng volume giữa các nước; mặc định lấy max).
4. **Đọc `out/research.md` và xử lý tầng "Cần người xem"**: mỗi từ ở đó phải được quyết định → thêm vào `research.overrides` (`"từ": "tier1|tier2|negative|competitor"`) hoặc bổ sung `brand_terms`/`niche_terms` để tool tự xếp lần sau. Chạy lại cho tới khi tầng này trống hoặc chỉ còn từ thật sự không liên quan.
5. **Kiểm tra `same_bucket_as`**: Keyword Planner gộp biến thể gần nhau và in CÙNG một volume. Tổng nhu cầu trong báo cáo đã khử trùng; **không cộng** các dòng "cùng bucket" khi báo cáo cho user.
6. **Kiểm tra xung đột phủ định**: cuối `research.md`. Nếu có dòng 🚨 → sửa `negatives` trong hồ sơ (đổi phrase → exact, hoặc bỏ hẳn) rồi chạy lại. `conflicts` cũng chạy được riêng với danh sách đang có trên tài khoản: `python -I tools/gadskit.py conflicts products/<slug> --negatives <file.txt>` (mỗi dòng `"phrase"` / `[exact]` / broad).

## Quy tắc xếp tầng (để giải thích cho user, và để chỉnh hồ sơ đúng)

| Tầng | Điều kiện | Match | Mục đích |
|---|---|---|---|
| tier1 | brand + product term, hoặc exclusive_term | Exact; +Phrase nếu vol (cả bucket) ≥ `phrase_min_volume.tier1`, trừ khi phrase ngắn hơn cùng camp đã bao | Khách đã biết tên sản phẩm — Top 1 |
| tier2 | niche + format term (chart, book, wall chart…) | Exact; +Phrase nếu vol ≥ `phrase_min_volume.tier2` | Ngách, CPC rẻ hơn, CVR thấp hơn |
| competitor | chứa tên thương hiệu đối thủ / kênh Creator viral | **Chỉ chạy `[Exact]` ở Ad Group tách riêng** | Không trộn vào nhóm lõi; nếu bán đúng cùng mặt hàng gốc (`100% Product Match`), tách nhóm riêng theo skill `gads-competitor-trademark-intel` (`0%` trademark/DKI trong RSA, thực chứng `CVR 25%+`) |
| negative | chứa toxic token thực sự rác (`free`, `pdf`, `download`, `used`, `unbound`…) | Phrase cho rác tuyệt đối; `[Exact]` cho từ rộng chứa gốc sản phẩm | Lá chắn phủ định sạch (cấm phủ định mù `"amazon"` hoặc tên kênh Creator làm viral sản phẩm) |
| review | không khớp luật nào | — | Người quyết định |

Điểm 0–100 = tầng + log(volume) + có từ mua (buy/hardcover/review…) + đang tăng trưởng. Dùng để sắp thứ tự, không phải để cắt.

## Không làm

- Không bịa volume/CPC. Thiếu file → yêu cầu user export, hoặc ghi rõ "chưa có dữ liệu".
- Không cho từ phủ định dạng **phrase** trùng với một phần tên sản phẩm (ví dụ `"map of history"` chặn `adams map of history`). Từ chung chung muốn chặn → dùng **[exact]**.
- Không chặn `review`/`reviews` hay phủ định mù `"amazon"` (cụm `[<tên sản phẩm> amazon]` thực chiến đạt `CVR 37.5%`, CPA siêu rẻ!).
- Không trộn lộn xộn từ khoá tên đối thủ vào chung nhóm lõi hoặc chèn tên đối thủ / `{KeyWord:...}` vào tiêu đề RSA — bắt buộc tách riêng Ad Group `[Exact Match]` sạch bản quyền USPTO theo `/gads-competitor-trademark-intel`.

## Bàn giao

Tóm tắt cho user: số từ mỗi tầng, tổng nhu cầu đã khử trùng, 3–5 từ Tier 1 quan trọng nhất kèm bid top-of-page, CPA hoà vốn theo gói, danh sách 4 mỏ từ khóa mở rộng (nếu có đối thủ viral), và các từ cần user quyết định. Bước tiếp: `/gads-campaign-builder` & `/gads-competitor-trademark-intel`.
