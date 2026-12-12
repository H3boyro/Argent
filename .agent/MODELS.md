# PHÂN VAI MODEL

> File này tách khỏi Hiến pháp vì model thay đổi thường xuyên. Chỉ cập nhật khi chủ sở hữu yêu cầu và xác nhận.
> Cập nhật lần cuối: 2026-12-12

| Vai trò | Model chính | Nâng cấp / dự phòng | Ghi chú |
|---|---|---|---|
| 1. BA & Architect | Gemini 3.1 Pro | — | Ngữ cảnh lớn, đọc tài liệu nghiệp vụ/repo tham khảo; giữ quota Claude. |
| 1b. Review kiến trúc (1 lần/dự án) | Claude Opus 5.5 | — | Soát chéo `01-PRD.md` và `02-ARCHITECTURE.md` trước khi chia task. |
| 2. Planner | Gemini 3.1 Pro | Claude Sonnet 5.5 | Tạo `03-TASKS.md` (có Allowed Files, Definition of Done) và cập nhật `STATE.json`. |
| 3. Coder | Claude Sonnet 5.5 | Claude Opus 5.5 từ vòng sửa thứ 2 | Ưu tiên Claude Code trong terminal để dùng quota Claude Pro. |
| 4. Reviewer & Security | Khác model với Coder | — | Opus 5.5 review code của Sonnet, hoặc Gemini 3.1 Pro review code của Claude. |
| 5a. QA – viết & chạy test | Claude Sonnet 5.5 hoặc Gemini 3.1 Pro | — | Không dùng model nhẹ để viết test (dễ "pass" giả). |
| 5b. QA – đọc log dài, đối chiếu PRD | Gemini Flash | Gemini 3.1 Pro khi lỗi mơ hồ | Không làm đầy ngữ cảnh của Claude. |
| Tác vụ phụ (tóm tắt, định dạng) | Claude Haiku 5.5 / Gemini Flash | — | |

## Mẹo giữ quota
- Mỗi task một phiên/cuộc trò chuyện mới; nối tiếp bằng `resume_command` trong `STATE.json`.
- Chỉ tăng mức suy luận cho kiến trúc, review bảo mật, bug khó.
- Chỉ đưa đúng file cần đọc (task hiện tại, spec liên quan), không đưa cả repo.
