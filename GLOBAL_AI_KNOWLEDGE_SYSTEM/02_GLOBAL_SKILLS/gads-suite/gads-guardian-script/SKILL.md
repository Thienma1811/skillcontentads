---
name: gads-guardian-script
description: Sinh và cài Google Ads Script (GAQL) chạy hằng giờ trên tài khoản — cảnh báo thẻ conversion hỏng, tự phủ định [exact] cụm tìm kiếm rác/lãng phí, giữ Top 1 cho camp Manual CPC. Dùng khi user nói "guardian script", "script canh top 1", "tự động lọc search terms", "guardian", "Google Ads Script".
---

# Guardian — Google Ads Script

Công cụ: `python -I tools/gadskit.py guardian products/<slug>` → `out/guardian.js` (cấu hình lấy từ `product.json` mục `guardian` + `research.toxic_tokens`).

## Script làm gì (giải thích đúng, đừng hứa quá)

| Khối | Hành vi | Giới hạn |
|---|---|---|
| A. Conversion health | Đếm click/conversion N ngày; log `[!]` + email nếu ≥ `tag_alert_clicks` click mà 0 conv | Chỉ cảnh báo, không sửa |
| B. Search-term shield | Phủ định **[exact]** từng cụm chứa toxic token (so **nguyên từ** — `lds` không dính `worlds`) hoặc tiêu ≥ `waste_cost` mà 0 conv (chỉ xét cửa sổ đã qua độ trễ Pixel ≥ 24h hoặc đã đối chiếu 0 đơn thật trên Shopify), trừ `protected_phrases`. Bỏ qua cụm đã có trong phủ định camp, cụm >10 từ | Chỉ camp Search đang bật |
| C. Bid guard | Chỉnh CPC từ khoá theo Abs. Top IS (±10%/−8%, trong [min,max]) | **Chỉ camp Manual CPC.** Maximize Clicks / Conversions / tCPA bỏ qua bid từ khoá — script tự lọc, không chạm |

> **Mở rộng Đồng bộ Chi phí & Độ phủ Realtime GMT+7**: Ngoài script Guardian 1h/lần, cài song song **5 bản Google Ads Script GAQL lệch nhau 12 phút/lần** đẩy `segments.hour` về Google Sheet để quy đổi chi phí mọi múi giờ về chuẩn `GMT+7 · USD` (xem chi tiết tại `/gads-forensic-realtime-pnl-bot`).

`DRY_RUN=true` mặc định: chỉ log, không thay đổi gì.

## Cài đặt (user làm tay, hướng dẫn từng bước)

1. Google Ads → *Công cụ (Tools)* → *Hành động hàng loạt (Bulk actions)* → *Tập lệnh (Scripts)* → **+**.
2. Đặt tên `Guardian`, xoá code mẫu, dán toàn bộ `out/guardian.js`.
3. Bấm **Uỷ quyền (Authorize)** → chọn tài khoản → cho phép.
4. Bấm **Xem trước (Preview)**, đọc *Nhật ký (Logs)*: các dòng `[NEG]` là cụm sẽ bị phủ định, `[BID]` là bid sẽ đổi, `[!]` là cảnh báo. Nếu thấy `[NEG]` chặn cụm tốt → thêm vào `guardian.protected_phrases`, sinh lại, dán lại.
5. Khi ưng: sửa dòng `"DRY_RUN": true` → `false` trong CONFIG, **Lưu (Save)**, *Tần suất (Frequency)* → **Hằng giờ (Hourly)**.
6. Muốn nhận email: điền `guardian.alert_email` trong hồ sơ trước khi sinh.

## Khi sửa script

- Sửa **hồ sơ** rồi sinh lại, đừng sửa tay `guardian.js` (lần sinh sau sẽ ghi đè).
- Muốn đổi logic → sửa `GUARDIAN_JS` trong `tools/gadskit.py`, giữ GAQL (`AdsApp.search`), không quay lại AWQL (`AdsApp.report(... FROM ..._REPORT)` đã ngừng hỗ trợ).
- Kiểm tra cú pháp nhanh: `node --check products/<slug>/out/guardian.js`.
- `waste_cost` mặc định = 1.5 × `economics.target_cpa` (tiền tệ tài khoản).

## Không làm

- Không bật `DRY_RUN=false` thay user; không khuyên bỏ bước Preview.
- Không phủ định dạng phrase/broad trong script — chỉ [exact] để không bao giờ chặn tên sản phẩm.
