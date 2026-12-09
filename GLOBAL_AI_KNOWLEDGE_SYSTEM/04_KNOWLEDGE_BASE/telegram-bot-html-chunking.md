# Knowledge Base: Telegram Bot HTML Chunking & Chống Lỗi `400 Bad Request`

> **Nguồn đúc kết:** `telegram_bot_client.mjs`, `dropship_bot_summary.mjs` (`splitTelegramHtml` / `splitBalancedTelegramHtml`, `repairBalancedChunks`, `verifyTelegramHtmlChunk`, `verifyTelegramHtmlChunks`) và bộ kiểm thử Property/Unit trong `tests/test_unified_pnl_and_bot.mjs`.

---

## 1. Hai Nguyên Nhân Gây Lỗi `400 Bad Request` Khi Gửi Báo Cáo Dài

1. **Vượt giới hạn cứng `4096` ký tự (`MESSAGE_TOO_LONG`):**
   - Telegram Bot API từ chối mọi tin nhắn có `text.length > 4096`.
   - **Bẫy phụ:** Nhiều code cắt chuỗi ở đúng `4000` ký tự, nhưng sau đó mới nối thêm tiền tố phân trang `<i>[Phần 1/3]</i>\n` hoặc tự đóng các thẻ HTML ở cuối -> làm tổng độ dài vọt qua `4096` và nổ lỗi `400`!
2. **Cắt đứt ngang thẻ HTML hoặc HTML entity (`can't parse entities`):**
   - Cắt chuỗi theo index thô dễ tạo ra các chunk hỏng cú pháp:
     - Chunk 1 mở `<b>...` hoặc `<a href="https://...">...` nhưng bị cắt trước khi đóng `</b>` / `</a>` (Telegram báo *`Can't find end tag corresponding to start tag`*!).
     - Cắt đôi ngay giữa tên thẻ (`<co` | `de>`) hoặc giữa entity (`&am` | `p;`) -> hỏng toàn bộ HTML parser của Telegram.

---

## 2. Kiến Trúc Cắt & Cân Bằng 3 Lớp (`splitBalancedTelegramHtml` + `verifyTelegramHtmlChunk`)

### Lớp 1 — Ngưỡng An Toàn & Cắt Theo Biên Ngữ Nghĩa (`splitTelegramHtml`)
- Đặt hằng số an toàn:
  - `TELEGRAM_HARD_LIMIT = 4096`
  - `TELEGRAM_SAFE_CHUNK_LEN = 3900`
  - Nếu tin nhắn dài cần chia nhiều phần: trừ dự phòng `~40–80` ký tự (`innerLimit = limit - 80`) để chừa chỗ cho tiền tố `[Phần X/Y]` và chuỗi thẻ đóng bù.
- Thứ tự ưu tiên cắt: **Đoạn (`\n\n`)** -> **Dòng (`\n`)** -> **Khoảng trắng (`splitOversizedLine`)**.
- Trong `splitOversizedLine`: trước khi chốt vị trí `cut`, kiểm tra ngược xem `cut` có nằm giữa `<...>` (khi `lastOpenTag > lastCloseTag`) hay giữa entity `&...;` (`lastAmp > lastSemi && cut - lastAmp <= 10`) không; nếu có, lùi `cut` về ngay trước `<` hoặc `&`.

### Lớp 2 — Cân Bằng Ngăn Xếp Thẻ HTML (`repairBalancedChunks`)
- Duyệt từng chunk thô qua regex hỗ trợ đầy đủ tập thẻ Telegram HTML:
  ```javascript
  const TELEGRAM_TAG_RE = /<(\/)?(b|strong|i|em|u|s|del|ins|code|pre|blockquote|tg-spoiler|a)(?:\s+[^>]*)?>/gi;
  ```
- Duy trì ngăn xếp `stack` các thẻ đang mở (lưu cả `{ tag, openTag }` nguyên thuộc tính như `<a href="...">`):
  1. Ở đầu chunk `i`: chèn nối tiếp `carryOpen.map(x => x.openTag).join('')` để mở lại các thẻ còn dang dở từ chunk trước.
  2. Duyệt toàn bộ thẻ trong chunk `i`: gặp thẻ mở đẩy vào `stack`, gặp thẻ đóng rút đúng thẻ tương ứng khỏi `stack`.
  3. Ở cuối chunk `i`: lưu `carryOpen = [...stack]` cho chunk sau; nếu `stack.length > 0`, tự động nối ngược thứ tự các thẻ đóng `</tag>` vào cuối chunk `i`.
  4. Kiểm tra lại `text.length <= maxLen` sau khi cân bằng thẻ.

### Lớp 3 — Cổng Xác Minh Bắt Buộc Trước Khi Gửi (`verifyTelegramHtmlChunk`)
- Trước mỗi lệnh gọi API `sendMessage`, chạy `verifyTelegramHtmlChunk(bodyText)`:
  - Kiểm tra ngăn xếp đóng/mở thẻ khớp tuyệt đối `100%` (không có closing tag lạc, không còn opening tag chưa đóng).
  - Kiểm tra `length <= TELEGRAM_SAFE_CHUNK_LEN` (`3900`).
  - Nếu fail -> ném lỗi ngay ở local thay vì gửi request rác lên Telegram API.

---

## 3. Kỷ Luật Bảo Mật & Chống Treo Trong `TelegramBotClient`

1. **Escape HTML dữ liệu đầu vào:** Mọi chuỗi động (tên sản phẩm, từ khóa, địa chỉ, trạng thái lỗi) phải qua `escapeHtml()` (`&`, `<`, `>`) trước khi ghép vào template HTML.
2. **Che dấu secret trên mọi log & exception (`maskSecret` & `redactSecrets`):**
   - Bọc regex xóa mọi mẫu `/bot\d{5,}:[A-Za-z0-9_-]{10,}` và token thô trong thông báo lỗi mạng trước khi in ra console hoặc log.
3. **Timeout & xử lý `429 retry_after` có trần (`Zero Hang`):**
   - Mỗi call HTTP `fetch` bọc `AbortController` `<= 15000ms`.
   - Khi nhận mã `429`, đọc `parameters.retry_after` (hoặc header `retry-after`), chỉ retry nếu `waitMs <= maxRetryWaitMs` (`15s`), tránh chờ vô hạn làm treo daemon.
4. **Hàm kiểm thử Property bắt buộc:**
   - *"Với mọi chuỗi HTML hợp lệ có độ dài lớn hơn `3900` (kể cả lồng nhiều thẻ `<b><i><code>` dài vắt qua nhiều đoạn), `splitBalancedTelegramHtml(html)` luôn trả về mảng các chunk mà mọi chunk đều có `verifyTelegramHtmlChunk(chunk).ok === true`, giữ nguyên nội dung plain text, và không bao giờ vượt `3900` ký tự."*
