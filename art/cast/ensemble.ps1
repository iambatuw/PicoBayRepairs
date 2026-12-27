param([string]$Luau = "luau")
$ErrorActionPreference="Stop"
$root=$PSScriptRoot
$code=Join-Path $root '../../src/client'
$mock=Get-Content -Raw "$root/mock.luau"
$art=Get-Content -Raw "$code/CastArt.luau"
$cast=(Get-Content -Raw "$code/Cast.luau").Replace("local Art = require(script.Parent.CastArt)","")
$review=Get-Content -Raw "$root/ensemble.luau"
$src=@($mock, "local Art=(function()", $art,"end)()", $cast.Replace("return Cast",$review))
$src | Set-Content "$root/collection.luau"
& $Luau "$root/collection.luau" > "$root/team.txt"
if($LASTEXITCODE -ne 0){throw "Portrait setup failed"}
Get-Content "$root/team.txt" | Select-String 'SCENE'
