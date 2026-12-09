# Differential test — hệ thống cũ làm đáp án

Dùng khi hành vi **phải giữ nguyên**: migration, viết lại, đổi thư viện, tối ưu hiệu năng, chuyển ngôn ngữ, đổi engine (backtest vector hóa ↔ chạy thật từng nến). Chạy bản cũ và bản mới trên **cùng đầu vào**; khác nhau = lỗi hoặc thay đổi cố ý cần duyệt.

## 1. Các cặp "cũ ↔ mới" thường gặp
| Cặp | Đáp án | Ghi chú |
|---|---|---|
| Commit cũ ↔ commit mới | `git worktree add ../cu <commit>` rồi chạy cả hai | phù hợp đổi luật / refactor lớn |
| Bản chậm-nhưng-đúng ↔ bản tối ưu | hàm tham chiếu giữ trong `tests/` | rẻ nhất, nên luôn có cho mã tối ưu |
| Backtest ↔ chạy thật từng bước | engine chạy theo nến, chỉ thấy quá khứ | bắt rò dữ liệu tương lai và lệch khớp lệnh |
| Hệ thống bên ngoài ↔ bản tự dựng | đầu ra đã ghi của hệ thống gốc | ví dụ so số lệnh / số tiền khớp từng giao dịch |
| API cũ ↔ API mới | gọi song song, so phản hồi đã chuẩn hóa | dùng mẫu lưu lượng thật đã ẩn danh |

## 2. Đầu vào
- **Sinh ngẫu nhiên** (tái dùng bộ sinh của property test) **và** **mẫu dữ liệu thật** (lưu lượng production, các kỳ dữ liệu lịch sử). Cả hai — ngẫu nhiên bắt biên, dữ liệu thật bắt phân phối thực tế.
- Cố định seed; ghi lại danh sách đầu vào đã dùng để tái hiện.
- Dữ liệu thật phải tôn trọng ranh giới: không dùng tập giữ kín / dữ liệu bị cấm chạm; ẩn danh dữ liệu cá nhân.

## 3. Chuẩn hóa trước khi so
Loại khác biệt **không liên quan** để không chìm trong nhiễu:
- khoảng trắng, xuống dòng, thứ tự khóa JSON, thứ tự phần tử không có nghĩa;
- dấu thời gian sinh ra lúc chạy, id ngẫu nhiên, đường dẫn tạm;
- số thực: so với dung sai có lý do (ghi rõ);
- múi giờ: đưa về UTC.

Viết hàm `chuan_hoa(dau_ra)` riêng, có unit test của nó.

## 4. Danh sách khác biệt đã duyệt
Thay đổi cố ý **không** được xử lý bằng cách nới so sánh. Ghi vào tệp, ví dụ `tests/differential/khac_biet_da_duyet.yaml`:
```yaml
- id: doi-quy-uoc-R-2026-11
  mo_ta: "R tính theo SL ban đầu thay vì SL sau dời"
  pham_vi: "cot r_ket_qua"
  nguoi_duyet: "chủ dự án"
  ngay: 2026-11-18
  ly_do: "quyết định D-xx"
```
Test differential: lệch nằm trong danh sách → bỏ qua có ghi log; lệch ngoài danh sách → đỏ. Khác biệt đã duyệt phải có người duyệt là **người dùng**, không phải agent.

## 5. Báo cáo lệch
Khi lệch, in **bảng nhỏ nhất đủ hiểu**: đầu vào (hoặc seed + chỉ số), giá trị cũ, giá trị mới, trường lệch, số ca lệch / tổng ca. Không dump toàn bộ đầu ra.

## 6. Mẫu Python (commit cũ ↔ mới qua worktree)
```python
import json, subprocess, sys
from pathlib import Path
import pytest

CU = Path("../_cu")  # git worktree add ../_cu <commit-cu>

def chay(goc: Path, dau_vao: Path) -> dict:
    kq = subprocess.run([sys.executable, "-m", "app.cli", "tinh", str(dau_vao)],
                        cwd=goc, capture_output=True, text=True, check=True)
    return chuan_hoa(json.loads(kq.stdout))

@pytest.mark.slow
@pytest.mark.parametrize("dau_vao", sorted(Path("tests/du_lieu/mau_that").glob("*.json")))
def test_cu_moi_khop(dau_vao):
    cu, moi = chay(CU, dau_vao.resolve()), chay(Path("."), dau_vao.resolve())
    lech = so_sanh(cu, moi, bo_qua=nap_khac_biet_da_duyet())
    assert not lech, bang_lech(lech)
```

## 7. Mẫu backtest ↔ chạy thật
Với mọi lệnh backtest sinh ra: dựng lại trạng thái **chỉ bằng dữ liệu tới trước nến vào**, gọi engine chạy thật, yêu cầu ra đúng chiều / mức vào / SL. Và chiều ngược lại: lấy mẫu ngẫu nhiên các nến backtest **không** vào → engine chạy thật cũng không được khớp lệnh. Hai chiều cùng có thì mới bắt được cả "vào thừa" lẫn "vào thiếu".
