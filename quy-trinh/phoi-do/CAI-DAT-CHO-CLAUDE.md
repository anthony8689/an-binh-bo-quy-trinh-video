# Cài quy trình "Video ảnh phối đồ" — hướng dẫn dành cho Claude

Bạn là Claude (Claude Code / tab Code của ứng dụng Claude) trên máy của khách. Khách vừa dán một câu nhờ bạn cài quy trình này. Hãy làm ĐÚNG từng bước dưới đây, tự chạy lệnh, KHÔNG bắt khách gõ lệnh. Nói với khách bằng tiếng Việt, xưng "em", gọi "anh/chị", câu ngắn, không thuật ngữ.

- Gói: `phoi-do-ai` phiên bản **1.2** (13,9 MB)
- Tải: https://raw.githubusercontent.com/anthony8689/an-binh-bo-quy-trinh-video/main/quy-trinh/phoi-do/phoi-do-ai.zip
- Mã băm SHA-256: `e04e2d78a5f6b9ced9e5895a9a7fc562b702467c9eb08386e831d79010cd9d54`
- Agent kèm theo: `phoi-do-cham-dung`, `phoi-do-giam-sat`, `phoi-do-soi-mat`, `phoi-do-soi-trang-phuc`, `phoi-do-thiet-ke`

Quy ước: `<HOME>` là thư mục người dùng (Windows: `%USERPROFILE%`, ví dụ `C:\Users\Lan`; Mac: `~`). Trên Mac dùng `python3` ở mọi chỗ ghi `python`. Mọi lệnh chạy được trong công cụ dòng lệnh của bạn (Windows: PowerShell hoặc Git Bash; Mac: Terminal/zsh).

## Bước 1 — Báo khách
Nói: "Em bắt đầu cài quy trình Video ảnh phối đồ, khoảng 3–5 phút. Anh/chị chờ em chút nhé."

## Bước 2 — Tải gói và kiểm mã băm
Tạo thư mục tạm `<HOME>/.claude/_tai-phoi-do-ai` rồi tải tệp zip vào đó:
- Windows (PowerShell): `curl.exe -L -o "$env:USERPROFILE\.claude\_tai-phoi-do-ai\phoi-do-ai.zip" "https://raw.githubusercontent.com/anthony8689/an-binh-bo-quy-trinh-video/main/quy-trinh/phoi-do/phoi-do-ai.zip"`
- Mac: `curl -L -o ~/.claude/_tai-phoi-do-ai/phoi-do-ai.zip "https://raw.githubusercontent.com/anthony8689/an-binh-bo-quy-trinh-video/main/quy-trinh/phoi-do/phoi-do-ai.zip"`

Kiểm mã băm phải đúng `e04e2d78a5f6b9ced9e5895a9a7fc562b702467c9eb08386e831d79010cd9d54`:
- Windows: `(Get-FileHash "$env:USERPROFILE\.claude\_tai-phoi-do-ai\phoi-do-ai.zip" -Algorithm SHA256).Hash.ToLower()`
- Mac: `shasum -a 256 ~/.claude/_tai-phoi-do-ai/phoi-do-ai.zip`

Sai mã băm → tải lại 1 lần; vẫn sai thì DỪNG, báo khách "tệp tải về bị lỗi, anh/chị nhắn người bán giúp em".

## Bước 3 — Giải nén và cài skill
Giải nén zip trong thư mục tạm → ra thư mục `phoi-do-ai/`:
- Windows (PowerShell): `Expand-Archive -Path "$env:USERPROFILE\.claude\_tai-phoi-do-ai\phoi-do-ai.zip" -DestinationPath "$env:USERPROFILE\.claude\_tai-phoi-do-ai" -Force` (KHÔNG dùng `tar` của Git Bash: nó không mở được zip)
- Mac: `cd ~/.claude/_tai-phoi-do-ai && unzip -o -q phoi-do-ai.zip`
- Nếu đã có `<HOME>/.claude/skills/phoi-do-ai/`: đọc dòng "phiên bản" trong `PHIEN-BAN.txt` của nó. Cùng phiên bản 1.2 → báo "đã cài bản mới nhất", bỏ qua bước 3–4. Khác → DỜI (không xóa) thư mục cũ sang `<HOME>/.claude/skill-ban-cu/phoi-do-ai-<phiên bản cũ>/` (KHÔNG để bản cũ trong `skills/`, Claude sẽ nạp 2 skill trùng tên).
- Chép cả thư mục `phoi-do-ai/` vào `<HOME>/.claude/skills/phoi-do-ai/`.
- Kiểm đủ: `SKILL.md`, `mau/video-mau.mp4`, `mau/TO-SO-MAU.md`, `BAI-HOC.md`, thư mục `agents/`, `scripts/`. Thiếu → DỪNG, báo khách.

## Bước 4 — Cài agent
Chép mọi tệp `<HOME>/.claude/skills/phoi-do-ai/agents/*.md` vào `<HOME>/.claude/agents/` (tạo thư mục nếu chưa có). Agent cùng tên đã có thì dời bản cũ sang `<HOME>/.claude/skill-ban-cu/agents/` trước khi chép.

## Bước 5 — Kiểm công cụ trên máy
1. **Python 3.9+**: `python --version` (Mac: `python3 --version`). Trên Windows, nếu đường dẫn python nằm trong `WindowsApps` thì coi như CHƯA có.
   Chưa có → Windows: `winget install Python.Python.3.12 --scope user`; Mac: `brew install python` (chưa có Homebrew thì nói khách cài từ https://brew.sh). Cài xong cần mở lại cửa sổ lệnh.
2. **ffmpeg**: `ffmpeg -version`. Chưa có → Windows: `winget install Gyan.FFmpeg --scope user`; Mac: `brew install ffmpeg`.
3. **Thư viện Python**: `python -m pip install --user numpy pillow` (Mac: `python3 -m pip install --user numpy pillow`; nếu báo "externally-managed" thì thêm `--break-system-packages`).
4. **Tự kiểm của gói**: `python -X utf8 <HOME>/.claude/skills/phoi-do-ai/scripts/kiem_may.py`. Mã 0 = đủ; mã 1 = làm theo dòng "thiếu" nó in ra (lệnh cài thiếu gì tự cài được thì tự cài, không cần quyền quản trị), rồi chạy lại tới khi đủ. Câu "card NVIDIA" hay "CPU" là bình thường: máy không card vẫn dựng được, chỉ chậm hơn.
Không cài gì cần quyền quản trị; nếu bắt buộc thì nói rõ cho khách tự bấm.

## Bước 6 — Trình duyệt và Muse
Quy trình tạo ảnh/clip trên **Muse (muse.ai)** qua tiện ích **Claude in Chrome**. Kiểm:
- Bạn có công cụ trình duyệt `mcp__claude-in-chrome__*` không (tìm bằng ToolSearch "claude-in-chrome"). Có → gọi danh sách trình duyệt; thấy Chrome kết nối là đạt.
- Chưa có → hướng dẫn khách từng bước: (1) mở Chrome, (2) vào https://claude.ai/chrome cài tiện ích "Claude in Chrome", (3) đăng nhập tiện ích bằng tài khoản Claude, (4) trong Chrome vào https://muse.ai và đăng nhập tài khoản Muse của khách. Xong khách nhắn "xong" thì kiểm lại.
- KHÔNG đăng nhập hộ, không gõ mật khẩu, không mua gói.

## Bước 7 — Đặt video mẫu cho khách xem
Video mẫu nằm ở `<HOME>/.claude/skills/phoi-do-ai/mau/video-mau.mp4` (tờ so từng cảnh: `mau/TO-SO-MAU.md`). Mở video cho khách xem (Windows: `start "" "<đường dẫn>"`; Mac: `open "<đường dẫn>"`) và nói: "Đây là video mẫu, video của anh/chị sẽ ra giống như vậy."

## Bước 8 — Dọn và báo khách
- Xóa thư mục tạm `<HOME>/.claude/_tai-phoi-do-ai` (chỉ thư mục tạm này).
- Báo khách đúng mẫu sau (thay chỗ trong ngoặc):

> Em đã cài xong **Video ảnh phối đồ** (bản 1.2).
> - Máy: (đủ / còn thiếu gì) · Dựng bằng: (card NVIDIA / CPU)
> - Chrome + Muse: (đã sẵn / anh/chị cần làm: …)
> - Video mẫu: (đường dẫn)
>
> **Cách dùng:** mở một chat Claude MỚI (để Claude nạp quy trình), rồi gõ:
> 1. Trong Chrome: cài tiện ích "Claude in Chrome" và đăng nhập muse.ai.
> 2. Mở Claude, gõ:  Làm video phối đồ cho shop, chủ đề "đi làm mùa đông"
> 3. Claude sẽ hỏi: đã có người mẫu AI chưa, và xin ảnh hoặc link sản phẩm quần áo (5–6 món là đẹp nhất).
> Khoảng 30 phút có video.
>
> Cập nhật bản mới sau này: dán lại đúng câu cài lúc nãy.

## Nếu lỗi
- Không tải được (mạng, tường lửa): thử lại 1 lần, rồi báo khách kèm nguyên văn lỗi.
- Bước nào không làm được: dừng ở đó, nói rõ đã xong bước nào, còn bước nào, khách cần làm gì. Không đoán, không bỏ qua bước.
