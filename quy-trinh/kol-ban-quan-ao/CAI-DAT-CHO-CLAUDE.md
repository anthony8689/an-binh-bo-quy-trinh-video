# Cài quy trình "Video KOL bán quần áo" — hướng dẫn dành cho Claude

Bạn là Claude (Claude Code / tab Code của ứng dụng Claude) trên máy của khách. Khách vừa dán một câu nhờ bạn cài quy trình này. Làm ĐÚNG từng bước dưới đây theo thứ tự, tự chạy lệnh, KHÔNG bắt khách gõ lệnh. Nói với khách bằng tiếng Việt, xưng "em", gọi "anh/chị", câu ngắn, không thuật ngữ. Ghi nhớ kết quả từng bước để điền tin báo ở Bước 8.

- Gói: `kol-ban-quan-ao-ai` phiên bản **1.0** (11,3 MB)
- Tải: https://raw.githubusercontent.com/anthony8689/an-binh-bo-quy-trinh-video/main/quy-trinh/kol-ban-quan-ao/kol-ban-quan-ao-ai.zip
- Mã băm SHA-256: `ca6c1d5a6a8add48199c45d28cd6e36c133e538f96aa7be66e4b07fe6cad0da5`
- Agent kèm theo: `kol-ban-quan-ao-giam-sat`, `kol-ban-quan-ao-soi-loi`, `kol-ban-quan-ao-soi-mat`, `kol-ban-quan-ao-soi-trang-phuc`

Quy ước: `<HOME>` là thư mục người dùng (Windows: `$env:USERPROFILE`, ví dụ `C:\Users\Lan`; Mac: `~`). Lệnh Windows dưới đây là **PowerShell** (nếu công cụ dòng lệnh của bạn là Bash: ghi khối lệnh ra tệp `.ps1` rồi chạy `powershell -NoProfile -ExecutionPolicy Bypass -File <tệp>`, hoặc bọc bằng nháy ĐƠN `powershell -NoProfile -Command '<lệnh>'` — nháy kép làm Bash nuốt `$`). Mỗi khối lệnh tự gán lại biến nó dùng (shell có thể mới mỗi lần). Trên Mac dùng `python3` ở mọi chỗ ghi `python`.

## Bước 1 — Báo khách
Nói: "Em bắt đầu cài quy trình Video KOL bán quần áo, thường 1–3 phút. Anh/chị chờ em chút nhé."

## Bước 2 — Tải gói và kiểm mã băm
Windows:
```
$T = "$env:USERPROFILE\.claude\_tai-kol-ban-quan-ao-ai"; New-Item -ItemType Directory -Force -Path $T | Out-Null
curl.exe -L -o "$T\kol-ban-quan-ao-ai.zip" "https://raw.githubusercontent.com/anthony8689/an-binh-bo-quy-trinh-video/main/quy-trinh/kol-ban-quan-ao/kol-ban-quan-ao-ai.zip"
(Get-FileHash "$T\kol-ban-quan-ao-ai.zip" -Algorithm SHA256).Hash.ToLower()
```
Mac:
```
T=~/.claude/_tai-kol-ban-quan-ao-ai; mkdir -p "$T"
curl -L -o "$T/kol-ban-quan-ao-ai.zip" "https://raw.githubusercontent.com/anthony8689/an-binh-bo-quy-trinh-video/main/quy-trinh/kol-ban-quan-ao/kol-ban-quan-ao-ai.zip"
shasum -a 256 "$T/kol-ban-quan-ao-ai.zip"
```
Mã băm phải đúng `ca6c1d5a6a8add48199c45d28cd6e36c133e538f96aa7be66e4b07fe6cad0da5`. Sai → tải lại 1 lần; vẫn sai thì xóa thư mục tạm, DỪNG, báo khách "tệp tải về bị lỗi, anh/chị nhắn người bán giúp em".

## Bước 3 — Kiểm bản đang có, giải nén, cài skill
**3a. Bản đang có.** Đọc phiên bản đã cài (nếu có):
- Windows: `$P="$env:USERPROFILE\.claude\skills\kol-ban-quan-ao-ai\PHIEN-BAN.txt"; if (Test-Path $P) { ([IO.File]::ReadAllLines($P,[Text.Encoding]::UTF8))[0] }` (cách này giữ đúng dấu tiếng Việt)
- Mac: `head -1 ~/.claude/skills/kol-ban-quan-ao-ai/PHIEN-BAN.txt 2>/dev/null`
Dòng đầu có dạng `kol-ban-quan-ao-ai phiên bản X.Y — …`. Nếu X.Y = 1.0: ghi "đã cài bản mới nhất", bỏ 3b–3c, làm tiếp 3d và **Bước 4** (chép lại agent phòng khi bị xóa), rồi Bước 5–8. Khác hoặc chưa có → làm tiếp 3b.

**3b. Dời bản cũ (nếu có), không xóa:**
- Windows: `$D="$env:USERPROFILE\.claude\skills\kol-ban-quan-ao-ai"; $C="$env:USERPROFILE\.claude\skill-ban-cu"; if (Test-Path $D) { New-Item -ItemType Directory -Force -Path $C | Out-Null; Move-Item $D "$C\kol-ban-quan-ao-ai-$(Get-Date -Format yyyyMMdd-HHmmss)" }`
- Mac: `D=~/.claude/skills/kol-ban-quan-ao-ai; [ -d "$D" ] && mkdir -p ~/.claude/skill-ban-cu && mv "$D" ~/.claude/skill-ban-cu/kol-ban-quan-ao-ai-$(date +%Y%m%d-%H%M%S)`
(Bản cũ KHÔNG được nằm trong `skills/`, nếu không Claude nạp 2 skill trùng tên.)

**3c. Giải nén thẳng vào thư mục skills** (zip đã chứa sẵn thư mục `kol-ban-quan-ao-ai/`, nên không bị lồng):
- Windows: `$T = "$env:USERPROFILE\.claude\_tai-kol-ban-quan-ao-ai"; New-Item -ItemType Directory -Force -Path "$env:USERPROFILE\.claude\skills" | Out-Null; Expand-Archive -Path "$T\kol-ban-quan-ao-ai.zip" -DestinationPath "$env:USERPROFILE\.claude\skills" -Force` (KHÔNG dùng `tar` của Git Bash: nó không mở được zip)
- Mac: `T=~/.claude/_tai-kol-ban-quan-ao-ai; mkdir -p ~/.claude/skills && unzip -o -q "$T/kol-ban-quan-ao-ai.zip" -d ~/.claude/skills`

**3d. Kiểm đủ** trong `<HOME>/.claude/skills/kol-ban-quan-ao-ai/`: `SKILL.md`, `PHIEN-BAN.txt`, `BAI-HOC.md`, `mau/video-mau.mp4`, `mau/TO-SO-MAU.md`, thư mục `agents/` và `scripts/`. Thiếu → DỪNG, báo khách.

## Bước 4 — Cài agent
Chép từng tệp `agents/*.md` của gói vào `<HOME>/.claude/agents/`; tệp cùng tên đã có thì dời bản cũ sang `<HOME>/.claude/skill-ban-cu/agents/` kèm hậu tố giờ:
- Windows:
```
$A="$env:USERPROFILE\.claude\agents"; $B="$env:USERPROFILE\.claude\skill-ban-cu\agents"; New-Item -ItemType Directory -Force -Path $A,$B | Out-Null
Get-ChildItem "$env:USERPROFILE\.claude\skills\kol-ban-quan-ao-ai\agents\*.md" | ForEach-Object { $O=Join-Path $A $_.Name; if (Test-Path $O) { Move-Item $O (Join-Path $B ($_.BaseName + "-" + (Get-Date -Format yyyyMMdd-HHmmss) + ".md")) }; Copy-Item $_.FullName $A }
```
- Mac:
```
A=~/.claude/agents; B=~/.claude/skill-ban-cu/agents; mkdir -p "$A" "$B"
for f in ~/.claude/skills/kol-ban-quan-ao-ai/agents/*.md; do n=$(basename "$f"); [ -f "$A/$n" ] && mv "$A/$n" "$B/${n%.md}-$(date +%Y%m%d-%H%M%S).md"; cp "$f" "$A/"; done
```
Xong xóa thư mục tạm `<HOME>/.claude/_tai-kol-ban-quan-ao-ai` (chỉ thư mục tạm này).

## Bước 5 — Kiểm công cụ trên máy
1. **Python 3.10+**: Windows `(Get-Command python -ErrorAction SilentlyContinue).Source` rồi `python --version`; Mac `python3 --version`. Windows: không có, hoặc đường dẫn chứa `WindowsApps` = CHƯA có.
2. **ffmpeg**: `ffmpeg -version`.
3. **Thiếu Python hoặc ffmpeg**: cài không cần quyền quản trị — Windows `winget install Python.Python.3.12 --scope user` / `winget install Gyan.FFmpeg --scope user`; Mac `brew install python ffmpeg` (chưa có Homebrew: nói khách cài từ https://brew.sh). Cài xong, lệnh mới chưa nhận ngay trong phiên này → nói khách: "Anh/chị đóng ứng dụng Claude, mở lại, rồi dán lại đúng câu cài lúc nãy; em sẽ làm tiếp (phần đã cài sẽ tự bỏ qua)." rồi DỪNG ở đây.
4. **Thư viện Python**: `python -m pip install --user numpy pillow opencv-python-headless faster-whisper` (Mac: `python3 -m pip …`; báo "externally-managed" thì thêm `--break-system-packages`). Thư viện đã có sẵn thì pip tự bỏ qua trong vài giây, vẫn cứ chạy. Video đầu tiên sẽ tự tải thêm bộ nghe giọng (~1,5–3 GB): báo khách trước.
5. **Tự kiểm của gói**: `python -X utf8 "<HOME>/.claude/skills/kol-ban-quan-ao-ai/scripts/kiem_may.py"`. Mã 0 = đủ; mã 1 = làm theo dòng "thiếu" nó in ra rồi chạy lại tới khi đủ. "Card NVIDIA" hay "CPU" đều được: máy không card vẫn dựng, chỉ chậm hơn.

## Bước 6 — Trình duyệt và Muse
Quy trình tạo ảnh/clip trên **Muse (muse.ai)** qua tiện ích **Claude in Chrome**.
- Tìm công cụ `mcp__claude-in-chrome__*` (ToolSearch "claude-in-chrome"), gọi danh sách trình duyệt đã kết nối. Có ít nhất 1 → "Chrome: đã kết nối" (KHÔNG chọn hay mở trình duyệt nào lúc cài). Có từ 2 trình duyệt trở lên → nhắc khách: khi làm video, em sẽ hỏi anh/chị dùng Chrome nào (chọn cái đã đăng nhập Muse).
- Không có công cụ hoặc không có trình duyệt nào → hướng dẫn khách: (1) mở Chrome, (2) vào https://claude.ai/chrome cài tiện ích "Claude in Chrome", (3) đăng nhập tiện ích bằng tài khoản Claude.
- Muse: lúc cài KHÔNG kiểm được khách đã đăng nhập chưa → luôn nhắc khách "trong Chrome mở https://muse.ai và đăng nhập tài khoản Muse của anh/chị (nếu chưa)".
- KHÔNG đăng nhập hộ, không gõ mật khẩu, không mua gói.

## Bước 7 — Đặt video mẫu vào thư mục của khách và cho xem
Video mẫu gốc: `<HOME>/.claude/skills/kol-ban-quan-ao-ai/mau/` (`video-mau.mp4` là video chính; gói có thể có thêm video mẫu phụ — chép TẤT CẢ tệp `.mp4` trong `mau/`; tờ so từng cảnh `TO-SO-MAU.md`).
CHÉP các video mẫu + `TO-SO-MAU.md` vào thư mục làm việc khách đang mở Claude (thư mục hiện tại), trong thư mục con `VIDEO MAU - Video KOL bán quần áo`:
- Windows: `$M = Join-Path (Get-Location) "VIDEO MAU - Video KOL bán quần áo"; New-Item -ItemType Directory -Force -Path $M | Out-Null; Copy-Item "$env:USERPROFILE\.claude\skills\kol-ban-quan-ao-ai\mau\*.mp4","$env:USERPROFILE\.claude\skills\kol-ban-quan-ao-ai\mau\TO-SO-MAU.md" $M`
- Mac: `M="$PWD/VIDEO MAU - Video KOL bán quần áo"; mkdir -p "$M"; cp ~/.claude/skills/kol-ban-quan-ao-ai/mau/*.mp4 ~/.claude/skills/kol-ban-quan-ao-ai/mau/TO-SO-MAU.md "$M/"`
Rồi mở video cho khách xem (Windows `Start-Process (Join-Path $M "video-mau.mp4")`; Mac `open "$M/video-mau.mp4"`) và nói: "Em đã để video mẫu trong thư mục **VIDEO MAU - Video KOL bán quần áo** ngay chỗ anh/chị đang làm. Video của anh/chị sẽ ra giống như vậy."

## Bước 8 — Báo khách
Báo đúng mẫu sau (điền chỗ trong ngoặc; dòng nào đã đạt thì ghi "sẵn sàng", không bảo khách làm lại):

> Em đã cài xong **Video KOL bán quần áo** (bản 1.0).
> - Máy: (đủ / còn thiếu: …) · Dựng video bằng: (card NVIDIA / CPU)
> - Chrome: (đã kết nối / anh/chị cần cài tiện ích Claude in Chrome: …)
> - Muse: nhớ đăng nhập https://muse.ai trong Chrome trước khi làm video.
> - Video mẫu: thư mục **VIDEO MAU - Video KOL bán quần áo** (ngay trong thư mục anh/chị đang làm)
>
> **Cách dùng:**
> 1. Mở một chat Claude MỚI (tab Code, chọn một thư mục làm việc riêng, vd Documents\Video KOL ban hang), gõ:  Làm video KOL bán mẫu áo này: <dán link sản phẩm>
> 2. Claude sẽ hỏi: đã có KOL chưa (chưa có thì tạo cho anh/chị chọn mặt), giọng Bắc hay Nam, rồi gửi ảnh KOL mặc mẫu và lời để duyệt.
> 3. Khoảng 30–45 phút có video 27–30 giây (lần đầu thêm ~15 phút tạo KOL). Video mẫu để so: mau/video-mau.mp4.
>
> Cập nhật bản mới sau này: dán lại đúng câu cài lúc nãy.

## Nếu lỗi
- Không tải được (mạng, tường lửa): thử lại 1 lần, rồi báo khách kèm nguyên văn lỗi.
- Bước nào không làm được: dừng ở đó, nói rõ đã xong bước nào, còn bước nào, khách cần làm gì. Không đoán, không bỏ qua bước.
