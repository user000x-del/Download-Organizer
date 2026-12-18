
# ==========================================
# AUTOMATIC DOWNLOAD ORGANIZER
# Windows + Google Chrome
# ==========================================

$DownloadPath = Join-Path $env:USERPROFILE "Downloads"

# Kategori ekstensi file
$Categories = @{
    "Installers" = @(".exe", ".msi", ".msix", ".appx")
    "Documents"  = @(".pdf", ".doc", ".docx", ".txt", ".rtf", ".xls", ".xlsx", ".ppt", ".pptx", ".csv")
    "Images"     = @(".jpg", ".jpeg", ".png", ".gif", ".webp", ".bmp", ".svg", ".ico")
    "Archives"   = @(".zip", ".rar", ".7z", ".tar", ".gz")
    "Videos"     = @(".mp4", ".mkv", ".avi", ".mov", ".webm")
    "Audio"      = @(".mp3", ".wav", ".flac", ".aac", ".ogg")
}

# Membuat folder kategori jika belum tersedia
foreach ($Category in $Categories.Keys) {
    $Folder = Join-Path $DownloadPath $Category

    if (!(Test-Path $Folder)) {
        New-Item -ItemType Directory -Path $Folder | Out-Null
    }
}

# Folder untuk file yang tidak dikenali
$OthersFolder = Join-Path $DownloadPath "Others"

if (!(Test-Path $OthersFolder)) {
    New-Item -ItemType Directory -Path $OthersFolder | Out-Null
}

Write-Host "====================================="
Write-Host " AUTOMATIC DOWNLOAD ORGANIZER"
Write-Host "====================================="
Write-Host "Monitoring: $DownloadPath"
Write-Host "Press CTRL + C to stop."
Write-Host ""

# Fungsi menentukan folder tujuan
function Get-TargetFolder($Extension) {

    foreach ($Category in $Categories.Keys) {
        if ($Categories[$Category] -contains $Extension) {
            return Join-Path $DownloadPath $Category
        }
    }

    return $OthersFolder
}

# Memantau folder Downloads
while ($true) {

    $Files = Get-ChildItem -Path $DownloadPath -File

    foreach ($File in $Files) {

        # Abaikan file sementara dan script organizer
        if (
            $File.Name -eq "organizer.ps1" -or
            $File.Name -match '\.(crdownload|part|tmp|download)$'
        ) {
            continue
        }

        # Pastikan ukuran file sudah stabil
        $SizeBefore = $File.Length
        Start-Sleep -Seconds 2

        if (!(Test-Path -LiteralPath $File.FullName)) {
            continue
        }

        $CurrentFile = Get-Item -LiteralPath $File.FullName

        if ($CurrentFile.Length -ne $SizeBefore) {
            continue
        }

        # Tentukan tujuan berdasarkan ekstensi
        $Extension = $CurrentFile.Extension.ToLower()
        $TargetFolder = Get-TargetFolder $Extension

        # Buat nama baru jika file sudah ada
        $Destination = Join-Path $TargetFolder $CurrentFile.Name

        if (Test-Path -LiteralPath $Destination) {
            $BaseName = $CurrentFile.BaseName
            $Ext = $CurrentFile.Extension
            $Counter = 1

            do {
                $NewName = "${BaseName}_$Counter$Ext"
                $Destination = Join-Path $TargetFolder $NewName
                $Counter++
            } while (Test-Path -LiteralPath $Destination)
        }

        # Pindahkan file
        try {
            Move-Item -LiteralPath $CurrentFile.FullName `
                      -Destination $Destination `
                      -ErrorAction Stop

            Write-Host "MOVED: $($CurrentFile.Name) -> $TargetFolder" -ForegroundColor Green
        }
        catch {
            Write-Host "=====================================" -ForegroundColor Red
            Write-Host "FAILED: $($CurrentFile.Name)" -ForegroundColor Red
            Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Yellow
            Write-Host "=====================================" -ForegroundColor Red
        }
    }

    # Periksa setiap 5 detik
    Start-Sleep -Seconds 5
}
