# Tài Liệu Thực Chiến: Tình Báo Đối Thủ 3 Lớp, Bảo Vệ Nhãn Hiệu & 4 Mỏ Từ Khóa Vàng

Tài liệu tham chiếu chuyên sâu cho skill [gads-competitor-trademark-intel](../SKILL.md). Toàn bộ khung thao tác ở **Phần A** áp dụng phổ quát cho **mọi sản phẩm E-commerce / Dropship mới**; **Phần B** ghi nhận số liệu đối chứng thực tế đã ẩn danh 100%; **Phần C, D, E** cung cấp biểu mẫu kiểm toán, công thức lọc dữ liệu và xử lý tình huống biên.

---

## Phần A: Quy Trình Chuẩn Cho Mọi Sản Phẩm E-Commerce / Dropship Mới

### 1. Biểu Mẫu Soi Đối Thủ 3 Lớp (`3-Layer Competitor Intel Matrix`)

Thực hiện rà soát tối thiểu top 3–5 đối thủ xuất hiện thường xuyên trong phiên đấu giá hoặc đang tạo làn sóng viral trên mạng xã hội:

| Hạng mục kiểm tra | Nguồn dữ liệu | Chỉ số & Câu hỏi cần giải đáp | Tín hiệu hành động |
|---|---|---|---|
| **1. Áp lực đấu giá** | Google Ads `Auction Insights` | Đối thủ nào có `Abs Top %` > 25% hoặc `Outranking Share` tăng vọt theo tuần? | Đối thủ mới leo Top nhanh → kiểm tra giá bán, ảnh mở hộp và ưu đãi freeship |
| **2. Pháp nhân & Ads** | `adstransparency.google.com` | Tên LLC xác minh, ngày khởi chạy Ads đầu tiên, tổng số creative, tỷ lệ kênh Video/YouTube/Demand Gen/Shopping/Search? | Đối thủ chạy Video/Demand Gen dày đặc nhưng Search chưa phủ kín → cơ hội hớt sóng |
| **3. Sóng viral ngoài Google** | SimilarWeb | Tổng traffic/tháng? Tỷ trọng kênh Social + YouTube + Direct? | Traffic vượt `200k+/tháng` từ Social/Video → nhu cầu tìm tên thương hiệu trên Search bùng nổ |
| **4. Rào chắn pháp lý** | USPTO (`tmsearch.uspto.gov`) | Tên brand đối thủ là `Registered` hay `Serial pending`? Thuộc Class nào? | Dù chỉ mới `Serial pending`, tuyệt đối không lập domain/store nhái hay chèn vào RSA |

#### Quy trình 5 bước thao tác trên Google Ads Transparency Center & SimilarWeb
1. Xuất danh sách domain từ `Auction Insights` (cấp Campaign và cấp Ad Group lõi) kết hợp các shop đang chạy video viral trên TikTok/YouTube.
2. Tra từng domain trên `adstransparency.google.com` (lọc đúng quốc gia mục tiêu, ví dụ `United States`) để đọc tên pháp nhân **Advertiser (LLC/Corp)** thực sự đứng sau.
3. Kiểm tra lịch sử ngày chạy mẫu quảng cáo đầu tiên và đếm tổng số creative để đánh giá quy mô ngân sách của đối thủ (shop test vài ngày vs. tay chơi bơm dài hạn).
4. Quan sát phân bổ kênh của đối thủ: nếu họ đẩy mạnh **Video / YouTube / Demand Gen / Shopping**, chắc chắn sẽ tạo ra lượng người xem nhớ tên thương hiệu rồi lên Google Search tìm kiếm lại.
5. Kiểm tra domain trên **SimilarWeb**: nếu tổng traffic đạt mức `200k+/tháng` (đặc biệt từ Social/YouTube/Direct) mà họ chưa khóa kín hết biến thể trên Search, lập tức chuyển sang **Mỏ 1** để dựng Ad Group hớt sóng.

#### Quy tắc ghi nhận bảng theo dõi đối thủ (Mẫu cột chuẩn)
- `Competitor_Alias`: Tên ẩn danh (ví dụ `Competitor_ViralBrand_A`).
- `Legal_Entity_Age`: Tuổi đời pháp nhân LLC và ngày chạy mẫu Ads đầu tiên.
- `Channel_Mix`: Kênh chủ lực (Video / Demand Gen / Shopping / Search).
- `Monthly_Traffic_Est`: Ước lượng traffic SimilarWeb và tỷ trọng Social/Video.
- `USPTO_Status`: `None` / `Serial pending` / `Registered`.
- `Spillover_Action`: Chỉ định tạo Ad Group `[Exact Match]` sạch hay chỉ theo dõi giá.

---

### 2. Ma Trận An Toàn Chính Sách Khi Hớt Sóng Đối Thủ (`Trademark-Safe Execution Matrix`)

Khi đối thủ chi tiền chạy Video/Social tạo nhu cầu khổng lồ cho cùng một mặt hàng gốc hoặc `public-domain`, tuân thủ nghiêm ngặt bảng ranh giới pháp lý & chính sách Google Ads dưới đây:

| Yếu tố triển khai | Trạng thái | Rủi ro nếu vi phạm / Cơ sở kỹ thuật |
|---|---|---|
| Lập domain / tên store nhái hoặc na ná tên thương hiệu đối thủ | **CẤM TUYỆT ĐỐI** | Rủi ro cực cao bị kiện **UDRP** (mất domain), **DMCA** (gỡ store), và khóa Google Ads vĩnh viễn lỗi `Misrepresentation / Counterfeit` |
| Đấu thầu từ khóa tên thương hiệu đối thủ dạng **`[Exact Match]`** | **CHO PHÉP 100%** | Google Ads cho phép đấu thầu trên từ khóa thương hiệu đối thủ miễn nội dung quảng cáo không chứa trademark |
| Chèn tên thương hiệu đối thủ vào **15 Headlines / 4 Descriptions / Display Path 1-2 / Assets** | **CẤM TUYỆT ĐỐI** | Bị từ chối quảng cáo (`Trademark in Ad Text`) hoặc tích lũy gậy vi phạm chính sách |
| Bật chèn từ khóa động **`{KeyWord:...}` (DKI)** trong Ad Group đối thủ | **CẤM TUYỆT ĐỐI** | DKI tự động lấy từ khóa kích hoạt (tên đối thủ) chèn thẳng lên Headline → dính lỗi Trademark tự động tức thì |
| Dùng từ **`"Official"`** (`Official Store`, `Official Site`, `Official Edition`) | **CẤM TUYỆT ĐỐI** | Kích hoạt cờ mạo danh chủ sở hữu nhãn hiệu (`Misrepresentation`) |
| Dùng mô tả lịch sử / thông số gốc trung tính (`"19th-Century 1871 Heritage Edition"`) | **KHUYÊN DÙNG** | Khớp 100% tâm lý nhận diện sản phẩm gốc (`100% Product Match`) mà hoàn toàn sạch bản quyền |

#### Bộ Khung RSA Phụ Đủ 15 Headlines + 4 Descriptions (0% Trademark, 0% DKI, 0% `"Official"`)
- **Nhóm Ad Group**: Tách riêng 1 Ad Group chuyên hớt sóng đối thủ/creator, chỉ chứa **`[Exact Match]`**.
- **15 Headlines trung tính nhận diện phiên bản gốc (không chứa tên đối thủ)**:
  1. `19th-Century 1871 Heritage Edition`
  2. `23-Foot Accordion-Fold Timeline`
  3. `Complete Unabridged Collector Print`
  4. `Restored Museum Archive Edition`
  5. `Hardcover Linen-Bound Edition`
  6. `Full-Color Heavy Archival Paper`
  7. `Not Split Into Small Pages`
  8. `Full 23ft Continuous Foldout`
  9. `6000-Year Illustrated History`
  10. `In Stock - Fast US Shipping`
  11. `Gift-Ready Collector Format`
  12. `30-Day Money-Back Guarantee`
  13. `Order Direct - Ready To Ship`
  14. `Heirloom Quality Classroom Chart`
  15. `Unabridged 1871 Original Layout`
- **4 Descriptions trung tính chốt chuyển đổi**:
  1. `Explore the complete 23-foot accordion-fold heritage chart. Printed on thick archival paper with a durable linen hardcover.`
  2. `Not a cut-down paperback or loose sheet. Full unabridged 1871 edition ready for homeschool, family study & display.`
  3. `In stock and shipping fast. Gift-ready hardcover format backed by our 30-day easy return guarantee.`
  4. `Compare our museum-grade print & solid binding before you buy. Ideal heirloom gift for history lovers.`
- **Display Path 1 / Path 2**: `/Heritage-Edition` và `/23ft-Chart` (tuyệt đối không chèn tên đối thủ vào Path).
- **Khớp tâm lý trên Landing Page**: Phần đầu trang (H1, ảnh mở hộp, bullet kích thước/chất liệu) phải cho khách hàng thấy ngay đúng ấn bản họ vừa xem trên video viral, hoàn toàn không nhắc tên thương hiệu đối thủ trên URL, Title hay nội dung trang.

---

### 3. Quy Trình Khai Thác 4 Mỏ Từ Khóa Vàng (Audit Định Kỳ 3–7 Ngày)

#### Mỏ 1: Ma Trận Biến Thể Thương Hiệu Viral & Tên Kênh Creator
Khi phát hiện một đối thủ (`Competitor_ViralBrand_A`) hoặc kênh Creator (`Creator_Museum_Channel`) tạo sóng viral, mở rộng đủ 6 nhánh `[Exact Match]`:
1. **Dạng chuẩn**: `[<brand> <sản phẩm>]`
2. **Thừa/thiếu chữ `s`**: `[<brands> <sản phẩm>]`, `[<brand> <sản phẩm>s]`
3. **Có/không từ nối `and` / `&`**: `[<brand> and <sản phẩm>]`, `[<brand> & <sản phẩm>]`, `[<brand> <sản phẩm>]`
4. **Viết liền không khoảng trắng**: `[<brandname><sản phẩm>]`
5. **Hậu tố tên miền / cửa hàng**: `[<brand>.co <sản phẩm>]`, `[<brand> co <sản phẩm>]`, `[<brand> shop <sản phẩm>]`, `[<brand> store <sản phẩm>]`
6. **Tên Kênh TikTok / YouTube Creator / Bảo tàng**: `[<tên kênh creator> <sản phẩm>]`, `[<tên kênh creator> <đặc điểm>]`

#### Mỏ 2: Nâng Cấp Cụm `Close Variant` Đã Ra Đơn Rẻ Lên `[Exact Match]`
Mở báo cáo `Search Terms` trong các nhóm cốt lõi (`Nhóm A`), lọc `Conversions >= 1` và kiểm tra cột `Match type`:
1. **Mỏ `[tên sản phẩm + amazon]`**:
   - Tuyệt đối không phủ định mù chữ `"amazon"` theo thói quen dropship cũ.
   - Khi bản trên Amazon bị người dùng đánh giá kém (giấy mỏng, sai quy cách, bị cắt) hoặc đứt hàng mùa cao điểm, người tìm `[<sản phẩm> amazon]` trên Google thấy bản Hardcover chất lượng của bạn ở Top 1 sẽ chuyển đổi cực cao.
2. **Biến thể sở hữu cách (`'s`)**: Tách riêng cả hai dạng `[<tác giả>'s <tên ấn phẩm>]` và `[<tác giả> <tên ấn phẩm>]` để tối ưu điểm chất lượng RSA và kiểm soát giá thầu từng cụm.
3. **Biến thể lược bỏ giới từ (`of`, `the`) hoặc đảo trật tự từ**: Người dùng di động thường gõ rút gọn. Khi `Close Variant` đã chứng minh ra đơn rẻ, tách ngay thành `[Exact Match]` để giữ vị trí đấu giá ổn định ở Top 1.

#### Mỏ 3: Kiểm Toán Gỡ "Tự Tay Chặn Nhầm" (`Negative Self-Block Audit`)
Rà soát toàn bộ Negative ở cả cấp **Account**, **Campaign**, **Ad Group** và **Negative Keyword Lists** dùng chung theo 3 bước:

| Bước kiểm toán | Lỗi hay gặp | Hành động sửa chuẩn |
|---|---|---|
| **1. Soi lịch sử thêm Negative** | Bấm chặn từ khóa cốt lõi khi mới có **`0–2 click`** chưa ra đơn | Gỡ ngay khỏi danh sách chặn; chỉ đánh giá cắt lỗ sau ngưỡng dữ liệu đủ lớn (`5+ click` liên quan hoặc `1x tCPA`) |
| **2. Quét danh sách mẫu từ ngoài** | Chép bộ negative mẫu trên mạng làm chặn nhầm tên **Kênh Creator / Bảo tàng viral** hoặc `"amazon"` | Rà soát từng từ có traffic thực tế; gỡ ngay tên các kênh creator đang review sản phẩm |
| **3. Kiểm tra kiểu khớp `"Phrase"`** | Dùng `"Phrase"` cho một cụm rộng 0 đơn có chứa từ gốc sản phẩm → giết chết luôn từ khóa mẹ và hàng chục biến thể dài | Giữ `"Phrase"` **CHỈ** cho rác 100% sai ý định; đổi toàn bộ cụm có chứa từ gốc sản phẩm sang **`[Exact Negative]`** |

- **Bộ `"Phrase Negative"` chuẩn cho rác tuyệt đối** (rà soát và tùy biến theo từng sản phẩm):
  - Nhóm tìm hàng miễn phí / bản số: `"free"`, `"pdf"`, `"download"`, `"ebook"`.
  - Nhóm tìm đồ cũ / đấu giá giá rẻ: `"used"`, `"ebay"`.
  - Nhóm sai quy cách / tài liệu giáo viên / tra mã không mua bản quà tặng: `"unbound"`, `"teacher's guide"`, `"isbn"`.
- **Nguyên tắc kiểm tra xung đột trước khi lưu Negative**: Luôn đối chiếu mọi `"Phrase Negative"` mới với danh sách từ khóa Tier 1 / Tier 2 đang chạy; nếu phát hiện `"Phrase"` chứa bất kỳ chữ nào nằm trong tên sản phẩm hoặc tên tác giả gốc → bắt buộc chuyển sang **`[Exact Negative]`**.

#### Mỏ 4: Từ Khóa "Đặc Điểm Gây Choáng" & Ngữ Cảnh Từ `1,000+` Review Thật
1. **Bắt nhóm khách quên tên sản phẩm sau khi xem video ngắn**:
   - Liệt kê mọi thông số vật lý gây ấn tượng mạnh: kích thước (`23 foot`, `23ft`, `giant fold out`), mốc số liệu (`6000 year`, `4004 bc`), niên đại (`1871`), cấu trúc (`accordion fold`, `pull out`).
   - Kết hợp `đặc điểm gây choáng + danh từ chung` thành bộ `[Exact Match]` riêng.
2. **Nhóm tên tác giả / nhà sáng tạo gốc**:
   - Luôn tách nhóm `[Exact Match]` riêng cho tên tác giả gốc; tệp khách tìm theo tên tác giả hiểu sâu giá trị nguyên tác nên thường đạt **AOV cao nhất** (dễ chốt bản collector / gói combo).
3. **Khai thác tệp `1,000+` review khách mua thật**:
   - Xuất review 4–5 sao (của shop mình hoặc đối thủ công khai), đếm cụm từ xuất hiện lặp lại về lý do mua: `homeschool`, `christmas gift`, `family study`, `grandparents gift`, `classroom display`.
   - Đưa thẳng các cụm bối cảnh này vào từ khóa đuôi dài và làm **Sitelinks / Callouts** tăng CTR mùa lễ.

---

## Phần B: [Case Study Thực Chứng 1,000+ Đơn — Ấn phẩm Lịch sử 23ft] (Đã Ẩn Danh)

Tổng hợp các phát hiện đã được kiểm chứng trên dữ liệu đơn hàng thực tế (`TK_A / TK_B / TK_C` — toàn bộ định danh riêng tư và ID tài khoản đã được ẩn danh hoàn toàn):

| Nhóm chiến thuật | Dữ liệu & Tình huống thực chứng | Kết quả ghi nhận | Nguyên tắc rút ra |
|---|---|---|---|
| **3-Layer Competitor Intel** | Soi `Competitor_ViralBrand_A` qua `Auction Insights` + `Ads Transparency` + `SimilarWeb` | Phát hiện đối thủ bơm **`200k+ traffic/tháng`** từ Social/Video tạo làn sóng tìm kiếm khổng lồ trên Google Search | Luôn kiểm tra nguồn Social/Video của đối thủ để hớt sóng tìm kiếm gián tiếp |
| **Trademark-Safe Spillover** | `Competitor_ViralBrand_A` có đơn nhãn hiệu `Serial pending` trên USPTO; triển khai `[Exact Match]` + `0%` trademark trong RSA/DKI + mô tả `"19th-Century 1871 Heritage Edition"` (`100% Product Match`) | Đạt **`CVR 25%–27%`** hoàn toàn sạch chính sách, không bị gậy bản quyền hay khóa store | Không cần lập domain nhái; khớp tâm lý sản phẩm gốc hợp pháp vẫn giữ CVR cực cao |
| **Mỏ 1 (Brand & Creator)** | Bổ sung đủ biến thể gõ thiếu (`s`, `and`, viết liền, `.co`) của `Competitor_ViralBrand_A` + tên kênh `Creator_Museum_Channel` | Thu thêm lượng lớn tìm kiếm trực tiếp từ người vừa xem video ngắn | Luôn gộp biến thể chính tả + tên kênh Creator viral vào `[Exact Match]` |
| **Mỏ 2 (`+ amazon` & Close Variant)** | Tách `[tên sản phẩm + amazon]` từ `Close Variant` (không chặn chữ `"amazon"`) và tách cụm `'s` / bỏ `of`/`the` | Cụm `+ amazon` đạt **`CVR 37.5%`, `CPA $6.97`**; các biến thể `'s` và bỏ giới từ đạt **`CPA $4.95–$12.58`** | Cấm phủ định mù chữ `"amazon"`; nâng cấp mọi `Close Variant` ra đơn rẻ lên `[Exact Match]` |
| **Mỏ 3 (Negative Audit)** | Gỡ cụm cốt lõi bị chặn ở `0–2 click`, gỡ tên `Creator_Museum_Channel` bị chép nhầm, chuẩn hóa `"Phrase"` rác (`"free"`, `"pdf"`, `"download"`, `"ebook"`, `"used"`, `"ebay"`, `"unbound"`, `"teacher's guide"`, `"isbn"`) và `[Exact]` cho cụm rộng | Khôi phục traffic chuyển đổi cao bị tự chặn mà vẫn khóa chặt rác tuyệt đối | Chỉ dùng `"Phrase"` cho rác 100%; từ rộng chứa gốc sản phẩm bắt buộc dùng `[Exact]` |
| **Mỏ 4 (Visual Specs & Reviews)** | Tách nhóm kích thước/niên đại (`23ft`, `6000 year`, `1871`), nhóm tên tác giả gốc và đuôi ngữ cảnh từ `1,000+` review (`homeschool`, `christmas gift`, `family study`) | Nhóm tên tác giả gốc mang lại **AOV cao nhất**; nhóm giáo cụ & quà tặng bứt phá mạnh vào mùa cao điểm | Đọc review thật để tìm ngôn ngữ khách hàng dùng khi quên tên sản phẩm |

---

## Phần C: Checklist Kiểm Toán Định Kỳ (Áp Dụng Mỗi Vòng 3–7 Ngày)

### C.1. Kiểm tra Tình báo & Chính sách
- [ ] Đã rà lại `Auction Insights` + `adstransparency.google.com` + `SimilarWeb` cho các đối thủ mới tăng `Abs Top %` hoặc `Outranking Share`.
- [ ] Đã kiểm tra trạng thái **USPTO** (bao gồm `Serial pending`) cho mọi tên thương hiệu mới trước khi thêm từ khóa.
- [ ] Đã kiểm tra 100% Ad Group đối thủ: **Exact Match only**, **0% Trademark** trong 15 Headlines / 4 Descriptions / Display Path / Assets, **tắt `{KeyWord:...}` (DKI)**, **không có `"Official"`**.

### C.2. Kiểm tra 4 Mỏ Từ Khóa & Negative
- [ ] Đã phủ đủ biến thể **Mỏ 1** (có/không `s`, `and`, viết liền, `.co`/`co`/`shop`, tên kênh Creator viral).
- [ ] Đã quét `Search Terms` để nâng cấp **Mỏ 2** (`Close Variant` ra đơn rẻ gồm `+ amazon`, `'s`, bỏ `of`/`the`, đảo từ) lên `[Exact Match]`.
- [ ] Đã hoàn tất **Negative Self-Block Audit (Mỏ 3)**: không chặn mù `"amazon"`, gỡ các cụm bị chặn oan ở `0–2 click`, gỡ tên kênh Creator bị chép nhầm, không có `"Phrase Negative"` chứa từ gốc sản phẩm.
- [ ] Đã bổ sung **Mỏ 4**: đặc điểm kích thước/niên đại gây choáng, tên tác giả gốc, và đuôi bối cảnh mua quà/giáo cụ từ review khách thật.
- [ ] Toàn bộ thay đổi được ghi nhật ký ngày/giờ áp dụng để đối chiếu độ trễ chuyển đổi sau 72 giờ.

---

## Phần D: Quy Trình Lọc Dữ Liệu Search Terms & Xử Lý Tình Huống Biên

### D.1. Bộ Lọc Chuẩn Khi Export Báo Cáo `Search Terms` (Chu Kỳ 7 Ngày)
1. **Bộ lọc 1 (Tìm Mỏ 2 — Nâng cấp lên Exact)**: `Match type != Exact match` AND `Conversions >= 1` AND `Cost / conv. <= tCPA`. Xuất toàn bộ để tạo `[Exact Match]` mới trong nhóm chuẩn.
2. **Bộ lọc 2 (Tìm cụm `+ amazon` & tên Creator)**: `Search term CONTAINS "amazon"` OR `Search term CONTAINS <tên creator>`; kiểm tra riêng tỷ lệ chuyển đổi trước khi quyết định giữ hay loại.
3. **Bộ lọc 3 (Kiểm toán Negative chặn nhầm)**: Xuất toàn bộ `Negative keywords` hiện hành, lọc cột `Match type = Phrase` và đối chiếu với danh sách từ gốc sản phẩm. Bất kỳ dòng `"Phrase"` nào trùng một phần với tên sản phẩm hoặc tác giả phải đổi sang `[Exact Negative]`.

### D.2. Xử Lý Tình Huống Biên (Edge Cases)
1. **Đối thủ đổi domain mới nhưng cùng một LLC trên Ads Transparency**: Vẫn giữ nguyên bộ `[Exact Match]` tên thương hiệu viral (vì khách tìm tên brand trên video chứ không nhớ domain mới), chỉ cập nhật lại đối chiếu giá/ưu đãi ở trang đích mới của họ.
2. **Khách tìm `<brand đối thủ> + review` hoặc `<brand đối thủ> + legit`**: Đây là nhóm khách sắp mua đang kiểm tra độ tin cậy; **KHÔNG** phủ định chữ `"review"` hay `"legit"` (chỉ đưa vào nhóm `[Exact Match]` sạch để đón bằng trang đích có bằng chứng ảnh thật & review thật).
3. **Google tự bật gợi ý thêm từ khóa rộng hoặc tự áp dụng Negative (`Auto-apply recommendations`)**: Bắt buộc tắt toàn bộ `Auto-apply` liên quan đến từ khóa và phủ định để bảo toàn ranh giới `Exact Match` và không làm tái phát lỗi tự chặn nhầm.
4. **Phát hiện đối thủ mới vừa chạy Demand Gen / YouTube nhưng chưa thấy trên SimilarWeb**: Lưu lại ngày phát hiện từ `adstransparency.google.com`, kiểm tra lại sau `14 ngày` trong `Auction Insights` và `Search Terms` để đón đầu đợt sóng tìm kiếm thương hiệu mới nổi ngay từ tuần đầu tiên.

---

## Phần E: Mẫu Cấu Trúc Import Nhanh Vào Google Ads Editor

```text
Campaign: Search_Spillover_Competitor_Safe (Exact Only)
├── Ad Group: AG_Competitor_ViralBrand_A_Exact
│   ├── Keywords:
│   │   ├── [competitor_viralbrand_a product]
│   │   ├── [competitor_viralbrand_a products]
│   │   ├── [competitor_viralbrand_a.co product]
│   │   └── [creator_museum_channel product]
│   ├── RSA Policy Gate:
│   │   ├── Brand Name in Headlines/Desc/Path: 0
│   │   ├── Dynamic Keyword Insertion {KeyWord:...}: OFF
│   │   └── Word "Official": OFF
│   └── Negative Shield (Inherited List):
│       ├── Phrase: "free", "pdf", "download", "ebook", "used", "ebay", "unbound", "teacher's guide", "isbn"
│       └── Exact only: [wide non-converting query] (NEVER block "amazon" blindly)
└── Ad Group: AG_Mine2_Mine4_Expansion_Exact
    └── Keywords: [<product> amazon], [<author>'s <product>], [<23ft> <niche>], [<product> homeschool]
```
