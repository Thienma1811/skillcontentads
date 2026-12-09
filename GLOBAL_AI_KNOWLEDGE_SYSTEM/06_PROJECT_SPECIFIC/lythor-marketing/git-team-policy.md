---
trigger: always_on
alwaysApply: true
description: "[PROJECT-SPECIFIC RULE] Quy tắc bắt buộc khi phối hợp phát triển dự án Lythor Marketing trên nhánh coder-dev cùng Anh Duy"
---

# Quy Tắc Bất Di Bất Dịch Phối Hợp Git & Kiến Trúc (Lythor Marketing — `coder-dev`)

> **[PROJECT-SPECIFIC RULE — KHÔNG CÀI VÀO GLOBAL]**  
> Nguồn gốc: `d:\2. Antigravity\.agent\rules\git-team-policy.md`.  
> Chỉ đặt quy tắc này trong `<lythor-marketing-workspace>/.agent/rules/git-team-policy.md`, **KHÔNG** cài vào `~/.gemini/config/rules/`.

1. **Phân nhánh nghiêm ngặt (`coder-dev`)**:
   - CHỈ làm việc và push lên nhánh `coder-dev` (hoặc nhánh con `feat/*` tách từ `coder-dev`).
   - **TUYỆT ĐỐI CẤM** push trực tiếp hoặc `push --force` vào nhánh `main` và `be-ha` của chủ dự án (Anh Duy).

2. **Đồng bộ đầu buổi làm việc**:
   - Đầu mỗi buổi trước khi sửa bất kỳ file nào: luôn chạy `git fetch origin && git merge origin/main` để đồng bộ bản mới nhất từ chủ dự án, triệt tiêu xung đột code.

3. **Kiến trúc tách Module & Hạn chế chạm file dùng chung**:
   - Khi code tính năng mới: ưu tiên tách file riêng (`src/main/<module>.ts`, `src/renderer/components/...`), hạn chế sửa tràn lan hoặc chạy auto-format đổi toàn bộ khoảng trắng các file dùng chung (`src/main/index.ts`, `src/preload/index.ts`, `src/renderer/App.tsx`, `src/renderer/types.ts`).

4. **Bảo toàn luồng bắn tin Zalo trực tiếp từ mọi SĐT**:
   - Mọi SĐT trong Kho (kể cả Số Thô) đều phải giữ nguyên khả năng bắn tin Zalo trực tiếp; bộ lọc chỉ dùng để xếp thứ tự ưu tiên, không bắt buộc.

5. **Kiểm tra TypeScript & Bảo mật trước khi Commit / Push**:
   - Trước mỗi lần `git commit` & `git push origin coder-dev`: bắt buộc chạy `npm run typecheck` đạt `0` lỗi và không bao giờ commit file khóa riêng tư, `.env` hay dữ liệu phiên cá nhân.
