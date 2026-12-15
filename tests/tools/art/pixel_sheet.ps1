# Pack the trial sheet and the two native, transparent comparison rows.
using namespace System.Drawing
using namespace System.Drawing.Drawing2D
using namespace System.Drawing.Imaging
param([Parameter(Mandatory)][string]$Base,[Parameter(Mandatory)][string]$Characters)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$refs=(Get-ChildItem -LiteralPath "$PSHOME/ref" -Filter '*.dll').FullName
$refs+=@("$PSHOME/System.Drawing.Common.dll","$PSHOME/System.Private.Windows.Core.dll","$PSHOME/System.Private.Windows.GdiPlus.dll")
Add-Type -Path "$PSScriptRoot/PixelExport.cs" -ReferencedAssemblies $refs
$data=[Console]::In.ReadToEnd() | ConvertFrom-Json -AsHashtable
$images=@{}
function Set-Detail([Bitmap]$Sprite,[int]$X,[int]$Y,[string[]]$Rows,[hashtable]$Palette) {
    for($i=0;$i -lt $Rows.Length;$i++){
        for($j=0;$j -lt $Rows[$i].Length;$j++){
            $c=$Rows[$i].Substring($j,1)
            if($c -ne '.'){$Sprite.SetPixel(($X+$j),($Y+$i),[ColorTranslator]::FromHtml($Palette[$c]))}
        }
    }
}
foreach($actor in $data.actors.Keys){
    $spec=$data.actors[$actor]
    $batch=@{}
    foreach($job in $data.jobs){
        if($job.actor -ne $actor){continue}
        foreach($f in $job.frames_data){
            $file=Join-Path $Base $f.file
            [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($file)) | Out-Null
            $cell=[PixelExport]::Cell((Join-Path $Base $f.source),$f.source_rect,$f.destination,$spec.canvas)
            $batch[$file]=$cell
            $images["$($job.id)/$($f.index)"]=$cell
        }
    }
    # Final pixel accents are placed before building the shared palette.
    if($actor -eq 'hero'){
        $skin=@{d='#371d22';b='#542e23';s='#bc6949';l='#ffd1a0';w='#ffedbd';o='#1e151b';g='#e9aa50';u='#925133'}
        Set-Detail $images['hero/idle/0'] 77 36 @('bs.ll.s','bdds.dd','s.odldo','..sll..','..bssb.') $skin
        Set-Detail $images['hero/hit1/3'] 122 42 @('..ll..s','bdds.dd','s.odldo','..sll..','...ss..') $skin
        Set-Detail $images['hero/idle/0'] 50 77 @('.ogwu.','owguuo','ogooou','ouooug','obuguo','.obbo.') $skin
        Set-Detail $images['hero/hit1/3'] 75 57 @('.ougu.','owgluo','ogooou','ouooug','obuguo','.obbo.') $skin
    }elseif($actor -eq 'laubpavian'){
        foreach($pose in $batch.Values){[PixelExport]::Fur($pose)}
        $jade=@{t='#18353e';l='#67a599';h='#accf99';d='#191927';b='#582f2d';i='#fee2ac';c='#d09052';s='#855137';u='#3a333d';g='#ffd981'}
        Set-Detail $images['laubpavian/idle/0'] 49 41 @('dd.ii.dd','.dd..dd.','..biib..','...ii...','..sdds..') $jade
        Set-Detail $images['laubpavian/attack/4'] 48 61 @('d..ii..d','.dd..dd.','..siis..','...ii...','..sdds..') $jade
        Set-Detail $images['laubpavian/idle/0'] 31 68 @('.gic.','..gc.') $jade
        Set-Detail $images['laubpavian/idle/0'] 68 68 @('.gic.','..gc.') $jade
        foreach($x in @(34,61)){
            Set-Detail $images['laubpavian/attack/4'] $x 77 @('.c..c..s.','s.b..b..b','.sb..b.s.') $jade
        }
    }elseif($actor -eq 'court_silk'){
        $gem=@{d='#32162b';r='#962549';g='#ffb768';w='#ffefcf';p='#ffcebe'}
        Set-Detail $images['court_silk/poses/0'] 107 25 @('..dd','ddrw','..p.') $gem
        Set-Detail $images['court_silk/poses/3'] 118 51 @('.dd....d','drwd..dw','..rp..p.') $gem
    }elseif($actor -eq 'court_silk_parts'){
        foreach($piece in $batch.Values){[PixelExport]::Chitin($piece)}
    }
    [PixelExport]::Index([Bitmap[]]@($batch.Keys | Sort-Object | ForEach-Object {$batch[$_]}),$spec.limit)
    foreach($file in $batch.Keys){$batch[$file].Save($file,[ImageFormat]::Png)}
}
function Add-Sprite([Bitmap]$Image,$Origin,$X,$Y,$Degrees=0,$Face=1){
    $state=$g.Save()
    $g.TranslateTransform([Math]::Round($X),[Math]::Round($Y))
    $g.RotateTransform($Degrees)
    $g.ScaleTransform($Face,1)
    $g.DrawImage($Image,-[int]$Origin[0],-[int]$Origin[1],$Image.Width,$Image.Height)
    $g.Restore($state)
}
function Write-Label($Text,$X,$Y,$Size,$Ink,$Family='Segoe UI',$Weight='Regular'){
    $font=[Font]::new($Family,$Size,[FontStyle]$Weight,[GraphicsUnit]::Pixel)
    $brush=[SolidBrush]::new([ColorTranslator]::FromHtml($Ink))
    $page.DrawString($Text,$font,$brush,[float]$X,[float]$Y)
    $font.Dispose();$brush.Dispose()
}
$width=704
$sheet=[Bitmap]::new($width,452)
$page=[Graphics]::FromImage($sheet)
$page.TextRenderingHint=[Text.TextRenderingHint]::AntiAliasGridFit
$page.Clear([ColorTranslator]::FromHtml('#171d26'))
Write-Label 'Tempel' 16 7 24 '#f8ead2' 'Georgia'
Write-Label 'P I X E L P R O B E    /    K 6 7' 109 18 10 '#e2bb77' 'Segoe UI' 'Bold'
Write-Label '1 Bildpixel je Spieleinheit' 535 16 12 '#c2cbd0'
Write-Label 'Arkanistin A' 47 48 13 '#d8e2eb' 'Segoe UI' 'Bold'
Write-Label 'Held C' 207 48 13 '#f2c895' 'Segoe UI' 'Bold'
Write-Label 'Laubpavian' 294 48 13 '#96d4be' 'Segoe UI' 'Bold'
Write-Label 'Seidenkönigin' 477 48 13 '#e7c9ea' 'Segoe UI' 'Bold'
for($i=0;$i -lt 2;$i++){
    $strip=[Bitmap]::new($width,178)
    $g=[Graphics]::FromImage($strip)
    $g.InterpolationMode=[InterpolationMode]::NearestNeighbor
    $g.PixelOffsetMode=[PixelOffsetMode]::Half
    $y=152
    foreach($k in @('arcanist','fox')){
        $img=[Bitmap]::new((Join-Path $Characters $data.references[$k][$i]))
        if($k -eq 'arcanist'){Add-Sprite $img @(112,115) 94 $y}
        else {Add-Sprite $img @(80,68) 141 $y}
        $img.Dispose()
    }
    $h=@('hero/idle/0','hero/hit1/3')[$i]
    $b=@('laubpavian/idle/0','laubpavian/attack/4')[$i]
    Add-Sprite $images[$h] $data.actors.hero.origin 225 $y
    Add-Sprite $images[$b] $data.actors.laubpavian.origin 331 $y
    foreach($p in $data.assembly[$i]){
        $a=$p[0].Split('/')[0]
        Add-Sprite $images["$($p[0])/$($p[1])"] $data.actors[$a].origin (523+$p[2]/2) ($y+$p[3]/2) $p[4] $p[5]
    }
    $g.Dispose()
    $strip.Save((Join-Path $Base "quellen/reihe_$i.png"),[ImageFormat]::Png)
    $top=73+184*$i
    $bg=[SolidBrush]::new([ColorTranslator]::FromHtml(@('#34414b','#44404a')[$i]))
    $page.FillRectangle($bg,10,$top,684,178)
    $bg.Dispose()
    Write-Label @('STAND','ANGRIFF')[$i] 17 ($top+8) 10 '#f8e6c6' 'Segoe UI' 'Bold'
    $page.DrawImageUnscaled($strip,0,$top)
    $strip.Dispose()
}
$page.Dispose()
$sheet.Save((Join-Path $Base "probebogen.png"),[ImageFormat]::Png)
[PixelExport]::Scale($sheet,(Join-Path $Base "probebogen_400.png"),4)
$sheet.Dispose()
foreach($bmp in $images.Values){$bmp.Dispose()}
