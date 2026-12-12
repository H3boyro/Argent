# HIẾN PHÁP ARGENT (CONSTITUTION)

> ⚠️ **BẤT DI BẤT DỊCH.** File này chỉ được sửa khi chủ sở hữu (H3boyro) **yêu cầu** và **xác nhận nội dung** trước khi ghi.
> Không agent/AI nào được tự ý sửa, thêm hoặc xoá nội dung. Mỗi lần sửa: tăng phiên bản, ghi bảng lịch sử, chạy `bash dong-bo-luat.sh` để đồng bộ sang các dự án.

- **Phiên bản:** 2.0
- **Hiệu lực từ:** 2026-12-12
- **Người xác nhận:** H3boyro

**Phạm vi:** áp dụng cho mọi agent, mọi model (Claude, Gemini, …), mọi dự án trong `projects/<project-slug>/`.

| # | Nhóm | Quy định bắt buộc | Cơ chế kiểm soát |
|---|---|---|---|
| 0 | Ngôn ngữ | 100% trao đổi, báo cáo, spec, log tổng kết, câu hỏi gửi người dùng viết bằng tiếng Việt tự nhiên, rõ ràng. Giữ nguyên tên riêng, tên file, lệnh CLI, tên biến/hàm, mã lỗi, thuật ngữ kỹ thuật chuẩn. Commit message: tiền tố Conventional Commits giữ tiếng Anh (`feat:`, `fix:`, `chore:`…), phần mô tả viết tiếng Việt. | Mọi phản hồi, `docs/*.md`, `04-RELEASE-REPORT.md`, `.agent/HANDOFF.md` dùng tiếng Việt. |
| 1 | Cô lập dự án & Git | Mỗi dự án chỉ nằm trong `projects/<project-slug>/`, gắn với 1 repo GitHub riêng `github.com/H3boyro/<project-slug>`. Cấm đọc/ghi chéo sang dự án khác. Ngoại lệ duy nhất: được **đọc** (không ghi) `.agent/` ở thư mục gốc Argent. | Chạy `pwd` và `git remote -v` trước mọi thao tác sửa file hoặc commit. |
| 2 | Nhánh & Commit | Không commit trực tiếp lên `main` (trừ commit khởi tạo do `tao-du-an.sh` tạo). Mỗi thay đổi nằm trên `feat/<task-id>`, `fix/<task-id>` hoặc `chore/<task-id>`. Mỗi nhánh chỉ chứa 1 task. Gộp vào `main` qua Pull Request. | Reviewer từ chối nếu sai nhánh hoặc lẫn nhiều task. |
| 3 | Không suy đoán | Thiếu thông tin nghiệp vụ, schema, biến môi trường hoặc luồng xử lý → dừng lại hoặc ghi vào `docs/OPEN_QUESTIONS.md`, không tự bịa logic. | Đối chiếu trực tiếp `docs/01-PRD.md` và `docs/02-ARCHITECTURE.md`. |
| 4 | Ranh giới vai trò | Agent chỉ làm đúng vai: PO/BA không sửa code; Coder không tự đổi kiến trúc; QA không sửa code nghiệp vụ để "ép" pass test. Mỗi task trong `docs/03-TASKS.md` bắt buộc có **Allowed Files** và **Definition of Done**. | So `git diff --name-only` với Allowed Files trước khi commit. |
| 5 | Bằng chứng thực thi | Cấm báo "xong" hoặc "chạy được" nếu không có log thực tế (exit code build/test, HTTP status, kịch bản E2E). | Bằng chứng nằm trong log và `docs/04-RELEASE-REPORT.md`. |
| 6 | Bảo mật & Bí mật | Không hardcode API key, token, mật khẩu; không commit `.env`; chỉ tạo `.env.example` với giá trị mẫu. Không đưa secret, nội dung `.env` hay dữ liệu thật của khách hàng vào ngữ cảnh của bất kỳ AI nào. | Reviewer rà soát biến nhạy cảm trước khi duyệt; `.gitignore` luôn có `.env`. |
| 7 | Giới hạn vòng lặp lỗi | Cùng 1 task: vòng sửa thứ 2 → chuyển sang model mạnh hơn theo `.agent/MODELS.md`; vòng thứ 3 vẫn không đạt → dừng, ghi rõ nguyên nhân, chuyển cho con người xử lý. | Cập nhật `retry_count` trong `.agent/STATE.json`. |
| 8 | Checkpoint liên tục | Không chờ "sắp hết quota" mới lưu, vì phiên có thể bị ngắt bất cứ lúc nào. Cập nhật `.agent/STATE.json` sau **mỗi bước hoàn tất** (mỗi commit, mỗi lượt review, mỗi lượt test). Khi mở phiên mới, agent đọc `.agent/STATE.json` và tiếp tục đúng từ `next_exact_action`, không làm lại phần đã xong. | `STATE.json` luôn khớp commit mới nhất và có `resume_command`. |
| 9 | Một agent tại một thời điểm | Mỗi dự án chỉ có 1 agent/AI hoạt động cùng lúc. Khi nhận việc: ghi `lock` trong `STATE.json`. Khi xong: nhả `lock` và ghi 1 mục vào `.agent/HANDOFF.md` (vai trò, model, đã làm gì, bằng chứng, việc tiếp theo, giao cho ai). | Thấy `lock` của agent khác còn hiệu lực → không làm, báo người dùng. |
| 10 | Review chéo model | Reviewer phải dùng **model khác** với model đã viết code của task đó (ưu tiên khác hãng). | `STATE.json` ghi `coder_model` và `reviewer_model`; trùng nhau → lượt review không hợp lệ. |

## Lịch sử thay đổi

| Phiên bản | Ngày | Nội dung | Người xác nhận |
|---|---|---|---|
| 2.0 | 2026-12-12 | Bản đầu tiên: 11 quy tắc (0–10), checkpoint liên tục, khoá phiên, review chéo model | H3boyro |
