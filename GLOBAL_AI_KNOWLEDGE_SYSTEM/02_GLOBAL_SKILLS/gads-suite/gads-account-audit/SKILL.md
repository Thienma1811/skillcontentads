---
name: gads-account-audit
description: Kiểm toán tài khoản Google Ads cho shop dropship trước khi đổ tiền — thẻ conversion Purchase, phủ định chặn nhầm, trần CPC vs bid thị trường, cảnh báo Limited, cài đặt camp, Shopify pixel. Dùng khi user nói "audit tài khoản", "account audit", "kiểm tra camp", "sao 0 conversion", "sao CPC đắt", hoặc trước khi bật camp mới.
---

# Kiểm toán tài khoản Google Ads

Không có API trong phiên này → kiểm toán dựa trên **ảnh chụp màn hình / file export user gửi** + tool `conflicts`. Hỏi user gửi đúng màn hình thay vì đoán.

## Checklist (hỏi/kiểm tra theo thứ tự — lỗi trên quyết định lỗi dưới)

### 1. Conversion tracking (quan trọng nhất)
- *Mục tiêu (Goals)* → *Chuyển đổi (Conversions)* → *Tóm tắt (Summary)*: hành động **Purchase** phải là **Chính (Primary)**, trạng thái *Đang ghi nhận (Recording conversions)*. "Awaiting conversions / Chưa có chuyển đổi gần đây" sau >50 click = thẻ hỏng.
- Add to cart / Begin checkout / Page view: **Phụ (Secondary)**. Nếu đang Primary → Smart Bidding sẽ tối ưu sai.
- Shopify (Checkout Extensibility): trang cảm ơn chạy trong sandbox, code trong `theme.liquid` **không chạy**. Purchase phải bắn từ **Settings → Customer events → Custom pixel** (`analytics.subscribe('checkout_completed', …)`) hoặc từ app Google & YouTube đã liên kết đúng tài khoản. Mẫu pixel: `shopify_purchase_pixel_<CID>.js` — **chỉ bắn 1 nhãn** `send_to`; nếu cả app Google & YouTube và custom pixel cùng bắn → 1 đơn đếm 2 lần; chỉ giữ 1 nguồn hoặc để 1 cái là Secondary.
- Nhãn trong pixel phải khớp nhãn hành động Purchase hiện tại trên tài khoản (ảnh *Tag setup → Use Google tag manager / Install tag yourself*).
- Bật *Chuyển đổi nâng cao (Enhanced conversions)* và gửi `transaction_id` để khử trùng.
- **Cảnh báo Bẫy Ảo Giác CPA Cao Trong Ngày (`3–6h Pixel Lag`)**: Google Ads trừ tiền click gần tức thời (15–30 phút) nhưng cột `Conversions` đi trễ **3–6 tiếng** và hụt vĩnh viễn **~18–20%** do iOS Safari ITP / AdBlock / ví nhanh (ví dụ UI báo `4 conv · CPA $37.83` trong khi Shopify đã thu tiền `12 đơn thật · CPA $12.61`!). Luôn đối soát đơn thật theo `ad_id / keyword` trên Shopify trước khi phán thẻ hỏng hay tắt nhầm nhóm đang lãi (xem `/gads-forensic-realtime-pnl-bot`).

### 2. Từ phủ định chặn nhầm
- Export danh sách phủ định (*Từ khoá → Từ khoá phủ định → tải xuống*) hoặc user dán vào file `.txt` (`"phrase"` / `[exact]`), rồi:
  `python -I tools/gadskit.py conflicts products/<slug> --negatives <file>` → exit 1 + bảng nếu có xung đột.
- Dấu hiệu: camp báo *Đủ điều kiện (bị giới hạn): Thiếu từ khoá có liên quan*; từ khoá chính 0 hiển thị; search terms toàn biến thể lạ.

### 3. Bid & ngân sách
- So **CPC trung bình** thực tế với **Top of page bid (high)** trong `out/research.md`. Maximize Clicks + trần cao + ít từ khoá đủ điều kiện = thuật toán bid sát trần. Trần nên ≈ 1.2–1.5× top-of-page bid cao nhất của Tier 1.
- Ngân sách ngày lớn hơn nhiều so với khả năng tiêu → cũng đẩy CPC lên. Bắt đầu nhỏ, scale theo `/gads-14day-optimizer`.

### 4. Cấu trúc & cài đặt camp
- Từ khoá [Exact] cho tên sản phẩm có bị Removed/Paused không. 
- Search partners & Display: tắt. Location: *Presence* (không phải *Presence or interest*). Ngôn ngữ đúng.
- RSA: 15/15 headline, 4/4 description, ad strength ≥ Good, headline 1 khớp từ khoá nhóm. Sitelink/callout có chưa.
- Chính sách: ảnh màn hình *Quản trị → Chính sách* — "You don't have any account issues" là tốt; nếu có *Misrepresentation* → xem lại claim (review giả, "official", ship nhanh).

### 5. Landing page (ảnh hưởng Quality Score + chính sách)
- Số review trên hero phải khớp widget review. Không copy FAQ đối thủ (sản phẩm không bán, đơn vị sai). Footer có pháp nhân/địa chỉ/email hỗ trợ. Chính sách hoàn tiền, thời gian ship ghi rõ.

## Đầu ra

Bảng: *Hạng mục | Tình trạng | Bằng chứng (ảnh/file nào) | Việc sửa | Ai làm*. Xếp theo mức ảnh hưởng: tracking → phủ định → bid → cấu trúc → landing. Ghi rõ hạng mục nào **chưa kiểm được vì thiếu ảnh/file** thay vì suy đoán.
