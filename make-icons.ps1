# Draws the home-screen icons into icons\. iOS rounds the corners itself,
# so these are full-bleed squares with no transparency.
Add-Type -AssemblyName System.Drawing

function New-RoundRect([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $d = $r * 2
  $p.AddArc($x, $y, $d, $d, 180, 90)
  $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
  $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
  $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
  $p.CloseFigure()
  return $p
}

function Save-Icon([int]$size, [string]$name, [float]$glyph) {
  $bmp = New-Object System.Drawing.Bitmap $size, $size
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.Clear([System.Drawing.Color]::FromArgb(255, 31, 32, 35))

  $c = $size / 2
  $u = $size * $glyph / 512         # one unit of the 24-unit icon grid, in pixels
  $X = { param($v) $c + ($v - 12) * $u }
  $Y = { param($v) $c + 0.012 * $size + ($v - 12.4) * $u }
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 211, 163, 93)), (1.55 * $u)
  $pen.StartCap = 'Round'; $pen.EndCap = 'Round'; $pen.LineJoin = 'Round'

  $g.DrawPath($pen, (New-RoundRect (& $X 3.5) (& $Y 4) (17 * $u) (15.5 * $u) (2.5 * $u)))
  $r = 3.2 * $u
  $g.DrawEllipse($pen, (& $X 12) - $r, (& $Y 11.75) - $r, 2 * $r, 2 * $r)
  $g.DrawLine($pen, (& $X 12), (& $Y 8.55), (& $X 12), (& $Y 7.2))
  $g.DrawLine($pen, (& $X 12), (& $Y 16.3), (& $X 12), (& $Y 14.95))
  $g.DrawLine($pen, (& $X 15.2), (& $Y 11.75), (& $X 16.55), (& $Y 11.75))
  $g.DrawLine($pen, (& $X 7.45), (& $Y 11.75), (& $X 8.8), (& $Y 11.75))
  $g.DrawLine($pen, (& $X 6.5), (& $Y 19.5), (& $X 6.5), (& $Y 20.6))
  $g.DrawLine($pen, (& $X 17.5), (& $Y 19.5), (& $X 17.5), (& $Y 20.6))

  $dir = Join-Path $PSScriptRoot 'icons'
  New-Item -ItemType Directory -Force $dir | Out-Null
  $bmp.Save((Join-Path $dir $name), [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose()
  "saved icons\$name"
}

Save-Icon 180 'apple-touch-icon.png' 16.5
Save-Icon 192 'icon-192.png' 16.5
Save-Icon 512 'icon-512.png' 16.5
Save-Icon 512 'maskable-512.png' 12.5   # smaller glyph stays inside Android's safe zone
