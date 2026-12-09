# E2E — kiểm cả luồng thật

Nếu chỉ được đầu tư một loại test, chọn E2E. Nó khó bị qua mặt: tính năng hoặc chạy, hoặc không; điều kiện "xong" rõ ràng; khi hỏng nó chỉ ra luồng nào hỏng.

## 1. Cho agent "tay và mắt" trên hệ thống thật
Agent phải tự **khởi động → điều khiển → quan sát** được ứng dụng:

| Loại ứng dụng | Khởi động | Điều khiển / quan sát |
|---|---|---|
| Web | dev server / build preview | Playwright, Chrome DevTools Protocol (CDP), skill `ck:web-testing`, `agent-browser` |
| CLI / script | `subprocess` với thư mục tạm | mã thoát, stdout/stderr, tệp ra |
| Dịch vụ / API | server cục bộ, cổng ngẫu nhiên | HTTP client (httpx, supertest), harness API |
| Bot chat (Telegram…) | chạy bot với **kênh giả** cài vào ranh giới gửi tin | nội dung tin, ảnh, nút đã gửi |
| Ứng dụng desktop / Electron | khởi chạy tiến trình | CDP, chụp màn hình |
| Hệ thống nối sàn / dịch vụ trả phí | **bản ghi phát lại** (đầu vào thật đã ghi sẵn) | tệp/lệnh mà hệ thống tạo ra |

Nếu dự án đã có skill khởi động app (`run`, skill riêng của dự án), dùng nó.

## 2. Bản đồ tính năng (feature map) — mẫu
Lưu ở `docs/ban-do-tinh-nang.md` (hoặc nơi dự án quy ước). Mỗi dòng là một luồng người dùng:

```markdown
| ID | Tính năng (góc nhìn người dùng) | Đường đi / thao tác | Đầu vào | Kết quả mong đợi (quan sát được) | Test E2E |
|----|------|------|------|------|------|
| F1 | Thêm hàng vào giỏ | Trang SP → nút `[data-test=add]` | SP còn hàng | Badge giỏ +1; `/cart` có SP | tests/e2e/test_gio.py::test_them |
| F2 | Gửi bản nhận định | lệnh `tu-van.cmd XAUUSD` | ảnh chụp MT5 đã ghi | 1 tin + 1 ảnh, đủ 6 khối, số khớp | tests/e2e/test_tu_van.py::test_luong_day_du |
| F3 | … | | | | (chưa có — rủi ro: …) |
```

Bản đồ vừa hướng dẫn agent viết test vừa là **thang chấm**: cột cuối trống = chưa được kiểm, phải xuất hiện ở mục "chưa kiểm" của báo cáo.

## 3. Viết E2E tốt
- **Một luồng, một test**, chạy từ đầu vào thật tới đầu ra quan sát được. Không assert trạng thái nội bộ khi đầu ra quan sát được đã đủ.
- **Dữ liệu cố định, môi trường cô lập**: thư mục tạm, cơ sở dữ liệu tạm, cổng ngẫu nhiên. Không đụng dữ liệu thật / tài khoản thật / tệp bí mật.
- **Giả ít nhất có thể**: chỉ thay ranh giới không kiểm soát được (sàn, mạng ngoài, LLM trả phí) bằng bản ghi phát lại. Mọi thứ bên trong chạy thật.
- **Chờ theo điều kiện, không `sleep` cố định** (nguồn chập chờn số 1). Playwright: `expect(locator).toBeVisible()`; Python: vòng chờ có hạn + điều kiện.
- **Selector ổn định**: `data-test` / `role` thay vì CSS theo vị trí.
- Khi hỏng phải **để lại bằng chứng**: ảnh chụp, log, trace (Playwright `trace: 'retain-on-failure'`), tệp ra.
- Đánh dấu `@pytest.mark.e2e` (hoặc tương đương) → chạy ở tầng T2, trước commit.

## 4. Bản ghi phát lại (record/replay) cho hệ thống phụ thuộc bên ngoài
1. Ghi một lần đầu vào thật (phản hồi API, ảnh chụp dữ liệu thị trường, câu trả lời LLM) vào `tests/du_lieu/<ten>/`.
2. Ghi kèm `README` nhỏ: nguồn, thời điểm ghi, vì sao chọn mẫu này.
3. Test nạp bản ghi qua đúng cổng mà mã thật dùng (thay client, không vá hàm nội bộ).
4. Làm mới bản ghi có chủ đích (lệnh riêng), không tự động — để thay đổi bên ngoài hiện ra như một khác biệt cần duyệt.

## 5. Mẫu Python (CLI + kênh giả)
```python
import subprocess, sys, json
import pytest

@pytest.mark.e2e
def test_luong_day_du(tmp_path):
    ra = tmp_path / "ra"
    kq = subprocess.run(
        [sys.executable, "-m", "app.cli", "chay", "--dau-vao", "tests/du_lieu/mau1", "--ra", str(ra), "--kenh", "gia"],
        capture_output=True, text=True, timeout=300,
    )
    assert kq.returncode == 0, kq.stderr
    tin = json.loads((ra / "kenh_gia.json").read_text(encoding="utf-8"))
    assert len(tin) == 1
    assert all(k in tin[0]["noi_dung"] for k in ("Nhận định", "Xu hướng", "Điểm vào"))
```

## 6. Mẫu Playwright (TypeScript)
```ts
import { test, expect } from '@playwright/test';
test('thêm hàng vào giỏ', async ({ page }) => {
  await page.goto('/san-pham/1');
  await page.getByTestId('add').click();
  await expect(page.getByTestId('cart-badge')).toHaveText('1');
  await page.goto('/cart');
  await expect(page.getByRole('row', { name: /Sản phẩm 1/ })).toBeVisible();
});
```
