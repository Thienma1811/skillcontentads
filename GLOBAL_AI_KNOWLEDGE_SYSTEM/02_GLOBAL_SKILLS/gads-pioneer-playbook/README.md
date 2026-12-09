# Google Ads Pioneer Playbook (`gads-pioneer-playbook`)

> **Nguồn đúc kết:** Chuỗi thực chiến `0 -> 1,018+ đơn · $64,500+ Doanh thu · +$26,482 Lãi tiền mặt thật` trong 10 ngày đầu tiên (đã ẩn danh hóa 100%), kết hợp kiểm toán pháp y 22 bẫy vận hành và kiến trúc kế toán tiền thật.  
> **Vai trò:** Đây là **Bộ 4 Kỹ Năng Tiên Phong (`gads-pioneer-playbook`)** nâng cấp toàn diện **Bộ 5 Kỹ Năng Cơ Bản (`gads-suite`)** — từ mức *chạy được Google Search cơ bản* lên *chiếm lĩnh thị trường, scale đa tài khoản không tự cắn, mở rộng Shopping/PMax đúng nhịp và khóa sổ lãi tiền mặt theo từng phút*.

---

## 1. Thành Phần Bộ 4 Kỹ Năng Tiên Phong

| # | Tên Skill | Đường dẫn | Năng lực cốt lõi & Điểm khác biệt |
|---:|---|---|---|
| 1 | `gads-competitor-trademark-intel` | `gads-competitor-trademark-intel/SKILL.md` | Soi Ads Transparency & SimilarWeb, đấu giá an toàn từ khóa đối thủ theo USPTO (`0%` trademark trong RSA/DKI), khai thác **4 mỏ từ khóa bị bỏ sót** (`+amazon`, creator viral brands, bỏ sở hữu cách/giới từ, thông số vật lý), kiểm toán lá chắn phủ định chống tự chặn |
| 2 | `gads-multi-account-waterfall-scale` | `gads-multi-account-waterfall-scale/SKILL.md` | Kiến trúc **Thác Nước 3 Tài Khoản** (luật Single-Display-URL), tách Ad Group dùng **Exact Cross-Negatives** kế thừa `400+` conv learning, phân biệt Sitelinks vs sửa RSA gây duyệt lại, mở van ngân sách giờ vàng theo múi giờ từng TK, cửa sổ sửa off-peak `12:00–16:00 GMT+7`, cổng kiểm định `5-Click / 1x tCPA` |
| 3 | `gads-shopping-pmax-expansion` | `gads-shopping-pmax-expansion/SKILL.md` | Phòng chống GMC Misrepresentation, quy tắc **2 mặt tiền SERP (Shopping + Search)** ở mức `~50% CPC`, giải mã vì sao Video DemandGen & PMax no-feed đốt tiền trên cold traffic, trình tự Standard Shopping trước rồi nâng lên Feed-Only / Brand-Excluded PMax sau `30–50` Shopping conversions |
| 4 | `gads-forensic-realtime-pnl-bot` | `gads-forensic-realtime-pnl-bot/SKILL.md` | Kiểm toán pháp y **22 bẫy số liệu**, lật tẩy ảo giác **Pixel lag 3–6h** (`$37.83` UI vs `$12.61` thực tế), đồng bộ GAQL `12m` IANA DST-safe `GMT+7`, chốt sổ 2 nhịp (`00:05 FX + 06:00 Invalid Clicks`), phí Shopify Balance thật (`PayPal/Amex/Affirm/Cross-border`), `tax_adjustment`, Refund/CB, hóa đơn NCC phân trang, Paid vs Blended CPA & Outbox Telegram 2 pha |

---

## 2. Bản Đồ Phối Hợp Nhịp Nhàng: `gads-suite` (5 Cơ Bản) + `gads-pioneer-playbook` (4 Tiên Phong)

Mọi sản phẩm dropship mới đi qua đúng **5 Giai Đoạn** sau — mỗi giai đoạn khóa chặt đầu vào/đầu ra giữa hai bộ kỹ năng:

| Giai đoạn | Mục tiêu chiến thuật | Bộ 5 Cơ Bản (`gads-suite`) | Bộ 4 Tiên Phong (`gads-pioneer-playbook`) | Cổng chuyển giai đoạn (Gate) |
|---|---|---|---|---|
| **Giai đoạn 0**<br>*Khám đối thủ & Săn từ khóa* | Khai thác toàn bộ nhu cầu thật, tránh bỏ sót mỏ từ khóa và tránh vi phạm nhãn hiệu | `gads-keyword-research`<br>(`gadskit.py research`, `conflicts`) | `gads-competitor-trademark-intel`<br>(Ads Transparency, USPTO, 4 Keyword Mines, Negative Shield Audit) | Có bảng phân tầng `Tier 1 / Tier 2 / Competitor / Negative`, `0` xung đột phủ định, `0` vi phạm Trademark |
| **Giai đoạn 1**<br>*Dựng Camp & Đo lường Tiền thật* | Lên camp sạch (`Paused`), gắn Custom Pixel chính xác và chốt hệ thống P&L tiền mặt ngay từ đơn #1 | `gads-campaign-builder`<br>`gads-account-audit`<br>`gads-guardian-script` | `gads-forensic-realtime-pnl-bot`<br>(Custom Pixel `Purchase` Primary, GAQL 12m GMT+7, Shopify Fees + Invoice Cost, Telegram Bot) | Pixel khớp 100% đơn Shopify, `Paid CPA` tách rạch ròi `Organic = $0.00`, `conservationDelta <= $0.01` |
| **Giai đoạn 2**<br>*Scale Tam giác 3 TK & Giờ vàng* | Giữ Top 1 từ khóa gốc và scale ngân sách qua 3 tài khoản mà không tự đấu giá lẫn nhau | `gads-14day-optimizer`<br>(`Max Clicks -> Max Conv -> tCPA`) | `gads-multi-account-waterfall-scale`<br>(3-Account Waterfall, Exact Cross-Negatives, Golden-Hour Unthrottling, 5-Click Gate) | Không vi phạm Single-Display-URL, không tự cắn CPC, sửa đổi chỉ thực hiện trong `12:00–16:00 GMT+7` |
| **Giai đoạn 3**<br>*Mở rộng Standard Shopping & PMax* | Chiếm 2 vị trí đồng thời trên SERP (Shopping ảnh + Search chữ) với CPC rẻ hơn Search ~50% | `gads-campaign-builder`<br>`gads-guardian-script` | `gads-shopping-pmax-expansion`<br>(GMC Cleanliness, Standard Shopping First, Brand-Excluded PMax) | GMC xanh `0` lỗi Misrepresentation; đạt `30–50` Shopping conv trước khi mở Feed-Only PMax |
| **Giai đoạn 4**<br>*Kiểm toán Pháp y & Bồi đắp Tri thức* | Soi 22 bẫy rò rỉ tiền mặt mỗi tuần và cập nhật bài học mới ngược lại vào kho Global Skills | `gads-account-audit`<br>`gads-14day-optimizer` | `gads-forensic-realtime-pnl-bot`<br>+ `pioneer-field-log-1000-orders.md`<br>+ `sync-pioneer-skills.ps1` | Đóng sổ 2 nhịp `00:05 + 06:00`, ghi entry mới vào Field Log và chạy `sync-pioneer-skills.ps1` đẩy GitHub |

---

## 3. Ranh Giới Vai Trò & Nguyên Tắc Bất Biến

1. **`gads-suite` giữ khung công cụ nền; `gads-pioneer-playbook` giữ chiến thuật thắng tiền thật:**
   - Dùng `gadskit.py` (`research`, `conflicts`, `build`, `guardian`, `terms`) trong `gads-suite` để xử lý CSV/Editor chuẩn xác.
   - Dùng `gads-pioneer-playbook` để quyết định **chiến lược đấu giá, chống tự chặn, kiến trúc đa tài khoản, điều phối giờ vàng, lộ trình Shopping/PMax và kế toán tiền mặt thực tế**.
2. **Không bao giờ cắt camp theo ảo giác UI trong ngày:**
   - Mọi quyết định tắt/hạ bid trong giờ cao điểm bắt buộc phải đối chiếu qua `gads-forensic-realtime-pnl-bot` (do độ trễ conversion `3–6h`) và lịch sử `All time` trước khi phủ định Close Variant.
3. **Bảo toàn lịch sử máy học (`400+` conversions) khi mở rộng:**
   - Khi mở rộng sang tài khoản phụ hoặc nhóm Exact mới, dùng **Exact Cross-Negatives** thay vì sửa nát RSA của Ad Group đang thắng; mọi chỉnh sửa cấu trúc chỉ làm trong cửa sổ `12:00–16:00 GMT+7`.
4. **Cập nhật 100% ở trạng thái an toàn trước khi đẩy Live:**
   - File `editor_import.csv` luôn xuất ở trạng thái `Paused`; mọi Google Ads Script luôn mặc định `DRY_RUN = true` khi kiểm tra lần đầu.

---

## 4. Luồng Chạy Nhanh Cho Sản Phẩm Mới (Quickstart)

```text
[1] Khởi tạo hồ sơ: copy products/_template/product.json -> products/<slug>/product.json
        │
        ▼
[2] Giai đoạn 0: /gads-competitor-trademark-intel  +  /gads-keyword-research
        │  (Quét Ads Transparency, USPTO, 4 mỏ từ khóa, kiểm tra conflicts = 0)
        ▼
[3] Giai đoạn 1: /gads-campaign-builder + /gads-account-audit + /gads-forensic-realtime-pnl-bot
        │  (Xuất editor_import.csv Paused + lắp Custom Pixel + GAQL + Cash P&L Bot)
        ▼
[4] Giai đoạn 2: /gads-14day-optimizer + /gads-multi-account-waterfall-scale
        │  (Mở van giờ vàng theo múi giờ TK, tách Exact Cross-Negatives, test 5-Click Gate)
        ▼
[5] Giai đoạn 3: /gads-shopping-pmax-expansion
        │  (GMC sạch -> Standard Shopping 2-Storefront -> Feed-Only PMax sau 30-50 conv)
        ▼
[6] Giai đoạn 4: Ghi bồi vào 04_KNOWLEDGE_BASE/pioneer-field-log-1000-orders.md
                 Chạy scripts/sync-pioneer-skills.ps1 -Apply -CommitAndPush
```

---

## 5. Ma Trận Kích Hoạt Nhanh Theo Triệu Chứng Thực Tế

| Triệu chứng đang gặp trên chiến dịch | Skill xử lý chính | Hành động tức thì |
|---|---|---|
| Traffic Search bị trần, thiếu từ khóa chuyển đổi cao | `gads-competitor-trademark-intel` | Khai thác 4 mỏ từ khóa (`+amazon`, creator brand, bỏ giới từ, thông số vật lý) + kiểm tra USPTO |
| CPC bị đẩy cao khi mở nhiều tài khoản chung domain | `gads-multi-account-waterfall-scale` | Thiết lập Single-Display-URL & Exact Cross-Negatives, không sửa RSA nhóm `400+` conv |
| Google Ads UI báo CPA vọt `$30+` trong giờ cao điểm | `gads-forensic-realtime-pnl-bot` | Kiểm tra Pixel lag 3–6h + đối chiếu bảng UTM/GAQL `GMT+7` trước khi đụng vào bid |
| Muốn nhân đôi diện tích hiển thị SERP & giảm CPC | `gads-shopping-pmax-expansion` | Dọn GMC sạch 100%, chạy Standard Shopping trước rồi mới mở Feed-Only PMax |

---

## 6. Đồng Bộ & Nâng Cấp Liên Tục Từ Phiên Tiên Phong

Bộ `gads-pioneer-playbook` được nuôi sống trực tiếp từ phiên tiên phong dẫn đầu thông qua:
- **Sổ tay thực chiến sống:** [pioneer-field-log-1000-orders.md](../../04_KNOWLEDGE_BASE/pioneer-field-log-1000-orders.md)
- **SOP vận hành cập nhật liên tục:** [continuous-pioneer-skill-sync.md](../../03_WORKFLOWS_SOP/continuous-pioneer-skill-sync.md)
- **Script kiểm định & đồng bộ an toàn (PowerShell 5.1):** [sync-pioneer-skills.ps1](../../scripts/sync-pioneer-skills.ps1)

```powershell
# Kiểm tra trước (DryRun mặc định — không ghi file, tự quét secret + YAML frontmatter)
powershell -NoProfile -ExecutionPolicy Bypass -File ".\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\sync-pioneer-skills.ps1"

# Áp dụng vào ~\.gemini\config\skills\ và đẩy lên GitHub sau khi vượt qua verify + secret-scan
powershell -NoProfile -ExecutionPolicy Bypass -File ".\GLOBAL_AI_KNOWLEDGE_SYSTEM\scripts\sync-pioneer-skills.ps1" -Apply -CommitAndPush -Message "chore(pioneer): update playbook from live field insight"
```
