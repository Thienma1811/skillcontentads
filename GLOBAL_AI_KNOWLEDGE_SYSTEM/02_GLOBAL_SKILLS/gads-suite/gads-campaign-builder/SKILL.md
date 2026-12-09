---
name: gads-campaign-builder
description: Dựng chiến dịch Google Search Ads từ từ khoá đã nghiên cứu — cấu trúc camp/ad group, RSA 15 headline + 4 description (tự kiểm tra độ dài & chính sách), lá chắn phủ định, xuất CSV nhập Google Ads Editor. Dùng khi user nói "lên camp", "tạo chiến dịch", "viết quảng cáo RSA", "xuất CSV Ads Editor".
---

# Lên camp Search (hồ sơ → CSV Google Ads Editor)

Công cụ: `python -I tools/gadskit.py build products/<slug>` → `out/editor_import.csv` + `out/ads_preview.md`.
Cần có `out/keywords.json` trước (chạy `/gads-keyword-research`).

## Quy trình

1. **Hoàn thiện hồ sơ** `products/<slug>/product.json`:
   - `campaigns[]`: tên, ngân sách ngày (tiền tệ tài khoản), `bid_strategy` ("Maximize clicks" khi chưa có conversion; xem `/gads-14day-optimizer`), `max_cpc_limit`, `locations`, `status` (**để "Paused"** — user bật tay sau khi kiểm tra).
   - `ad_groups[]`: ≤ 3 nhóm/camp (gom dữ liệu cho Smart Bidding). `match_any` quyết định từ khoá rơi vào nhóm nào; nhóm không có `match_any` là nhóm mặc định của tầng đó. Thứ tự trong mảng = thứ tự ưu tiên.
   - `ads.<ad_group>`: Chọn 1 trong 2 chế độ thực chiến: (a) **Unpinned 15H/4D** (không ghim vị trí để đạt `Ad Strength = Excellent` & `100% Optimization Score`, thực chứng `CTR > 23%` khi nhóm từ khóa đồng nhất hoặc khi tách nhóm hớt đối thủ sạch USPTO); hoặc (b) Ghim H1 chỉ khi cần ép khớp chính xác tên ngách hẹp.
   - `assets`: 4 sitelink (4 URL hoặc `#anchor` nội dung **khác nhau**, ≤25 ký tự — gắn Sitelinks ở cấp Camp/AdGroup giúp nhân đôi diện tích quảng cáo trên mobile mà **không làm reset mẫu RSA**), 4–6 callout (≤25).
2. **Chạy build.** Tool dừng nếu: headline >30 / description >90 / path >15, quá 1 dấu `!`, từ trong `policy.block_words`, phủ định chặn từ khoá. Sửa hồ sơ, chạy lại tới khi "OK".
3. **Đọc `out/ads_preview.md`** cùng user: từ khoá từng nhóm, bảng headline/description kèm số ký tự, mục **"Phải khớp với trang đích"** — từng claim (free ship, money-back, giá combo…) phải có thật trên landing page trước khi bật.
4. **Nhập vào Google Ads Editor** (user làm tay):
   - Mở Editor → chọn tài khoản → *Tài khoản (Account)* → *Nhập (Import)* → *Từ tệp (From file)* → chọn `editor_import.csv` → xem *Review proposed changes* → *Finish and review changes* → kiểm tra tab lỗi → **Đăng (Post)**.
   - Sau khi post: thêm sitelink/callout trong Editor hoặc giao diện web (*Tài sản / Assets*), bật tắt *Đối tác tìm kiếm (Search partners)* và *Mạng hiển thị (Display)* ở cài đặt camp, đặt *Vị trí → Hiện diện (Presence)*, rồi mới **Enable** camp.
5. **Tài khoản đã có camp đang thắng lớn (`100–400+` đơn)**:
   - Khi mở thêm tệp từ khóa mới (như họ từ khóa đối thủ viral): ưu tiên **tạo Ad Group mới ngay bên trong camp đang thắng** + gắn **`Exact Cross-Negatives` `[...]` ở cấp Nhóm cũ** để kế thừa 100% máy học mà 0% mất traffic nhóm cũ (xem `/gads-multi-account-waterfall-scale`).
   - Khi mẫu `RSA1` đang thắng lớn (`CTR > 20%`), **tuyệt đối không sửa đè chữ vào `RSA1`** (sẽ đẩy mẫu vào xét duyệt lại); muốn test thông điệp mới thì tạo **`RSA2` chạy song song**, và chỉ thao tác cấu trúc vào khung đêm Mỹ (`12:00–16:00 GMT+7`).

## Quy tắc viết RSA

- Headline 1–3 của mỗi nhóm = tên sản phẩm đúng như khách gõ, pin 1. Headline pin 2 = điểm khác biệt vật lý (kích thước, chất liệu).
- Không dùng: "Official" (trừ khi là chủ thương hiệu), "Fast shipping" khi ship >7 ngày, "Authentic", "#1", "Best", số review không có thật, chữ IN HOA (trừ `policy.caps_ok`).
- Mọi con số/khuyến mãi trong ad phải có trên trang đích. Description cuối chốt offer combo.
- Path 1/2: tên sản phẩm + quy cách, ≤15 ký tự mỗi path.

## Cấu trúc mặc định cho dropship đón cầu

| Camp | Ngân sách | Từ khoá | Vị trí |
|---|---|---|---|
| Tier1_Core (80%) | theo hồ sơ | tier1, 2 ad group: tên phổ biến / tên gốc-học thuật | Tier-1 English: US + CA + UK + AU nếu ship được |
| Tier2_Niche (20%) | 20–25% của camp 1 | tier2 | chỉ US 7 ngày đầu |

Chỉ Google Search network. Ngôn ngữ English. Mục tiêu chuyển đổi: **chỉ Purchase là Primary**; Add to cart / Begin checkout / Page view để Secondary.

## Bàn giao

Báo cho user: số dòng CSV, số từ khoá mỗi nhóm, các cảnh báo, checklist claim cần khớp trang đích, và các bước tay trong Editor. Bước tiếp: `/gads-guardian-script` và `/gads-account-audit` trước khi bật.
