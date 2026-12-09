# Quy Chuẩn Kỹ Thuật GMC, Standard Shopping & Hàng Rào PMax

Tài liệu tham chiếu thực chiến chuyên sâu cho skill `gads-shopping-pmax-expansion`. Toàn bộ quy chuẩn dưới đây được thiết kế thành **quy trình tổng quát cho mọi sản phẩm eCommerce / Dropshipping mới** tại thị trường Mỹ (và Tier-1 English), tách bạch hoàn toàn khỏi thông tin nhạy cảm hay định danh tài khoản thật.

---

## Phần A — Checklist Dựng Google Merchant Center (GMC) Sạch Chuẩn Mỹ Chống Khóa `Misrepresentation`

Bot kiểm duyệt GMC của Google đối chiếu chéo đồng thời **Storefront HTML**, **Checkout Flow**, **Policy Pages** và **Business Information**. Chỉ một sai lệch nhỏ giữa nội dung hiển thị cho người mua và thông số khai báo trong GMC đều có thể dẫn đến tạm ngưng tài khoản vì lỗi `Misrepresentation`.

### A1. 5 Thông Tin Bắt Buộc Đồng Bộ 100% (Footer + Contact Page + Checkout + GMC)

| # | Hạng mục kiểm tra | Chuẩn bắt buộc (US / Tier-1) | Sai lầm phổ biến gây gậy `Misrepresentation` |
|---|---|---|---|
| 1 | **Địa chỉ kinh doanh thật** | Hiển thị đầy đủ ở Footer, trang Contact Us, Terms/Privacy và khớp từng ký tự với phần Business Information trong GMC. | Dùng địa chỉ ảo trùng hàng loạt store khác, thiếu số Suite/Unit hoặc sai mã ZIP. |
| 2 | **Số điện thoại Mỹ hoạt động** | Format chuẩn US `+1 (XXX) XXX-XXXX`, có khả năng nhận cuộc gọi/SMS và trùng khớp với số đã xác minh trên GMC. | Dùng số ngoài vùng bán hàng, số chết hoặc số giả dạng `000-0000`. |
| 3 | **Email cùng domain cửa hàng** | Dạng `support@your-store-domain.com`, có hộp thư nhận phản hồi thật. | Để email miễn phí (`@gmail.com`, `@yahoo.com`) hoặc domain email khác domain website. |
| 4 | **Chính sách Shipping & Return** | Ghi rõ Handling Time (VD: `1–2 business days`), Transit Time (VD: `4–7 business days`), biểu phí ship theo từng mức đơn, thời hạn đổi trả (`30 days`), điều kiện hoàn tiền và địa chỉ nhận hàng trả về. | Policy ghi "Free Shipping" nhưng Checkout thu `$4.99`, hoặc số ngày giao hàng trên site lệch với bảng Shipping trong GMC. |
| 5 | **Checkout & Cổng thanh toán** | Khách xem được tổng giá cuối (gồm thuế + ship) trước khi bấm thanh toán; icon phương thức thanh toán ở Footer khớp cổng thanh toán hoạt động thật. | Treo logo Visa/PayPal/Amex ở Footer nhưng tắt ở Checkout, hoặc ẩn phí phát sinh tới bước cuối. |

### A2. Quy Trình Quét Sạch "Cờ Đỏ" Trước Khi Gửi Xét Duyệt GMC

Thực hiện đủ 6 bước rà soát trước khi nối Feed hoặc bấm Request Review:

1. **Tắt đồng hồ đếm ngược giả (Fake Urgency)**: Xóa mọi countdown timer tự reset về mốc cũ khi tải lại trang (F5).
2. **Xóa popup đơn hàng ảo (Fake Social Proof)**: Gỡ sạch các widget thông báo giả kiểu *"Customer in Texas just purchased 2 mins ago"*.
3. **Loại bỏ từ ngữ phóng đại / mạo danh**: Xóa sạch chữ `"Official"`, `"Official Store"`, `"Authorized Dealer"`, `"#1 Best"`, `"Guaranteed Cure"` nếu không có quyền sở hữu nhãn hiệu hợp pháp.
4. **Kiểm tra trạng thái sản phẩm & tồn kho**: Không để quá nhiều SKU `Out of Stock` trên trang chủ; giá và tình trạng còn hàng trên trang sản phẩm phải khớp `100%` với Feed tại thời điểm bot quét.
5. **Kiểm tra 100% liên kết Footer & Menu**: Đảm bảo `0` link hỏng (`404`), mọi trang chính sách (Privacy Policy, Terms of Service, Shipping Policy, Refund Policy, Contact Us) đều truy cập được bằng 1 click từ Footer.
6. **Bật Automatic Item Updates trong GMC**: Kích hoạt tự động đồng bộ `Price` và `Availability` dựa trên dữ liệu có cấu trúc (JSON-LD Schema) của trang sản phẩm để tránh lệch giá tạm thời khi chạy khuyến mãi.

---

## Phần B — Cấu Trúc Product Feed: SKU Đơn + Combo Bundle (`.tsv` / Content API)

Mục tiêu kép của Product Feed là **vượt qua kiểm duyệt sạch sẽ** và **tối ưu hóa giá trị đơn hàng (AOV) ngay trên dải Shopping Carousel**.

### B1. Bảng Chuẩn Hóa Trường Dữ Liệu Feed Google Shopping

| Trường Feed | Quy chuẩn kỹ thuật tối ưu | Ghi chú triển khai thực chiến |
|---|---|---|
| `id` | Mã định danh duy nhất, bất biến suốt vòng đời SKU. | Không thay đổi `id` sau khi đã chạy quảng cáo để giữ nguyên lịch sử điểm chất lượng và dữ liệu máy học của sản phẩm. |
| `item_group_id` | Gom các biến thể màu sắc/kích thước của cùng 1 mẫu sản phẩm. | **Tách `item_group_id` riêng cho SKU Combo/Bundle** để Google có thể hiển thị thẻ Bundle song song với thẻ SKU đơn. |
| `title` | Tối đa `150` ký tự (`70` ký tự đầu tiên quyết định khả năng khớp truy vấn và hiển thị). | Công thức: `[Core Product Noun] + [Physical Specs / Material / Capacity] + [Color / Pack Size] + [Primary Use Case]`. |
| `description` | `500–1,500` ký tự, mô tả trung thực thông số vật lý và bộ phụ kiện trong hộp. | Tránh nhồi nhét danh sách từ khóa; viết rõ kích thước, chất liệu, số lượng chi tiết đi kèm. |
| `price` / `sale_price` | Định dạng `<số> USD`, khớp từng cent với JSON-LD và giá hiển thị Checkout. | Nếu dùng giá gạch (`Compare-at price`), đưa giá gốc vào `price` và giá bán thật vào `sale_price`. |
| `image_link` | Ảnh sản phẩm thực tế sắc nét trên nền sạch (khuyến nghị `>= 1000x1000px`). | Cấm tuyệt đối chèn chữ khuyến mãi (`50% OFF`), badge `Best Seller` hoặc watermark đè lên ảnh chính. |
| `additional_image_link` | Tối đa `10` ảnh phụ qua URL sạch thuộc domain chính. | Bắt buộc có **ảnh trải mở sản phẩm thực tế**, ảnh cận chất liệu và ảnh đặt trong bối cảnh sử dụng thật. |
| `google_product_category` | Chọn nhánh taxonomy chi tiết nhất theo bảng phân loại chuẩn Google. | Giúp hệ thống phân loại đúng ngữ cảnh truy vấn mua hàng ngay từ ngày đầu. |
| `custom_label_0` | Phân nhóm theo **biên lợi nhuận & chiến lược đấu thầu**. | Gắn đúng 3 giá trị chuẩn: `bundle_high_aov`, `hero_margin`, `accessory`. |
| `custom_label_1` | Phân nhóm theo dải giá bán hoặc chu kỳ kiểm thử. | Ví dụ: `tier_under_40`, `tier_40_80`, `tier_over_80`. |

### B2. Chiến Lược Đưa Gói Combo 2–3 Sản Phẩm Thành SKU Độc Lập Trong Feed

Không chỉ đẩy SKU lẻ `1 chiếc` lên Shopping rồi hy vọng upsell sau Checkout. Hãy tạo thêm các biến thể/sản phẩm Combo thực sự trong store và đưa vào Feed:

```text
Ví dụ cấu trúc Feed tách tầng (ẩn danh hóa):
- SKU đơn:   PRD-CORE-BLK-1PK   | item_group_id: GRP-CORE-1PK   | custom_label_0: hero_margin      | price: 39.99 USD
- SKU đôi:   PRD-CORE-DUO-2PK   | item_group_id: GRP-CORE-2PK   | custom_label_0: bundle_high_aov  | price: 69.99 USD
- SKU bộ 3:  PRD-CORE-TRIO-3PK  | item_group_id: GRP-CORE-3PK   | custom_label_0: bundle_high_aov  | price: 94.99 USD
- Phụ kiện:  PRD-ACC-CASE-01    | item_group_id: GRP-ACC-01     | custom_label_0: accessory        | price: 14.99 USD
```

- **Tác động trực tiếp lên lợi nhuận**: Ảnh chụp `2–3` sản phẩm xếp gọn cùng hộp kèm nhãn giá tiết kiệm giúp kéo thẳng AOV lên `1.7x–2.4x` ngay từ cú click đầu tiên, trong khi CPC Shopping chỉ nhỉnh hơn SKU đơn một chút.

---

## Phần C — SOP Triển Khai `Standard Shopping` (Mũi Tiên Phong Trước PMax)

### C1. Cấu Trúc Chiến Dịch & Phân Tầng Thầu Ban Đầu

| Thành phần | Thiết lập chuẩn giai đoạn tích lũy `30–50` đơn đầu | Lý do kỹ thuật |
|---|---|---|
| **Campaign Type** | `Standard Shopping` (1 Campaign lõi cho thị trường US) | Giữ `100%` chi tiêu ở mặt tiền Shopping/Search, gom đủ dữ liệu chuyển đổi vào 1 nguồn. |
| **Networks** | Chỉ bật `Google Search Network` (cân nhắc tắt `Search Partners` 7 ngày đầu) | Đảm bảo lưu lượng truy cập tinh khiết nhất trên SERP chính của Google Mỹ. |
| **Location Option** | `United States` -> `Presence: People in or regularly in your included locations` | Chặn traffic tò mò từ các quốc gia ngoài vùng giao hàng. |
| **Bidding Strategy** | `Manual CPC` (tắt Enhanced CPC) hoặc `Maximize Clicks` có trần Max CPC | Khóa cứng chi phí click ở vùng **`$0.80–$1.50`** (~50% CPC Search chữ), tránh thuật toán đẩy bid vọt lên khi mới chạy. |
| **Product Groups** | Chia 3 nhánh theo `custom_label_0`: `bundle_high_aov` > `hero_margin` > `accessory` | Dồn ngân sách cho SKU biên lãi cao và AOV lớn; hạ thấp hoặc loại trừ `accessory` giá rẻ. |

### C2. Quy Trình Đồng Bộ Phủ Định 2 Chiều & Kiểm Chứng Dual-SERP

1. **Ngày 0 — Đắp bộ Phủ định Sạch từ Search**: Xuất toàn bộ danh sách từ khóa phủ định đã tích lũy bên chiến dịch Search (những cụm từ chứa ý định miễn phí, tự làm, sửa chữa, đồ cũ, tài liệu PDF, đối thủ sai phân khúc) đưa vào **Shared Negative Keyword List** áp thẳng cho chiến dịch `Standard Shopping`.
2. **Mỗi 24–48 giờ — Tỉa Search Terms trên Standard Shopping**: Vì Standard Shopping hiển thị `100%` truy vấn thực tế, đọc kỹ báo cáo *Search terms* hằng ngày để phủ định sớm các cụm từ rộng không mang ý định mua.
3. **Kiểm tra Dual-SERP Dominance**: Dùng *Ad Preview and Diagnosis* (không tự search và bấm quảng cáo thật) trên các từ khóa chủ lực để xác nhận cùng 1 domain đang hiện diện đồng thời ở **Shopping Carousel trên đỉnh trang** và **Search Text bên dưới**.

---

## Phần D — Kiến Trúc `PMax` Có Hàng Rào Thép & Giao Thức Giám Sát 72 Giờ

### D1. Bảng So Sánh `Feed-Only PMax` vs `Full-Asset PMax`

| Tiêu chí | `Feed-Only PMax` (Khuyên dùng khi mới mở PMax) | `Full-Asset PMax` (Chỉ mở khi cần Visual Discovery) |
|---|---|---|
| **Cấu hình Asset Group** | Nối GMC Feed; **không nạp** video, banner ảnh, logo bổ sung hay text asset phụ. | Có đủ GMC Feed + Video dọc/ngang + Ảnh lifestyle + Headlines/Descriptions. |
| **Kênh phân phối thực tế** | Ép thuật toán tập trung đại đa số ngân sách vào **Google Shopping** và Dynamic Retargeting sạch. | Mở rộng ra YouTube In-Stream/Shorts, Discover, Gmail, Display + Shopping. |
| **Rủi ro đốt tiền inventory rác** | Rất thấp (hạn chế tối đa Display/YouTube giải trí). | Cao nếu thiếu `Placement Exclusions` và `Brand Exclusions`. |
| **Điều kiện kích hoạt** | `Standard Shopping` đã có **`30–50` chuyển đổi thật**. | Đã ổn định ở `Feed-Only PMax` và có Video/Ảnh sản phẩm chất lượng cao. |

### D2. Bốn Chốt An Toàn Bắt Buộc Khi Bật PMax (`$40–$60/ngày` Trên Tài Khoản Tách Riêng)

1. **Chốt 1 — `Brand Exclusions` & Bảo vệ `[Exact Match]` bên Search**:
   - Thêm danh sách tên thương hiệu/domain cửa hàng vào mục **Brand Exclusions** của chiến dịch PMax.
   - Giữ toàn bộ từ khóa sinh lời chủ lực của chiến dịch Search ở dạng **`[Exact Match]`**: khi người dùng gõ khớp chính xác hoàn toàn, hệ thống đấu giá của Google luôn ưu tiên Search trước PMax, triệt tiêu tình trạng PMax cướp đơn sẵn có.
2. **Chốt 2 — `Account-Level Placement Exclusions`**:
   - Mở *Tools & Settings -> Content Suitability -> Placement Exclusions* ở cấp tài khoản.
   - Chặn toàn bộ danh mục **Mobile Apps & Games** (tất cả nhóm app trên Apple App Store và Google Play) để cắt đứt 100% click nhầm từ game/ứng dụng di động.
3. **Chốt 3 — `Final URL Expansion = OFF`**:
   - Trong *Campaign Settings -> Asset optimization / Final URL expansion*, tắt hoàn toàn (**OFF — Only send traffic to the URLs you've provided**).
   - Cấm thuật toán tự động chuyển hướng người dùng sang trang Blog, About Us, Contact hay Shipping Policy có tỷ lệ chốt đơn gần bằng `0`.
4. **Chốt 4 — Nạp Mồi `Search Themes` + `Customer Match`**:
   - Nạp danh sách khách đã mua hàng thật từ Shopify (`Customer Match` đã hash chuẩn) làm **Audience Signal** để thuật toán nhận diện chân dung người mua ngay lập tức.
   - Điền tối đa `25` **`Search Themes`** tập trung vào từ khóa sản phẩm lõi và tệp từ khóa đối thủ viral đã kiểm chứng có đơn bên Search.

### D3. Postmortem: Vì Sao Video / Demand Gen Lạnh & No-Feed PMax Đốt Tiền `0` Đơn?

- **Thiếu bộ lọc giá & hình dáng trước khi click**: Quảng cáo video giải trí trên YouTube/Discover không ép người dùng đối chiếu giá như thẻ Shopping; tỷ lệ click tò mò rất cao nhưng ý định mua tức thì rất thấp.
- **Thuật toán tối ưu sai hướng khi thiếu tín hiệu chuyển đổi**: Không có GMC Feed và chưa đủ lịch sử đơn hàng, máy học tự động tìm nơi có giá click/view rẻ nhất (`<$0.20`) ở inventory giải trí để tiêu hết ngân sách ngày -> đốt ngân sách liên tục với `0` đơn hàng.
- **Quy tắc an toàn cho Demand Gen**: Chỉ thử nghiệm lại khi đã có nguồn khách ấm lớn (`Warm Retargeting`: khách đã Add-to-Cart / View Product) và **bắt buộc gắn kèm GMC Product Feed**.

### D4. Ma Trận Giám Sát 72 Giờ Đầu Sau Khi Bật PMax

Đánh giá bắt buộc ở mốc `24h`, `48h`, `72h` dựa trên **Tổng Đơn Toàn Shop (`Search + Shopping + PMax`)** chứ không nhìn ROAS riêng lẻ của PMax:

| Chỉ số kiểm tra chéo | Trạng thái Đạt (Giữ & scale chậm) | Trạng thái Báo động (Can thiệp ngay) | Hành động xử lý tức thì |
|---|---|---|---|
| **Tổng đơn toàn shop** | Tăng ròng rõ rệt so với baseline trước khi mở PMax. | Đi ngang hoặc giảm dù giao diện PMax báo nhiều chuyển đổi. | Kiểm tra *Insights -> Search terms* của PMax; bổ sung Negative Keywords cấp tài khoản cho PMax để chặn ăn trùng Search. |
| **Search Impression Share** | Biến động bình thường trong khoảng `+-10%`. | **Tụt trên `20%`** sau khi PMax bắt đầu tiêu tiền. | Kiểm tra lại từ khóa `[Exact Match]` bên Search, siết `Brand Exclusions`, giảm 50% ngân sách PMax hoặc chuyển về `Feed-Only PMax`. |
| **Chi tiêu ngoài Shopping** | `< 15–20%` tổng chi PMax (hoặc ~`0%` với Feed-Only). | `> 40%` ngân sách chảy sang Display/Video nhưng `0` đơn sau `48h`. | Rà lại `Account-Level Placement Exclusions`, gỡ Video/Banner để ép về `Feed-Only PMax` hoặc dồn ngân sách về `Standard Shopping`. |

---

## Phần E — Mẫu Feed `.tsv`, SOP Kháng Nghị GMC & Công Thức Định Giá Thầu

### E1. Mẫu Header & Cấu Trúc Tệp Feed `.tsv` Chuẩn (SKU Đơn + Combo Bundle)

Khi xuất Feed thủ công dạng `.tsv` hoặc kiểm tra dữ liệu Content API trả về từ Shopify, đảm bảo có đầy đủ các cột cốt lõi sau (sử dụng domain giữ chỗ `your-store-domain.com`, tuyệt đối không gắn ID tài khoản thật):

```tsv
id	item_group_id	title	description	link	image_link	additional_image_link	availability	price	sale_price	brand	condition	google_product_category	custom_label_0	custom_label_1
PRD-CORE-BLK-1PK	GRP-CORE-SINGLE	Insulated Travel Tumbler 40oz Matte Black Single Pack	Durable double-wall insulated stainless steel tumbler with leakproof lid and comfort grip handle. Includes 1 tumbler and 1 reusable straw.	https://your-store-domain.com/products/travel-tumbler?variant=101	https://cdn.your-store-domain.com/images/tumbler-black-clean.jpg	https://cdn.your-store-domain.com/images/tumbler-black-unboxed.jpg	in_stock	44.99 USD	34.99 USD	YourBrand	new	4156	hero_margin	tier_under_40
PRD-CORE-DUO-2PK	GRP-CORE-DUO	Insulated Travel Tumbler 40oz 2-Pack Value Bundle Black & Sand	Complete 2-pack value bundle for couples or daily commute. Includes 2 insulated 40oz tumblers, 2 leakproof lids, and 2 straws in gift-ready box.	https://your-store-domain.com/products/travel-tumbler-2pack?variant=201	https://cdn.your-store-domain.com/images/tumbler-2pack-clean.jpg	https://cdn.your-store-domain.com/images/tumbler-2pack-openbox.jpg	in_stock	89.98 USD	59.99 USD	YourBrand	new	4156	bundle_high_aov	tier_40_80
PRD-CORE-TRIO-3PK	GRP-CORE-TRIO	Insulated Travel Tumbler 40oz 3-Pack Family Bundle Assorted	Family 3-pack bundle with maximum savings. Includes 3 insulated 40oz tumblers with leakproof lids and spare gasket kit.	https://your-store-domain.com/products/travel-tumbler-3pack?variant=301	https://cdn.your-store-domain.com/images/tumbler-3pack-clean.jpg	https://cdn.your-store-domain.com/images/tumbler-3pack-lifestyle.jpg	in_stock	134.97 USD	82.99 USD	YourBrand	new	4156	bundle_high_aov	tier_over_80
PRD-ACC-LID-01	GRP-ACC-LIDS	Replacement Leakproof Tumbler Lid BPA-Free Clear	Universal replacement lid compatible with 40oz travel tumblers.	https://your-store-domain.com/products/replacement-lid?variant=401	https://cdn.your-store-domain.com/images/lid-clean.jpg	https://cdn.your-store-domain.com/images/lid-installed.jpg	in_stock	14.99 USD	12.99 USD	YourBrand	new	4156	accessory	tier_under_40
```

> **Lưu ý quan trọng**: Cột `image_link` phải luôn là ảnh nền sạch sắc nét (không text giảm giá, không watermark), còn `additional_image_link` là ảnh trải mở hộp hoặc ảnh sử dụng thực tế. Nếu cần nhiều ảnh phụ, phân tách bằng dấu phẩy `,` không có khoảng trắng dư hoặc truyền mảng qua Content API.

### E2. SOP 5 Bước Kháng Nghị Khi GMC Bị Khóa `Misrepresentation`

Tuyệt đối **không bấm nút Request Review liên tục** khi chưa sửa tận gốc — mỗi lần bấm lại khi lỗi còn tồn tại sẽ kéo dài thời gian khóa (`cooldown` từ `7` ngày tăng lên `14–30` ngày hoặc khóa vĩnh viễn):

1. **Bước 1 — Đóng băng & Kiểm toán toàn trang**: Đối chiếu lại toàn bộ 5 mục ở bảng `A1` và 6 bước ở mục `A2`. Chụp ảnh kiểm chứng từng trang: Footer, Contact Us, Shipping Policy, Refund Policy, Terms of Service và trang Checkout cuối cùng.
2. **Bước 2 — Kiểm tra tính nhất quán Business Profile**: Vào *GMC -> Business info -> Details & Website* xác nhận tên doanh nghiệp, địa chỉ vật lý, số điện thoại US đã verify và email domain trùng 100% với trang web.
3. **Bước 3 — Kiểm tra Shipping & Return trong GMC**: Đối chiếu từng dòng trong *GMC -> Shipping and returns* với trang Policy trên Shopify (nếu web ghi "Free Shipping on orders over `$50`, `$4.99` under `$50`" thì bảng Shipping trong GMC phải cấu hình đúng 2 bậc giá tương ứng).
4. **Bước 4 — Xóa sạch yếu tố rủi ro kỹ thuật**: Gỡ app tạo đồng hồ đếm ngược giả, app popup đơn hàng ảo, theme badge sai sự thật, hoặc các trang sản phẩm copy mô tả thô thiếu thông số rõ ràng.
5. **Bước 5 — Chờ index lại rồi mới bấm Request Review**: Sau khi sửa xong toàn bộ website và Feed, đợi ít nhất `24–48` giờ cho bot Google thu thập lại trang mới, sau đó mới gửi yêu cầu xét duyệt kèm mô tả ngắn gọn các điểm minh bạch đã cập nhật.

### E3. Công Thức Tính Trần Max CPC Standard Shopping Theo Từng Phân Khúc Sản Phẩm

Để áp dụng chính xác cho mọi sản phẩm mới (dù giá bán `$25` hay `$120`), không đặt cứng một con số CPC duy nhất mà tính theo biên lãi thực tế:

$$\text{Max CPC}_{\text{Khởi Điểm}} = \text{Break-Even CPA} \times \text{Target Margin Factor (0.65)} \times \text{Expected Shopping CVR}$$

| Phân khúc AOV sản phẩm | Biên lãi gộp giả định sau COGS & phí | Target CPA mục tiêu | Trần Max CPC khuyến nghị giai đoạn đầu |
|---|---|---|---|
| **Nhóm `$30–$45` (SKU đơn nhỏ)** | `$16–$22` | `$12–$16` | **`$0.60–$0.95`** (tách riêng, giám sát sát để tránh lỗ phí ship) |
| **Nhóm `$50–$80` (Hero / Bundle 2)** | `$28–$45` | `$18–$28` | **`$0.80–$1.50`** (vùng ngọt ngào nhất của Standard Shopping US) |
| **Nhóm `$85–$140+` (Bundle 3 / High-Ticket)** | `$48–$75` | `$30–$45` | **`$1.20–$2.00`** (vẫn chỉ bằng ~40–55% CPC Search chữ ở cùng ngách) |

- **Quy tắc điều chỉnh sau 7 ngày đầu**: Nếu một SKU hoặc nhóm `custom_label_0` đạt tỷ lệ chuyển đổi thực tế cao hơn kỳ vọng và CPA thấp hơn mục tiêu `>= 25%`, nâng dần trần Max CPC thêm `+10–15%` mỗi `48 giờ` để mở rộng hiển thị ở các vị trí đầu Shopping Carousel.
- **Quy tắc cắt lỗ SKU**: Bất kỳ SKU đơn nào tiêu chạm mốc **`1.5x Target CPA` mà `0` chuyển đổi** và `0` Add-to-Cart -> loại trừ SKU đó khỏi Product Group để dồn ngân sách về nhóm `bundle_high_aov` và `hero_margin`.

### E4. Checklist Kiểm Toán Nhanh Hàng Tuần (Weekly Shopping & PMax Audit)

Thực hiện đều đặn mỗi tuần 1 lần để duy trì biên lãi thực tế:

1. **Rà Search Terms Standard Shopping**: Lọc các cụm từ chi tiêu `>= $10` nhưng `0` Add-to-Cart -> phủ định ngay và đồng bộ ngược lại sang Search nếu cần.
2. **Kiểm tra trạng thái GMC Diagnostics**: Đảm bảo tỷ lệ sản phẩm `Disapproved` dưới `2%` và không có cảnh báo thiếu GTIN/MPN hoặc Price Mismatch.
3. **Soi phân bổ chi tiêu PMax**: Nếu tỷ trọng chi ngoài Shopping vượt `20%` mà CPA tăng, kiểm tra lại `Placement Exclusions` và `Search Themes`.
4. **Kiểm tra đối chiếu Search Impression Share**: Bảo đảm PMax không làm tụt hiển thị của các nhóm từ khóa `[Exact Match]` chủ lực bên Search quá ngưỡng `20%`.
