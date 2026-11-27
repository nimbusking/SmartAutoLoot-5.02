#requires -Version 5.1
[CmdletBinding()]
param(
    [string] $ModZip,
    [string] $GameRoot,
    [string] $OutputZip
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
if ([string]::IsNullOrWhiteSpace($OutputZip)) {
    $OutputZip = Join-Path $PSScriptRoot 'SmartAutoLoot-1.1.7-W3-5.02-local.zip'
}
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

function Get-FileSystemPath([string] $PathText) {
    # Explorer and some browsers wrap copied paths in quotes or direction markers.
    $clean = $PathText.Trim().Trim([char[]]@('"', [char]0x202A, [char]0x202C))
    if ([string]::IsNullOrWhiteSpace($clean)) { throw '请输入完整路径。' }
    return $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($clean)
}

function Get-BytesHash([byte[]] $Data) {
    $sha = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($sha.ComputeHash($Data)).Replace('-', '').ToLowerInvariant() }
    finally { $sha.Dispose() }
}

function Read-ZipBytes([IO.Compression.ZipArchive] $Archive, [string] $Name) {
    $entry = $Archive.GetEntry($Name)
    if ($null -eq $entry) { throw "压缩包中缺少 $Name" }
    $source = $entry.Open()
    $buffer = [IO.MemoryStream]::new()
    try {
        $source.CopyTo($buffer)
        return ,$buffer.ToArray()
    }
    finally {
        $source.Dispose()
        $buffer.Dispose()
    }
}

function Merge-PlayerHooks([byte[]] $BaseBytes, [byte[]] $ModBytes) {
    $utf8 = [Text.UTF8Encoding]::new($false, $true)
    $sourceLines = $utf8.GetString($ModBytes).Split([char]10)
    $baseText = $utf8.GetString($BaseBytes)
    # Keep every original line terminator, including the mixture of LF and CRLF.
    $baseLines = [regex]::Matches($baseText, '[^\n]*\n|[^\n]+$')
    $result = [Text.StringBuilder]::new($baseText.Length + 2048)

    # Keys: insert immediately after this original 5.02 line (1-based).
    # Values: inclusive 1-based lines from the verified upstream 1.1.7 script.
    $blocks = @{
        36   = @(37, 54)     # manager fields, factory, timer callback
        479  = @(498, 503)   # reset/init on player spawn
        2000 = @(2023, 2027) # recovery in the controller timer
        3942 = @(3963, 3976) # periodic scan in the player tick
    }
    for ($i = 0; $i -lt $baseLines.Count; $i++) {
        $line = $baseLines[$i].Value
        $null = $result.Append($line)
        $block = $blocks[$i + 1]
        if ($null -eq $block) { continue }
        $ending = if ($line.EndsWith("`r`n")) { "`r`n" } else { "`n" }
        for ($sourceNumber = $block[0]; $sourceNumber -le $block[1]; $sourceNumber++) {
            $null = $result.Append($sourceLines[$sourceNumber - 1].TrimEnd([char]13)).Append($ending)
        }
    }
    return ,$utf8.GetBytes($result.ToString())
}

if ([string]::IsNullOrWhiteSpace($ModZip)) { $ModZip = Read-Host '请输入 Smart AutoLoot Remaster 1.1.7 原版 ZIP 的完整路径' }
if ([string]::IsNullOrWhiteSpace($GameRoot)) { $GameRoot = Read-Host '请输入巫师 3 5.02 游戏目录（包含 bin 和 content 的文件夹）' }
$sourcePath = Get-FileSystemPath $ModZip
$gamePath = Get-FileSystemPath $GameRoot
$target = Get-FileSystemPath $OutputZip
$parent = [IO.Path]::GetDirectoryName($target)
if (-not [IO.Directory]::Exists($parent)) { throw "输出文件夹不存在：$parent" }
if ([IO.File]::Exists($target) -or [IO.Directory]::Exists($target)) { throw "输出已存在，请移走或指定新的 -OutputZip：$target" }

$sourceHash = '55c4159b7331be20984bd2e716725042f73e87a213dc60d54b387ff6bbbe74ad'
$baseHash = '0a679c93ef48808afd6862f6220cb4ca0a971205bf731d68771bb7a7862572ed'
$resultHash = 'db1b4e2093318f9b36bc784b6ff47d3275707aa8befac4636041d220f463c94a'
$player = 'game/player/playerWitcher.ws'
$sourcePrefix = 'mods/modAutoLoot/content/scripts/'
$outputPrefix = 'Mods/modSmartAutoLoot502Local/content/scripts/'
$scriptNames = @(
    $player
    'game/gameplay/containers/container.ws'
    'game/gui/hud/modules/hudModuleLootFeed.ws'
    'game/gui/popups/LootPopup.ws'
    'local/modAutoLootConfig.ws'
    'local/modAutoLootLoc.ws'
    'local/modAutoLootManager.ws'
    'local/modAutoLootMenuWrapper.ws'
)
$configNames = @('bin/config/base/autoloot.ini', 'bin/config/r4game/user_config_matrix/pc/modAutoLoot.xml')
$base = [IO.File]::ReadAllBytes((Join-Path $gamePath "content/content0/scripts/$player"))
if ((Get-BytesHash $base) -ne $baseHash) {
    throw '游戏内 playerWitcher.ws 校验失败。此版本仅支持 Steam 5.02，构建号 26940956 的原版脚本。'
}
$files = [ordered]@{}
# Use the checked bytes directly so the ZIP cannot change between verification and reading.
$sourceBytes = [IO.File]::ReadAllBytes($sourcePath)
if ((Get-BytesHash $sourceBytes) -ne $sourceHash) { throw '原包校验失败。请选择作者的 SmartAutoLoot Remaster V1.1.7 原始 ZIP。' }
$inputStream = [IO.MemoryStream]::new($sourceBytes, $false)
try {
    $inputZip = [IO.Compression.ZipArchive]::new($inputStream, [IO.Compression.ZipArchiveMode]::Read)
    try {
        foreach ($name in $scriptNames) { $files[$outputPrefix + $name] = Read-ZipBytes $inputZip ($sourcePrefix + $name) }
        foreach ($name in $configNames) { $files[$name] = Read-ZipBytes $inputZip $name }
    }
    finally { $inputZip.Dispose() }
}
finally { $inputStream.Dispose() }
$playerKey = $outputPrefix + $player
$files[$playerKey] = Merge-PlayerHooks $base $files[$playerKey]
if ((Get-BytesHash $files[$playerKey]) -ne $resultHash) { throw '移植后的玩家脚本没有通过实测版本的散列校验。' }

$stage = Join-Path $parent (([Guid]::NewGuid().ToString('N')) + '.part')
$stageOwned = $false
try {
    $stream = [IO.File]::Open($stage, [IO.FileMode]::CreateNew)
    $stageOwned = $true
    try {
        $zip = [IO.Compression.ZipArchive]::new($stream, [IO.Compression.ZipArchiveMode]::Create)
        try {
            foreach ($name in $files.Keys) {
                $entry = $zip.CreateEntry($name, [IO.Compression.CompressionLevel]::Optimal)
                $entry.LastWriteTime = [DateTimeOffset]::new(2026, 11, 27, 0, 0, 0, [TimeSpan]::Zero)
                $writer = $entry.Open()
                try { $writer.Write($files[$name], 0, $files[$name].Length) }
                finally { $writer.Dispose() }
            }
        }
        finally { $zip.Dispose() }
    }
    finally { $stream.Dispose() }
    $check = [IO.Compression.ZipFile]::OpenRead($stage)
    try {
        if ($check.Entries.Count -ne $files.Count) { throw '安装包文件数校验失败。' }
        foreach ($name in $files.Keys) {
            if ((Get-BytesHash (Read-ZipBytes $check $name)) -ne (Get-BytesHash $files[$name])) { throw "安装包校验失败：$name" }
        }
    }
    finally { $check.Dispose() }
    [IO.File]::Move($stage, $target)
    $stageOwned = $false
}
finally { if ($stageOwned) { [IO.File]::Delete($stage) } }
Write-Output "已生成并校验安装包（10 个文件）：$target"
