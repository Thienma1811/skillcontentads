# Mẫu báo cáo kiểm thử (bắt buộc)

Lưu ở `plans/reports/kiem-thu-<yyyymmdd>-<chu-de>.md` (hoặc nơi dự án quy ước) và tóm tắt lại trong câu trả lời. Viết bằng ngôn ngữ của người dùng. Không bỏ mục; mục không áp dụng thì ghi "không áp dụng — lý do".

```markdown
# Kiểm thử: <chủ đề> — <ngày>

## 0. Phạm vi
- Thay đổi được kiểm: <tệp / tính năng / commit>
- Loại thay đổi: tính năng mới | sửa lỗi | viết lại/migration | tối ưu | khác

## 1. Trạng thái trước (khảo sát)
| Chỉ số | Trước | Sau |
|---|---|---|
| Số test (qua / hỏng / bỏ qua) | | |
| Thời gian T1 | | |
| Thời gian T2 | | |
| Test chập chờn đã biết | | |

## 2. Lệnh đã chạy
| Tầng | Lệnh | Thời gian | Kết quả |
|---|---|---|---|
| T0 | `ruff check .` ; `gitleaks git --staged --redact` | | |
| T1 | `pytest` | | |
| T2 | `pytest -m "slow or e2e or not slow"` | | |

## 3. Test mới / sửa
| Loại | Test | Kiểm điều gì (bằng lời) | Ghi chú |
|---|---|---|---|
| E2E | `tests/e2e/...::...` | luồng F2 trong bản đồ tính năng | dữ liệu phát lại: ... |
| Property | `...::test_khong_nhin_truoc` | "Với mọi chuỗi và điểm cắt, tín hiệu quá khứ không đổi" | 500 ví dụ, derandomize |
| Differential | `...::test_cu_moi_khop` | cũ `abc123` ↔ mới, 40 mẫu thật + 200 ngẫu nhiên | 2 khác biệt đã duyệt |
| Unit hồi quy | `...::test_loi_x` | phản ví dụ thu nhỏ từ property | đỏ trên mã cũ ✔ |

Bất kỳ test nào bị **sửa assertion / skip / xfail / nới ngưỡng**: liệt kê riêng kèm bằng chứng và người duyệt.

## 4. Lỗi tìm được
| # | Lỗi | Tìm bằng | Phản ví dụ tối giản | Đã sửa ở | Test chặn tái phát |
|---|---|---|---|---|---|

## 5. Chập chờn / chậm
- Chập chờn: <test — nguyên nhân — đã sửa / cách ly có duyệt>
- Chậm nhất: <test — thời gian — đã chuyển tầng / thu nhỏ>

## 6. Differential
- Số ca so: … | lệch: … | trong danh sách đã duyệt: … | lệch chưa duyệt: …
- Bảng lệch chưa duyệt (nếu có).

## 7. Bản đồ tính năng — độ phủ E2E
| Tính năng | Có E2E? | Ghi chú |
|---|---|---|

## 8. Chưa được kiểm & rủi ro còn lại  ← không được để trống
- …

## 9. Kết luận
Đạt Definition of Done: CÓ / CHƯA — nếu chưa, còn thiếu mục nào.
```

## Câu trả lời trong khung chat (tóm tắt)
1. Một câu kết luận: đạt hay chưa đạt điều kiện "xong".
2. Số liệu chính (qua/hỏng, thời gian các tầng).
3. Lỗi thật tìm được (nếu có).
4. Phần chưa kiểm và rủi ro.
5. Đường dẫn báo cáo đầy đủ.
