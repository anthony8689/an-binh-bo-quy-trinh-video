# Cài / cập nhật "Bộ quy trình video An Bình" — MỘT câu lệnh, không cần quyền quản trị.
# Khách chạy (khi đã có link):
#   $w=New-Object Net.WebClient;$w.Encoding=[Text.Encoding]::UTF8;& ([scriptblock]::Create($w.DownloadString('<LINK>/cai-bo-quy-trinh.ps1').TrimStart([char]0xFEFF)))
#   (không dùng irm|iex: PowerShell 5.1 đọc sai dấu tiếng Việt)
# Thử trên máy (không cần mạng):
#   powershell -ExecutionPolicy Bypass -File cai-bo-quy-trinh.ps1 -DanhMuc <đường dẫn danh-muc.json> -ThuMucCai <thư mục>\.claude\skills
# Chạy lại cùng câu lệnh = cập nhật: gói nào có phiên bản mới mới cài lại, bản cũ dời sang .claude\skill-ban-cu\.
param(
    [string]$DanhMuc = "https://raw.githubusercontent.com/anthony8689/an-binh-bo-quy-trinh-video/main/danh-muc.json",
    [string]$ThuMucCai = "",
    [switch]$CaiLaiHet
)
$ErrorActionPreference = "Stop"
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}
function Noi($s) { Write-Host $s }
function La-Link($s) { return ($s -match '^https?://') }

if ($DanhMuc -like ("*__LINK_" + "DANH_MUC__*")) { throw "Bộ cài chưa có địa chỉ danh mục. Dùng -DanhMuc <đường dẫn hoặc link danh-muc.json> do người bán gửi." }
if (-not $ThuMucCai) { $ThuMucCai = Join-Path $HOME ".claude\skills" }
$GocClaude = Split-Path $ThuMucCai -Parent
$Tam = Join-Path $GocClaude ("_tam-bo-quy-trinh-" + [guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Force -Path $Tam, $ThuMucCai | Out-Null

try {
    # 1. Đọc danh mục
    if (La-Link $DanhMuc) {
        $DmTep = Join-Path $Tam "danh-muc.json"; Invoke-WebRequest -Uri $DanhMuc -OutFile $DmTep -UseBasicParsing
        $GocNguon = $DanhMuc.Substring(0, $DanhMuc.LastIndexOf("/"))
    } else {
        $DmTep = (Resolve-Path $DanhMuc).Path; $GocNguon = Split-Path $DmTep -Parent
    }
    $Dm = [System.IO.File]::ReadAllText($DmTep, [System.Text.Encoding]::UTF8) | ConvertFrom-Json
    Noi "=== $($Dm.ten_bo) $($Dm.phien_ban) ($($Dm.ngay)) ==="

    # 2. Tải tệp nền tảng + kiểm mã băm
    $Nt = $Dm.nen_tang
    $NtTep = Join-Path $Tam $Nt.tep
    if (La-Link $Nt.url) { Noi "Đang tải tệp nền tảng ($([math]::Round($Nt.kich_thuoc/1MB,1)) MB)..."; Invoke-WebRequest -Uri $Nt.url -OutFile $NtTep -UseBasicParsing }
    else { Copy-Item (Join-Path $GocNguon $Nt.url) $NtTep }
    if ((Get-FileHash $NtTep -Algorithm SHA256).Hash.ToLower() -ne $Nt.sha256.ToLower()) { throw "Tệp nền tảng tải về bị hỏng (sai mã băm). Chạy lại lệnh; vẫn lỗi thì báo người bán." }
    $NtBung = Join-Path $Tam "nen-tang"; Expand-Archive -Path $NtTep -DestinationPath $NtBung -Force

    # 3. Cài / cập nhật từng gói
    $DaCai = @(); $BoQua = @()
    foreach ($G in $Dm.goi) {
        $Dich = Join-Path $ThuMucCai $G.ten
        $PbCu = ""
        $PbTep = Join-Path $Dich "PHIEN-BAN.txt"
        if (Test-Path $PbTep) { $m = [regex]::Match([System.IO.File]::ReadAllText($PbTep, [System.Text.Encoding]::UTF8), 'phiên bản\s+(\d+(\.\d+)+)'); if ($m.Success) { $PbCu = $m.Groups[1].Value } }
        if (($PbCu -eq $G.phien_ban) -and -not $CaiLaiHet) { $BoQua += "$($G.ten_hien) $($G.phien_ban) (đã mới nhất)"; continue }

        $Zip = Join-Path $NtBung $G.tep
        if ((Get-FileHash $Zip -Algorithm SHA256).Hash.ToLower() -ne $G.sha256.ToLower()) { throw "Gói $($G.ten) bị hỏng (sai mã băm)." }
        $Bung = Join-Path $Tam ("goi-" + $G.ten); Expand-Archive -Path $Zip -DestinationPath $Bung -Force
        $Nguon = Join-Path $Bung $G.ten
        foreach ($m in @("SKILL.md", "mau/video-mau.mp4", "mau/TO-SO-MAU.md")) {
            if (-not (Test-Path (Join-Path $Nguon $m))) { throw "Gói $($G.ten) thiếu $m — không cài." }
        }
        if (Test-Path $Dich) {
            $KhoCu = Join-Path $GocClaude "skill-ban-cu"; New-Item -ItemType Directory -Force -Path $KhoCu | Out-Null
            Move-Item $Dich (Join-Path $KhoCu ("$($G.ten)-" + $(if ($PbCu) { $PbCu } else { "cu" }) + "-" + (Get-Date -Format "yyyyMMdd-HHmmss")))
        }
        Copy-Item -Path $Nguon -Destination $Dich -Recurse -Force
        $DaCai += $G
        Noi ("Đã cài: {0} {1}{2}" -f $G.ten_hien, $G.phien_ban, $(if ($PbCu) { " (thay bản $PbCu)" } else { "" }))
    }
    foreach ($b in $BoQua) { Noi "Giữ nguyên: $b" }
    foreach ($c in $Dm.chua_co) { Noi "Sắp có: $($c.ten_hien)" }

    # Lưu danh mục đã cài (để lần sau biết đang ở bản nào)
    $GhiBo = Join-Path $GocClaude "bo-quy-trinh-video"; New-Item -ItemType Directory -Force -Path $GhiBo | Out-Null
    Copy-Item $DmTep (Join-Path $GhiBo "danh-muc-da-cai.json") -Force
} finally {
    Remove-Item -Recurse -Force $Tam -ErrorAction SilentlyContinue
}

# 4. Kiểm máy (không tự cài thứ cần quyền quản trị)
$ErrorActionPreference = "Continue"
Noi ""; Noi "=== Kiểm máy ==="
$Thieu = @()
if (Get-Command nvidia-smi -ErrorAction SilentlyContinue) {
    $Card = (& nvidia-smi --query-gpu=name --format=csv,noheader 2>$null | Select-Object -First 1)
    Noi "Card đồ họa: $Card → dựng video bằng card (nhanh, nhẹ máy)"
} else { Noi "Không thấy card NVIDIA → dựng bằng CPU (chậm hơn, vẫn chạy được trên máy 8 GB)" }
if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) { $Thieu += "ffmpeg: chạy  winget install Gyan.FFmpeg --scope user  rồi mở lại PowerShell" }
$Py = Get-Command python -ErrorAction SilentlyContinue
if ($Py -and ($Py.Source -notlike "*WindowsApps*")) {
    & python -m pip install --user --quiet numpy pillow 2>$null
    foreach ($G in $Dm.goi) {
        $Km = Join-Path (Join-Path $ThuMucCai $G.ten) "scripts\kiem_may.py"
        if (Test-Path $Km) { Noi "--- $($G.ten_hien)"; & python -X utf8 $Km; if ($LASTEXITCODE -ne 0) { $Thieu += "$($G.ten_hien): xem mục còn thiếu ở trên" } }
    }
} else { $Thieu += "Python: chạy  winget install Python.Python.3.12 --scope user  rồi mở lại PowerShell và chạy lại lệnh cài" }

# 5. Hướng dẫn
Noi ""
if ($Thieu.Count -gt 0) { Noi "CẦN LÀM THÊM:"; $Thieu | ForEach-Object { Noi "  - $_" }; Noi "" }
Noi "=== CÁCH DÙNG (mở Claude rồi gõ một trong các câu dưới) ==="
foreach ($G in $Dm.goi) {
    $Cd = Join-Path (Join-Path $ThuMucCai $G.ten) "CACH-DUNG.txt"
    Noi ""; Noi "■ $($G.ten_hien) — video mẫu: $(Join-Path (Join-Path $ThuMucCai $G.ten) 'mau\video-mau.mp4')"
    if (Test-Path $Cd) { Get-Content $Cd -Encoding UTF8 | Where-Object { $_ -notmatch '^===' } | ForEach-Object { Noi "  $_" } }
}
Noi ""; Noi "Cập nhật sau này: chạy lại đúng câu lệnh cài. Gói nào có bản mới sẽ tự thay."
