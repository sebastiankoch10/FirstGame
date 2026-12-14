# Repack painted cells at their measured pivots. There are no drawing primitives here.
using namespace System.Drawing
using namespace System.Drawing.Drawing2D
using namespace System.Drawing.Imaging
param([Parameter(Mandatory)][string]$Base,[switch]$Preview)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$Data = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $Base 'lieferung.json') | ConvertFrom-Json -AsHashtable
$Cache=@{}
function Read-AtlasBitmap([string]$Name){
    if(!$Cache.ContainsKey($Name)){
        $src=[Bitmap]::new((Join-Path $Base $Name))
        # Remove the residual transparent matte in the atlas before sampling. Preserve continuous edge coverage.
        if($Data.matte -and $Data.matte.ContainsKey($Name)){
            $low=$Data.matte[$Name]
            $attrs=[ImageAttributes]::new()
            $map=[ColorMatrix]::new()
            $map.Matrix33=255/(250-$low)
            $map.Matrix43=-$low/(250-$low)
            $attrs.SetColorMatrix($map)
            $clean=[Bitmap]::new($src.Width,$src.Height,[PixelFormat]::Format32bppArgb)
            $gr=[Graphics]::FromImage($clean)
            $gr.CompositingMode=[CompositingMode]::SourceCopy
            $gr.DrawImage($src,[Rectangle]::new(0,0,$src.Width,$src.Height),0,0,$src.Width,$src.Height,[GraphicsUnit]::Pixel,$attrs)
            $gr.Dispose();$attrs.Dispose();$src.Dispose()
            $src=$clean
        }
        $Cache[$Name]=$src
    }
    return $Cache[$Name]
}
function New-AtlasCanvas([int]$W,[int]$H) {
    $bmp=[Bitmap]::new($W,$H,[PixelFormat]::Format32bppArgb)
    $g=[Graphics]::FromImage($bmp)
    $g.Clear([Color]::Transparent)
    $g.InterpolationMode=[InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode=[PixelOffsetMode]::Half
    $g.CompositingQuality=[CompositingQuality]::HighQuality
    return @($bmp,$g)
}
try {
    foreach ($Job in $Data.jobs){
        $actor=$Data.actors[$Job.actor]
        if(!$Preview){
            foreach($frame in $Job.frames_data){
                if(!$frame.ContainsKey("pack")){continue}
                $dest=Join-Path $Base $frame.file
                [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dest)) | Out-Null
                $bmp,$g=New-AtlasCanvas $actor.canvas[0] $actor.canvas[1]
                foreach($part in $frame.pack){
                    $img=Read-AtlasBitmap $part[0]
                    $rect=[Rectangle]::new($part[5],$part[6],$part[7],$part[8])
                    $g.DrawImage($img,$rect,[int]$part[1],[int]$part[2],[int]$part[3],[int]$part[4],[GraphicsUnit]::Pixel)
                }
                $g.Dispose()
                $bmp.Save($dest,[ImageFormat]::Png)
                $bmp.Dispose()
            }
        }
    }
    # The contact sheet uses the same frames, same anchors and same spark phase as the HTML.
    if($Preview){
        $bmp,$g=New-AtlasCanvas 1152 488
        $g.Clear([Color]::FromArgb(39,44,47))
        $rows=@("chest/closed","chest/open","magnet/idle","heal/idle","bomb/idle","coin/idle")
        $elements=@("fire","ice","lightning","wind","earth","light","dark","xp")
        foreach($idx in 0..7){
            $cx=72+$idx*144
            foreach($row in 0..5){
                $key=$rows[$row]
                $j=$Data.jobs | Where-Object { $_.id -eq $key }
                $frame=$j.frames_data[0]
                $origin=$Data.actors[$j.actor].origin
                $baseY=@(106,202,256,328,328,328)[$row]
                $x=$cx-($row -eq 3 ? 44 : ($row -eq 5 ? -44 : 0))-$origin[0]
                $y=$baseY-$origin[1]
                if($row -eq 2){$y+=$Data.inventory.magnet.preview_y[$idx]}
                if($row -ge 3){$y+=$Data.inventory.heal.preview_y[$idx]}
                $g.DrawImageUnscaled((Read-AtlasBitmap $frame.file),$x,$y)
                foreach($name in @("shine","fuse")){
                    if(!$frame.anchors.ContainsKey($name)){continue}
                    $anchor=$frame.anchors[$name]
                    $mark="frames/$name/loop/none/"+$idx.ToString("D2")+".png"
                    $pt=$Data.actors[$name].origin
                    $g.DrawImageUnscaled((Read-AtlasBitmap $mark),($x+$anchor[0]-$pt[0]),($y+$anchor[1]-$pt[1]))
                }
            }
            foreach($e in 0..7){
                $file="frames/"+$elements[$e]+"/big/none/"+$idx.ToString("D2")+".png"
                $g.DrawImageUnscaled((Read-AtlasBitmap $file),($cx-94+($e%4)*40),(366+46*[Math]::Floor($e/4)))
            }
        }
        $g.Dispose()
        $bmp.Save((Join-Path $Base "quellen/kleinteile_bildfolge.png"),[ImageFormat]::Png)
        $bmp.Dispose()
    }
} finally {
    foreach($img in $Cache.Values){$img.Dispose()}
}
