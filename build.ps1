# Genera la version para GitHub Pages (carpeta .\docs) a partir de index.html (la version del artifact).
# Uso:  powershell -ExecutionPolicy Bypass -File build.ps1
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$out  = Join-Path $root 'docs'
New-Item -ItemType Directory -Force $out | Out-Null
$utf8 = New-Object System.Text.UTF8Encoding $false

# --- index.html completo (el artifact no trae doctype/head) ---
$src = [IO.File]::ReadAllText((Join-Path $root 'index.html'), $utf8)
$cut = $src.IndexOf('<div id="app">')
if ($cut -lt 0) { throw 'No encontre <div id="app"> en index.html' }
$headPart = $src.Substring(0, $cut).TrimEnd()
$bodyPart = $src.Substring($cut)

$html = @"
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover, user-scalable=no">
<meta name="apple-mobile-web-app-status-bar-style" content="default">
<meta name="theme-color" content="#D9F2E6">
<link rel="apple-touch-icon" href="apple-touch-icon.png">
<link rel="icon" type="image/png" href="icon-512.png">
<link rel="manifest" href="manifest.webmanifest">
<style>
*,*::before,*::after{box-sizing:border-box}
:root{padding-top:env(safe-area-inset-top,0px);padding-bottom:env(safe-area-inset-bottom,0px)}
body{margin:0}
[hidden]{display:none!important}
</style>
$headPart
</head>
<body>
$bodyPart
</body>
</html>
"@
[IO.File]::WriteAllText((Join-Path $out 'index.html'), $html, $utf8)

# --- manifest ---
$manifest = @'
{
  "name": "Bibi English",
  "short_name": "Bibi",
  "start_url": "./",
  "display": "standalone",
  "orientation": "any",
  "background_color": "#D9F2E6",
  "theme_color": "#D9F2E6",
  "icons": [
    { "src": "apple-touch-icon.png", "sizes": "180x180", "type": "image/png" },
    { "src": "icon-512.png", "sizes": "512x512", "type": "image/png" }
  ]
}
'@
[IO.File]::WriteAllText((Join-Path $out 'manifest.webmanifest'), $manifest, $utf8)

# --- iconos: Bibi dibujado (mismo dibujo que el SVG, viewBox 100x100) ---
Add-Type -AssemblyName System.Drawing
function New-Icon([int]$size, [string]$path) {
  $bmp = New-Object System.Drawing.Bitmap $size, $size
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'
  $s = $size / 100.0
  $c = { param($hex) [System.Drawing.ColorTranslator]::FromHtml($hex) }
  $g.Clear((& $c '#D9F2E6'))
  # escala el dibujo un poco hacia dentro para que iOS no lo recorte
  $g.TranslateTransform(8 * $s, 10 * $s); $g.ScaleTransform(0.84, 0.84)
  $ink = New-Object System.Drawing.Pen((& $c '#1E3448'), (4 * $s)); $ink.StartCap = 'Round'; $ink.EndCap = 'Round'
  $fill = { param($hex, $x, $y, $w, $h) $b = New-Object System.Drawing.SolidBrush((& $c $hex)); $g.FillEllipse($b, [single]($x*$s), [single]($y*$s), [single]($w*$s), [single]($h*$s)); $b.Dispose() }
  $g.DrawBezier($ink, 38*$s, 24*$s, 32*$s, 12*$s, 30*$s, 6*$s, 40*$s, 6*$s)
  $g.DrawBezier($ink, 62*$s, 24*$s, 68*$s, 12*$s, 70*$s, 6*$s, 60*$s, 6*$s)
  & $fill '#FFC93C' 35 2 10 10
  & $fill '#3E97DB' 55 2 10 10
  & $fill '#FF6B57' 10 23 80 74
  & $fill '#FFB8A6' 26 56 48 34
  & $fill '#FFFFFF' 25 39 22 22
  & $fill '#FFFFFF' 53 39 22 22
  & $fill '#1E3448' 32.5 46.5 11 11
  & $fill '#1E3448' 56.5 46.5 11 11
  & $fill '#FFFFFF' 38.2 48.2 3.6 3.6
  & $fill '#FFFFFF' 62.2 48.2 3.6 3.6
  & $fill '#FF9A8A' 18 59 10 10
  & $fill '#FF9A8A' 72 59 10 10
  $g.DrawBezier($ink, 41*$s, 66*$s, 47*$s, 72*$s, 53*$s, 72*$s, 59*$s, 66*$s)
  $g.Dispose()
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
}
New-Icon 180 (Join-Path $out 'apple-touch-icon.png')
New-Icon 512 (Join-Path $out 'icon-512.png')

Write-Output "Listo: $out"
Get-ChildItem $out | Select-Object Name, Length
