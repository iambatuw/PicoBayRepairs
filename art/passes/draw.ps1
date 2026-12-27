# Run with pwsh -File art/passes/draw.ps1 on Windows. No fonts or external artwork.
using namespace System.Drawing
using namespace System.Drawing.Drawing2D
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$ink = '153545'
$paper = 'FFF7DF'

function Paint-Path($path, $fill, [single]$width = 0, $outline = $ink) {
    if ($fill) {
        $brush = [SolidBrush]::new([ColorTranslator]::FromHtml("#$fill"))
        $g.FillPath($brush, $path)
        $brush.Dispose()
    }
    if ($width) {
        $pen = [Pen]::new([ColorTranslator]::FromHtml("#$outline"), $width)
        $pen.LineJoin = 'Round'
        $pen.StartCap = $pen.EndCap = 'Round'
        $g.DrawPath($pen, $path)
        $pen.Dispose()
    }
    $path.Dispose()
}

function Paint-Disc([single]$x, [single]$y, [single]$r, $fill, [single]$width = 0, $outline = $ink) {
    $p = [GraphicsPath]::new()
    $p.AddEllipse(($x-$r), ($y-$r), (2*$r), (2*$r))
    Paint-Path $p $fill $width $outline
}

function Paint-Mark([single]$x, [single]$y, [single]$u, [single]$v, [single]$width, $color) {
    $p = [GraphicsPath]::new()
    $p.AddLine($x, $y, $u, $v)
    Paint-Path $p $null $width $color
}

function New-Case([single]$x, [single]$y, [single]$w, [single]$h, [single]$r) {
    $p = [GraphicsPath]::new()
    $d = 2*$r
    $p.AddArc($x,$y,$d,$d,180,90)
    $p.AddArc(($x+$w-$d),$y,$d,$d,270,90)
    $p.AddArc(($x+$w-$d),($y+$h-$d),$d,$d,0,90)
    $p.AddArc($x,($y+$h-$d),$d,$d,90,90)
    $p.CloseFigure()
    return $p
}

function Paint-Spark([single]$x,[single]$y,[single]$r,$color) {
    $p = [GraphicsPath]::new()
    $p.AddBezier($x,($y-$r),$x,$y,$x,$y,($x+$r),$y)
    $p.AddBezier(($x+$r),$y,$x,$y,$x,$y,$x,($y+$r))
    $p.AddBezier($x,($y+$r),$x,$y,$x,$y,($x-$r),$y)
    $p.AddBezier(($x-$r),$y,$x,$y,$x,$y,$x,($y-$r))
    Paint-Path $p $color 6 $color
}

function Paint-Wave([single]$y,$fill,$rim) {
    $p = [GraphicsPath]::new()
    $p.AddBezier(-113,$y,-42,($y-56),23,($y+46),113,($y-12))
    $p.AddLine(113,180,-113,180)
    $p.CloseFigure()
    Paint-Path $p $fill 10 $rim
}

function Paint-Sunset {
    foreach ($degrees in -72,-36,0,36,72) {
        $r = [Math]::PI*$degrees/180
        $x = [Math]::Sin($r)
        $y = -[Math]::Cos($r)
        Paint-Mark (72*$x) (9+72*$y) (86*$x) (9+86*$y) 10 $light
    }
    Paint-Disc 0 9 54 $light
    Paint-Wave 20 $mat $paper
    Paint-Wave 60 $deep $accent
    Paint-Mark -32 83 10 83 8 $light
    Paint-Mark 0 101 22 101 7 $accent
}

function Paint-Sea {
    Paint-Disc -49 -75 12 $null 7 $light
    Paint-Disc -14 -97 7 $light
    $p = [GraphicsPath]::new()
    $p.AddBezier(-80,-7,-44,-62,14,-64,48,-19)
    $p.AddLine(48,-19,79,-42)
    $p.AddBezier(79,-42,68,-19,68,4,79,28)
    $p.AddLine(79,28,48,6)
    $p.AddBezier(48,6,10,51,-46,43,-80,-7)
    Paint-Path $p $accent
    $p = [GraphicsPath]::new()
    $p.AddBezier(-80,-7,-68,-26,-49,-39,-29,-44)
    $p.AddBezier(-29,-44,-14,-24,-15,10,-30,29)
    $p.AddBezier(-30,29,-48,26,-68,11,-80,-7)
    Paint-Path $p $light
    Paint-Disc -44 -11 9 $ink
    Paint-Mark 3 -10 14 -17 10 $mat
    Paint-Wave 72 $mat $light
    Paint-Wave 108 $accent $accent
}

function Export-Badge($name,$mat,$deep,$accent,$light) {
    $canvas = [Bitmap]::new(2048,2048)
    $g = [Graphics]::FromImage($canvas)
    $g.SmoothingMode = 'AntiAlias'
    $g.ScaleTransform(4,4)
    Paint-Disc 256 256 232 $paper 12
    Paint-Disc 256 256 214 $mat 7 $ink
    # Graduations on the mat.
    $matState = $g.Save()
    $g.TranslateTransform(256,256)
    foreach ($i in 0..47) {
        $end = if ($i%4) { 197 } else { 185 }
        if ($i -notin (6,7,8,9,30,31,32,33)) { Paint-Mark 0 204 0 $end 5 $accent }
        $g.RotateTransform(7.5)
    }
    $g.Restore($matState)
    $caseState = $g.Save()
    $g.TranslateTransform(256,254)
    $g.RotateTransform(-13)
    Paint-Path (New-Case -121 -159 234 344 45) $deep 12
    Paint-Path (New-Case -117 -172 234 344 45) $paper 13
    $screen = New-Case -95 -124 190 250 17
    $screenState = $g.Save()
    $g.SetClip($screen)
    if ($name -eq 'sunset') {
        Paint-Disc 0 0 200 $accent
        Paint-Sunset
    } else {
        Paint-Disc 0 0 200 $deep
        Paint-Sea
    }
    $g.Restore($screenState)
    Paint-Path $screen $null 9
    Paint-Mark -20 -147 20 -147 11 $ink
    Paint-Disc 42 -147 6 $ink
    Paint-Mark -26 149 26 149 9 $ink
    $g.Restore($caseState)
    Paint-Spark 392 143 34 $paper
    Paint-Spark 419 201 13 $light
    Paint-Spark 114 353 25 $light
    Paint-Spark 91 306 11 $paper
    $g.Dispose()
    $out = [Bitmap]::new(512,512)
    $render = [Graphics]::FromImage($out)
    $render.InterpolationMode = 'HighQualityBicubic'
    $render.PixelOffsetMode = 'Half'
    $render.DrawImage($canvas,0,0,512,512)
    $out.Save((Join-Path $PSScriptRoot "$name.png"),[Imaging.ImageFormat]::Png)
    $render.Dispose()
    $out.Dispose()
    $canvas.Dispose()
}

Export-Badge sunset '9D4656' '562E49' 'FF995E' 'FFE1A1'
Export-Badge deepsea '136C82' '103B60' '48E0D3' 'AAEDFF'
