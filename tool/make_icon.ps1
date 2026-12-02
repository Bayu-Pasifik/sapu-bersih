# Generates windows\runner\resources\app_icon.ico (a white broom on a teal rounded square).
# Run: powershell -ExecutionPolicy Bypass -File tool\make_icon.ps1
Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = 'Stop'

function New-IconBitmap([int]$size) {
  $bmp = New-Object System.Drawing.Bitmap $size, $size, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'
  $g.PixelOffsetMode = 'HighQuality'
  $g.Clear([System.Drawing.Color]::Transparent)

  # Rounded square background in the brand colour.
  $r = $size * 0.22
  $d = $r * 2
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $path.AddArc(0, 0, $d, $d, 180, 90)
  $path.AddArc($size - $d, 0, $d, $d, 270, 90)
  $path.AddArc($size - $d, $size - $d, $d, $d, 0, 90)
  $path.AddArc(0, $size - $d, $d, $d, 90, 90)
  $path.CloseFigure()
  $bg = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 0x1F, 0x7A, 0x6D))
  $g.FillPath($bg, $path)

  # Broom: rotate 40 degrees around the centre, draw a vertical handle and bristles.
  $g.TranslateTransform($size / 2, $size / 2)
  $g.RotateTransform(40)
  $white = [System.Drawing.Color]::White
  $pen = New-Object System.Drawing.Pen $white, ($size * 0.07)
  $pen.StartCap = 'Round'
  $pen.EndCap = 'Round'
  $g.DrawLine($pen, 0, (-$size * 0.36), 0, ($size * 0.06))

  $brush = New-Object System.Drawing.SolidBrush $white
  $top = $size * 0.06
  $bottom = $size * 0.38
  $halfTop = $size * 0.10
  $halfBottom = $size * 0.21
  $pts = @(
    (New-Object System.Drawing.PointF (-$halfTop), $top),
    (New-Object System.Drawing.PointF $halfTop, $top),
    (New-Object System.Drawing.PointF $halfBottom, $bottom),
    (New-Object System.Drawing.PointF (-$halfBottom), $bottom)
  )
  $g.FillPolygon($brush, $pts)

  # Bristle lines in the background colour.
  $line = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 0x1F, 0x7A, 0x6D)), ([Math]::Max(1, $size * 0.018))
  foreach ($k in -1, 0, 1) {
    $g.DrawLine($line, ($k * $halfTop * 0.6), ($top + $size * 0.05), ($k * $halfBottom * 0.62), ($bottom - $size * 0.015))
  }
  $g.Dispose()
  return $bmp
}

$sizes = 16, 24, 32, 48, 64, 128, 256
$pngs = @()
foreach ($s in $sizes) {
  $bmp = New-IconBitmap $s
  $ms = New-Object System.IO.MemoryStream
  $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
  $pngs += , $ms.ToArray()
  $bmp.Dispose()
}

# ICO container with PNG-compressed images.
$out = New-Object System.IO.MemoryStream
$w = New-Object System.IO.BinaryWriter $out
$w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
for ($i = 0; $i -lt $sizes.Count; $i++) {
  $s = $sizes[$i]
  $dim = if ($s -ge 256) { 0 } else { $s }
  $w.Write([byte]$dim); $w.Write([byte]$dim); $w.Write([byte]0); $w.Write([byte]0)
  $w.Write([uint16]1); $w.Write([uint16]32)
  $w.Write([uint32]$pngs[$i].Length); $w.Write([uint32]$offset)
  $offset += $pngs[$i].Length
}
foreach ($p in $pngs) { $w.Write($p) }
$w.Flush()

$root = Split-Path -Parent $PSScriptRoot
$target = Join-Path $root 'windows\runner\resources\app_icon.ico'
[System.IO.File]::WriteAllBytes($target, $out.ToArray())

# A 512 px PNG for the README and store listings.
$big = New-IconBitmap 512
$docs = Join-Path $root 'docs'
$big.Save((Join-Path $docs 'icon.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$big.Dispose()
Write-Host "Wrote $target ($([math]::Round((Get-Item $target).Length / 1KB, 1)) KB) and docs\icon.png"
