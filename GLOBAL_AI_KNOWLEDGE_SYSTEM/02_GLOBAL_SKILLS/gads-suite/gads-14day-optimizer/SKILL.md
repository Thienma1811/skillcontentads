---
name: gads-14day-optimizer
description: Tối ưu Google Search Ads theo lộ trình 14 ngày cho shop dropship — đọc báo cáo Search terms, đề xuất phủ định/từ khoá mới, quyết định pha bidding (Maximize Clicks → Maximize Conversions → tCPA), scale ngân sách theo CPA hoà vốn. Dùng khi user gửi báo cáo search terms, hỏi "tối ưu camp", "khi nào chuyển smart bidding", "tăng ngân sách", "scale".
---

# Tối ưu 14 ngày

Công cụ: `python -I tools/gadskit.py terms products/<slug> <search_terms.csv>` → `out/terms_review.md` + `out/negatives_to_add.txt`.
Export: *Chiến dịch → Thông tin chi tiết & báo cáo → Cụm từ tìm kiếm (Search terms)* → chọn khoảng ngày → *Tải xuống (Download)* CSV. Cột cần có: Search term, Campaign, Cost, Conversions.

## Mỗi lần user gửi báo cáo

1. Chạy `terms`. Đọc `terms_review.md`:
   - **Phủ định đề xuất**: duyệt từng dòng với user; phần "Kiểm tra xung đột" phải ✅. Dán `negatives_to_add.txt` vào *Từ khoá phủ định* cấp camp (dạng [exact]).
   - **Ứng viên từ khoá mới**: cụm có conversion chưa nằm trong `keywords.json` → thêm `[exact]` vào ad group phù hợp (và vào `research.must_keep` của hồ sơ để lần build sau có).
   - **Pha đề xuất**: tool tính từ tổng conversion & CPA so với `economics.target_cpa`.
2. Hỏi thêm 3 số từ giao diện: **Impr. (Abs. Top) %** của Tier 1, **CPC trung bình**, **Quality Score** từ khoá chính (cột ẩn: *Cột → Điểm chất lượng*).

## Pha (gateway theo dữ liệu, không theo ngày lịch)

| Pha | Điều kiện vào | Bidding | Việc làm |
|---|---|---|---|
| 1 Khởi động | Purchase trên Google Ads < `optimizer.maxconv_at` (15) | Maximize Clicks + trần CPC | Mỗi 12h: Abs. Top % Tier1 <65% → +10% trần (tối đa `bid_guard.max_cpc`); >88% → −8%. Tối: dọn search terms. Xác nhận đơn Shopify = conversion Google Ads (nếu lệch → `/gads-account-audit` mục 1). |
| 2 Máy học | 15–30 conv, thẻ ổn định | Maximize Conversions, **không đặt target 48h** | Không đổi gì khác trong 3–5 ngày. CPC thường tự giảm khi Quality Score lên. |
| 3 Scale | ≥30 conv và CPA ≤ target×1.15 | tCPA = CPA thực tế 7 ngày ±10–15% (hoặc tROAS nếu AOV lệch nhiều giữa gói) | Ngân sách +`scale_step_pct`% (20%) mỗi 48h khi CPA 7 ngày < CPA hoà vốn gói thấp nhất. Dừng tăng nếu CPA tăng 2 lần liên tiếp. Mở Tier2 sang CA/UK/AU. |

Trần CPA tuyệt đối = CPA hoà vốn gói 1 cuốn trong `research.md` (mục Kinh tế đơn vị). Vượt trần 3 ngày liên tiếp → giảm ngân sách 30% và xem lại search terms, không "đợi máy học".

## Dấu hiệu cần dừng & audit thay vì tối ưu

- Shopify có đơn, Google Ads không có conversion → tracking, không phải bid.
- Camp *Limited: thiếu từ khoá liên quan* → phủ định chặn nhầm (`conflicts`).
- CTR Tier 1 < 4% → ad không khớp từ khoá hoặc đang hiển thị cho cụm lạ.
- Chi tiêu tăng, Abs. Top % không tăng → đối thủ tăng bid; xem *Thông tin đấu giá (Auction insights)* trước khi tăng trần.

## Bàn giao

Ngắn gọn: pha hiện tại và lý do (số conv, CPA vs target), danh sách phủ định sẽ thêm, từ khoá mới, 1–3 hành động cụ thể cho 48h tới kèm con số (trần CPC, ngân sách). Không hứa CPC/CPA cụ thể — chỉ nêu ngưỡng cần đạt để sang pha sau.
