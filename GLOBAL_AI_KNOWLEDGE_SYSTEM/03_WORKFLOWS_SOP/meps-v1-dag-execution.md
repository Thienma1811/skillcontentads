# SOP Thực Thi Đa Tác Tử Theo Chuẩn `MEPS v1.0` & `DAG Waves`

> **Phạm vi áp dụng:** Cấp hệ thống cho mọi tác vụ tầm trung (`Tier M`) và quy mô lớn (`Tier L`) cần phối hợp `1 AI Lead + 1 Dedicated Planner + 1..50 Worker Sub-Agents` (+ `Continuous Monitor` tùy chọn).  
> **Nguồn chuẩn hóa:** `multi-agent-orchestrator.md`, `workflow-collab-policy.md`, `MASTER_PLAN_MEPS_V1.md`.

---

## 1. Kiến Trúc Tổng Thể & Phân Luồng Độ Phức Tạp

Trước khi viết bất kỳ dòng code nào, AI Lead phân loại tác vụ theo 3 tầng:

| Phân tầng | Điều kiện nhận diện | Quy trình lập kế hoạch | Đội hình thực thi |
| :--- | :--- | :--- | :--- |
| **`Tier S`** | 1 ý rõ ràng, tối đa `1 file` (`< 50 LOC`), hỏi nhanh, lệnh đơn | **Bỏ qua Planner (`0 Planner`)** | AI Lead thực thi trực tiếp trong 1 lượt |
| **`Tier M`** | `>= 2` ý độc lập hoặc chạm `2–5 files`, có phụ thuộc liên tầng | **1 Dedicated Planner** (`research`, read-only) | `1 AI Lead + 1 Planner + 2–8 Workers` |
| **`Tier L`** | Chạm `> 5 files`, kiến trúc đa tầng, refactor lớn, fan-out diện rộng | **1 Master Planner** xuất Master Plan đa tầng | `1 AI Lead + 1 Planner + 9–50 Workers` (`invoke_subagent` / `run_workflow`) |

### Hai Chế Độ Phê Duyệt Linh Hoạt (`2A`)
- **Chế độ 1 (Đã rõ đầu ra / đặc tả kỹ thuật):** AI Lead tự thẩm định Plan `MEPS v1.0`, lưu file `.agent/plans/PLAN-<slug>.md`, rồi phóng ngay các Wave thực thi mà không làm gián đoạn bằng câu hỏi thừa.
- **Chế độ 2 (Tính năng / nghiệp vụ mới chưa khóa chi tiết):** Sau khi Planner khảo sát code thật và lưu `.agent/plans/PLAN-<slug>.md`, AI Lead trình tóm tắt kiến trúc kèm tối đa `3–4` câu hỏi trắc nghiệm A/B (gắn nhãn `(Khuyên dùng)` vào phương án tối ưu, tiết kiệm, an toàn nhất). Chỉ code sau khi có xác nhận chốt.

---

## 2. Quy Trình 5 Pha (`Planner -> DAG Waves -> QA Gate`)

```text
[Pha 1: Survey & Plan]
  AI Lead gọi Dedicated Planner (read-only) -> Khảo sát code thật & module tái sử dụng
  -> Xuất Master/Sub-Plan chuẩn MEPS v1.0 tại .agent/plans/PLAN-<slug>.md
        │
        ▼
[Pha 2: Wave Scheduling (W0 -> W1 -> ... -> Wn)]
  Kiểm tra bất biến owned_files(A) ∩ owned_files(B) = ∅ trong cùng 1 Wave
  Chọn Model (pro/inherit | flash | flash_lite) & Workspace (inherit | share | branch)
        │
        ▼
[Pha 3: Parallel Fan-Out Execution]
  Gọi song song Worker Sub-Agents cho Wave Wk (hoặc kèm 1 Continuous Monitor)
  Mỗi Worker tự chạy verification_cmd trước khi gửi báo cáo hoàn thành
        │
        ▼
[Pha 4: AI Lead QA Gate & Rework Loop]
  AI Lead đọc từng file kết quả -> đối chiếu io_contract & acceptance_criteria
  Chạy typecheck / build / test / kiem-thu-toan-dien
  Nếu LỖI hoặc THIẾU -> send_message trả thẳng conversationId bắt sửa đến khi đạt 100%
        │
        ▼
[Pha 5: Sign-Off & Delivery]
  Mọi Wave đạt 100% -> AI Lead tổng hợp báo cáo + gắn link file:///... đồng bộ App ĐT
```

---

## 3. Đặc Tả Chuẩn Ngôn Ngữ Máy `MEPS v1.0` (`10 Trường Khóa Cứng`)

Mỗi tác vụ giao cho Worker Sub-Agent bắt buộc khai báo đủ 10 trường chuẩn hóa:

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

### 3 Định Luật Bất Biến (`MEPS Hard Invariants`)
1. **Disjoint File Ownership (`owned_files(A) ∩ owned_files(B) = ∅`):** Hai Worker chạy song song trong cùng một `Wave` tuyệt đối không được chạm chung bất kỳ file nào. Mọi file nằm ngoài `owned_files` mặc định thuộc `forbidden_files`.
2. **Strict Typed I/O Contract:** Task ở `Wave Wk` chỉ được phép import/phụ thuộc vào `outputs` và `exported_symbols` đã chốt cứng trong `io_contract` của `Wave < Wk`, cấm đoán mò tên hàm hay signature.
3. **Self-Verification & Lead Rework Loop:** Worker phải tự chạy `verification_cmd` (exit code `0`) trước khi nộp qua `send_message`. AI Lead không bao giờ tin lời khai thô mà phải tự kiểm chứng lại.

---

## 4. Ma Trận Chọn Model, Workspace & Watchdog

- **Phân bổ Model theo độ khó:**
  - `pro` / `inherit`: Planner Agent, kiến trúc lõi, thuật toán, dịch ngược, debug sâu, QA tổng hợp.
  - `flash`: Module tiêu chuẩn, giao diện UI, tài liệu SOP/KB, bộ test unit.
  - `flash_lite`: Fan-out `10–50` agents quét log, trích xuất dữ liệu diện rộng, đối soát nhiều file độc lập.
- **Phân bổ Workspace:**
  - `inherit`: Dùng mặc định khi `owned_files` đã tách rời tuyệt đối giữa các Worker.
  - `share` / `branch`: Dùng khi nhiều Worker cần build, chạy test hoặc chỉnh sửa độc lập trên cùng vùng repo trước khi AI Lead nghiệm thu và gộp kết quả.
- **Đội hình 7 Agent có Watchdog (`squad-7-agent`):** Với tác vụ dài/nhiều nhánh, AI Lead có thể gắn thêm `1 Continuous Monitor` chạy `schedule` `30–40s` (tối đa `2–3` nhịp, cấm shell `sleep`) để phát hiện sớm Worker treo lệnh, lỗi `429`/timeout, hoặc mâu thuẫn số liệu giữa các nhánh và báo ngay cho AI Lead.

---

## 5. Cổng Nghiệm Thu & Vòng Lặp Bắt Sửa (`QA Gate` + `send_message`)

1. **Kiểm tra ranh giới file:** Xác nhận Worker chỉ tạo/sửa đúng danh sách `owned_files`, không chạm `forbidden_files`, không làm rò rỉ secret.
2. **Kiểm tra thực chứng:** AI Lead trực tiếp đọc file đầu ra, đối chiếu từng mục `io_contract` và `acceptance_criteria`, chạy `typecheck` / `build` / `test` (`T0 -> T1 -> T2`).
3. **Vòng lặp bắt sửa (`send_message`):** Nếu phát hiện thiếu sót, sai hợp đồng I/O, lộ secret hoặc fail test:
   - AI Lead **không spawn agent mới làm lại từ đầu** làm mất ngữ cảnh.
   - Gọi `send_message` gửi thẳng danh sách lỗi và yêu cầu kỹ thuật vào `conversationId` của đúng Worker đó để sửa đến khi đạt `100%`.
4. **Quy tắc chống treo (Zero Hang):** Mọi lệnh kiểm tra runtime giao cho Sub-Agent phải đặt `NotificationTimeoutSeconds` và hard timeout tự thoát; nếu Sub-Agent bị kẹt lệnh quá hạn không tiến triển trong log (`> 60s`), AI Lead `kill` ngay thay vì chờ dây chuyền.
