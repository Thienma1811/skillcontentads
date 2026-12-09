# Sổ Tay Nhật Ký Chiến Trường Sống: Hành Trình Tiên Phong `0 → 1,000+ Đơn` (`pioneer-field-log-1000-orders.md`)

> **Phiên dẫn đầu (Ẩn danh 100%):** Dữ liệu thực chứng từ **10 ngày đầu tiên** của sản phẩm tiên phong `<REDACTED_PRODUCT_A>` (`<REDACTED_STORE>`): **`1,018+` đơn hàng · `$64,500+` Doanh thu · `+$26,482` Lãi tiền mặt thật** trên hệ thống đa tài khoản (`TK-Primary`, `TK-ExactOverflow`, `TK-NicheTest`).  
> **Tính chất tài liệu:** Đây là **Living Field Log (Nhật Ký Sống)**. Mọi bài học mới phát sinh trong quá trình vận hành dài hạn sẽ được ghi nối tiếp vào cuối file theo khuôn mẫu `[ENTRY-YYYY-MM-DD-XX]` và đồng bộ trực tiếp lên Global Skills + GitHub qua `sync-pioneer-skills.ps1`.

---

## Phần I. Tách Bạch Nguyên Tắc: Thực Chứng Dự Án vs Quy Luật Tổng Quát

| Hạng mục | Case Study Thực Chứng (`<REDACTED_PRODUCT_A>`, 10 ngày) | Quy Luật Tổng Quát Cho Mọi Sản Phẩm Mới |
|---|---|---|
| **Quy mô kiểm chứng** | `1,018+` đơn, `$64,500+` doanh thu, `+$26,482` lãi tiền mặt ròng sau tất cả phí & Ads | Mọi con số CPA/AOV phụ thuộc biên lợi nhuận riêng trong `product.json`, nhưng **cơ chế & thứ tự ưu tiên** giữ nguyên 100% |
| **Kênh tạo lãi lõi** | Google Search (khóa cụm mua thật + đối thủ an toàn) & Standard Shopping | Luôn chốt sạch Search Top 1 + Custom Pixel trước, rồi mở Standard Shopping, sau cùng mới đến Feed-Only PMax |
| **Bẫy tốn tiền lớn nhất** | Ảo giác Pixel lag 3–6h, tự chặn từ khóa bằng Phrase Negative, chạy Video DemandGen / PMax no-feed quá sớm | Không bao giờ ra quyết định cắt/tăng camp dựa trên UI trong ngày hoặc chạy kênh cold-video khi chưa đủ nền Search + Shopping |
| **Kế toán tiền thật** | Đối chiếu 22 điểm pháp y: tách `Organic = $0.00`, trừ đủ phí PayPal/Amex/Affirm/Cross-border, `tax_adjustment`, Refund/CB & hóa đơn NCC | Hệ thống P&L của mọi sản phẩm mới bắt buộc hạch toán theo **Cash-Basis (tiền mặt thực thu - thực chi)**, không dùng doanh thu thô Shopify |

---

## Phần II. 4 Bước Ngoặt Thực Chiến Đắt Giá Nhất (`0 → 1,018+ Đơn`)

### [MILESTONE-01] Khai Mở 4 Mỏ Từ Khóa Bị Bỏ Sót & Lá Chắn USPTO (`Ngày 1–3`)

#### 1. Phát hiện thực chứng (đã ẩn danh)
- Khi chỉ chạy từ khóa tên sản phẩm chuẩn mực, lượng tìm kiếm bị chạm trần sớm. Soi *Search Terms* 10 ngày kết hợp **Ads Transparency** & **SimilarWeb** cho thấy đối thủ đang ăn tiền từ **4 mỏ từ khóa bị bỏ sót**:
  1. Cụm **`<product_term> + amazon`**: khách có sẵn thẻ & ý định mua ngay, đang kiểm tra giá hoặc tìm bản chính hãng.
  2. Tên **Creator / Viral Brand** đang bùng nổ trên mạng xã hội: chuyển đổi cao nhưng bắt buộc tra cứu **USPTO Serial/Registration** trước để không giẫm nhãn hiệu bảo hộ cứng.
  3. Biến thể **bỏ sở hữu cách / bỏ giới từ** (`<creator> <item> <topic>` thay vì `<creator>'s <item> of <topic>`): CPC rẻ hơn vì ít người chạy đúng dạng gõ tắt.
  4. **Thông số vật lý đặc trưng** (`<length_ft>`, `<material_type>`, `<edition_format>`): lọc triệt để khách mua sản phẩm vật lý khỏi tệp tìm tài liệu miễn phí.
- **Bài học `Close Variant` sống còn:** Một cụm biến thể viết nhầm/gần đúng bị nghi đốt tiền khi nhìn dữ liệu **1 ngày**, nhưng khi kiểm toán **`All time`** lại đạt **`CVR 25.21%`** với **`30` chuyển đổi** ở mức **`CPA $13.11`**.
- **Tai nạn tự chặn (`Negative Shield Self-Block`):** Thêm một cụm con của tên sản phẩm vào **Phrase Negative** khiến hệ thống tự bóp hiển thị từ khóa gốc, ép thuật toán dạt sang truy vấn lạ đắt đỏ hơn.

#### 2. Quy luật tổng quát (`-> gads-competitor-trademark-intel`)
1. Chỉ được bid từ khóa đối thủ/creator khi đã kiểm tra **USPTO** và giữ **`0%` tên thương hiệu đối thủ trong RSA Headlines/Descriptions**, tuyệt đối **không dùng `{KeyWord:...}` (DKI)** ở nhóm từ khóa đối thủ.
2. Kỹ thuật **Price & Format Qualification**: đưa thẳng mức giá khởi điểm, gói combo và thông số vật lý (`"Not a flimsy PDF"`) vào RSA để lọc non-buyers ngay trên trang kết quả tìm kiếm.
3. Cấm tuyệt đối dùng **Phrase Negative** cho tập con tên sản phẩm hoặc từ khóa cuối phễu (`review`, `reviews`); chỉ dùng **`[Exact Negative]`** và chạy `gadskit.py conflicts` đạt `0` xung đột trước khi đẩy lên tài khoản.
4. Không bao giờ cắt Close Variant khi mẫu `< 5 clicks` hoặc mới xem `1 ngày` — bắt buộc đối chiếu dữ liệu `All time` và bảng quy đổi UTM trên Google Sheet.

---

### [MILESTONE-02] Lật Tẩy Ảo Giác Pixel Lag & Kiểm Toán Pháp Y 22 Bẫy (`Ngày 4–6`)

#### 1. Phát hiện thực chứng (đã ẩn danh)
- Trong giờ cao điểm, Google Ads UI báo **CPA `$37.83`** (tưởng lỗ nặng!), nhưng khi đối chiếu sổ cái theo đơn hàng thực tế khớp `gclid/utm` thì **CPA thực tế chỉ `$12.61`** — nguyên nhân do độ trễ ghi nhận conversion của Google Ads (`3–6 giờ` trong ngày). Nếu tắt camp theo UI, sẽ chặt nhầm đúng chiến dịch đang sinh lời cao nhất!
- Hệ thống cũ từng mắc dây chuyền sai lệch kế toán ở 5 nhóm chính:
  - **Sai lệch múi giờ & tiền tệ:** 3 tài khoản chạy ở `GMT+8`, `GMT-4`, `GMT-8` và trộn `USD` với `SGD`, khiến số tổng "Today" trên UI bị lệch ngày khi quy về giờ kinh doanh Việt Nam (`GMT+7`).
  - **Thiếu phí Shopify Balance thực tế:** Tính phí phẳng `2.9% + $0.30` làm sót phần chênh cao hơn từ **PayPal, Amex, Affirm (BNPL)** và **phí Cross-border / FX**; đồng thời bỏ sót dòng `tax_adjustment` của kênh Marketplace.
  - **Thiếu Refund / Chargeback & Giá vốn hóa đơn:** Chưa trừ đủ đơn hoàn tiền/tranh chấp và chưa phân trang hết hóa đơn nhà cung cấp (`Link: rel="next"`).
  - **Ảo giác Blended CPA:** Gộp chung đơn **Organic** vào mẫu số tính CPA chung khiến `Paid CPA` bị làm đẹp giả tạo.
  - **ValueTrack & Telegram Outbox:** Sai tham số ValueTrack (thiếu `matchtype`/`device`/`adgroupid` chuẩn) và bắn thông báo đơn hàng 1 pha bị rớt tin khi mạng chập chờn hoặc vượt giới hạn ký tự HTML Telegram.

#### 2. Quy luật tổng quát (`-> gads-forensic-realtime-pnl-bot`)
1. Lắp **Shopify Custom Pixel** chuẩn Checkout Extensibility (`analytics.subscribe('checkout_completed', ...)`), chỉ đặt **`Purchase` làm Primary**, chống F5 đếm đúp bằng `transaction_id`, không để app bên thứ 3 bắn trùng.
2. Đồng bộ Ads qua **GAQL server-side chạy lệch pha 12 phút**, quy đổi từng giờ sang **`GMT+7` (IANA DST-safe)**, chỉ ghi ngày hoàn chỉnh khi đủ cả hai đầu ngày địa phương (`conservationDelta <= $0.01`).
3. Thực hiện **Chốt sổ 2 nhịp (2-Stage Midnight Seal):**
   - **Nhịp 1 (`00:05 GMT+7`):** Khóa tỷ giá FX quy đổi và số đơn/doanh thu thô trong ngày vừa qua.
   - **Nhịp 2 (`06:00 GMT+7`):** Đối chiếu & trừ bù **Invalid Clicks**, cập nhật trạng thái Payout/Fee Shopify Balance thật, Refund/CB và hóa đơn nhà cung cấp có phân trang đầy đủ.
4. Bắt buộc tách 2 chỉ số riêng trên Sheet & Bot: **`Paid CPA`** (`Organic = $0.00` tuyệt đối) vs **`Blended CPA`**, tính **Lãi Ròng Tiền Mặt (`Cash-Basis P&L`)**, và gửi cảnh báo qua **2-Phase Telegram Outbox** (`HTML` chunking an toàn, parity 100% giữa Telegram và Google Sheet `YOUR_SPREADSHEET_ID_PLACEHOLDER`).

---

### [MILESTONE-03] Kiến Trúc Thác Nước 3 Tài Khoản & Vận Hành Giờ Vàng (`Ngày 6–8`)

#### 1. Phát hiện thực chứng (đã ẩn danh)
- Khi cố nhồi nhiều tài khoản cùng bid 1 bộ từ khóa trỏ về 1 domain, luật **Single-Display-URL (Double Serving)** khiến các tài khoản tự đẩy giá sàn đấu giá lên **`$3.50–$4.63/click`** mà tổng hiển thị không tăng.
- Khi tổ chức lại theo **Kiến trúc Thác Nước 3 Tài Khoản (`3-Account Waterfall`)**:
  - `TK-Primary`: Giữ trọn cụm từ khóa lõi đang có lịch sử **`400+ conversions`** làm xương sống máy học.
  - `TK-ExactOverflow`: Đón lưu lượng dư và từ khóa thắng chắc bằng **Exact Cross-Negatives** tách bạch hoàn toàn khỏi `TK-Primary`.
  - `TK-NicheTest`: Chuyên thử nghiệm cụm từ khóa ngách / đối thủ an toàn / thông số mới để không làm nhiễu tín hiệu `TK-Primary`.
- **Quan sát hành vi hệ thống Google Ads:** Sửa **Sitelinks** hiếm khi kích hoạt lại quá trình duyệt dài như sửa **RSA Headlines/Descriptions**; mọi thay đổi cấu trúc/ngân sách lớn chỉ nên thao tác trong cửa sổ ít lưu lượng (**`12:00–16:00 GMT+7`**).

#### 2. Quy luật tổng quát (`-> gads-multi-account-waterfall-scale`)
1. Tuân thủ tuyệt đối **Single-Display-URL Mutual Exclusion**: không bao giờ để 2 tài khoản cùng domain đấu chung từ khóa + quốc gia + khung giờ mà không có lớp **Exact Cross-Negatives** khóa chéo.
2. Không sửa RSA của Ad Group đang mang lịch sử `400+` conversions — khi cần tách nhóm mới, tạo Ad Group/Campaign riêng và dùng **Exact Cross-Negatives** để giữ nguyên di sản máy học của nhóm cũ.
3. **Mở van ngân sách giờ vàng theo múi giờ từng TK:** Tính `Daily Budget` theo giờ địa phương của từng tài khoản (`Spent So Far + Target Hourly Spend * Remaining Local Hours`) thay vì đặt ngân sách mù theo giờ Việt Nam.
4. Mọi từ khóa thử nghiệm mới phải đi qua **Cổng kiểm định `5-Click / 1x tCPA`** trước khi được thăng hạng hoặc mở rộng sang Exact/Phrase ở nhóm chính.

---

### [MILESTONE-04] Thắng Ở Standard Shopping, Bài Học Đốt Tiền Ở DemandGen/PMax Mù (`Ngày 8–10`)

#### 1. Phát hiện thực chứng (đã ẩn danh)
- Thử nghiệm **Video DemandGen** và **PMax no-feed** quá sớm trên tệp lạnh (cold traffic) làm chi phí tăng vọt và CPA vượt ngưỡng hòa vốn vì thuật toán chưa có đủ tín hiệu mua hàng.
- Khi dọn sạch **Google Merchant Center (GMC)** và kích hoạt **Standard Shopping**: sản phẩm chiếm đồng thời **2 mặt tiền trên SERP (Shopping có ảnh + giá bên trên và Search chữ ở dưới)** với mức **CPC Shopping chỉ bằng ~50% Search**!

#### 2. Quy luật tổng quát (`-> gads-shopping-pmax-expansion`)
1. Hoàn tất **GMC Cleanliness Checklist** trước (chính sách giao hàng, hoàn trả, thông tin doanh nghiệp, feed giá/tồn kho khớp 100% trang đích) để triệt tiêu nguy cơ *Misrepresentation*.
2. Chạy **Standard Shopping trước** để chiếm **2-Storefront SERP** ở mức ~50% CPC Search và kiểm chứng SKU/ảnh/tiêu đề nào ra đơn thật.
3. Chỉ mở **Feed-Only / Brand-Excluded PMax** sau khi Standard Shopping tích lũy đủ **`30–50 conversions`** sạch, và luôn loại trừ từ khóa thương hiệu khỏi PMax để không báo cáo ảo đơn Search Brand.

---

## Phần III. Bản Đồ Tổng Hợp 22 Điểm Kiểm Toán Pháp Y Đã Kiểm Chứng

Bảng dưới đây khóa lại **22 điểm kiểm toán pháp y** đã được rút ra từ phiên tiên phong để mọi dự án đàn em không lặp lại sai sót:

| Nhóm | # | Điểm bẫy thực chiến (đã ẩn danh) | Chuẩn xử lý bắt buộc |
|---|---|---|---|
| **Đo lường & Pixel** | 1 | Ảo giác Pixel lag 3–6h (`$37.83` UI vs `$12.61` thật) | Đối chiếu đơn thật khớp UTM trước khi quyết định cắt/giảm camp |
| **Đo lường & Pixel** | 2 | `Purchase` báo *Awaiting conversions* do Shopify Sandbox | Cài Custom Pixel `checkout_completed` với `allow_enhanced_conversions: true` |
| **Đo lường & Pixel** | 3 | Đếm đúp `2x` khi khách F5 hoặc bật trùng app | Khử trùng theo `transaction_id` (RAM + storage) & giữ 1 nguồn Primary |
| **Đo lường & Pixel** | 4 | Smart Bidding tối ưu nhầm vào `Add to Cart` | Chỉ giữ `Purchase` là Primary; toàn bộ phễu trên để Secondary |
| **Đo lường & Pixel** | 5 | ValueTrack thiếu/sai tham số `matchtype`/`device`/`adgroupid` | Chuẩn hóa template tracking URL và parser `landing_site` / `referring_site` |
| **Múi giờ & Tiền tệ** | 6 | Lệch ngày khi gộp 3 TK (`GMT+8`, `GMT-4`, `GMT-8`) | Dịch từng giờ (`segments.hour`) theo IANA DST-safe sang `GMT+7` |
| **Múi giờ & Tiền tệ** | 7 | Ghi đè số thiếu khi chưa đủ `00:00–23:00 GMT+7` | Chỉ ghi ngày khi đủ cả 2 ngày local giao thoa (`computeCompleteGmt7Dates`) |
| **Múi giờ & Tiền tệ** | 8 | Cộng thô đa tiền tệ (`USD` + `SGD`) hoặc hardcode FX | Giữ tiền tệ gốc, quy đổi tập trung 1 ô FX live (`conservationDelta <= $0.01`) |
| **Múi giờ & Tiền tệ** | 9 | Sai số do chỉ lấy số trước nửa đêm | Chốt sổ 2 nhịp: `00:05 GMT+7` (FX) + `06:00 GMT+7` (Invalid Clicks) |
| **Kế toán Cash P&L** | 10 | Tính phí thanh toán phẳng `2.9% + $0.30` | Lấy phí thật Shopify Balance từng cổng (`PayPal`, `Amex`, `Affirm`, Cross-border) |
| **Kế toán Cash P&L** | 11 | Bỏ sót dòng `tax_adjustment` kênh Marketplace | Cộng/trừ đúng `tax_adjustment` từ payout transactions vào P&L |
| **Kế toán Cash P&L** | 12 | Không trừ đủ Refund & Chargeback | Kéo `refunds[]` + `shopify_payments/disputes.json` trừ thẳng vào ngày/đơn |
| **Kế toán Cash P&L** | 13 | Thiếu giá vốn khi hóa đơn NCC vượt 1 trang | Phân trang đầy đủ qua header `Link: rel="next"` + map SKU chính xác |
| **Kế toán Cash P&L** | 14 | Đánh đồng `Paid CPA` và `Blended CPA` | Ép `Organic = $0.00` tuyệt đối, báo cáo tách bạch `Paid CPA` vs `Blended CPA` |
| **Từ khóa & Bidding** | 15 | Cắt nhầm Close Variant qua số liệu 1 ngày | Kiểm chứng `All time` + UTM sheet trước khi chặn (bài học `CVR 25.21%`) |
| **Từ khóa & Bidding** | 16 | Tự chặn từ khóa gốc bằng Phrase Negative | Cấm Phrase trùng tập con tên SP hoặc `review`; dùng `[Exact Negative]` |
| **Từ khóa & Bidding** | 17 | Bỏ trống hoặc đặt quá cao/thấp trần `Max CPC` | Chốt trần `1.2–1.5x` GKP Top High, tinh chỉnh theo nhịp `12–24h` |
| **Từ khóa & Bidding** | 18 | Dùng `% Bid Adjustment` trên `tCPA` tưởng có tác dụng | Smart Bidding bỏ qua `%` (trừ `-100%`); chỉ Manual CPC mới ăn `%` |
| **Đa TK & Kênh mở rộng** | 19 | Tự cắn giá click lên `$3.50–$4.63` khi chung domain | Tuân thủ Single-Display-URL & Exact Cross-Negatives giữa 3 tài khoản |
| **Đa TK & Kênh mở rộng** | 20 | Sửa RSA phá máy học nhóm `400+` conversions | Tách nhóm mới + giữ Sitelinks/giờ sửa `12:00–16:00 GMT+7` + cổng `5-Click` |
| **Đa TK & Kênh mở rộng** | 21 | Đốt tiền ở Video DemandGen / PMax no-feed | Dọn GMC sạch -> Standard Shopping 2-Storefront -> Feed-Only PMax (`30–50` conv) |
| **Vận hành & Cảnh báo** | 22 | Bot Telegram mất tin / lệch số với Google Sheet | Dùng **2-Phase Telegram Outbox** + chung nguồn sổ cái GMT+7 (`15m` refresh) |

---

---

## Phần IV. Bảng Ngưỡng Ra Quyết Định Thực Chiến (`Validated Decision Thresholds`)

Mọi phiên bản đàn em áp dụng trực tiếp các ngưỡng đã được kiểm chứng từ hành trình `1,018+` đơn sau đây (thay vì đoán cảm tính):

| Chỉ số / Cổng kiểm soát | Ngưỡng chuẩn hóa | Hành động khi chạm ngưỡng |
|---|---|---|
| **Kiểm định từ khóa mới (`5-Click / 1x tCPA Gate`)** | `>= 5 clicks` hoặc chi tiêu `>= 1x tCPA` mục tiêu chưa có tín hiệu tốt | Giữ lại để tích lũy nếu chưa đủ mẫu; chỉ quyết định cắt/giảm sau khi qua cổng + đối chiếu `All time` |
| **Cửa sổ thao tác cấu trúc / ngân sách lớn** | `12:00–16:00 GMT+7` (khung ít traffic Mỹ/Âu nhất) | Chỉ chỉnh sửa chiến dịch, tách nhóm hoặc nâng trần lớn trong khung giờ này để tránh nhiễu phiên cao điểm |
| **Ngưỡng bảo toàn máy học Ad Group gốc** | `>= 400 conversions` lịch sử | Tuyệt đối không sửa RSA/cấu trúc trực tiếp trên nhóm lõi; tách Ad Group mới + khóa **Exact Cross-Negatives** |
| **Điều kiện mở Feed-Only / Brand-Excluded PMax** | `30–50 conversions` sạch từ Standard Shopping | Chỉ mở rộng sang PMax sau khi GMC xanh sạch và Standard Shopping đạt đủ `30–50` đơn xác thực |
| **Sai số bảo toàn sổ cái Ads (`GAQL` vs UI)** | `conservationDelta <= $0.01` | Đạt chuẩn mới cho phép đóng sổ ngày `GMT+7`; vượt ngưỡng phải cảnh báo và giữ trạng thái chờ đồng bộ |
| **Lịch chốt sổ P&L tiền thật 2 nhịp** | `00:05 GMT+7` (FX) & `06:00 GMT+7` (Invalid Clicks) | Khóa tạm lúc `00:05` và chốt cứng sau `06:00` để không lệch hoàn tiền, Invalid Clicks & phí Shopify Balance |
| **Độ tươi nguồn GAQL ưu tiên** | `<= 90 phút` | Dùng trực tiếp `source=GAQL` (Zero-Touch Ads); chỉ fallback Chrome CDP Read-Only nếu quá `90 phút` |

---

## Phần V. Quy Tắc & Khuôn Mẫu Ghi Nối Tiếp (`Living Field Log Append Template`)

> **Quy tắc bắt buộc cho Phiên Tiên Phong khi ghi thêm mục mới:**
> 1. **Ẩn danh 100%:** Tuyệt đối không ghi tên miền thật, tên sản phẩm thật, CID 10 số, Google Sheet ID 44 ký tự (chỉ dùng `YOUR_SPREADSHEET_ID_PLACEHOLDER`), API Key, Bot Token, hay tham số `euid=`/`__u=`/`ocid=`.
> 2. **Gắn đúng Skill chịu tác động:** Mỗi entry mới phải chỉ rõ cần sửa skill nào trong `02_GLOBAL_SKILLS/gads-pioneer-playbook/` (hoặc tạo skill mới).
> 3. **Đồng bộ ngay sau khi ghi:** Chạy `scripts/sync-pioneer-skills.ps1 -Apply -CommitAndPush -Message "chore(pioneer): ..."` để khóa an toàn (`secret-scan` + `verify`) và đẩy lên GitHub.

### Khuôn Mẫu Copy-Paste Cho Các Phát Hiện Mới

```markdown
### [ENTRY-YYYY-MM-DD-01] <Tiêu đề ngắn gọn phát hiện mới (ẩn danh 100%)>
- **Bối cảnh & Triệu chứng:** <Hiện tượng quan sát được trên Ads / GMC / Shopify / Sheet / Bot; ghi số liệu đã ẩn danh hóa định danh>
- **Nguyên nhân gốc rễ (Root Cause):** <Cơ chế thật của Google Ads / Pixel / Kế toán gây ra vấn đề>
- **Phát hiện / Công thức mới (Generalizable Rule):** <Quy luật áp dụng chung cho mọi sản phẩm mới, điều kiện kích hoạt & ngưỡng số liệu>
- **Skill được cập nhật:** `gads-pioneer-playbook/<ten-skill>/SKILL.md` (và/hoặc `references/<ten-file>.md`)
- **Trạng thái kiểm định:** Đã kiểm tra `secret-scan.ps1` + `sync-pioneer-skills.ps1 -Apply -CommitAndPush` (`Commit: <SHA>`)
```

---

## Phần VI. Nhật Ký Nối Tiếp Từ Phiên Tiên Phong (`Appended Entries`)

*(Các phát hiện mới sau ngày 2026-12-10 sẽ được nối tiếp trực tiếp bên dưới dòng này theo đúng khuôn mẫu `[ENTRY-YYYY-MM-DD-XX]` ở Phần V.)*
