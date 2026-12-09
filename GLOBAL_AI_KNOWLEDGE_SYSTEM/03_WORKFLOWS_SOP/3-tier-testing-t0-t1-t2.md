# SOP Kiểm Thử Toàn Diện 3 Tầng (`T0 -> T1 -> T2`) Trước Khi Commit

> **Nguyên tắc gốc:** Bộ test do AI tự viết dễ mang đúng điểm mù của code AI vừa sinh ra. Muốn bộ test đáng tin, phải lấy **đáp án từ ngoài agent** (hệ thống thật, bất biến toán học, hệ thống tham chiếu cũ) và phân tầng chạy nhanh/nặng đúng thời điểm.  
> **Nguồn chuẩn hóa:** `kiem-thu-toan-dien` (`SKILL.md`, `chap-chon-va-cham.md`, `mau-bao-cao.md`) & `test_unified_pnl_and_bot.mjs`.

---

## 1. Bốn Loại Test & Nguồn Đáp Án

| Loại test | Nguồn đáp án | Bắt được lỗi gì | Vai trò bắt buộc |
| :--- | :--- | :--- | :--- |
| **E2E** | Hệ thống thật đang chạy (Sheet live, UI trình duyệt, CLI thật) | Luồng người dùng đứt gãy dù từng hàm lẻ chạy đúng | Bắt buộc cho mọi tính năng có luồng người dùng |
| **Property** | Quy luật toán học / bất biến (`A = B`, bảo toàn tổng, idempotency, cân bằng thẻ) | Trường hợp biên mà cả người lẫn agent cùng quên | Bắt buộc cho hàm thuần: parse, chuẩn hóa giờ/tiền, chia chunk, tính P&L |
| **Differential** | Bản cũ / bản chậm-nhưng-đúng / đối chiếu chéo 2 nguồn độc lập | Đổi hành vi ngoài ý muốn khi refactor, tối ưu hoặc viết lại | Bắt buộc khi refactor/migration hoặc đối khớp Sheet ↔ Bot |
| **Unit** | Ví dụ cụ thể tự thiết kế hoặc phản ví dụ thu nhỏ từ lỗi thật | Hồi quy nhanh cho bug đã biết | Hỗ trợ nhanh ở `T1`, **không đủ để kết luận xong** |

---

## 2. Kiến Trúc Phân Tầng Thời Gian (`T0 -> T1 -> T2 -> T3`)

| Tầng | Thành phần kiểm tra | Thời điểm chạy | Ngân sách thời gian |
| :--- | :--- | :--- | :--- |
| **`T0` (Tĩnh & Bảo mật)** | • Linter / Formatter (`eslint`, `ruff`)<br>• Kiểm tra kiểu / cú pháp (`npm run typecheck`, `node --check`)<br>• Quét bí mật (`gitleaks git --staged --redact`)<br>• Quét bất biến tĩnh trên source code (cấm lộ CID 10 số, cấm `Lãi trc Ads`, cấm viết trực tiếp `'Đơn hàng'!` thiếu `INDIRECT`) | **Sau mỗi lần sửa code** | Vài giây |
| **`T1` (Nhanh — Unit + Property nhỏ)** | • Unit test hồi quy cho bug đã biết<br>• Property test số lượng mẫu vừa (`~50` ví dụ) dùng PRNG cố định seed (`makePrng` / `derandomize` ở Hypothesis / `fast-check`)<br>• Không chạm mạng/API thật | **Sau mỗi thay đổi logic** | **`<= 2 phút`** (lý tưởng `< 60s`) |
| **`T2` (Nặng — Gate trước Commit)** | • E2E luồng chính trên hệ thống thật<br>• Differential đối chiếu chéo (ví dụ Sheet Hub live ↔ dữ liệu thô `'Đơn hàng'` ↔ Telegram preview)<br>• Property đầy đủ (`500–1000` ví dụ)<br>• Chạy lặp tối thiểu `2` lần để phát hiện test chập chờn | **Bắt buộc trước `git commit` / bàn giao** | `<= 15 phút` |
| **`T3` (Sâu — Định kỳ)** | • Differential trên tập dữ liệu lớn thực tế, property hàng chục nghìn mẫu, chạy lặp `3–5` lượt bằng `do_bo_test.py` tìm flaky | Trước phát hành lớn / định kỳ | Không giới hạn cứng |

---

## 3. Quy Trình 7 Bước Thực Thi Chuẩn

1. **Bước 0 — Khảo sát Baseline trước khi sửa:**
   - Đo bộ test sẵn có (`python do_bo_test.py --thu-muc <repo> --lap 2`), ghi nhận tổng thời gian, test chậm, test chập chờn hoặc test đang đỏ *trước* khi đụng code để không nhận nhầm lỗi tồn dư.
   - Kiểm tra công cụ Property có sẵn (`hypothesis` cho Python, `fast-check` hoặc PRNG deterministic cho JS/TS, `proptest` cho Rust).
2. **Bước 1 — Lập Bản đồ Tính năng (Feature Map):**
   - Liệt kê từng luồng theo góc nhìn người dùng (đầu vào -> kết quả mong đợi -> điểm quan sát). Tính năng nào chưa có dòng E2E = chưa kiểm chứng xong.
3. **Bước 2 — Chọn loại test theo tình huống:**
   - Sửa bug -> bắt buộc viết test **đỏ trên mã cũ, xanh trên mã mới**.
   - Hàm tính toán tiền, múi giờ, HTML chunking, parsing -> bắt buộc viết **Property** ("Với mọi X hợp lệ, bất biến Y luôn đúng").
   - Refactor/di chuyển -> bắt buộc viết **Differential** cũ ↔ mới.
4. **Bước 3 — Viết test đúng kỷ luật:**
   - Mỗi test chỉ có **1 lý do để đỏ**; tên test mô tả hành vi, không gắn mã kế hoạch/số phase.
   - Không mock chính đối tượng đang kiểm thử; chỉ giả lập ranh giới ngoài (mạng, đồng hồ, API trả phí).
   - Đặt hard timeout tự thoát ở đầu script test (`Zero Hang Policy`, ví dụ `45s`).
5. **Bước 4 — Chạy tuần tự `T0 -> T1 -> T2`:**
   - Nếu `T1` vượt `2 phút`, tìm test chậm chuyển marker xuống `T2` (`@pytest.mark.slow` / project riêng trong `vitest.config.ts`), **tuyệt đối không xóa test hay giảm assertion**.
6. **Bước 5 — Luật cứng khi Test Đỏ:**
   - **Cấm chạy lại cầu may cho qua.** Đỏ 1 lần là tín hiệu lỗi thật (hoặc race condition thật).
   - Khi Property đỏ: lấy đúng **phản ví dụ thu nhỏ (shrunk counterexample)** lưu thành unit test hồi quy cố định rồi mới sửa code sản phẩm.
   - Mặc định **sửa code, không sửa test**; không tự ý nới tolerance, không thêm `skip`/`xfail`, không tăng timeout để né lỗi.
   - Differential lệch: hoặc sửa lỗi, hoặc ghi vào danh sách khác biệt đã được chủ dự án duyệt.
7. **Bước 6 & 7 — Điều kiện "Xong" & Báo cáo Bắt buộc:**
   - Chỉ kết luận hoàn thành khi `T0 + T1 + T2` xanh `100%`, chạy lặp `>= 2` lần không chập chờn, và xuất đủ báo cáo kiểm thử (`plans/reports/kiem-thu-<yyyymmdd>-<chu-de>.md`) gồm đủ 9 mục: Phạm vi, Trạng thái trước/sau, Lệnh đã chạy & thời gian, Danh sách test mới theo loại, Lỗi tìm được + phản ví dụ, Test chập chờn/chậm, Kết quả Differential, Độ phủ Feature Map, và **mục 8 "Những gì CHƯA được kiểm & rủi ro còn lại" (không bao giờ để trống)**.
