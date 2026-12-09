# Test chập chờn và test chậm

## 1. Phát hiện
```bash
# đo thời gian + chạy lặp 3 lần tìm chập chờn (script kèm skill)
python <thu-muc-skill>/scripts/do_bo_test.py --thu-muc <repo> --lap 3 --ra <repo>/plans/reports/do-bo-test
# chỉ một phần bộ test
python <thu-muc-skill>/scripts/do_bo_test.py --thu-muc <repo> --dich "tests/test_a.py tests/test_b.py" --lap 5
# JS/TS: lệnh tùy ý miễn ghi JUnit XML ra {junit}
python <thu-muc-skill>/scripts/do_bo_test.py --thu-muc <repo> --lenh "npx vitest run --reporter=junit --outputFile={junit}"
```
Script in: tổng thời gian mỗi lượt, test chậm (trung vị ≥ ngưỡng), tỉ trọng thời gian, test **chập chờn** (lúc qua lúc hỏng giữa các lượt), test hỏng cố định. Mã thoát 1 nếu có hỏng hoặc chập chờn.

Bổ sung khi cần: `pytest -p randomly` (đảo thứ tự, bắt phụ thuộc lẫn nhau), `pytest -n auto` (xdist, bắt trạng thái dùng chung).

## 2. Nguyên nhân chập chờn thường gặp → cách sửa
| Nguyên nhân | Dấu hiệu | Sửa |
|---|---|---|
| `sleep` cố định / chờ theo thời gian | hỏng khi máy bận | chờ theo điều kiện có hạn |
| Đồng hồ thật (`now()`, `today()`) | hỏng quanh nửa đêm, cuối tuần, đổi giờ | tiêm đồng hồ / `freezegun` / `time-machine` |
| Ngẫu nhiên không cố định seed | hỏng không tái hiện được | seed cố định; property dùng `derandomize` ở T1/T2 |
| Thứ tự test / trạng thái dùng chung | qua khi chạy riêng, hỏng khi chạy cả bộ | fixture riêng, thư mục tạm, dọn trạng thái toàn cục |
| Mạng / dịch vụ ngoài | timeout lúc có lúc không | bản ghi phát lại; test mạng thật chuyển T3 |
| Thứ tự dict/set, so số thực `==` | lệch nhỏ khác máy | sắp xếp trước khi so; dung sai có lý do |
| Cổng / tệp cố định | xung đột khi chạy song song | cổng ngẫu nhiên, `tmp_path` |
| Deadline / timeout quá sát | hỏng trên máy chậm | `deadline=None`, kiểm hiệu năng ở test riêng |

**Luật:** chập chờn là lỗi — của test hoặc của mã (race condition thật). Điều tra trước khi kết luận là lỗi test.

## 3. Làm nhanh tầng T1
1. Đo, lấy 10 test chậm nhất. Thường vài test chiếm phần lớn thời gian.
2. Với từng test: thu nhỏ dữ liệu (ít nến hơn, ít bước train hơn) mà **vẫn giữ đúng điều cần kiểm**; dùng fixture `scope="session"/"module"` cho dữ liệu đắt; nếu không thu nhỏ được → gắn `slow`, chuyển T2.
3. Không xóa test chậm. Không giảm assertion để nhanh.

## 4. Cấu hình tầng — pytest
```toml
# pyproject.toml
[tool.pytest.ini_options]
markers = [
  "slow: test nặng, chạy trước commit (T2)",
  "e2e: luồng đầu-cuối (T2)",
  "sau: kiểm sâu, chạy định kỳ (T3)",
]
addopts = "-m 'not slow and not e2e and not sau'"
```
```bash
pytest                                   # T1
HYPOTHESIS_PROFILE=day_du pytest -m "slow or e2e or not slow"   # T2: toàn bộ trừ sau
pytest -m "slow or e2e" -p no:randomly   # chỉ phần nặng
HYPOTHESIS_PROFILE=sau pytest -m "sau or slow or e2e or not slow" # T3
```
Lưu ý: `-m` trên dòng lệnh ghi đè `-m` trong `addopts` (lần xuất hiện sau thắng).

Windows PowerShell: `$env:HYPOTHESIS_PROFILE='day_du'; pytest -m "slow or e2e or not slow"`.

## 5. Cấu hình tầng — Vitest
```ts
// vitest.config.ts
export default defineConfig({ test: { projects: [
  { test: { name: 'nhanh', include: ['src/**/*.test.ts'], exclude: ['**/*.e2e.test.ts', '**/*.slow.test.ts'] } },
  { test: { name: 'nang', include: ['**/*.e2e.test.ts', '**/*.slow.test.ts'] } },
] } });
```
`npx vitest run --project nhanh` (T1), `npx vitest run` (T2).

## 6. Móc trước commit
Chạy T0 + T2 trước commit (pre-commit hook hoặc lệnh `.cmd`/`make` của dự án). Gitleaks ở T0: `gitleaks git --staged --redact` (bản 8.19+; bản cũ dùng `gitleaks protect --staged`).
