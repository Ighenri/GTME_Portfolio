<#
.SYNOPSIS
  Crop, resize and compress one image for the website. Uses only built-in Windows .NET (System.Drawing), no installs.

.EXAMPLE
  powershell -File tools/optimize_images.ps1 -Src "my Profile.PNG" -Dest site/assets/img/henry.jpg -Crop 239,1056,880,1100 -MaxWidth 800 -Quality 82

.PARAMETER Crop
  x,y,width,height in source pixels. Omit to keep the whole image.
.PARAMETER MaxWidth
  Output is scaled down (never up) to this width, keeping aspect ratio.
.PARAMETER Quality
  JPEG quality 1-100. Ignored for .png output.
#>
param(
  [Parameter(Mandatory)][string]$Src,
  [Parameter(Mandatory)][string]$Dest,
  [int[]]$Crop,
  [int]$MaxWidth = 1600,
  [int]$Quality = 82
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$srcPath = (Resolve-Path -LiteralPath $Src).Path
$destDir = Split-Path -Parent $Dest
if ($destDir -and -not (Test-Path $destDir)) { New-Item -ItemType Directory -Force $destDir | Out-Null }
$destPath = Join-Path (Resolve-Path $destDir).Path (Split-Path -Leaf $Dest)

$img = [System.Drawing.Image]::FromFile($srcPath)
try {
  if ($Crop) {
    if ($Crop.Count -ne 4) { throw "Crop needs 4 numbers: x,y,width,height" }
    $rect = New-Object System.Drawing.Rectangle($Crop[0], $Crop[1], $Crop[2], $Crop[3])
    if ($rect.Right -gt $img.Width -or $rect.Bottom -gt $img.Height) {
      throw "Crop $($Crop -join ',') exceeds source size $($img.Width)x$($img.Height)"
    }
  } else {
    $rect = New-Object System.Drawing.Rectangle(0, 0, $img.Width, $img.Height)
  }

  $scale = [Math]::Min(1.0, $MaxWidth / $rect.Width)
  $w = [int][Math]::Round($rect.Width * $scale)
  $h = [int][Math]::Round($rect.Height * $scale)

  $bmp = New-Object System.Drawing.Bitmap($w, $h)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.DrawImage($img, (New-Object System.Drawing.Rectangle(0, 0, $w, $h)), $rect, [System.Drawing.GraphicsUnit]::Pixel)
  $g.Dispose()

  if ($destPath -match '\.png$') {
    $bmp.Save($destPath, [System.Drawing.Imaging.ImageFormat]::Png)
  } else {
    $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
    $params = New-Object System.Drawing.Imaging.EncoderParameters(1)
    $params.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]$Quality)
    $bmp.Save($destPath, $codec, $params)
  }
  $bmp.Dispose()
  $kb = [Math]::Round((Get-Item $destPath).Length / 1KB)
  Write-Output "$Dest  ${w}x${h}  ${kb} KB"
} finally {
  $img.Dispose()
}
