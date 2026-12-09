# Property test — ràng buộc không thể gãy

Thay vì nghĩ ra ví dụ, ta viết một **mệnh đề luôn đúng**, rồi để thư viện sinh hàng nghìn đầu vào tìm cách bác nó. Đầu vào không mang cùng thiên kiến với agent đã viết mã → bắt được trường hợp biên mà cả người lẫn agent bỏ sót. Đặc biệt hữu ích khi viết lại mà spec đã lệch khỏi hành vi thật.

Thư viện: Python **Hypothesis** · JS/TS **fast-check** · Rust **proptest** · Go `testing/quick` / `rapid` · Java **jqwik**.

## 1. Năm khuôn tính chất (dùng làm danh mục rà soát)

| Khuôn | Mệnh đề | Ví dụ |
|---|---|---|
| **Khứ hồi** | `decode(encode(x)) == x` | JSON/CSV ghi rồi đọc; đổi múi giờ đi rồi về; parse ↔ format; nén ↔ giải nén |
| **Bất biến** | điều luôn đúng sau mọi thao tác | số dư ≥ 0; tổng rủi ro ≤ trần; danh sách đã sắp vẫn sắp; low ≤ open,close ≤ high |
| **Lũy đẳng** | `f(f(x)) == f(x)` | chuẩn hóa, migration, cập nhật dữ liệu, retry, dedupe |
| **Tương đương** | `nhanh(x) == cham_nhung_dung(x)` | bản vector hóa vs vòng lặp; cache vs không cache; thuật toán mới vs cũ |
| **Phép thử biến đổi (metamorphic)** | biết đầu vào đổi thế nào thì đầu ra đổi thế nào | nhân giá ×k thì tín hiệu dựa trên tỉ lệ không đổi; đảo thứ tự đầu vào không đổi tổng |

Thêm một khuôn bắt buộc cho **dữ liệu chuỗi thời gian / dự báo / bot giao dịch**:

| **Không nhìn trước (no-lookahead)** | kết quả tại thời điểm *i* tính trên `data[:i]` **bằng** kết quả tại *i* khi tính trên toàn bộ dữ liệu | thêm nến tương lai không được làm đổi bất kỳ quyết định quá khứ nào |

Một property này canh được cả họ lỗi rò dữ liệu (dùng `shift(-1)`, `center=True`, chuẩn hóa bằng thống kê toàn chuỗi, `resample` lấy nhãn sai phía…).

## 2. Quy trình viết một property
1. Viết mệnh đề bằng lời trong docstring: "Với mọi chuỗi OHLC hợp lệ và mọi điểm cắt i, …".
2. Viết **bộ sinh có ràng buộc** (strategy / arbitrary) chỉ sinh đầu vào hợp lệ theo nghiệp vụ. Đầu vào phi thực tế → lỗi giả → agent học cách nới test.
3. Viết assertion, chạy, để thư viện thu nhỏ (shrink) phản ví dụ.
4. Phản ví dụ thật → **chép thành unit test hồi quy** cố định (`@example(...)` trong Hypothesis, hoặc test thường) rồi sửa mã.
5. Phản ví dụ do bộ sinh sai → sửa bộ sinh, ghi rõ ràng buộc nghiệp vụ nào bị thiếu.

## 3. Chống chập chờn khi dùng property (quan trọng)
Property sinh ngẫu nhiên → một lỗi hiếm có thể lúc thấy lúc không → đúng lỗi "test chập chờn dạy agent chạy lại cho qua". Bắt buộc:
- **Hypothesis**: profile cho agent/CI dùng `derandomize=True` (hoặc giữ `.hypothesis/` database) để lần chạy lặp lại đúng ví dụ; profile "sâu" (T3) mới ngẫu nhiên thật với nhiều ví dụ.
- **fast-check**: in `seed` và `path` khi hỏng; tái hiện bằng `fc.assert(prop, { seed, path })`.
- Đặt `deadline=None` (Hypothesis) cho hàm nặng, kiểm thời gian ở chỗ khác — deadline dao động theo máy là nguồn chập chờn.

```python
# conftest.py
import os
from hypothesis import settings, HealthCheck
settings.register_profile("nhanh", max_examples=50, derandomize=True, deadline=None)
settings.register_profile("day_du", max_examples=500, derandomize=True, deadline=None)
settings.register_profile("sau", max_examples=20_000, deadline=None,
                          suppress_health_check=[HealthCheck.too_slow])
settings.load_profile(os.environ.get("HYPOTHESIS_PROFILE", "nhanh"))
```
Tầng T1 chạy `nhanh`, T2 chạy `HYPOTHESIS_PROFILE=day_du`, T3 chạy `sau`.

## 4. Mẫu Python
```python
from hypothesis import given, strategies as st, example
import numpy as np, pandas as pd

@st.composite
def chuoi_ohlc(draw, n_min=60, n_max=400):
    """Đi ngẫu nhiên có giới hạn: giá dương, low ≤ open,close ≤ high."""
    n = draw(st.integers(n_min, n_max))
    buoc = draw(st.lists(st.floats(-0.01, 0.01, allow_nan=False), min_size=n, max_size=n))
    close = 100 * np.exp(np.cumsum(buoc))
    open_ = np.r_[close[0], close[:-1]]
    rau = np.array(draw(st.lists(st.floats(0, 0.005), min_size=n, max_size=n)))
    high = np.maximum(open_, close) * (1 + rau)
    low = np.minimum(open_, close) * (1 - rau)
    idx = pd.date_range("2024-01-01", periods=n, freq="15min", tz="UTC")
    return pd.DataFrame({"open": open_, "high": high, "low": low, "close": close}, index=idx)

@given(df=chuoi_ohlc(), cat=st.floats(0.3, 0.95))
def test_khong_nhin_truoc(df, cat):
    """Với mọi chuỗi và mọi điểm cắt, tín hiệu quá khứ không đổi khi thêm dữ liệu tương lai."""
    i = int(len(df) * cat)
    day_du = tinh_tin_hieu(df).iloc[:i]
    cat_ngan = tinh_tin_hieu(df.iloc[:i])
    pd.testing.assert_series_equal(day_du, cat_ngan)

@given(st.lists(st.integers(), max_size=200))
def test_chuan_hoa_luy_dang(xs):
    assert chuan_hoa(chuan_hoa(xs)) == chuan_hoa(xs)

@given(st.datetimes(timezones=st.just(__import__("datetime").timezone.utc)), st.sampled_from(["Asia/Ho_Chi_Minh", "America/New_York", "Europe/London"]))
def test_doi_mui_gio_khu_hoi(t, tz):
    assert ve_utc(sang_dia_phuong(t, tz)) == t

@given(von=st.floats(10, 1e6), rui_ro=st.floats(0.001, 0.02), kc_sl=st.floats(1e-4, 50))
def test_khoi_luong_khong_vuot_tran(von, rui_ro, kc_sl):
    lot = tinh_khoi_luong(von, rui_ro, kc_sl)
    assert lot >= 0
    assert lot * kc_sl * GIA_TRI_DIEM <= von * rui_ro + 1e-9
```

## 5. Mẫu fast-check (TypeScript)
```ts
import fc from 'fast-check';
import { test } from 'vitest';
test('parse(format(x)) === x', () => {
  fc.assert(fc.property(fc.record({ id: fc.nat(), ten: fc.string() }), (x) => {
    expect(parse(format(x))).toEqual(x);
  }), { numRuns: 500 });
});
```

## 6. Cạm bẫy
- Assertion chép lại đúng công thức của mã → property vô nghĩa. Mệnh đề phải độc lập với cách cài đặt.
- `assume()` / `filter` quá nhiều → Hypothesis báo health check; viết lại bộ sinh thay vì lọc.
- So số thực bằng `==` → dùng dung sai có lý do (ghi rõ vì sao chọn mức đó).
- Property chạy quá lâu ở T1 → giảm `max_examples` ở T1, không bỏ property.
