# HƯỚNG DẪN TRIỂN KHAI DỰ ÁN MỚI TRÊN ANTIGRAVITY

Ví dụ dùng tên dự án `quan-ly-kho`. Thay bằng tên của bạn (chữ thường, không dấu, nối bằng `-`).

---

## Bước 0 — Chuẩn bị một lần duy nhất

Mở Terminal trên Mac:

```bash
git --version                 # phải có git
git config --global user.name  "H3boyro"
git config --global user.email "<email-github-cua-ban>"
```

Tuỳ chọn nhưng nên có:
- **GitHub CLI** (tạo repo bằng 1 lệnh): `brew install gh` rồi `gh auth login`.
- **Claude Code** (để dùng quota Claude Pro trong terminal của Antigravity): cài theo hướng dẫn tại docs.claude.com, rồi chạy `claude` một lần để đăng nhập.
- **Gemini CLI** (tuỳ chọn, cho QA đọc log dài): `npm install -g @google/gemini-cli`.

Đưa khung Argent lên GitHub (một lần):

```bash
cd "/Users/h3boyro/Documents/CODE/Triển khai Argent code"
git init -b main && git add -A && git commit -m "chore: khởi tạo khung Argent (Hiến pháp v2.0)"
gh repo create H3boyro/argent --private --source . --push    # hoặc tạo repo "argent" trên web rồi git push
```

> Thư mục `projects/` đã nằm trong `.gitignore` nên code dự án không bị lẫn vào repo `argent`.

---

## Bước 1 — Tạo dự án

```bash
cd "/Users/h3boyro/Documents/CODE/Triển khai Argent code"
bash tao-du-an.sh quan-ly-kho
```

Script tự tạo `projects/quan-ly-kho/` với đủ `AGENTS.md`, `.agent/STATE.json`, `docs/*`, `git init`, commit khởi tạo và remote `github.com/H3boyro/quan-ly-kho`. Nếu đã cài `gh`, script hỏi có tạo repo và đẩy lên luôn không → gõ `y`.
Nếu không có `gh`: tạo repo **rỗng** tên `quan-ly-kho` tại https://github.com/new rồi chạy lệnh `git push` mà script in ra.

---

## Bước 2 — Mở dự án trong Antigravity

1. Antigravity → **File → Open Folder** → chọn đúng `…/Triển khai Argent code/projects/quan-ly-kho` (**không** mở thư mục gốc).
2. Antigravity tự nạp `AGENTS.md` của dự án (đã chứa toàn văn Hiến pháp) làm luật luôn bật.
3. Mở **Agent panel**. Chọn model ở bộ chọn model cho từng giai đoạn theo bảng dưới.

> **Về quota:** model Claude chọn trong Agent panel của Antigravity (nếu có) dùng hạn mức của Antigravity/Google. Muốn dùng hạn mức **Claude Pro** của bạn, chạy `claude` trong **Terminal tích hợp** của Antigravity (Terminal → New Terminal).

---

## Bước 3 — Chạy quy trình theo giai đoạn

Mỗi giai đoạn: **mở cuộc trò chuyện mới**, chọn đúng model, dán câu lệnh mẫu. Agent sẽ tự đọc `AGENTS.md` và `STATE.json`.

### 3.1 BA & Architect — Gemini 3.1 Pro (Agent panel)
```
Vai trò: BA & Architect. Đây là ý tưởng của tôi: <mô tả dự án, người dùng, tính năng chính, công nghệ mong muốn nếu có>.
Hãy viết docs/01-PRD.md, sau đó docs/02-ARCHITECTURE.md. Thông tin nào thiếu thì ghi vào docs/OPEN_QUESTIONS.md và hỏi tôi, không tự bịa.
Làm trên nhánh chore/TASK-000-spec. Cập nhật .agent/STATE.json và .agent/HANDOFF.md khi xong.
```
→ Trả lời các câu hỏi trong `OPEN_QUESTIONS.md` cho đến khi PRD và kiến trúc đầy đủ.

### 3.2 Review kiến trúc — Claude Opus 5.5 (một lần)
Trong terminal tích hợp: `claude` (chọn Opus bằng lệnh `/model`), rồi dán:
```
Vai trò: Reviewer kiến trúc. Review docs/01-PRD.md và docs/02-ARCHITECTURE.md: tìm mâu thuẫn, thiếu sót, rủi ro bảo mật, điểm khó mở rộng.
Ghi kết luận vào mục "Kết quả review kiến trúc". Không sửa code. Cập nhật STATE.json và HANDOFF.md.
```
→ Bạn đọc kết luận, quyết định sửa gì; gộp nhánh `chore/TASK-000-spec` vào `main` qua Pull Request.

### 3.3 Planner — Gemini 3.1 Pro
```
Vai trò: Planner. Từ 01-PRD.md và 02-ARCHITECTURE.md, chia thành các task nhỏ trong docs/03-TASKS.md theo đúng mẫu
(mỗi task có Allowed Files, Definition of Done, lệnh test cụ thể, phụ thuộc). Cập nhật STATE.json: active_task = task đầu tiên, next_exact_action rõ ràng.
```

### 3.4 Vòng lặp cho MỖI task

| Bước | Model | Câu lệnh mẫu |
|---|---|---|
| Code | Claude Sonnet 5.5 (`claude` trong terminal) | `Vai trò: Coder. Làm TASK-001 trong docs/03-TASKS.md trên nhánh feat/TASK-001. Chỉ sửa Allowed Files. Chạy lệnh test trong Definition of Done, dán exit code làm bằng chứng. Cập nhật STATE.json (coder_model) và HANDOFF.md.` |
| Review | **Khác model với Coder**: Gemini 3.1 Pro (Agent panel) hoặc Claude Opus 5.5 | `Vai trò: Reviewer & Security. Review nhánh feat/TASK-001 so với main: đúng Allowed Files, đúng kiến trúc, không lộ secret, có bằng chứng test. Ghi kết luận DUYỆT/TỪ CHỐI + lý do vào HANDOFF.md, cập nhật reviewer_model. Không sửa code.` |
| QA | Claude Sonnet 5.5 hoặc Gemini 3.1 Pro | `Vai trò: QA. Kiểm chứng TASK-001 theo Definition of Done, chạy test thật, ghi bằng chứng vào docs/04-RELEASE-REPORT.md. Không sửa code nghiệp vụ.` |
| Gộp | Bạn | Tạo Pull Request `feat/TASK-001` → `main` trên GitHub (hoặc `gh pr create --fill`), xem lại rồi Merge. |

- Bị **TỪ CHỐI**: quay lại bước Code (retry_count +1). Vòng thứ 2 → dùng Claude Opus 5.5. Vòng thứ 3 vẫn hỏng → agent dừng, bạn xử lý.
- Log quá dài: dùng Gemini Flash / Gemini CLI để tóm tắt trước khi đưa cho Claude.

---

## Bước 4 — Khi hết quota hoặc bị ngắt giữa chừng

`STATE.json` được cập nhật sau mỗi bước, nên chỉ cần:
- Claude Code: `claude --continue`, hoặc mở phiên mới và dán `resume_command` trong `.agent/STATE.json`.
- Agent panel Antigravity / Gemini CLI: mở cuộc trò chuyện mới, dán `resume_command`.

Nếu agent báo `lock` đang thuộc agent khác mà bạn chắc chắn phiên đó đã chết: mở `.agent/STATE.json`, đặt `"lock": null`, rồi chạy lại.

---

## Bước 5 — Phát hành
Khi mọi task `done`:
```
Vai trò: QA & Verification. Chạy toàn bộ test và kịch bản E2E, hoàn thiện docs/04-RELEASE-REPORT.md với bằng chứng thật (lệnh, exit code, HTTP status).
```
Sau đó tạo tag phiên bản: `git tag v1.0.0 && git push --tags`.

---

## Sửa Hiến pháp sau này
1. Nói với Claude: "Tôi muốn sửa Hiến pháp: …". Claude soạn đề xuất và **chờ bạn xác nhận** mới ghi.
2. Sau khi ghi: `bash dong-bo-luat.sh` để đồng bộ sang mọi dự án, rồi commit trong từng dự án trên nhánh `chore/…`.
