# Draws the app icon. Writes icon.ico (all sizes), icon.png (256px) and icon-preview.png next to it.
param([string]$Out = (Join-Path (Split-Path $PSScriptRoot) 'icon.ico'))
$Out = [IO.Path]::GetFullPath($Out)
Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = 'Stop'

function C($hex, $a = 255) { $c = [System.Drawing.ColorTranslator]::FromHtml($hex); [System.Drawing.Color]::FromArgb($a, $c) }
function P($x, $y) { New-Object System.Drawing.PointF $x, $y }
function RoundRect($x, $y, $w, $h, $d) {
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $p.AddArc($x, $y, $d, $d, 180, 90); $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
  $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90); $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
  $p.CloseFigure(); $p
}
# One page of the open book, drawn in a 256x256 design space. $m mirrors it to the right side.
function PagePath($dy, [bool]$m) {
  $f = { param($x) if ($m) { 256 - $x } else { $x } }
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $p.AddBezier((P (& $f 128) (84 + $dy)), (P (& $f 104) (64 + $dy)), (P (& $f 62) (60 + $dy)), (P (& $f 34) (72 + $dy)))
  $p.AddLine((P (& $f 34) (72 + $dy)), (P (& $f 34) (184 + $dy)))
  $p.AddBezier((P (& $f 34) (184 + $dy)), (P (& $f 62) (172 + $dy)), (P (& $f 104) (176 + $dy)), (P (& $f 128) (196 + $dy)))
  $p.CloseFigure(); $p
}

function Render([int]$size) {
  $bmp = New-Object System.Drawing.Bitmap $size, $size
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'
  $g.Clear([System.Drawing.Color]::Transparent)
  $small = $size -le 32
  # Small icons: use more of the canvas so the shape reads at 16-32 px.
  $pad = if ($small) { 2 } else { 8 }
  $g.ScaleTransform($size / 256, $size / 256)

  # Tile with a warm vertical gradient and a soft top highlight
  $tile = RoundRect $pad $pad (256 - 2 * $pad) (256 - 2 * $pad) 64
  $bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush (P 0 0), (P 0 256), (C '#E8804D'), (C '#A3401F')
  $g.FillPath($bg, $tile)
  if (-not $small) {
    $hl = New-Object System.Drawing.Drawing2D.LinearGradientBrush (P 0 $pad), (P 0 120), (C '#FFFFFF' 46), (C '#FFFFFF' 0)
    $g.SetClip($tile); $g.FillRectangle($hl, 0, 0, 256, 120); $g.ResetClip()
    # soft shadow under the book
    $g.FillEllipse((New-Object System.Drawing.SolidBrush (C '#3A1408' 42)), 44, 194, 168, 20)
  }

  # Page edges (book thickness), then the pages themselves
  foreach ($m in $false, $true) {
    $g.FillPath((New-Object System.Drawing.SolidBrush (C '#E2CCAA')), (PagePath 9 $m))
    $g.FillPath((New-Object System.Drawing.SolidBrush (C '#F2E4CC')), (PagePath 4 $m))
    $x0 = if ($m) { 222 } else { 34 }
    $pg = New-Object System.Drawing.Drawing2D.LinearGradientBrush (P $x0 0), (P 128 0), (C '#FFFDF7'), (C '#E9D9BD')
    $blend = New-Object System.Drawing.Drawing2D.Blend 3
    $blend.Factors = [single[]](0, 0.15, 1); $blend.Positions = [single[]](0, 0.7, 1)
    $pg.Blend = $blend
    $g.FillPath($pg, (PagePath 0 $m))
  }
  $spine = New-Object System.Drawing.Pen (C '#B89D78'), 2.5
  $g.DrawLine($spine, 128, 84, 128, 196)

  # Lines of text, following the page curve
  if (-not $small) {
    $ink = New-Object System.Drawing.Pen (C '#C9A486'), 7
    $ink.StartCap = 'Round'; $ink.EndCap = 'Round'
    foreach ($i in 0..4) {
      $y = 96 + $i * 18
      $g.DrawBezier($ink, (P 52 ($y - 6)), (P 70 ($y - 9)), (P 96 ($y - 7)), (P 112 ($y + 2)))
      $endX = if ($i -eq 4) { 164 } else { 184 }
      $g.DrawBezier($ink, (P 144 ($y + 2)), (P 160 ($y - 7)), (P 186 ($y - 9)), (P $endX ($y - 6)))
    }
  }

  # Bookmark ribbon hanging from the right page
  $rib = New-Object System.Drawing.Drawing2D.GraphicsPath
  $rx = if ($small) { 186 } else { 194 }; $rw = if ($small) { 26 } else { 18 }
  $rib.AddPolygon([System.Drawing.PointF[]]@((P $rx 64), (P ($rx + $rw) 63), (P ($rx + $rw) 226), (P ($rx + $rw / 2) 214), (P $rx 226)))
  $rb = New-Object System.Drawing.Drawing2D.LinearGradientBrush (P $rx 0), (P ($rx + $rw) 0), (C '#2C4A80'), (C '#1E355E')
  $g.FillPath($rb, $rib)

  $g.Dispose()
  $bmp
}

$sizes = 16, 20, 24, 32, 40, 48, 64, 96, 128, 256
$images = foreach ($s in $sizes) {
  $b = Render $s
  $ms = New-Object System.IO.MemoryStream
  $b.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
  if ($s -eq 256) { $b.Save(($Out -replace '\.ico$', '.png'), [System.Drawing.Imaging.ImageFormat]::Png) }
  $b.Dispose()
  [pscustomobject]@{ Size = $s; Bytes = $ms.ToArray() }
}

# Multi-resolution .ico (PNG-compressed entries)
$fs = [System.IO.File]::Create($Out)
$bw = New-Object System.IO.BinaryWriter $fs
$bw.Write([UInt16]0); $bw.Write([UInt16]1); $bw.Write([UInt16]$images.Count)
$offset = 6 + 16 * $images.Count
foreach ($im in $images) {
  $d = if ($im.Size -ge 256) { 0 } else { $im.Size }
  $bw.Write([Byte]$d); $bw.Write([Byte]$d); $bw.Write([Byte]0); $bw.Write([Byte]0)
  $bw.Write([UInt16]1); $bw.Write([UInt16]32); $bw.Write([UInt32]$im.Bytes.Length); $bw.Write([UInt32]$offset)
  $offset += $im.Bytes.Length
}
foreach ($im in $images) { $bw.Write($im.Bytes) }
$bw.Close()

# Preview sheet: every size on light and dark backgrounds
$sheet = New-Object System.Drawing.Bitmap 760, 330
$g = [System.Drawing.Graphics]::FromImage($sheet)
$g.FillRectangle((New-Object System.Drawing.SolidBrush (C '#F3F3F3')), 0, 0, 760, 165)
$g.FillRectangle((New-Object System.Drawing.SolidBrush (C '#202020')), 0, 165, 760, 165)
foreach ($row in 0, 1) {
  $x = 10
  foreach ($s in 16, 24, 32, 48, 64, 96, 256) {
    $b = Render $s; $draw = [Math]::Min($s, 150)
    $g.DrawImage($b, $x, 8 + $row * 165, $draw, $draw); $x += $draw + 14; $b.Dispose()
  }
}
$g.Dispose()
$sheet.Save(($Out -replace '\.ico$', '-preview.png'), [System.Drawing.Imaging.ImageFormat]::Png)
