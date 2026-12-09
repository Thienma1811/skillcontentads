---
name: kiem-thu-toan-dien
description: Quy trình kiểm thử đầy đủ cho agent AI — chọn đúng loại test (E2E, property, differential, unit), chia tầng chạy nhanh/nặng, chống test chập chờn và test chậm, điều kiện "xong", và mẫu báo cáo đầu ra bắt buộc. Dựa trên chia sẻ của Claude team "3 tests worth investing in". Dùng skill này BẤT CỨ KHI NÀO cần thiết kế hay rà bộ test, viết test cho tính năng/sửa lỗi quan trọng, viết lại/di chuyển (migration, refactor lớn) mà hành vi phải giữ nguyên, nghi test "xanh mà tính năng vẫn hỏng", test chập chờn hoặc chạy quá lâu, hoặc khi người dùng hỏi "test thế nào cho đủ", "kiểm thử toàn diện", "property test", "Hypothesis", "fast-check", "differential test", "E2E", "test có đáng tin không" — kể cả khi họ chỉ nói "viết test cho cái này".
---

# Kiểm thử toàn diện

**Nguyên tắc gốc:** test do chính agent viết thường mang đúng điểm mù của mã agent viết. Một bộ test đáng tin phải lấy **đáp án từ ngoài agent**:

| Nguồn đáp án | Loại test | Bắt được gì |
|---|---|---|
| Hệ thống thật đang chạy | **E2E** | Tính năng hỏng dù từng mảnh đều đúng |
| Quy luật toán học / bất biến | **Property** | Trường hợp biên người và agent cùng bỏ sót |
| Hệ thống cũ (hoặc bản chậm-nhưng-đúng) | **Differential** | Đổi hành vi ngoài ý muốn khi viết lại / tối ưu |
| Ví dụ cụ thể người viết nghĩ ra | Unit | Lỗi đã biết, hồi quy nhanh — rẻ nhưng dễ bị "qua mặt" |

Unit test vẫn cần (nhanh, ít chập chờn) nhưng **không đủ để tuyên bố xong**.

## Ba lỗi phải tránh trước mọi thứ

1. **Test chập chờn** → agent học cách *chạy lại cho qua* thay vì sửa mã. Không bao giờ chấp nhận "chạy lại thì qua" là kết quả. Xem [references/chap-chon-va-cham.md](references/chap-chon-va-cham.md).
2. **Test chậm** → agent chạy ít lần, gom nhiều thay đổi rồi mới test, không biết thay đổi nào gây lỗi. Tầng nhanh phải chạy được sau **mỗi** thay đổi.
3. **Test nặng chạy sai lúc** → E2E, differential lớn, property nhiều ví dụ chạy **trước khi commit**, không phải sau mỗi lần sửa một dòng.

## Quy trình 7 bước

### Bước 0 — Khảo sát (không bỏ qua)
- Đọc README, `docs/`, cấu hình test (`pytest.ini`, `pyproject.toml`, `vitest.config.*`, `conftest.py`).
- Đo bộ test hiện có: `python scripts/do_bo_test.py --thu-muc <repo> --lap 2` (script đi kèm skill, đường dẫn tính từ thư mục skill). Ghi lại: tổng thời gian, test chậm, test chập chờn, test đang hỏng **trước** khi mình sửa gì — để không nhận nhầm lỗi có sẵn là lỗi mình gây ra.
- Kiểm thư viện: Python → `hypothesis`; JS/TS → `fast-check`; Rust → `proptest`. Thiếu thì đề xuất cài (hỏi trước nếu repo có quy ước khóa phụ thuộc).

### Bước 1 — Bản đồ tính năng (feature map)
Liệt kê tính năng **theo góc nhìn người dùng**: đường đi, đầu vào, kết quả mong đợi, cách quan sát (selector, lệnh CLI, tệp ra, tin nhắn, API). Bản đồ này vừa là hướng dẫn viết E2E vừa là **thang chấm**: tính năng nào chưa có dòng E2E = chưa được kiểm. Mẫu trong [references/e2e.md](references/e2e.md).

### Bước 2 — Chọn loại test theo tình huống

| Tình huống | Bắt buộc | Nên thêm |
|---|---|---|
| Tính năng mới có luồng người dùng | E2E cho luồng chính | Property cho phần lõi tính toán |
| Sửa lỗi | Test tái hiện lỗi (đỏ trước khi sửa, xanh sau) | Property nếu lỗi là vi phạm bất biến |
| Hàm thuần: parse, tính toán, chuẩn hóa, chuyển đổi | Property | Unit cho ví dụ đặc trưng |
| Viết lại / migration / tối ưu hiệu năng | **Differential** cũ ↔ mới | Property tương đương |
| Tiền, rủi ro, quyền, dữ liệu không được mất | Property bất biến | E2E luồng chính |
| Dữ liệu chuỗi thời gian / mô hình dự báo | Property **không nhìn trước** | Differential backtest ↔ chạy thật |
| Giao diện web | E2E qua trình duyệt (gọi skill `ck:web-testing`) | Ảnh chụp so sánh |

Chi tiết từng loại: [e2e.md](references/e2e.md) · [property.md](references/property.md) · [differential.md](references/differential.md).

### Bước 3 — Viết test
- Mỗi test có **một lý do để đỏ**; tên test nói hành vi, không nói chi tiết cài đặt.
- Test sửa lỗi: chạy cho **đỏ trước** trên mã cũ, chứng minh nó bắt được lỗi.
- Property: bắt đầu bằng mệnh đề viết thành câu ("với mọi X hợp lệ, … luôn …"), rồi mới viết code. Bộ sinh dữ liệu phải **có ràng buộc** để không sinh đầu vào phi thực tế gây lỗi giả.
- Không mock thứ mình đang kiểm. Chỉ giả lập ranh giới ngoài (mạng, sàn, API trả phí, đồng hồ) — và E2E thì càng ít giả càng tốt.
- Không đưa mã kế hoạch / số phase / mã audit vào tên test hay chú thích.

### Bước 4 — Chạy theo tầng

| Tầng | Gồm | Khi nào | Ngân sách thời gian |
|---|---|---|---|
| T0 tĩnh | lint/format (`ruff`, `eslint`), kiểu, `gitleaks` | Sau mỗi lần sửa | vài giây |
| T1 nhanh | unit + property ít ví dụ (≈50) | Sau mỗi thay đổi | ≤ 2 phút (lý tưởng < 60 s) |
| T2 nặng | E2E, differential, property đầy đủ (≈500–1000) | **Trước commit** | ≤ 15 phút |
| T3 sâu | differential trên mẫu dữ liệu thật lớn, property hàng chục nghìn ví dụ, chạy lặp tìm chập chờn | Trước phát hành / định kỳ | không giới hạn cứng |

Tách tầng bằng marker (`@pytest.mark.slow`, `@pytest.mark.e2e`; Vitest dùng project/thư mục riêng) — mẫu cấu hình ở [chap-chon-va-cham.md](references/chap-chon-va-cham.md). Nếu T1 vượt ngân sách: tìm test chậm bằng `do_bo_test.py` và chuyển xuống T2, đừng xóa.

### Bước 5 — Xử lý khi test đỏ (luật cứng)
1. **Không chạy lại cho qua.** Đỏ một lần là có thông tin; ghi lại seed / ví dụ tối giản.
2. Property đỏ → lấy **ví dụ đã thu nhỏ** (shrunk) Hypothesis/fast-check in ra, viết thành unit test hồi quy cố định, rồi sửa mã.
3. Mặc định **sửa mã, không sửa test**. Chỉ sửa test khi chứng minh được test sai (trích spec, hành vi cũ đã duyệt, hay số liệu) và nói rõ trong báo cáo.
4. **Không nới assertion, không thêm `skip`/`xfail`, không tăng timeout** để qua. Cách ly test chập chờn chỉ khi người dùng đồng ý và phải kèm lý do + việc cần làm.
5. Differential lệch → hoặc là lỗi (sửa), hoặc là thay đổi cố ý (thêm vào **danh sách khác biệt đã duyệt** kèm người duyệt / lý do). Không có trường hợp thứ ba.

### Bước 6 — Điều kiện "xong" (Definition of Done)
Chỉ được tuyên bố xong khi **tất cả** đúng:
- [ ] T0 + T1 xanh; T2 xanh nếu sắp commit.
- [ ] Mỗi tính năng đụng tới có ít nhất một dòng E2E trong bản đồ tính năng **hoặc** ghi rõ vì sao không (và rủi ro còn lại).
- [ ] Mỗi phần lõi tính toán/biến đổi dữ liệu đụng tới có ít nhất một property.
- [ ] Viết lại / tối ưu có differential so với bản cũ, mọi khác biệt nằm trong danh sách đã duyệt.
- [ ] Không có test chập chờn mới (chạy lặp ≥ 2 lần với tầng đã đụng tới).
- [ ] Không thêm skip/xfail/nới ngưỡng nào chưa được người dùng duyệt.
- [ ] Test sửa lỗi đã được chứng minh đỏ trên mã cũ.
- [ ] Báo cáo đầu ra đủ mục (dưới đây).

### Bước 7 — Báo cáo đầu ra (bắt buộc)
Theo đúng mẫu [references/mau-bao-cao.md](references/mau-bao-cao.md). Tối thiểu phải có:
1. **Lệnh đã chạy** + tầng + thời gian thực.
2. **Kết quả số**: qua / hỏng / bỏ qua, so với lúc khảo sát (bước 0).
3. **Test mới**: theo loại (E2E / property / differential / unit), mỗi property ghi mệnh đề bằng lời + số ví dụ + seed nếu cố định.
4. **Lỗi tìm được** và đã sửa ra sao (kèm ví dụ thu nhỏ).
5. **Test chập chờn / chậm** phát hiện được.
6. **Khác biệt differential** và trạng thái duyệt.
7. **Những gì CHƯA được kiểm** và rủi ro còn lại — mục này không được để trống; nếu thật sự không còn gì, ghi lý do.

Báo cáo trung thực: test đỏ thì nói đỏ, kèm đầu ra; bước nào bỏ qua thì nói bỏ qua.

## Giới hạn cần nói thẳng
Test chứng minh **mã làm đúng thiết kế**, không chứng minh **thiết kế đúng** (với bot giao dịch: không chứng minh có lợi thế). Đừng để bộ test xanh thay cho kiểm định thống kê / tập giữ kín / so với đường cơ sở ngẫu nhiên.

## Skill liên quan
- `test-driven-development` (superpowers): nhịp viết test trước khi viết mã.
- `ck:test`: chạy bộ test, độ phủ. `ck:web-testing`: Playwright, k6, ảnh so sánh.
- `ck:debug` / `systematic-debugging`: khi test đỏ mà chưa rõ nguyên nhân.
