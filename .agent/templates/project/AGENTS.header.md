# DỰ ÁN {{SLUG}} — HƯỚNG DẪN CHO MỌI AI

> File này được tạo tự động bởi `tao-du-an.sh` và đồng bộ bởi `dong-bo-luat.sh`. Không sửa tay phần Hiến pháp bên dưới.

## Khởi động mỗi phiên (bắt buộc, theo thứ tự)
1. Giao tiếp 100% bằng tiếng Việt.
2. Chạy `pwd` và `git remote -v`; xác nhận đang ở dự án `{{SLUG}}` và remote là `github.com/H3boyro/{{SLUG}}`.
3. Đọc `.agent/STATE.json`. Nếu `lock` đang thuộc agent khác và chưa nhả → dừng, báo người dùng.
4. Ghi `lock` của mình vào `STATE.json` (vai trò, model, thời điểm).
5. Chỉ đọc thêm các file cần cho bước hiện tại: `docs/01-PRD.md`, `docs/02-ARCHITECTURE.md`, `docs/03-TASKS.md` (đúng task đang làm).
6. Làm tiếp đúng từ `next_exact_action`.

## Kết thúc mỗi bước (bắt buộc)
- Cập nhật `.agent/STATE.json` (stage, branch, last_commit, completed/pending, next_exact_action, retry_count).
- Khi xong lượt của mình: nhả `lock`, ghi 1 mục vào `.agent/HANDOFF.md`.

## Tài liệu dự án
| File | Vai trò ghi | Nội dung |
|---|---|---|
| `docs/01-PRD.md` | BA | Yêu cầu nghiệp vụ |
| `docs/02-ARCHITECTURE.md` | Architect | Kiến trúc, công nghệ, schema, API contract |
| `docs/03-TASKS.md` | Planner | Danh sách task, Allowed Files, Definition of Done |
| `docs/OPEN_QUESTIONS.md` | Mọi vai | Câu hỏi cần chủ sở hữu trả lời |
| `docs/04-RELEASE-REPORT.md` | QA | Bằng chứng chạy thật, kết quả test |
| `.agent/MODELS.md` | (chỉ đọc) | Model dùng cho từng vai |

---

