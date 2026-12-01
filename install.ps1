param([string]$GameDir, [string]$DocumentsDir = [Environment]::GetFolderPath('MyDocuments'))
$ErrorActionPreference = 'Stop'
function IsGame([string]$path) {
    if (!$path) { return $false }
    foreach ($exe in 'bin/x64/witcher3.exe','bin/x64_dx12/witcher3.exe') {
        if ([IO.File]::Exists((Join-Path $path $exe))) { return $true }
    }
    return $false
}
if (Get-Process witcher3 -ErrorAction SilentlyContinue) { throw 'Close The Witcher 3 first.' }
if (!$GameDir) {
    $candidates = @($PSScriptRoot,(Split-Path $PSScriptRoot))
    foreach ($key in 'HKLM:/SOFTWARE/Microsoft/Windows/CurrentVersion/Uninstall/Steam App 292030','HKLM:/SOFTWARE/WOW6432Node/GOG.com/Games/1207664643') {
        $v = Get-ItemProperty $key -ErrorAction SilentlyContinue
        $candidates += @($v.InstallLocation,$v.path)
    }
    $steam = (Get-ItemProperty 'HKCU:/Software/Valve/Steam' -ErrorAction SilentlyContinue).SteamPath
    if ($steam) {
        $libs = @($steam)
        $vdf = Join-Path $steam 'steamapps/libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf) {
            foreach ($m in [regex]::Matches([IO.File]::ReadAllText($vdf),'"path"\s+"([^"]+)"')) { $libs += $m.Groups[1].Value.Replace('\\','\') }
        }
        foreach ($lib in $libs) { $candidates += Join-Path $lib 'steamapps/common/The Witcher 3' }
    }
    $found = @($candidates | Where-Object { IsGame $_ } | Select-Object -Unique)
    if ($found.Count -eq 1) { $GameDir = $found[0] }
    else { $GameDir = (Read-Host 'Enter The Witcher 3 game folder').Trim('"') }
}
if (!(IsGame $GameDir)) { throw 'Game executable missing. Select the folder containing bin.' }
$mods = Join-Path $GameDir Mods
foreach ($legacy in 'modWitcherWispLight','modCombatCapsJump') {
    if (Test-Path -LiteralPath (Join-Path $mods $legacy)) { throw "Move the old $legacy folder outside Mods, then rerun." }
}
$settings = Join-Path $DocumentsDir 'The Witcher 3/input.settings'
if (![IO.File]::Exists($settings)) { throw 'Start and close the game once to create input.settings, then rerun.' }
$raw = [IO.File]::ReadAllBytes($settings)
# Preserve bytes outside edited ASCII bindings, including BOM and line endings.
$enc = [Text.Encoding]::GetEncoding(28591)
$skip = 0
foreach ($candidate in [Text.Encoding]::UTF8,[Text.Encoding]::Unicode,[Text.Encoding]::BigEndianUnicode) {
    $bom = $candidate.GetPreamble()
    if ($raw.Length -ge $bom.Length -and [BitConverter]::ToString($raw,0,$bom.Length) -eq [BitConverter]::ToString($bom)) {
        $enc = $candidate; $skip = $bom.Length; break
    }
}
$original = $enc.GetString($raw,$skip,$raw.Length-$skip)
$ini = $original
$nl = if ($ini.Contains("`r`n")) { "`r`n" } else { "`n" }
foreach ($section in 'Exploration','Combat','Horse','Boat','Swimming','Diving') {
    $pattern = "(?ims)^\[$section\][ \t]*(?:\r?\n|$).*?(?=^\[|\z)"
    $matchesFound = [regex]::Matches($ini,$pattern)
    if ($matchesFound.Count -gt 1) { throw "Duplicate section [$section] in input.settings." }
    $part = $matchesFound[0]
    $block = if ($part) { $part.Value } else { "[$section]$nl" }
    $keys = [ordered]@{IK_Minus='WispLightToggle'}
    if ($section -eq 'Combat') { $keys.Add('IK_CapsLock','Jump') }
    $block = [regex]::Replace($block,'(?im)^[ \t]*IK_F8\s*=\s*\(Action=WispLightToggle\)[ \t]*(?:\r?\n|$)','')
    foreach ($key in $keys.Keys) {
        $binding = "$key=(Action=$($keys[$key]))"
        $linePattern = "(?im)^[ \t]*$key[ \t]*=[^\r\n]*(?:\r?\n|$)"
        $existing = [regex]::Matches($block,$linePattern)
        if ($existing.Count -eq 1 -and $existing[0].Value.Trim() -eq $binding) { continue }
        $block = [regex]::Replace($block,$linePattern,'')
        if (!$block.EndsWith("`n")) { $block += $nl }
        $block += $binding+$nl
    }
    if ($part) { $ini = $ini.Remove($part.Index,$part.Length).Insert($part.Index,$block) }
    else { $ini += $nl+$block }
}
$relative = 'modWispLightCombatJump/content/scripts/local'
$jobs = @()
foreach ($name in 'witcherWispLight.ws','combatCapsJump.ws') {
    $src = Join-Path $PSScriptRoot "$relative/$name"
    $dst = Join-Path $mods "$relative/$name"
    $bytes = [IO.File]::ReadAllBytes($src)
    if (!$bytes.Length) { throw "Empty script: $src" }
    if (![IO.File]::Exists($dst) -or [Convert]::ToBase64String($bytes) -cne [Convert]::ToBase64String([IO.File]::ReadAllBytes($dst))) {
        $jobs += @{Path=$dst; Bytes=$bytes}
    }
}
if ($ini -cne $original) {
    $jobs += @{Path=$settings; Bytes=[byte[]]($enc.GetPreamble()+$enc.GetBytes($ini))}
}
$done = @()
$id = [Guid]::NewGuid().ToString('N')
try {
    foreach ($job in $jobs) {
        $path = $job.Path
        [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path)) | Out-Null
        $tmp = "$path.$id.tmp"
        $backup = "$path.$id.bak"
        try {
            [IO.File]::WriteAllBytes($tmp,$job.Bytes)
            if ([IO.File]::Exists($path)) { [IO.File]::Replace($tmp,$path,$backup); $done += @{Path=$path; Backup=$backup} }
            else { [IO.File]::Move($tmp,$path); $done += @{Path=$path; Backup=$null} }
        } finally { if ([IO.File]::Exists($tmp)) { [IO.File]::Delete($tmp) } }
    }
} catch {
    [array]::Reverse($done)
    foreach ($item in $done) {
        if ($item.Backup) { [IO.File]::Copy($item.Backup,$item.Path,$true) }
        else { [IO.File]::Delete($item.Path) }
    }
    throw
}
Write-Host "Ready: $GameDir. Minus toggles the wisp. Caps Lock jumps in combat."
if ($ini -cne $original) { Write-Host "Previous controls: $settings.$id.bak" }
