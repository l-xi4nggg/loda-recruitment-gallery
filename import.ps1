param([switch]$LocalOnly,[switch]$InternationalOnly)
Add-Type -AssemblyName System.Drawing
$sources=@(
 @{Path='E:\ChatGPT(Work)\图片素材\Facebook\Exp\外省招商';Category='international'},
 @{Path='E:\ChatGPT(Work)\图片素材\Facebook\Exp\本土招商\金边招商-三组15款';Category='local'}
)
$target=Join-Path $PSScriptRoot 'dist'
$retiredFolders=@(Get-Content -LiteralPath (Join-Path $PSScriptRoot 'retired-provincial-folders.json') -Raw | ConvertFrom-Json)
New-Item -ItemType Directory -Path "$target\images","$target\thumbs" -Force | Out-Null
$items=@(); $i=0
$previous=@{}
$oldItems=@()
if(Test-Path "$target\catalog.js"){
 $oldJson=[IO.File]::ReadAllText("$target\catalog.js") -replace '^const catalog=','' -replace ';\s*$',''
 $oldItems=@(ConvertFrom-Json $oldJson)
 foreach($old in $oldItems){$previous[$old.id]=$old}
}
$added=0;$updated=0
$encoder=[System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object MimeType -eq 'image/jpeg'
$parameters=New-Object System.Drawing.Imaging.EncoderParameters(1)
$parameters.Param[0]=New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality,85L)
foreach($entry in $sources){
 if(($LocalOnly -and $entry.Category -ne 'local') -or ($InternationalOnly -and $entry.Category -ne 'international')){$items+=@($oldItems | Where-Object category -eq $entry.Category);$i=$items.Count;continue}
 if(!(Test-Path -LiteralPath $entry.Path)){throw "Source directory unavailable: $($entry.Path)"}
 $source=$entry.Path
Get-ChildItem -LiteralPath $source -Recurse -File | Where-Object {$_.Extension -match '^\.(png|jpg|jpeg|webp)$' -and $_.FullName.Substring($source.Length+1) -notmatch '(^|\\)psd(\\|$)'} | Sort-Object FullName | ForEach-Object {
 $file=$_; $relative=$file.FullName.Substring($source.Length+1); $parts=$relative.Split('\'); $folder=$parts[0]
 if($entry.Category -eq 'international' -and $retiredFolders -contains $folder){return}
 if($parts -contains 'Style Preview'){return}
 if(@($parts | Where-Object {$_ -match '测试|试做|(?i)^test(?:[\s._-]|$)'}).Count){return}
 $province=$file.BaseName -replace '^LODA-','' -replace '-\d+-of-\d+$','' -replace '-\d+$',''
 if($file.BaseName -notlike 'LODA-*'){$province='Style Preview'}
 if($entry.Category -eq 'international' -and $file.BaseName -match '磅士卑'){$province='Kampong-Speu'}
 if($entry.Category -eq 'local'){
  if($parts.Length -ne 2 -or $parts[0] -notin @('A-精简卖点','B-金边14区','C-联合版') -or $file.Extension -ne '.png'){return}
  $folder=$parts[0];$province='Phnom-Penh'
  $checkImage=[System.Drawing.Image]::FromFile($file.FullName)
  try{if($checkImage.Width -ne 1080 -or $checkImage.Height -ne 1350){throw "Local poster must be 1080x1350: $($file.FullName)"}}finally{$checkImage.Dispose()}
 }
 # Exclude contact sheets, comparison boards and preview-only materials.
 if($province -eq 'Style Preview'){return}
 $hash=[Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes($entry.Category+'/'+$relative))
 $id=([Convert]::ToHexString($hash)).Substring(0,20).ToLower(); $ext=$file.Extension.ToLower()
 $cached=$previous[$id];$original="$target\images\$id$ext";$thumbnail="$target\thumbs\$id.jpg"
 if($cached -and (Test-Path -LiteralPath $original) -and (Test-Path -LiteralPath $thumbnail)){
  $saved=Get-Item -LiteralPath $original
  $same=$saved.Length -eq $file.Length
  if($same -and ($LocalOnly -or $InternationalOnly)){$same=(Get-FileHash -LiteralPath $original -Algorithm SHA256).Hash -eq (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash}
  elseif($same){$same=$saved.LastWriteTimeUtc -eq $file.LastWriteTimeUtc}
  if($same){$items+=$cached;$i++;return}
 }
 if($cached){$updated++}else{$added++}
 Copy-Item -LiteralPath $file.FullName -Destination "$target\images\$id$ext"
 $image=[System.Drawing.Image]::FromFile($file.FullName)
 $width=[Math]::Min(480,$image.Width); $height=[int]($image.Height*$width/$image.Width)
 $thumb=New-Object System.Drawing.Bitmap($width,$height)
 $graphics=[System.Drawing.Graphics]::FromImage($thumb); $graphics.InterpolationMode='HighQualityBicubic'
 $graphics.DrawImage($image,0,0,$width,$height); $thumb.Save("$target\thumbs\$id.jpg",$encoder,$parameters)
 $revision=(Get-FileHash -LiteralPath $original -Algorithm SHA256).Hash.Substring(0,20).ToLower()
 $items += [ordered]@{id=$id;category=$entry.Category;folder=$folder;province=$province;name=$file.BaseName;file="images/$id$ext";thumb="thumbs/$id.jpg";bytes=$file.Length;width=$image.Width;height=$image.Height;revision=$revision}
 $graphics.Dispose();$thumb.Dispose();$image.Dispose();$i++
}
}
$json=ConvertTo-Json -InputObject @($items) -Depth 4 -Compress
[IO.File]::WriteAllText("$target\catalog.js", "const catalog=$json;",[Text.UTF8Encoding]::new($false))
Write-Output "Imported $i images. PSD excluded."
Write-Output "Added $added; updated $updated."
