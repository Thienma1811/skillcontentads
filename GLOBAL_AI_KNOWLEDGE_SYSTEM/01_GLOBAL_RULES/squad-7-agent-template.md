---
trigger: always_on
description: Mẫu điều phối đội hình 7 Agent cấp hệ thống (1 AI Lead + 5 Execution Workers + 1 Continuous Monitor) cho tác vụ nghiên cứu/triển khai đa tầng.
---

# Mẫu Điều Phối Đội Hình 7 Agent Cấp Hệ Thống (`Squad 7-Agent Template`)

> **Nguồn tổng hợp:** `C:\Users\Admin\.gemini\config\rules\squad-7-agent-template.md`  
> **Cấu trúc đội hình:** `1 AI Lead + 5 Execution Workers + 1 Continuous Monitor`

---

## 1. Khi Nào Kích Hoạt Đội Hình 7 Agent

- Khi Anh Dũng iu yêu cầu kích hoạt đội hình **7 Agent** (ví dụ qua `/teamwork` hoặc `squad-7-agent`).
- Khi xử lý các tác vụ nghiên cứu chuyên sâu hoặc triển khai đa tầng phức tạp cần phân chia 5 mũi chuyên môn song song và giám sát chất lượng liên tục.

---

## 2. Phân Vai Chi Tiết Trong Đội Hình

### 1) AI Lead (`1` Agent — mặc định `Gemini 4 Argon High` hoặc model chủ lực đang chọn)
- Phân tích yêu cầu và tiêu chí nghiệm thu.
- Xuất nhanh kế hoạch `MEPS v1.0` tại `.agent/plans/PLAN-<slug>.md`, khóa cứng `owned_files` rời nhau giữa các thành viên, rồi giao việc song song cho 6 Sub-Agent còn lại.
- Đóng vai trò **QA Approver** duy nhất: trực tiếp kiểm tra code, số liệu, test và giao diện; dùng `send_message` ép Worker sửa lại nếu còn thiếu hoặc sai thiết kế đến khi đạt 100% mới bàn giao.

### 2) 5 Worker Sub-Agents Thực Thi (`invoke_subagent` song song — `pro` / `inherit` / `flash` tùy độ khó)
- Chia thành **5 mũi chuyên sâu độc lập** tùy bản chất bài toán (ví dụ: *Nghiên cứu / Pháp lý*, *Trình duyệt Chrome Live*, *Cạnh tranh / Backend*, *Dữ liệu / Xếp hạng*, *UI / Rủi ro & Chiến lược*).
- **Ràng buộc bắt buộc**:
  - Tuân thủ tuyệt đối **Zero Hang Policy** (timeout rõ ràng, tuyệt đối không dùng shell `sleep`).
  - Ghi kết quả vào `owned_files` riêng biệt theo chuẩn `MEPS v1.0`, tuyệt đối không ghi đè file của Worker khác.

### 3) 1 Continuous Monitor Sub-Agent (`#6` — Watchdog & QA Chéo Liên Tục)
- **Nhiệm vụ chuyên trách**: Theo dõi liên tục tiến độ của 5 Execution Workers thông qua các file đầu ra và `transcript.jsonl` (dùng `schedule` chu kỳ `30–40s`, tối đa `2–3` nhịp; cấm dùng shell `sleep`).
- **Cảnh báo tức thời về AI Lead**:
  - Hễ phát hiện Worker nào gặp lỗi (`timeout`, `429`, `CAPTCHA`, kẹt lệnh), làm sót câu hỏi, hoặc xuất ra số liệu mâu thuẫn với Worker khác → dùng `send_message` báo ngay lập tức về AI Lead để Lead xử lý hoặc bắt sửa kịp thời.
- **Đầu ra cuối**: Xuất biên bản kiểm toán QA chéo tổng hợp để AI Lead đối chiếu và nghiệm thu trước khi trả kết quả cho Anh Dũng iu.
