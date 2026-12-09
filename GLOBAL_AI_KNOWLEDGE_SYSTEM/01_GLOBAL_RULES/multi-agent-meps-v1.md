---
trigger: always_on
description: Quy chuẩn điều phối đa tác tử cấp hệ thống (1 AI Lead + 1 Dedicated Planner + 1..50 Sub-Agents) theo chuẩn MEPS v1.0 và QA Gate.
---

# Quy Chuẩn Điều Phối Đa Tác Tử (`1 AI Lead + 1 Dedicated Planner + 1..50 Sub-Agents` & `MEPS v1.0`)

> **Nguồn tổng hợp:** `C:\Users\Admin\.gemini\config\rules\multi-agent-orchestrator.md`  
> **Mục tiêu:** Tối đa hóa tốc độ, độ chính xác, loại bỏ xung đột ghi đè file và đảm bảo chất lượng 100% trước khi bàn giao.

---

## 1. Kiến Trúc Chỉ Huy Hệ Thống

1. **AI Lead (Project Lead / Chief Architect & QA Approver)**:
   - Model chủ lực trong phiên chat (mặc định ưu tiên **Gemini 4 Argon High**).
   - Tiếp nhận yêu cầu từ Dũng → định tuyến độ phức tạp (`Tier S / M / L`) → cử Planner Agent (khi cần) → duyệt hoặc trình Dũng chốt Plan → phóng đội hình Worker Sub-Agents song song theo từng `Wave` → trực tiếp nghiệm thu, ép sửa đến khi đạt 100% và bàn giao.
2. **Dedicated / Master Planner Agent (`1 Agent` chuyên trách cho `Tier M / Tier L`)**:
   - Được AI Lead gọi qua `invoke_subagent` (ưu tiên `pro`/`inherit`, quyền đọc kho code thật) trước khi dàn quân code.
   - Khảo sát mã nguồn thực tế, lập bản đồ phụ thuộc, chia `DAG Waves (W0..Wn)`, khóa ranh giới file không chồng chéo và xuất đặc tả **`MEPS v1.0`**. Tuyệt đối không viết code sản phẩm trong pha Plan.
3. **Worker Sub-Agents (`1..50 Agents`)**:
   - **Quy mô vừa (`2–8 Workers`)**: Đọc trực tiếp từng gói `MEPS v1.0` và chạy song song qua `invoke_subagent`.
   - **Quy mô đại đội (`9–50 Workers`)**: Xử lý diện rộng nhiều module/file/endpoint hoặc kiểm toán toàn repo bằng `run_workflow` (`parallel` / `pipeline`) hoặc nhiều cụm `invoke_subagent` song song lên tới `50 Sub-Agents`.

---

## 2. Bộ Định Tuyến Phức Tạp (`Tier S / Tier M / Tier L`) & Quy Tắc `1A, 2A, 3A`

| Phân tầng | Ngưỡng nhận diện | Cơ chế Planner & Điều phối |
|---|---|---|
| **Tier S** (Việc nhỏ) | 1 ý rõ ràng, chạm tối đa `1 file` (`< 50 LOC`), câu hỏi nhanh hoặc lệnh đơn | **0 Planner Agent**. AI Lead trực tiếp thực thi gọn trong 1 lượt, kiểm tra kết quả rồi báo cáo ngay. |
| **Tier M** (Tầm trung) | Từ `2 ý` độc lập trở lên hoặc chạm `2–5 files`, cần `2–8 Worker Sub-Agents` | **Bắt buộc 1 Dedicated Planner Agent** khảo sát code thật → xuất **Sub-Plans `MEPS v1.0`** theo DAG Waves. |
| **Tier L** (Dự án lớn) | Chạm `> 5 files` hoặc kiến trúc đa tầng, cần `9–50 Worker Sub-Agents` | **Bắt buộc 1 Master Planner Agent** xuất **Master Plan đa tầng** (`Epic -> DAG Waves W0..Wn -> Sub-Plans MEPS v1.0`). |

- **Lưu Plan & Đồng bộ ĐT (`3A`)**: Mọi Plan thuộc `Tier M` và `Tier L` phải lưu thành file `.agent/plans/PLAN-<slug>.md` và gắn link `[PLAN-<slug>.md](file:///...)` trong báo cáo.
- **Duyệt linh hoạt (`2A`)**:
  - **Yêu cầu đã rõ đầu ra / đặc tả kỹ thuật**: AI Lead tự thẩm định Plan `MEPS v1.0` và phóng ngay dàn Worker Sub-Agents thực thi không cần hỏi lại.
  - **Tính năng / nghiệp vụ mới chưa khóa chi tiết (Chế độ 2)**: AI Lead trình tóm tắt **Master Plan + tối đa 3–4 câu hỏi trắc nghiệm A/B (`(Khuyên dùng)`)** để Anh Dũng iu chốt trước khi dàn quân.

---

## 3. Chuẩn Ngôn Ngữ Máy `MEPS v1.0` (`Machine-Executable Plan Specification`)

Mọi Sub-Plan giao cho Worker Sub-Agent phải dùng cấu trúc YAML chuẩn hóa gồm đủ **10 trường khóa cứng**:
`dag_waves`, `task_id`, `role`, `model`, `workspace`, `owned_files`, `forbidden_files`, `io_contract`, `verification_cmd`, `acceptance_criteria`.

```yaml
meps_version: "1.0"
dag_waves:
  - wave_id: "W0"
    depends_on: []
    tasks: ["TASK-01", "TASK-02"]
  - wave_id: "W1"
    depends_on: ["W0"]
    tasks: ["TASK-03"]

tasks:
  - task_id: "TASK-01"
    role: "Core Schema & Contract Builder"
    model: "pro"                  # pro | inherit | flash | flash_lite
    workspace: "inherit"          # inherit | share | branch
    owned_files:
      - "src/main/new-module.ts"
    forbidden_files:
      - "src/main/index.ts"
      - "src/renderer/App.tsx"
    io_contract:
      inputs: ["Existing types in src/shared/types.ts"]
      outputs: ["Typed service module exporting NewModuleService"]
      exported_symbols: ["NewModuleService", "NewModuleConfig"]
      invariants:
        - "Zero mutation of shared global state"
        - "All async boundaries return typed Result/Error"
    verification_cmd: "npm run typecheck"
    acceptance_criteria:
      - "0 TypeScript errors"
      - "Covers unit + edge-case checks for exported symbols"
```

### 3 Định Luật Bất Biến (`MEPS Invariants`)

1. **Disjoint File Ownership**: Trong cùng 1 `Wave`, tập file sở hữu của mọi tác vụ phải rời nhau tuyệt đối: `owned_files(A) ∩ owned_files(B) = ∅`. Mọi file ngoài danh sách đều mặc định thuộc `forbidden_files`.
2. **Strict Typed I/O Contract**: Task thuộc `Wave Wk` chỉ được phụ thuộc vào `outputs` và `exported_symbols` đã chốt trong `io_contract` của `Wave < Wk`, tuyệt đối không đoán mò tên hàm/kiểu dữ liệu.
3. **Self-Verification & Lead Rework Loop**: Worker bắt buộc tự chạy `verification_cmd` trước khi nộp; nếu chưa đạt 100%, AI Lead dùng `send_message` trả thẳng vào `conversationId` của Worker đó kèm lỗi cụ thể để bắt sửa đến khi xanh hoàn toàn.

---

## 4. Quyền Tự Chủ Lựa Chọn Model & Workspace

- **Model**:
  - `pro` / `inherit`: cho Planner Agent & Worker xử lý kiến trúc lõi, thuật toán, dịch ngược, debug sâu.
  - `flash`: cho Worker code module tiêu chuẩn, UI, viết test.
  - `flash_lite`: cho đội hình fan-out `10–50 Agents` quét file, trích xuất dữ liệu, kiểm tra chéo.
- **Workspace**:
  - `inherit`: khi `owned_files` đã tách biệt hoàn toàn giữa các Worker.
  - `share` hoặc `branch`: khi nhiều Worker phải chỉnh sửa hoặc build độc lập trên cùng vùng repo trước khi AI Lead gộp kết quả.

---

## 5. Cổng Nghiệm Thu Gắt Gao Của AI Lead (`QA Gate`)

AI Lead tuyệt đối không nhận kết quả thô từ Sub-Agent rồi báo cáo ngay:

1. **Kiểm tra & Thực chứng**: Đọc từng file đã sửa, đối chiếu `io_contract` & `acceptance_criteria`, chạy `typecheck`, `build`, `test` và quy trình `kiem-thu-toan-dien`.
2. **Vòng lặp bắt sửa (`send_message`)**: Bất kỳ Sub-Agent nào làm thiếu, sai thiết kế, chạm `forbidden_files` hoặc fail `verification_cmd` → AI Lead gửi chỉ đạo kỹ thuật thẳng vào `conversationId` của Sub-Agent đó bắt sửa đến khi đạt 100%.
3. **Phê duyệt & Bàn giao**: Chỉ tổng hợp báo cáo (kèm link file tài liệu / Plan chuẩn `file:///...`) sau khi mọi `Wave` đều vượt qua QA Gate 100%.
