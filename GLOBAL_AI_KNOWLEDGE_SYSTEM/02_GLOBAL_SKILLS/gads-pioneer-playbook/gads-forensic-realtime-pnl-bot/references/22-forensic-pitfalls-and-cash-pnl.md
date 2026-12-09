# Danh Mục 22 Bẫy Sai Lệch Số Liệu Pháp Y & Công Thức Cash-Basis P&L Chuẩn Từng Xu

> Tài liệu tham chiếu thực chiến đúc kết từ cuộc kiểm toán pháp y toàn hệ thống trên tập dữ liệu **1,000+ đơn hàng thật** (`Google Ads + Shopify Payments + Fulfillment/Supplier + Google Sheets + Telegram Bot`). Mọi bẫy dưới đây đều đã từng làm lệch hàng trăm đến hàng nghìn USD hoặc gây quyết định tắt nhầm nhóm quảng cáo đang lãi đậm.

---

## Cụm I — Sai Lệch Giao Diện Google Ads, Múi Giờ & Sổ Cái (`#01` – `#06`)

### Bẫy #01 — "Ảo Giác CPA Cao" Do Lệch Pha Thời Gian Thực Trên Google Ads UI
- **Triệu chứng thực tế:** Nhóm quảng cáo mới lên tiêu `$151.31` (`48 clicks`), giao diện Google Ads báo chỉ có `4.00 chuyển đổi` → **`CPA = $37.83`** (báo động đỏ tưởng lỗ), trong khi cùng thời điểm đó đối soát `ad_id` trên các đơn Shopify đã thu tiền thật đã nổ **`12 đơn thật`** (`CVR = 25.0%`, **`CPA thật = $12.61`**, lãi ròng đút túi **`+$396.52`** sau 5 tiếng).
- **Cơ chế gốc rễ:** Google Ads trừ `cost_micros` & `clicks` gần như tức thời (`15–30 phút`), nhưng `conversions` đi trễ **3–6 tiếng** và bị hụt vĩnh viễn **`~18%–20%`** do Safari ITP, AdBlock và ví thanh toán nhanh.
- **Red Flag kiểm tra:** `Clicks >= 30` mà Pixel báo `CPA > 2x` mục tiêu trong 4h đầu chạy → kiểm tra ngay đơn thật theo `ad_id`.
- **Công thức khắc phục:** **Cấm tắt nhóm quảng cáo trong ngày theo UI CPA.** Đối soát bắt buộc theo đơn đã thu tiền thật:
  `Real_CPA(ad_group) = Spend_GMT7(ad_group) / Count(Paid_Orders WHERE ad_id IN ad_group_ads)`

### Bẫy #02 — Hardcode Offset Múi Giờ Tĩnh (`-8`) Làm Lệch 1 Giờ Mùa Hè Mỹ (`DST`)
- **Triệu chứng thực tế:** Đặt `offset = -8` cố định cho tài khoản `America/Los_Angeles`; khi Mỹ bước vào giờ mùa Hè (**PDT `UTC-7`**, tháng 3–11), chi phí khung `23:00–23:59` bị đẩy sang sai ngày trên bảng `GMT+7`.
- **Cơ chế gốc rễ:** Google Ads ghi nhận `segments.date` & `segments.hour` theo múi giờ tài khoản tự nhảy Daylight Saving Time, còn phép cộng giờ cố định thì không.
- **Red Flag kiểm tra:** Tổng chi `00:00–23:59 GMT+7` lệch đúng bằng cột `hour = 23` so với báo cáo giờ gốc tài khoản trong mùa Hè Mỹ.
- **Công thức khắc phục:** Quy đổi động qua **IANA Timezone**:
  `new Intl.DateTimeFormat('en-CA', { timeZone: accountIanaTz, hourCycle: 'h23', year: 'numeric', month: '2-digit', day: '2-digit', hour: '2-digit' })`

### Bẫy #03 — Khóa Sổ Quá Sớm Lúc `01:30 GMT+7` Bỏ Lỡ Click Trễ & Hoàn Tiền `Invalid Clicks`
- **Triệu chứng thực tế:** Số chi chốt ngày hôm qua trên Sheet cao hơn thực tế bị trừ tiền trên Billing do chưa kịp trừ khoản hoàn tiền **`Invalid Clicks`** hoặc thiếu click phát sinh lúc `21:00–23:59`.
- **Cơ chế gốc rễ:** Google Ads cần vài giờ sau nửa đêm để đồng bộ click trễ và quyết toán hoàn tiền click không hợp lệ.
- **Red Flag kiểm tra:** Chênh lệch chi phí ngày cũ trên Sheet so với tab `Billing -> Summary` sau 48h.
- **Công thức khắc phục:** Áp dụng **Chốt Sổ 2 Tầng (`Two-Stage Midnight Seal`)**:
  - `00:05 GMT+7` (**Soft Seal FX**): Đóng băng tỷ giá ngoại tệ của ngày hôm qua.
  - `06:00 GMT+7` (**Hard Seal Cost**): Kéo lại trọn ngày hôm qua sau khi Google hoàn tiền `Invalid Clicks` rồi mới khóa cứng vĩnh viễn thành số tĩnh.

### Bẫy #04 — Công Thức Tỷ Giá Sống (`=$B$2` / `GOOGLEFINANCE` Live) Làm Trôi Tiền Ngày Cũ
- **Triệu chứng thực tế:** Tổng chi và lãi ròng của tuần trước tự động tăng/giảm mỗi sáng khi tỷ giá `SGD/USD` biến động, đồng thời thiếu phí chuyển đổi ngoại tệ của ngân hàng.
- **Cơ chế gốc rễ:** Toàn bộ các dòng lịch sử trỏ vào 1 ô tỷ giá live duy nhất + bỏ qua phí thẻ `BANK_FX_MARKUP` (`~1.5%–3.0%`).
- **Red Flag kiểm tra:** Chụp ảnh tổng lãi ròng tháng trước lúc sáng và tối thấy tự đổi dù không có đơn hay chi phí mới.
- **Công thức khắc phục:** Lúc `00:05 GMT+7` ghi cứng tỷ giá ngày qua (`sealed_fx_rate`) thành số tĩnh cho riêng ngày đó:
  `Cost_USD = Cost_Account_Currency * sealed_fx_rate * (1 + BANK_FX_MARKUP)`

### Bẫy #05 — Cào UI Cộng Dồn & Nhầm Tiền Nạp Billing Với Nợ Ngưỡng (`Threshold`)
- **Triệu chứng thực tế:** Script cào UI Chrome (CDP) đọc nhầm số tích lũy hoặc báo sai tiền mặt đã chi vì gộp lẫn phần nợ ngưỡng (`Threshold`) chưa xuất tiền từ ví/thẻ.
- **Cơ chế gốc rễ:** Phụ thuộc DOM giao diện thay đổi bất ngờ và thiếu đối chiếu sổ cái ví Billing.
- **Red Flag kiểm tra:** `Tổng chi Sổ cái` vượt quá `Tổng tiền đã trừ thẻ + Ví còn lại`.
- **Công thức khắc phục:** Chuyển sang **GAQL Cloud-to-Cloud** (`5` Google Ads Script lệch nhau `12` phút đẩy `segments.hour` về `YOUR_SPREADSHEET_ID_PLACEHOLDER`, Watcher đọc `3` phút/lần — Zero-CDP) và kiểm toán bất biến mỗi ngày:
  `Total_Ledger_Spend <= Total_Billing_Topups - Remaining_Wallet_Balance` *(tách riêng `Threshold_Unbilled` thành chỉ số công nợ tạm)*.

### Bẫy #06 — Bẫy Trần Dòng Sheet (`Ledger is full`), Mất Cache `Clicks` 3.5 Ngày (`CPC` Vọt `9.5x`) & Chia Nhầm `Clicks`
- **Triệu chứng thực tế:** (a) Sau vài tuần bảng `A10:L40` đầy dòng gây lỗi `Ledger is full`; (b) Khi mất cache giờ (~`3.5` ngày), `Spend` còn nhưng `Clicks` tụt gần `0` làm `CPC` ngày biên vọt gấp **`9.5 lần`**; (c) Chia `Spend 1 Campaign` cho `Clicks toàn Tài khoản` làm méo hoàn toàn CPC.
- **Cơ chế gốc rễ:** Dùng vùng range cố định quá nhỏ, không lưu lịch sử `Clicks` GMT+7 xuống Sheet, và sai mẫu số khi chia `CPC`.
- **Red Flag kiểm tra:** `CPC` một ngày cũ bất ngờ nhảy vọt gấp `5x–10x` ngày liền kề dù giá thầu không đổi.
- **Công thức khắc phục:** Mở dải dòng **`2,500+` hàng**; lưu bền vững `Clicks` GMT+7 từng `campaign_id` xuống Sheet ngay khi đọc GAQL; tính chuẩn:
  `CPC(campaign, date) = Spend_USD(campaign, date) / Persisted_Clicks_GMT7(campaign, date)`

---

## Cụm II — Sai Lệch Tầng Thanh Toán Shopify (`Cash-Basis Payout`) (`#07` – `#12`)

### Bẫy #07 — Công Thức Cứng `2.9% + $0.30` Làm Lệch Nặng Phí Thật (`~23%` Đơn Mỹ Thu Cao Hơn)
- **Triệu chứng thực tế:** Bảng P&L báo lãi cao hơn số tiền thật đổ về tài khoản ngân hàng hàng trăm USD mỗi tuần.
- **Cơ chế gốc rễ:** Khoảng **`~23%` đơn Mỹ** đi qua các cổng/loại thẻ có phí cao hơn nhiều mức chuẩn:
  - **PayPal Wallet:** `3.49% + $0.49`
  - **Amex / Commercial Card:** `3.5% + $0.30`
  - **Shop Pay Installments / Affirm:** **`5.9% + $0.30`** (gấp đôi mức chuẩn!)
  - **Thẻ quốc tế (`CA / AU / ...`):** **`+1.0%` Cross-border fee**
  - **Tách dòng `shop_cash`:** hạch toán sai khoản trợ giá/chiết khấu Shop Cash.
- **Red Flag kiểm tra:** Tổng cột Phí TT trên Sheet nhỏ hơn tổng `fee` trong file CSV Payout của Shopify Payments.
- **Công thức khắc phục:** Kéo trực tiếp trường `fee` và `net` thật từ endpoint `shopify_payments/balance/transactions.json?source_order_id={order_id}` (và phí giao dịch thật từ PayPal cho đơn qua ví PayPal ngoài Shopify Payments).

### Bẫy #08 — Thuế Tiểu Bang Mỹ Ẩn (`tax_adjustment` Debits) Trong Đơn `Shop App`
- **Triệu chứng thực tế:** Doanh thu tổng trên đơn `Shop App` bị cộng khống đúng bằng khoản thuế bang Mỹ mà Shopify thu hộ và trừ thẳng trước khi payout.
- **Cơ chế gốc rễ:** Thuế marketplace facilitator nằm ẩn trong `total_price` nhưng bị khấu trừ dưới dạng giao dịch ghi nợ `type: "tax_adjustment"` trong Balance Transactions.
- **Red Flag kiểm tra:** Đơn có `source_name == 'shop_app'` có `payout_net` nhỏ hơn `total_price - fee` đúng bằng tiền thuế tiểu bang.
- **Công thức khắc phục:**
  `Cash_Gross_Order = Gross_Paid - Abs(Sum(balance_tx WHERE type == 'tax_adjustment'))`

### Bẫy #09 — Bỏ Sót `Refund`, `Pending/Deferred Refund` & Cộng Hoàn Nhầm Phí Thẻ
- **Triệu chứng thực tế:** Đơn hoàn tiền một phần/toàn phần vẫn giữ nguyên doanh thu cũ, hoặc khi trừ refund lại trừ nhầm cả phí xử lý thẻ đã mất.
- **Cơ chế gốc rễ:** Cổng thanh toán **không hoàn lại phí thẻ** khi shop refund, đồng thời refund mới khởi tạo nằm ở trạng thái `pending` / `deferred` trước khi settle.
- **Red Flag kiểm tra:** Đơn đã hoàn tiền trên Shopify Admin nhưng vẫn còn `Lãi > $0` trên Sheet.
- **Công thức khắc phục:** Quét cả `refund` lẫn `pending / deferred refund`:
  `Net_Cash_After_Refund = Cash_Gross_Order - Refund_Amount - Original_Gateway_Fee`

### Bẫy #10 — Bỏ Sót `Chargeback / Dispute` (`-$15.00` Phí Phạt) & `payout_failure`
- **Triệu chứng thực tế:** Đơn bị khách chargeback vẫn tính là đơn lãi, hoặc payout từ Shopify bị ngân hàng trả lại (`payout_failure`) mà chủ shop không hề hay biết.
- **Cơ chế gốc rễ:** Chỉ đồng bộ `orders.json` mà bỏ qua `type == 'dispute'` trong `balance/transactions.json` và trạng thái `payouts.json`.
- **Red Flag kiểm tra:** Có đơn `dispute` trên Shopify Payments nhưng không có bút toán trừ `$15.00` trong P&L.
- **Công thức khắc phục:** Khi phát hiện `dispute` bị trừ tiền, khấu trừ thẳng **`Order_Amount + $15.00`** vào Lãi ròng; khi phát hiện `payout_failure`, gửi cảnh báo khẩn Telegram ngay lập tức.

### Bẫy #11 — Đọc Ké Tab Chrome Shopify (CDP) Bị "Chết Im Lặng" Khi Logout / Đóng Tab
- **Triệu chứng thực tế:** Hệ thống ngừng đồng bộ đơn hàng nhiều tiếng liên tiếp mà không báo lỗi rõ ràng vì tab Chrome Shopify bị logout hoặc đóng nhầm.
- **Cơ chế gốc rễ:** Phụ thuộc cookie sống trên trình duyệt cá nhân.
- **Red Flag kiểm tra:** Thời gian cập nhật đơn cuối cùng đứng yên dù Shopify Admin vừa có đơn mới.
- **Công thức khắc phục:** Chuyển 100% sang **`Shopify Read-Only Admin API Token`** (`read_orders`, `read_shopify_payments_payouts`, `read_shopify_payments_accounts`) chạy ngầm **Zero-CDP**.

### Bẫy #12 — Đứt Gãy Tham Chiếu Công Thức Sheet Khi Chèn Đơn Mới Ở Đầu Bảng (`Row Shift`)
- **Triệu chứng thực tế:** Sau khi chèn thêm `1` dòng đơn mới ở dòng `2`, công thức `'Đơn hàng'!D2:D` bị Google Sheet tự đẩy thành `'Đơn hàng'!D3:D` → bỏ sót toàn bộ các đơn vừa về!
- **Cơ chế gốc rễ:** Tham chiếu dải ô trực tiếp tự động dịch theo thao tác `insertRowBefore`.
- **Red Flag kiểm tra:** Số đơn hôm nay trên tab Tổng Quan ít hơn số dòng ngày hôm nay trên tab `'Đơn hàng'`.
- **Công thức khắc phục:** Bắt buộc bọc mọi tham chiếu sang `'Đơn hàng'` bằng **`INDIRECT(...)`**:
  `=SUMIFS(INDIRECT("'Đơn hàng'!G2:G"), INDIRECT("'Đơn hàng'!A2:A"), A2)`

---

## Cụm III — Sai Lệch Tầng Giá Vốn Nhà Cung Cấp (Supplier Basecost) (`#13` – `#17`)

### Bẫy #13 — Dùng Bảng Giá Ước Tính Cứng & Không Theo Dõi Số Dư Ví NCC
- **Triệu chứng thực tế:** Đơn combo 4 món, đơn đi `CA/AU` có phụ phí ship quốc tế, hoặc phụ kiện nhỏ phát sinh bị tính sai giá vốn; ví NCC cạn tiền làm đơn kẹt chưa đẩy sản xuất.
- **Cơ chế gốc rễ:** Dùng lookup table thủ công thay vì đồng bộ hóa đơn thật và ví tiền từ hệ thống nhà cung cấp.
- **Red Flag kiểm tra:** Tổng chi nạp cho NCC trong tháng lệch lớn so với tổng cột Giá Vốn trên Sheet.
- **Công thức khắc phục:** Pull **hóa đơn giá vốn thật (`real_invoice_cost`)** theo từng đơn hàng + đồng bộ **Số dư ví NCC (`supplier_wallet_balance`)** lên báo cáo sức khỏe vận hành.

### Bẫy #14 — Đụng Trùng Mã Đơn (`#1001`) Khi 1 Tài Khoản NCC Nối Nhiều Shop
- **Triệu chứng thực tế:** Đơn `#1001` của Shop A bị gán nhầm giá vốn `$48` của đơn `#1001` thuộc Shop B vì dùng chung tài khoản NCC.
- **Cơ chế gốc rễ:** Khớp đơn chỉ bằng `order_number` thay vì cặp khóa `(store_name, order_number)`.
- **Red Flag kiểm tra:** Đơn bán 1 món giá `$29` nhưng giá vốn NCC báo `$55` (của gói hàng shop khác).
- **Công thức khắc phục:** Khóa cứng bộ lọc **`store_name` / `shop_domain`** trong mọi truy vấn API nhà cung cấp trước khi ánh xạ giá vốn về đơn hàng.

### Bẫy #15 — Cắt Cụt Phân Trang (`pageSize: 200`) Làm Kẹt Hàng Trăm Đơn Ở Trạng Thái "Đang Xử Lý"
- **Triệu chứng thực tế:** Hàng trăm đơn cũ từ trang `2` trở đi đã giao xong và trừ tiền ví NCC từ lâu nhưng trên Sheet vẫn treo ở trạng thái đang xử lý / thiếu giá vốn.
- **Cơ chế gốc rễ:** Script chỉ đọc trang 1 (`pageSize: 200`) rồi kết thúc vòng lặp.
- **Red Flag kiểm tra:** Số đơn đang chờ giá vốn đứng yên đúng ở mốc `> 200` đơn gần nhất.
- **Công thức khắc phục:** Bật **Full Pagination Loop** (`page = 1; while (hasNextPage) { fetchPage(page); page++; }`) đảm bảo quét **100% đơn**.

### Bẫy #16 — Ghi Số Cứng Vào Cột Lãi Ròng Thay Vì Công Thức Động `=ROUND(G-H-I; 2)`
- **Triệu chứng thực tế:** Khi cập nhật lại giá vốn thật hoặc phát sinh refund/tax_adjustment, cột Lãi ròng không tự tính lại theo dữ liệu mới.
- **Cơ chế gốc rễ:** Ghi giá trị số tĩnh thay vì công thức Sheet.
- **Red Flag kiểm tra:** Bấm vào ô Lãi ròng thấy số cứng thay vì bắt đầu bằng dấu `=`.
- **Công thức khắc phục:** Luôn ghi **công thức động** vào cột Lãi ròng (chuẩn `=ROUND(G{r}-H{r}-I{r}; 2)`: Doanh thu ròng sau thuế/refund trừ Tổng phí cổng & Giá vốn NCC trừ Chi Ads phân bổ).

### Bẫy #17 — Hai Script Ghi Đè Kéo Co Chuỗi Trạng Thái Trên Cùng Cột Sheet
- **Triệu chứng thực tế:** Script Shopify ghi `"Paid / Fulfilled"`, sau đó Script NCC ghi đè `"Đã thanh toán"` hoặc chữ hoa/thường khác nhau tạo vòng lặp cập nhật liên tục.
- **Cơ chế gốc rễ:** Hai tiến trình bất đồng bộ cùng ghi chung 1 cột với 2 chuẩn chuỗi khác nhau.
- **Red Flag kiểm tra:** Lịch sử chỉnh sửa Google Sheet (`Version History`) hiện 2 bot sửa qua sửa lại cùng 1 ô liên tục.
- **Công thức khắc phục:** Áp dụng **Single Writer per Column** (tách riêng cột trạng thái Shopify và cột trạng thái NCC) + thống nhất 1 bảng Enum trạng thái chuẩn hóa duy nhất.

---

## Cụm IV — Sai Lệch Attribution UTM, GAQL Chi Tiết & Telegram Outbox (`#18` – `#22`)

### Bẫy #18 — Mất / Đọc Thiếu Biến ValueTrack & Gộp Nhầm `srsltid` (Organic SEO `$0`) Vào Paid Ads
- **Triệu chứng thực tế:** (a) Thiếu `matchtype`, `device`, `adgroup`, chỉ đọc `utm_campaign` mà bỏ qua `gad_campaignid`, hoặc mất `gclid/gbraid/wbraid`; (b) Gộp nhầm đơn có `srsltid` (**Google Organic SEO `$0` Ads**) hoặc **`Shop App`** vào doanh thu Paid Ads; (c) Safari ITP / khách quay lại ở phiên sau làm mất sạch UTM thành `(direct)`.
- **Cơ chế gốc rễ:** Thiếu tầng tách nguồn miễn phí (`srsltid`, `Shop App`) và thiếu script giữ vết First-Touch phía frontend.
- **Công thức khắc phục:**
  - Chạy **First-Touch UTM Persistence** ghi toàn bộ ValueTrack chạm đầu (`utm_*`, `gad_campaignid`, `adgroup`, `ad_id`, `matchtype`, `device`, `gclid/gbraid/wbraid`) vào **Cart `note_attributes`**.
  - Phân loại chuẩn: có `gclid/gbraid/wbraid/gad_campaignid` → **Paid Ads**; chỉ có `srsltid` → **Google Organic SEO (`$0` Ads)**; nguồn `Shop App` → **Shop App (`$0` Ads)**.

### Bẫy #19 — Dùng `Blended CPA` Để Đặt Thầu `tCPA` (Tự Bóp Nghẹt Camp Paid)
- **Triệu chứng thực tế:** Nhìn thấy `Blended CPA` thấp nhờ có nhiều đơn Organic kéo xuống liền hạ `tCPA` xuống quá sâu → camp mất phiên đấu giá và tụt đơn.
- **Cơ chế gốc rễ:** Trộn đơn `$0` Ads vào mẫu số CPA của chiến dịch trả phí.
- **Công thức khắc phục:** Luôn tách song song 2 chỉ số trên mọi dashboard & bot Telegram:
  - **`Paid CPA`** `= Paid_Ads_Spend / Paid_Orders` *(căn cứ duy nhất để chỉnh thầu `tCPA`)*
  - **`Blended CPA`** `= Paid_Ads_Spend / (Paid_Orders + Organic_Orders)` *(theo dõi sức khỏe tổng toàn shop)*

### Bẫy #20 — Thiếu Tầng `Ad Group`, `Keyword` (`keyword_view`), `% Top / % Abs Top 1` (`TODAY`) & `Auction Insights`
- **Triệu chứng thực tế:** Cấp Campaign nhìn vẫn hòa vốn nhưng thực tế có `1` từ khóa hoặc `1` nhóm quảng cáo đốt `60%` tiền mà `0` đơn, hoặc rớt Top 1 ngay trong ngày.
- **Cơ chế gốc rễ:** Chỉ đồng bộ GAQL cấp `campaign`.
- **Công thức khắc phục:** Đồng bộ đủ **`ad_group`** (`segments.hour` + map ngược `ad_id -> ad_group`), **`keyword_view`** (cảnh báo từ khóa đốt tiền `0` đơn), **`TODAY` `% Top / % Abs Top 1`** (`search_top_impression_share`, `search_absolute_top_impression_share`), và **Scheduled Google Sheet cho `Auction Insights`**.

### Bẫy #21 — Phán Quyết Chỉ Bằng `1` Nguồn (`Đơn Thật` Không Đối Chiếu `Pixel Conv`)
- **Triệu chứng thực tế:** Mù thông tin khi Pixel rớt 20% (Safari/ITP) hoặc ngược lại không phát hiện được lỗi Pixel bắn trùng gấp đôi (`Custom Pixel + Google App`).
- **Cơ chế gốc rễ:** Không đặt chỉ số đối soát chéo giữa 2 hệ thống.
- **Công thức khắc phục:** Theo dõi chỉ số **`Pixel Capture Rate = Pixel_Conv / Real_Paid_Orders`** (ngưỡng bình thường: `0.78–1.00`; `< 0.70` → kiểm tra Custom Pixel; `> 1.05` → báo động đếm trùng đơn!).

### Bẫy #22 — Mất Tin Nổ Đơn Telegram Hoặc Treo Đồng Bộ Sheet Khi Mạng Chập Chờn
- **Triệu chứng thực tế:** Mất vĩnh viễn thông báo nổ đơn khi mạng timeout / Telegram `429`, hoặc lỗi gửi Telegram kéo chết luôn tiến trình cập nhật Google Sheet.
- **Cơ chế gốc rễ:** Đánh dấu `notified = true` trước khi gửi thành công và gộp chung Sheet sync với Telegram trong 1 luồng đồng bộ.
- **Công thức khắc phục:** Tách **Sheet Sync** độc lập với **Telegram 2-Phase Outbox + Retry 3 lần**:
  1. Tạo record Outbox `status = 'pending'` khóa duy nhất theo `order_id`.
  2. Gửi API `sendMessage` kèm retry tối đa **3 lần** (backoff `1s -> 3s -> 7s`).
  3. **CHỈ cập nhật `status = 'sent'` + lưu `message_id` SAU KHI Telegram xác nhận `ok === true && result.message_id`**.

---

## Bảng Tổng Hợp Công Thức Cash-Basis P&L & Checklist Kiểm Toán Nhanh

| Chỉ tiêu | Công thức chuẩn (Zero-Estimate) |
|---|---|
| **Chi Ads USD (`GMT+7`)** | `Sum(cost_micros / 1e6) * sealed_fx_rate * (1 + BANK_FX_MARKUP)` *(Hard Seal `06:00 GMT+7`)* |
| **Doanh thu Tiền mặt Thật** | `Gross_Paid - Abs(tax_adjustment) - Refunds(settled + pending)` |
| **Phí Thanh toán Thật** | `Sum(balance_tx.fee) + External_PayPal_Fee + Chargeback_Dispute_Fee($15)` |
| **Giá Vốn NCC Thật** | `Sum(real_supplier_invoice_cost)` *(lọc `store_name` + phân trang `100%`)* |
| **Lãi Ròng Tiền Mặt (`Cash Net`)** | `Doanh thu Tiền mặt Thật - Phí Thanh toán Thật - Giá Vốn NCC Thật - Chi Ads USD` |
| **Kiểm toán Khớp Quỹ Cuối Ngày** | `Delta_Cash = (Số dư đầu + Payout về - Nạp Ads - Nạp NCC) - Số dư cuối` *(sai số `<= $0.05`)* |

### Checklist Phản Ứng Nhanh Theo Nhóm Triệu Chứng
- **Thấy Google Ads báo CPA cao đột biến trong ngày:** Kiểm tra ngay **#01** (độ trễ 3–6h & hụt 20% Pixel) và **#21** (`Pixel Capture Rate`).
- **Thấy số ngày hôm qua hoặc tuần trước tự nhảy:** Kiểm tra **#02** (DST IANA), **#03** (`06:00` Hard Seal), **#04** (tỷ giá live) và **#12** (`INDIRECT()`).
- **Thấy lãi trên Sheet cao hơn tiền về ngân hàng:** Kiểm tra **#07** (phí Affirm `5.9%`/PayPal/Cross-border), **#08** (`tax_adjustment`), **#09** (`Refund`), **#10** (`Chargeback $15`) và **#13–#15** (giá vốn NCC & phân trang).
- **Thấy Bot Telegram rớt đơn hoặc CPC nhảy bất thường:** Kiểm tra **#06** (cache `Clicks` GMT+7), **#18–#19** (`srsltid` & `Paid vs Blended CPA`), **#22** (`2-Phase Outbox`).

---

## Bảng Ánh Xạ Sự Kiện Shopify Payments (`balance/transactions.json`)

| `type` trong Balance API | Ý nghĩa dòng tiền | Quy tắc hạch toán Cash-Basis |
|---|---|---|
| `charge` | Thu tiền đơn hàng thành công | `+gross`, trừ đúng `fee` thật (đã gồm PayPal/Amex/Affirm/Cross-border) |
| `tax_adjustment` | Khấu trừ thuế tiểu bang Mỹ (`Shop App`) | Trừ `abs(amount)` khỏi Doanh thu gộp để không cộng khống |
| `refund` / `pending_refund` | Hoàn tiền một phần hoặc toàn phần | Trừ tiền hoàn khỏi Doanh thu ròng, **giữ nguyên `fee` đã mất** |
| `dispute` | Chargeback / Tranh chấp bị trừ tiền | Trừ `abs(amount)` + **`$15.00` phí phạt dispute** |
| `shop_cash` / `adjustment` | Trợ giá hoặc tách dòng `shop_cash` | Hạch toán tách dòng riêng, đối chiếu theo `source_order_id` |
| `payout` (`status: failed`) | Lỗi giải ngân (`payout_failure`) | Bắn cảnh báo khẩn Telegram để kiểm tra tài khoản ngân hàng |

---

## Ma Trận Kiểm Toán Đủ 22 Bẫy Pháp Y (22-Point Sign-Off)

| Mã bẫy | Tầng | Tên bẫy cốt lõi | Tiêu chuẩn PASS |
|---|---|---|---|
| `#01` | Ads UI | Ảo giác CPA cao (`$37.83` vs `$12.61`) | Đối soát `ad_id` đơn thật trước khi tắt |
| `#02` | Timezone | Hardcode offset `-8` sai mùa DST | Dùng `Intl.DateTimeFormat` + IANA TZ |
| `#03` | Seal | Khóa sổ non `01:30` mất hoàn Invalid Clicks | Chốt 2 tầng: `00:05` FX + `06:00` Cost |
| `#04` | FX | Công thức tỷ giá sống làm trôi ngày cũ | Đóng băng số tĩnh + `BANK_FX_MARKUP` |
| `#05` | Billing | Cào UI cộng dồn & nhầm nợ ngưỡng `Threshold` | GAQL `12m` + `Sổ cái <= Topup - Ví` |
| `#06` | Sheet/CPC | Trần dòng Sheet & mất cache `Clicks` (`CPC 9.5x`) | Dải `2,500+` dòng + lưu cứng `Clicks` |
| `#07` | Gateway | Phí cứng `2.9%+$0.30` sai `~23%` đơn Mỹ | Kéo `fee` thật từ Balance Transactions |
| `#08` | Tax | Thuế tiểu bang ẩn `tax_adjustment` (`Shop App`) | Trừ `tax_adjustment` khỏi Gross |
| `#09` | Refund | Bỏ sót `pending/deferred refund` & hoàn phí thẻ | Trừ refund, giữ nguyên phí thẻ |
| `#10` | Dispute | Bỏ sót `Chargeback` (`-$15`) & `payout_failure` | Trừ đơn + `$15`, alert khi fail payout |
| `#11` | Auth | Đọc ké tab Chrome Shopify chết im lặng | Dùng `Read-Only Admin API Token` |
| `#12` | Formula | Trượt range khi chèn đơn đầu bảng | Bọc mọi tham chiếu bằng `INDIRECT()` |
| `#13` | Supplier | Bảng giá ước tính cứng & quên ví NCC | Ghi hóa đơn thật + số dư ví NCC |
| `#14` | Supplier | Đụng trùng `#1001` khi 1 NCC nối nhiều shop | Lọc bắt buộc theo `store_name` |
| `#15` | Supplier | Cắt cụt `pageSize: 200` làm kẹt đơn cũ | Vòng lặp phân trang `100%` đơn |
| `#16` | Sheet | Ghi số cứng thay công thức `=ROUND(G-H-I; 2)` | Cột Lãi ròng luôn là công thức động |
| `#17` | Sheet | Hai script ghi đè kéo co chuỗi trạng thái | `Single Writer per Column` + Enum |
| `#18` | UTM | Thiếu ValueTrack & gộp nhầm `srsltid` (`$0`) | Tách `srsltid`/`Shop App` + First-Touch |
| `#19` | CPA | Dùng `Blended CPA` đặt thầu `tCPA` | Tách song song `Paid CPA` & `Blended CPA` |
| `#20` | GAQL | Thiếu `Ad Group`, `Keyword`, `% Top`, `Auction Insights` | Kéo đủ 4 tầng + Scheduled Sheet |
| `#21` | Pixel | Phán quyết 1 nguồn không đối chiếu chéo | Theo dõi `Pixel Capture Rate` |
| `#22` | Telegram | Mất tin nổ đơn / treo Sheet khi lỗi mạng | Outbox 2 pha + Retry 3x (`message_id`) |
