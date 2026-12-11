# Builds "Builds\Windows\Dungeons n' Puzzles v1.0 Setup.exe" from Builds\Windows, with the game icon on the setup file.
# Needs Inno Setup 6 (winget install JRSoftware.InnoSetup). Run from the repo root: pwsh Tools\BuildWindowsInstaller.ps1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

# Tools\AppIcon.ico from Assets\Art\AppIcon.png: one PNG-compressed image per size (Windows Vista and later read these).
$src = [System.Drawing.Image]::FromFile((Resolve-Path 'Assets\Art\AppIcon.png'))
$pngs = foreach ($s in 16, 24, 32, 48, 64, 128, 256) {
    $bmp = [System.Drawing.Bitmap]::new($s, $s)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = 'HighQualityBicubic'
    $g.PixelOffsetMode = 'HighQuality'
    $g.DrawImage($src, 0, 0, $s, $s)
    $ms = [System.IO.MemoryStream]::new()
    $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose(); $bmp.Dispose()
    , @($s, $ms.ToArray())
}
$src.Dispose()

$out = [System.IO.MemoryStream]::new()
$w = [System.IO.BinaryWriter]::new($out)
$w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]$pngs.Count) # ICONDIR: reserved, type 1 = icon, count
$offset = 6 + 16 * $pngs.Count
foreach ($p in $pngs) {
    $size = $p[0] % 256 # 0 means 256
    $w.Write([byte]$size); $w.Write([byte]$size); $w.Write([byte]0); $w.Write([byte]0)
    $w.Write([uint16]1); $w.Write([uint16]32); $w.Write([uint32]$p[1].Length); $w.Write([uint32]$offset)
    $offset += $p[1].Length
}
foreach ($p in $pngs) { $w.Write($p[1]) }
$w.Flush()
[System.IO.File]::WriteAllBytes((Join-Path $PWD 'Tools\AppIcon.ico'), $out.ToArray())

& "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe" /Q 'Tools\WindowsInstaller.iss'
if ($LASTEXITCODE) { throw "ISCC failed ($LASTEXITCODE)" }
Get-Item "Builds\Windows\Dungeons n' Puzzles v1.0 Setup.exe"
