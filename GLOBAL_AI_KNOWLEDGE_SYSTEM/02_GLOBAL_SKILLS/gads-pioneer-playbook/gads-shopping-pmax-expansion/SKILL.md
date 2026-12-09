---
name: gads-shopping-pmax-expansion
description: Phác đồ mở rộng đa kênh Google Ads thực chiến (Google Merchant Center / GMC, Standard Shopping, Performance Max / PMax và Video / Demand Gen) giúp vượt trần 150–300 đơn/ngày bằng luật Dual-SERP Dominance mà không đốt tiền oan vào inventory rác hay bị PMax cướp đơn của Search. Kích hoạt NGAY khi người dùng hỏi về mở rộng Google Shopping, dựng hoặc kháng Google Merchant Center (GMC) Misrepresentation, tối ưu Feed SKU đơn & Bundle, chạy Standard Shopping, mở Performance Max (PMax), chạy Video/Demand Gen, hoặc muốn phủ đa mặt tiền hệ sinh thái Google an toàn.
---

# Mở Rộng Đa Kênh Google Ads: GMC → Standard Shopping → PMax Có Hàng Rào

Skill này đóng gói quy luật tổng quát để mở rộng từ **Google Search** sang **Google Shopping & Performance Max (PMax)** cho thương hiệu eCommerce / Dropshipping thị trường Mỹ (và Tier-1 English) mà **không trả học phí oan**. Mọi thông số trong tài liệu tách bạch **quy luật chuẩn cho mọi sản phẩm mới** khỏi dữ liệu nhận diện tài khoản hay sản phẩm cụ thể, bảo đảm tính tái sử dụng cao và an toàn bảo mật tuyệt đối.

> Tài liệu tham chiếu kỹ thuật chuyên sâu (checklist GMC 100%, mẫu Feed `.tsv` SKU đơn + Bundle, cấu trúc Ad Group Standard Shopping, 4 chốt khóa cứng PMax và ma trận giám sát 72h): đọc [gmc-standard-shopping-pmax-guardrails.md](references/gmc-standard-shopping-pmax-guardrails.md).

---

## 1. Khi Nào Kích Hoạt Skill Này?

Kích hoạt ngay khi người dùng hoặc hệ thống rơi vào một trong các tình huống sau:
- Kênh Google Search đã có chuyển đổi ổn định và muốn **vượt trần `150–300 đơn/ngày`** bằng cách phủ thêm mặt tiền hình ảnh trên SERP.
- Cần dựng **Google Merchant Center (GMC)** mới hoặc gỡ lỗi/kháng nghị tài khoản bị khóa **`Misrepresentation`**.
- Cần chuẩn hóa **Product Feed** (`.tsv` hoặc Content API), tách biến thể màu sắc/kích thước hoặc đóng gói thêm **SKU Combo 2–3 sản phẩm** để nâng AOV.
- Đang phân vân giữa **Standard Shopping**, **Performance Max (PMax)** và **Video / Demand Gen**, hoặc vừa bật PMax/Video nhưng bị đốt tiền `0` đơn / nghi ngờ PMax cướp đơn từ Search.

---

## 2. Sự Thật 80/20 Về Phủ Đa Kênh Trong Hệ Sinh Thái Google

Muốn bứt phá doanh thu trên Google Mỹ mà không đốt ngân sách vào những chiến dịch trình diễn đẹp mắt nhưng không ra đơn, phải nắm rõ sự phân tách **80% động lực tăng trưởng thật** và **20% cạm bẫy chết người**.

### 80% Đúng: Vì sao bắt buộc phải mở Shopping & PMax để vượt trần đơn?

1. **Luật "Chiếm Hợp Pháp 2 Mặt Tiền Cùng Lúc" (Dual-SERP Dominance)**:
   - Trên trang kết quả tìm kiếm Google Mỹ, dải ô hình ảnh kèm giá tiền (**Shopping Carousel**) nằm ngay trên đỉnh trang — cao hơn cả khối quảng cáo Search Text.
   - Google **cấm tuyệt đối** một domain chạy 2 quảng cáo Search chữ cùng lúc (chính sách Double Serving), **NHƯNG CHO PHÉP** cùng 1 domain xuất hiện đồng thời ở **Ô Hình Ảnh Shopping LẪN Dòng Quảng Cáo Search Chữ** trong cùng 1 phiên tìm kiếm.
   - Khi người mua nhìn thấy sản phẩm kèm giá ở Shopping trước, rồi kéo xuống thấy chính thương hiệu đó đứng ở vị trí đầu Search chữ, độ tin cậy tăng vọt và tỷ lệ chuyển đổi toàn shop được khuếch đại rõ rệt.
2. **CPC Shopping rẻ bằng một nửa Search chữ (`~$0.80–$1.60` vs `$3.00+`)**:
   - Khác với Search chữ (chỉ hiện chữ, khách bấm vào mới thấy hình dáng và giá bán), thẻ Shopping hiển thị sẵn **ảnh sản phẩm + mức giá + tên cửa hàng** ngay trên SERP.
   - Cơ chế hiển thị trước giá và hình ảnh tự động lọc bỏ phần lớn người dùng chỉ tìm hiểu thông tin hoặc không chấp nhận mức giá ngay trước khi phát sinh click.
   - Nhờ bộ lọc tự nhiên này, CPC của Shopping thường chỉ bằng ~50% Search chữ trên cùng nhóm truy vấn cạnh tranh cao.
3. **Mở phễu Visual Discovery & Retargeting (YouTube In-Feed, Discover, Gmail)**:
   - Khi Search và Shopping đã tạo được tệp khách truy cập có ý định mua cao, lớp hiển thị trực quan giúp bám đuổi khách đã bấm Search/Shopping nhưng chưa thanh toán và mở rộng tệp khách mới — đúng cấu trúc giúp các đối thủ lớn duy trì `200k+ traffic/tháng`.

### 20% Bẫy Chết Người Cần Tránh (Bài học xương máu đốt tiền 0 đơn)

| Cạm bẫy phổ biến | Cơ chế đốt tiền của thuật toán | Dấu hiệu nhận diện sớm trên báo cáo |
|---|---|---|
| **Video / Demand Gen lạnh** | Thiếu thẻ sản phẩm kèm giá lọc ý định mua; thuật toán tối ưu theo click/view rẻ và đẩy quảng cáo sang YouTube giải trí, Shorts, Discover -> đốt ngân sách đều nhưng `0 đơn`. | CPC rất thấp (`<$0.20`), tỷ lệ xem cao, thời gian trên trang `<10s`, `0` Add-to-Cart sau `$100–$200`. |
| **PMax "chay" không có GMC Feed** | Bật PMax chỉ nạp text/banner/video mà không nối Google Merchant Center Shopping Feed -> PMax mất mặt tiền Shopping và biến thành chiến dịch Display/App/Game trá hình. | Phần lớn ngân sách trôi vào Placement Mobile Apps, kênh giải trí trẻ em, tỷ lệ thoát `>90%`. |
| **PMax "ăn cắp công" (Search Cannibalization)** | Bật PMax không dựng hàng rào -> PMax lấn quyền ưu tiên ở mọi truy vấn không khớp `[Exact Match]` tuyệt đối, cướp chính khách thương hiệu và từ khóa lõi đang mua sẵn của Search. | PMax báo ROAS đẹp ảo, nhưng **tổng đơn toàn shop không tăng**, trong khi Search tụt hiển thị `>20%`. |

---

## 3. Lộ Trình Mở Rộng 3 Bước Chuẩn Cao Thủ — 0% Học Phí Oan

Nguyên tắc khóa chặt thứ tự thực thi: **Chưa sạch GMC → Cấm chạy Shopping; Chưa tích lũy đủ chuyển đổi Standard Shopping → Cấm bật PMax; Bật PMax → Phải dựng đủ 4 chốt rào trước khi chi tiêu.**

```text
[Bước 1: GMC Sạch Chuẩn Mỹ]
   ├── Đồng bộ 5 thông tin Footer/Checkout + dọn cờ đỏ Misrepresentation
   └── Tối ưu Feed: Tách biến thể + SKU Combo 2–3 sp + custom_label_0 theo biên lãi
          │
          ▼ (100% SKU Approved, 0 cảnh báo chính sách)
[Bước 2: Standard Shopping Tiên Phong]
   ├── 100% ngân sách đánh ý định mua (0% lọt Display/App/YouTube)
   ├── Đắp bộ Phủ định Sạch từ Search + soi 100% Search Terms hằng ngày
   └── Khóa trần CPC thấp ($0.80–$1.50), đứng song kiếm hợp bích cùng Search
          │
          ▼ (Đạt mốc 30–50 chuyển đổi Shopping sạch)
[Bước 3: PMax Có Hàng Rào Thép]
   ├── Tài khoản tách riêng / Mũi 3 Mở rộng, ngân sách khởi điểm $40–$60/ngày
   ├── Chế độ Feed-Only PMax HOẶC Full-Asset PMax với đủ 4 chốt khóa cứng
   └── Giám sát 72h đầu theo Tổng Đơn Toàn Shop (Search + Shopping/PMax)
```

---

### Bước 1 — Dựng `Google Merchant Center (GMC)` Sạch Chuẩn Mỹ Chống Gậy `Misrepresentation`

1. **Đồng bộ tuyệt đối 5 thông tin chân trang (Footer) & Checkout**:
   - **Địa chỉ kinh doanh thật**: Trùng khớp từng dòng ở Footer, trang Contact Us, Policy và Business Information trong GMC.
   - **Số điện thoại Mỹ hoạt động được**: Định dạng chuẩn US (`+1 ...`), xác minh số trên GMC trùng 100% với số hiển thị trên website.
   - **Email theo đúng domain cửa hàng**: Dùng email domain riêng (tuyệt đối không để `@gmail.com` hay `@yahoo.com`).
   - **Chính sách Shipping / Return / Refund minh bạch**: Ghi rõ số ngày xử lý (Handling), số ngày vận chuyển (Transit), phí ship, thời hạn đổi trả, điều kiện hoàn tiền và địa chỉ nhận trả hàng — **khớp 100%** với cài đặt bảng Shipping & Return trong GMC.
   - **Checkout minh bạch cổng thanh toán & tổng chi phí**: Biểu tượng phương thức thanh toán ở Footer khớp cổng thanh toán hoạt động thật; hiển thị rõ tổng tiền cuối cùng trước khi khách xác nhận trả tiền.
2. **Dọn sạch các yếu tố kích hoạt bot quét `Misrepresentation`**:
   - Xóa bỏ đồng hồ đếm ngược giả tạo tự reset khi tải lại trang.
   - Xóa các chữ phóng đại dễ vi phạm nhãn hiệu như `"Official"`, `"Authorized"`, `"#1 Best"` nếu không có giấy ủy quyền thương hiệu.
   - Gỡ bỏ popup giả đơn hàng ảo và kiểm tra toàn bộ link chân trang để bảo đảm `0` trang lỗi `404`.
3. **Tối ưu Feed sản phẩm (`.tsv` hoặc Content API)**:
   - Tách đủ từng biến thể màu sắc/kích thước theo `item_group_id` chuẩn.
   - **Tạo thêm SKU riêng cho gói Combo 2–3 sản phẩm (`Bundle SKU`)**: Đưa thẳng gói 2–3 món lên Shopping Feed để nâng **AOV** ngay từ điểm chạm thẻ Shopping đầu tiên.
   - **Ảnh chính (`image_link`)**: Ảnh thực tế sắc nét trên nền sạch, độ phân giải cao, không chèn text giảm giá hay watermark.
   - **Ảnh phụ (`additional_image_link`)**: Bổ sung ảnh **trải mở / sử dụng sản phẩm thực tế** để tăng độ tin cậy và tỷ lệ click có ý định mua thật.
   - **Phân tầng biên lợi nhuận bằng `custom_label_0`**:
     - `bundle_high_aov`: gói Combo 2–3 sản phẩm lãi gộp cao nhất.
     - `hero_margin`: sản phẩm đơn chủ lực biên lãi tốt.
     - `accessory`: phụ kiện / sản phẩm giá thấp (tách thầu thấp hoặc chặn riêng để không hút hết ngân sách).

---

### Bước 2 — Chạy `Standard Shopping` (Mua Sắm Chuẩn) TRƯỚC TIÊN

Không bao giờ nhảy thẳng lên PMax khi vừa được duyệt GMC. Bắt buộc khởi động bằng `Standard Shopping` vì 4 lý do sống còn:

1. **100% ngân sách chỉ phục vụ người đang gõ tìm mua hàng**: Standard Shopping chỉ hiển thị trên Google Shopping và Search SERP; **`0%` ngân sách** bị rò rỉ sang Display, Gmail, Mobile Apps hay YouTube giải trí.
2. **Xem được 100% báo cáo Search Terms**: Cho phép đọc toàn bộ cụm từ truy vấn thực tế, từ đó **đắp ngay bộ Phủ định Sạch từ Search sang** ngay ngày đầu và tiếp tục tỉa từ khóa rác mỗi 24–48 giờ.
3. **Khóa trần CPC thấp (`$0.80–$1.50`)**: Dùng Manual CPC (hoặc Maximize Clicks có trần Max CPC) để giữ giá click bằng ~1/2 Search chữ trong giai đoạn tích lũy chuyển đổi, tách mức thầu riêng theo `custom_label_0`.
4. **Đứng song kiếm hợp bích ngay trên đầu Search**: Vừa xuất hiện ở Shopping Carousel trên đỉnh trang, vừa giữ vị trí Search Text bên dưới để tối ưu tỷ lệ chiếm mặt tiền SERP.

---

### Bước 3 — Bật `PMax` Có Hàng Rào Thép (Sau khi GMC tích lũy `30–50` chuyển đổi Shopping)

Chỉ mở `PMax` khi `Standard Shopping` đã nạp đủ **`30–50` chuyển đổi thật** vào GMC/Pixel để thuật toán có mẫu khách mua hàng chuẩn:

1. **Tách tài khoản & ngân sách khởi động an toàn**:
   - Ưu tiên triển khai trên **tài khoản tách riêng** (hoặc tài khoản Mũi 3 Mở rộng) để không làm nhiễu lịch sử máy học và ngân sách Search cốt lõi.
   - Khởi điểm ở mức ngân sách vừa phải: **`$40–$60/ngày`**.
2. **Chọn chế độ triển khai đúng giai đoạn**:
   - **`Feed-Only PMax` (Khuyên dùng giai đoạn đầu)**: Chỉ gắn GMC Feed vào Asset Group, **không nạp video/banner/headline** để ép PMax tập trung đánh Shopping + Dynamic Retargeting sạch.
   - **`Full-Asset PMax` (Khi mở rộng Visual Discovery)**: Chỉ kích hoạt khi đã có bộ ảnh/video sản phẩm thực tế chất lượng và **bắt buộc khóa đủ 4 chốt an toàn** bên dưới.
3. **4 Chốt An Toàn Bắt Buộc Khi Chạy PMax**:
   - **Chốt 1 — `Brand Exclusions` & Bảo vệ `[Exact Match]` Search**: Đưa tên thương hiệu/domain của shop vào Brand Exclusions của PMax; đồng thời giữ các từ khóa sinh lời cốt lõi bên Search ở dạng `[Exact Match]` để Google ưu tiên Search, chặn PMax cướp đơn.
   - **Chốt 2 — `Account-Level Placement Exclusions`**: Chặn toàn bộ danh mục **Mobile Apps & Games** ở cấp tài khoản để cắt hoàn toàn click rác từ game/app di động.
   - **Chốt 3 — `Final URL Expansion = OFF`**: Tắt tự động mở rộng URL đích, ép PMax chỉ dẫn thẳng về đúng trang sản phẩm chốt đơn cao, cấm tự đẩy khách sang trang Blog, About Us hay Policy.
   - **Chốt 4 — Nạp `Search Themes` + `Customer Match`**: Nạp danh sách `Search Themes` nhắm thẳng tệp sản phẩm / đối thủ viral đã kiểm chứng từ Search Terms cùng tệp `Customer Match` (khách đã mua hàng thật) để định hướng máy học chuẩn ngay từ đầu.

---

## 4. Quy Tắc Giám Sát 72 Giờ Đầu & Cơ Chế Cắt / Siết Rào

Mọi quyết định tăng/giảm ngân sách PMax trong `72 giờ` đầu tiên phải dựa trên **Tổng Đơn Toàn Shop (`Search + Shopping + PMax`)**, tuyệt đối không chỉ nhìn ROAS đẹp cục bộ trong tab PMax:

| Kịch bản quan sát trong 72h đầu | Nguyên nhân gốc | Hành động điều chỉnh bắt buộc |
|---|---|---|
| **Tổng đơn toàn shop tăng rõ; Search giữ nguyên hoặc tăng nhẹ** | PMax mở được khách mới & hỗ trợ Dual-SERP sạch. | Giữ nguyên rào; tăng ngân sách chậm tối đa `+15–20%` mỗi `48–72h` nếu CPA thực tế đạt ngưỡng. |
| **PMax báo lên đơn nhưng Search tụt hiển thị `>20%`, tổng đơn toàn shop đứng yên hoặc giảm** | **Search Cannibalization** — PMax đang cướp truy vấn sẵn của Search. | Siết rào ngay: kiểm tra lại `[Exact Match]` bên Search, bổ sung Negative Keywords cấp tài khoản cho PMax, kiểm tra `Brand Exclusions`, hạ 50% ngân sách PMax hoặc chuyển về `Feed-Only PMax`. |
| **PMax tiêu hết `$40–$60/ngày` trong 48h với `0` đơn hoặc CPC `<$0.25`** | Ngân sách trôi sang Display/YouTube giải trí không có ý định mua. | Tạm dừng Full-Asset PMax, chuyển về `Feed-Only PMax` hoặc chuyển toàn bộ ngân sách về `Standard Shopping`. |

---

## 4. Nguyên Tắc Tách Bạch: Quy Luật Tổng Quát vs Thông Số Sản Phẩm Mới

Để áp dụng mượt mà cho mọi sản phẩm mới (từ phân khúc `$30` đến `$150+`) mà không rập khuôn mù quáng:

- **Quy luật bất biến (Áp dụng cho 100% dự án)**:
  1. Luật Dual-SERP Dominance (chiếm đồng thời ô Shopping Carousel và dòng Search Text).
  2. Thứ tự triển khai bắt buộc: `GMC Sạch` → `Standard Shopping (30–50 đơn)` → `PMax có 4 chốt rào`.
  3. Cấm tuyệt đối Video/Demand Gen lạnh và PMax không có Product Feed trên tài khoản eCommerce mới.
  4. Luôn đo hiệu quả bằng **Tổng Đơn Toàn Shop (`Search + Shopping + PMax`)**, không tin ROAS cục bộ trên giao diện PMax.
- **Tham số biến thiên theo từng sản phẩm (Cần tính lại trước khi chạy)**:
  - **Trần Max CPC của Standard Shopping**: Tính theo biên lãi ròng mục tiêu:
    $$\text{Max CPC}_{\text{Shopping}} \le \text{Target CPA} \times \text{Expected CVR}_{\text{Shopping}} \times 0.85$$
    Thông thường khởi điểm bằng `40%–55%` mức CPC trung bình của Search chữ (phổ biến `$0.80–$1.50` cho thị trường Mỹ).
  - **Tỷ lệ chiết khấu SKU Combo 2–3 sản phẩm**: Thiết kế mức giảm `12%–22%` cho gói Combo 2–3 món so với mua lẻ để hấp dẫn ngay trên thẻ Shopping nhưng vẫn giữ biên lãi ròng tăng mạnh nhờ tiết kiệm phí vận chuyển/giao dịch trên từng đơn.
  - **Ngân sách khởi điểm PMax**: Giữ quanh `1x–1.5x` mức Target CPA/ngày (thông lệ `$40–$60/ngày`) trong `72 giờ` đầu trước khi quyết định scale hoặc siết rào.

---

## 5. Kịch Bản Thực Thi Nhanh Cho AI Agent Theo Từng Tình Huống

Khi người dùng kích hoạt skill này, xác định ngay tình huống hiện tại và trả ra bộ đầu ra tương ứng:

| Tình huống đầu vào | Hành động chuẩn của AI Agent | Đầu ra bắt buộc phải bàn giao |
|---|---|---|
| **Tình huống A: Mới dựng store / Bị khóa GMC `Misrepresentation`** | Rà toàn bộ 5 thông tin chân trang, chính sách Shipping/Return và danh sách cờ đỏ trên website + cài đặt GMC. | Bảng checklist điểm lệch cần sửa + nội dung chuẩn hóa cho Footer, Policy và quy trình xin duyệt lại an toàn. |
| **Tình huống B: Đã duyệt GMC / Cần dựng Feed & Standard Shopping** | Chuẩn hóa cấu trúc Feed SKU đơn + SKU Combo 2–3 sản phẩm + phân tầng `custom_label_0`, sau đó dựng cấu trúc chiến dịch Standard Shopping. | Bảng cấu trúc Feed `.tsv` + sơ đồ chia Product Groups + danh sách Phủ định Sạch chuyển từ Search sang + trần CPC khởi điểm. |
| **Tình huống C: Đã có `30–50` đơn Shopping / Muốn mở PMax hoặc cứu PMax đốt tiền** | Kiểm tra điều kiện tách tài khoản, thiết lập chế độ `Feed-Only PMax` hoặc khóa đủ 4 chốt cho `Full-Asset PMax`, kiểm toán Search Cannibalization. | Checklist 4 chốt khóa cứng + cấu trúc `Search Themes`/`Customer Match` + bảng theo dõi `24h/48h/72h` theo tổng đơn toàn shop. |

---

## 6. Checklist Nghiệm Thu Trước Khi Bật Chiến Dịch

Trước khi đề xuất bật bất kỳ chiến dịch Shopping / PMax nào, rà soát và xác nhận đủ 5 cổng sau:

1. **Cổng GMC**: 5 thông tin chân trang + Shipping/Return khớp 100%, `0` lỗi `Misrepresentation`, `0` link 404, `0` timer/popup giả.
2. **Cổng Feed**: Đủ SKU biến thể + SKU Combo `2–3` sản phẩm, ảnh nền sạch + `additional_image_link` trải mở thực tế, đủ `custom_label_0`.
3. **Cổng Thứ Tự**: `Standard Shopping` chạy trước đạt `30–50` chuyển đổi mới mở `PMax`; tuyệt đối không chạy Video/Demand Gen lạnh đơn lẻ.
4. **Cổng 4 Chốt PMax**: `Brand Exclusions` / Exact Search, `Placement Exclusions` (Apps/Games), `Final URL Expansion = OFF`, `Search Themes` + `Customer Match`.
5. **Cổng Bảo Mật & KPI**: Tuyệt đối không ghi API key, token, Google Sheet ID thật hay thông tin pháp nhân nhạy cảm; theo dõi đủ `72h` đầu theo **Tổng Đơn Toàn Shop**.

---

## 7. Liên Kết Phối Hợp Trong Bộ Kỹ Năng `gads-pioneer-playbook`

Để khai thác tối đa sức mạnh của phác đồ đa kênh, phối hợp theo thứ tự liên thông sau:

1. **Trước khi mở Shopping / PMax**: Khai thác từ khóa lõi, đối thủ và dựng bộ phủ định sạch ban đầu từ `gads-competitor-trademark-intel` (bảo đảm toàn bộ từ khóa sinh lời đã được khóa `[Exact Match]` làm lá chắn trước PMax).
2. **Khi vận hành song song Search + Shopping + PMax**: Tách riêng tài khoản Mũi 3 Mở rộng theo kiến trúc đa tài khoản của `gads-multi-account-waterfall-scale` để không làm nhiễu lịch sử đấu giá tài khoản Search chủ lực.
3. **Khi nghiệm thu lãi tiền mặt thật (Cash P&L)**: Đối chiếu đơn tổng toàn shop và CPA thực tế theo múi giờ chuẩn `GMT+7` qua `gads-forensic-realtime-pnl-bot`, tuyệt đối không ra quyết định scale dựa trên số liệu ảo bị trễ 3–6 giờ của giao diện Google Ads.
