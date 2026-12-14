# Capture the eight phases as a contact sheet from the actual exported PNGs.
using namespace System.Drawing
using namespace System.Drawing.Drawing2D
using namespace System.Drawing.Imaging
param([Parameter(Mandatory)][string]$Base,[Parameter(Mandatory)][string]$Actor)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$Data=Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $Base 'lieferung.json') | ConvertFrom-Json -AsHashtable
$Jobs=@{}
foreach($job in $Data.jobs){$Jobs[$job.id]=$job}
function Add-Phase($Frame,[double]$X,[double]$Y,[double]$Angle=0,[double]$SX=1,[double]$SY=1) {
    $bmp=[Bitmap]::new((Join-Path $Base $Frame.file))
    $state=$g.Save()
    try {
        $origin=$Data.actors[$Frame.file.Split('/')[1]].origin
        $g.TranslateTransform($X,$Y)
        $g.RotateTransform($Angle)
        $g.ScaleTransform($SX,$SY)
        $g.DrawImage($bmp,-[int]$origin[0],-[int]$origin[1],$bmp.Width,$bmp.Height)
    } finally {$g.Restore($state);$bmp.Dispose()}
}
function New-Phases([int]$W,[int]$H,[int]$Rows,[string]$Name,[scriptblock]$Render){
    $sheet=[Bitmap]::new((8*$W),($H*$Rows))
    $g=[Graphics]::FromImage($sheet)
    try{
        $g.InterpolationMode=[InterpolationMode]::HighQualityBicubic
        $g.PixelOffsetMode=[PixelOffsetMode]::Half
        for($r=0;$r -lt $Rows;$r++){
            $brush=if($r%2){[Brushes]::Tan}else{[Brushes]::DarkSlateGray}
            $g.FillRectangle($brush,0,($H*$r),(8*$W),$H)
            for($i=0;$i -lt 8;$i++){
                & $Render $i $r (($i+.5)*$W) ($r*$H)
            }
        }
        $sheet.Save((Join-Path $Base "quellen/${Actor}_$Name.png"),[ImageFormat]::Png)
    }finally{$g.Dispose();$sheet.Dispose()}
}
if($Actor -eq 'laubpavian'){
    $actions=@('idle','walk','attack','hurt','death')
    New-Phases 208 184 5 'bildfolge' {
        param($i,$row,$pos,$top)
        $direction=@(0,2,1,3,4)[$row]
        Add-Phase $Jobs["$Actor/$($actions[$row])"].frames_data[($direction*8+$i)] $pos ($top+166)
    }
    New-Phases 208 184 5 'kontakt' {
        param($i,$row,$pos,$top)
        Add-Phase $Jobs["$Actor/attack"].frames_data[($row*8+$i)] $pos ($top+166)
    }
}
else {
    $enc=$Data.encounters[$Actor]
    New-Phases 360 278 1 'bildfolge' {
        param($i,$row,$pos,$top)
        if($Actor -eq 'court_glass'){
            $g.TranslateTransform($pos,210)
            $g.ScaleTransform(.39,.39)
        }else{
            $g.TranslateTransform($pos,225)
            $g.ScaleTransform(.49,.49)
        }
        foreach($p in $enc.preview[$i]){
            Add-Phase $Jobs[$p[0]].frames_data[$p[1]] $p[2] $p[3] $p[4] $p[5]
        }
        $g.ResetTransform()
    }
    New-Phases 132 124 4 'ebenen' {
        param($i,$row,$pos,$top)
        foreach($layer in $enc.layers){
            $sign=if($layer -eq 'far'){-1}elseif($layer -eq 'near'){1}else{0}
            $delta=$sign*9*[Math]::Sin($i*[Math]::PI/4)
            Add-Phase $Jobs["${Actor}_fx/$layer"].frames_data[$row] ($pos+$delta) ($top+62-$delta) (2*$delta)
        }
    }
}
