# Rename the template mod (Windows): ./scripts/rename.ps1 NewModId
param([Parameter(Mandatory = $true)][string]$NewId)
$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)

if ($NewId -notmatch '^[A-Za-z_][A-Za-z0-9_]*$') { throw "ModId must be a valid C# identifier" }
$csproj = Get-ChildItem -Filter *.csproj | Select-Object -First 1
$old = ([regex]::Match((Get-Content $csproj.FullName -Raw), '<ModId>(.*)</ModId>')).Groups[1].Value
if ($old -eq $NewId) { Write-Host "already $NewId"; exit 0 }

$skip = '[\\/](\.git|bin|obj|dist|decompiled)[\\/]'
Get-ChildItem -Recurse -File | Where-Object { $_.FullName -notmatch $skip } | ForEach-Object {
    $text = [IO.File]::ReadAllText($_.FullName)
    if ($text.Contains($old)) { [IO.File]::WriteAllText($_.FullName, $text.Replace($old, $NewId)) }
}
foreach ($ext in "csproj", "json", "pck") {
    if (Test-Path "$old.$ext") { Rename-Item "$old.$ext" "$NewId.$ext" }
}
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue bin, obj, dist
Write-Host "Renamed $old -> $NewId. Now edit name/author/description in $NewId.json."
