---
trigger: always_on
description: Quy chuẩn đồng bộ tài liệu (.docx, .md, .pdf, .xlsx, .csv, .txt, .zip) sang App Điện thoại em-iu-mobile và giới hạn GEMINI.md < 24KB.
---

# Quy Chuẩn Đồng Bộ Tài Liệu Sang App Điện Thoại (`em-iu-mobile`) & Giới Hạn `GEMINI.md`

> **Nguồn tổng hợp:** `C:\Users\Admin\.gemini\GEMINI.md` & `C:\Users\Admin\.gemini\config\rules\multi-agent-orchestrator.md`  
> **Lưu ý bảo mật:** Toàn bộ endpoint tunnel được ẩn danh hóa bằng placeholder `<REDACTED_MOBILE_SYNC_URL>`; tuyệt đối không lưu URL ngrok, token hay secret thật vào kho tri thức.

---

## 1. Quy Chuẩn Gắn Link Đồng Bộ File Tài Liệu

- **Phạm vi định dạng hỗ trợ**: `.docx`, `.doc`, `.md`, `.pdf`, `.xlsx`, `.csv`, `.txt`, `.zip` tại bất kỳ workspace nào trên máy tính.
- **Quy tắc bắt buộc**:
  - Bất cứ khi nào tạo mới, chỉnh sửa hoặc nhắc tới một file tài liệu thuộc các định dạng trên, AI **luôn phải đính kèm link Markdown chuẩn** trong câu trả lời:
    ```markdown
    [tên_file](file:///đường_dẫn_tuyệt_đối_dùng_forward_slash)
    ```
  - Ví dụ đúng trên Windows: `[PLAN-example.md](file:///d:/2.%20Antigravity/.agent/plans/PLAN-example.md)` hoặc `[bao_cao.docx](file:///d:/docs/bao_cao.docx)` (luôn dùng dấu gạch chéo xuôi `/` cho `file:///`).
- **Cơ chế hoạt động phía App Điện thoại (`Em Iu 💕 Antigravity`)**:
  - Hệ thống `em-iu-mobile` (endpoint: `<REDACTED_MOBILE_SYNC_URL>`) tự động quét các liên kết `[tên_file](file:///...)` trong phản hồi để render thành thẻ thao tác nhanh **📖 Đọc ngay** & **📥 Tải về ĐT** ngay trên màn hình điện thoại của Anh Dũng iu.

---

## 2. Đồng Bộ File Plan `MEPS v1.0` (`Quy tắc 3A`)

- Mọi kế hoạch thuộc `Tier M` và `Tier L` đều phải lưu thành file thực tế trên đĩa tại:
  ```text
  .agent/plans/PLAN-<slug>.md
  ```
- Trong báo cáo trả về cho Anh Dũng iu, phải gắn link chuẩn `[PLAN-<slug>.md](file:///...)` để file kế hoạch được đồng bộ thẳng sang điện thoại tiện theo dõi và duyệt.

---

## 3. Giới Hạn Kích Thước `GEMINI.md < 24KB (24,576 bytes)`

- File cấu hình toàn cục `GEMINI.md` được nạp tự động ở đầu mỗi phiên làm việc và chịu giới hạn ngân sách token của hệ thống rules.
- **Ngưỡng bắt buộc**: Luôn giữ kích thước `GEMINI.md` nhỏ hơn **`24KB` (`24,576 bytes`)** để tránh bị cắt bớt (`exceeded the rules token budget and were excluded from inline injection`).
- **Cách tổ chức chuẩn**:
  - `GEMINI.md` chỉ giữ phần hợp đồng cốt lõi ngắn gọn (xưng hô, Zero Hang Policy, tóm tắt điều phối, identity binding).
  - Mọi quy chuẩn chi tiết, mẫu YAML, template đội hình tách ra các file chuyên biệt trong `~/.gemini/config/rules/` hoặc `<workspace>/.agent/rules/` để nạp có chọn lọc khi cần.
