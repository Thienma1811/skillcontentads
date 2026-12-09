---
name: squad-7-agent
description: Quy trình điều phối đội hình 7 Agent cấp hệ thống: 1 AI Lead (Argon 4 High) làm chủ dự án, điều phối, quyết định và phê duyệt + 5 Worker Sub-Agents thực thi song song + 1 Continuous Monitor Sub-Agent giám sát liên tục và QA chéo.
---

# Quy Trình Đội Hình 7 Agent (`1 AI Lead + 5 Execution Workers + 1 Continuous Monitor`)

Kích hoạt skill này khi triển khai tác vụ đa tầng, nhiều module độc lập, hoặc khi Dũng yêu cầu chạy đội hình **7 Agent** để đạt tốc độ và độ chính xác 100%.

## 1. Cấu Trúc Đội Hình (7 Agents)
1. **AI Lead (`1` Agent — Model chủ lực `Argon 4 High`)**:
   - Đóng vai trò **Chủ Lead Dự Án, Điều Phối, Quyết Định & QA Approver duy nhất**.
   - Tiếp nhận yêu cầu từ Dũng → phân tích yêu cầu và kết quả cần đạt → gọi Planner khảo sát và lập bản kế hoạch **`MEPS v1.0`** tại `.agent/plans/PLAN-<slug>.md` (khóa cứng `owned_files` rời nhau tuyệt đối, `io_contract`, `verification_cmd`, `acceptance_criteria`).
   - Phóng đồng loạt **5 Execution Workers + 1 Continuous Monitor**.
   - Trực tiếp nghiệm thu từng kết quả, đọc code/số liệu/test thực tế. Nếu bất kỳ Worker nào làm thiếu, sai hoặc chưa đạt → dùng `send_message` đưa phương án triển khai cụ thể vào `conversationId` của Worker đó bắt sửa/làm lại cho đến khi hoàn chỉnh 100% mới phê duyệt.

2. **5 Execution Workers (`5` Sub-Agents — Tự chọn model theo độ khó từng task)**:
   - Mỗi Worker nhận 1 gói `TASK-01..05` chuẩn `MEPS v1.0` với `owned_files` riêng biệt (tuyệt đối không ghi đè file nhau trong cùng Wave).
   - Lựa chọn model hợp lý:
     - `pro` / `inherit`: Kiến trúc lõi, công thức tài chính/múi giờ, thuật toán, API tích hợp phức tạp.
     - `flash`: Viết code module tiêu chuẩn, UI, bot formatter, viết test.
     - `flash_lite`: Quét/trích xuất dữ liệu diện rộng, kiểm tra chéo.
   - Bắt buộc tự chạy `verification_cmd` và tuân thủ **Zero Hang Policy** (timeout rõ ràng, không dùng shell `sleep`) trước khi nộp bài về Lead.

3. **1 Continuous Monitor (`1` Sub-Agent — Watchdog & QA Chéo liên tục)**:
   - Chạy song song ngay từ đầu cùng 5 Workers.
   - Giám sát liên tục tiến độ của 5 Workers qua `owned_files` và `transcript.jsonl` (dùng `schedule` 30–40s tối đa 2–3 nhịp, cấm shell `sleep`).
   - Hễ phát hiện Worker nào gặp tắc nghẽn (`timeout`, kẹt lệnh, lỗi API, mâu thuẫn dữ liệu giữa các Worker, chạm file ngoài phạm vi) → **gửi `send_message` báo cáo ngay lập tức về AI Lead** để Lead xử lý kịp thời.
   - Khi 5 Workers nộp đủ bài, xuất biên bản đối soát QA chéo cuối cùng cho AI Lead nghiệm thu.

## 2. Nguyên Tắc Bất Biến
- **Không chồng chéo file (`Disjoint File Ownership`)** trong cùng Wave.
- **Không báo cáo hoàn thành khi chưa thực chứng** (phải chạy test/verify sau lần sửa cuối cùng theo skill `kiem-thu-toan-dien`).
- **Bảo mật tuyệt đối**: Không commit token/API key vào git repo công khai.
