@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Run with no arguments, or pass the full path to a different dota_lv folder.
set "DOTA2_INSTALLER=%~f0"
set "DOTA2_TARGET_DIR=%~1"
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -NonInteractive -Command "$lines = [IO.File]::ReadAllLines($env:DOTA2_INSTALLER); $start = [Array]::IndexOf($lines, '# PowerShell installer') + 1; if ($start -eq 0) { exit 1 }; & ([ScriptBlock]::Create(($lines[$start..($lines.Length - 1)] -join [Environment]::NewLine)))"
set "INSTALL_EXIT=%ERRORLEVEL%"
echo(
pause
exit /b %INSTALL_EXIT%

# PowerShell installer
$ErrorActionPreference = 'Stop'
$stagedFile = $null

function Get-Sha256([string]$LiteralPath) {
    $file = [IO.File]::OpenRead($LiteralPath)
    try {
        $algorithm = [Security.Cryptography.SHA256]::Create()
        try {
            [BitConverter]::ToString($algorithm.ComputeHash($file))
        } finally {
            $algorithm.Dispose()
        }
    } finally {
        $file.Dispose()
    }
}

try {
    $fileName = 'pak01_dir.vpk'
    $source = Join-Path ([IO.Path]::GetDirectoryName($env:DOTA2_INSTALLER)) $fileName
    if (-not [IO.File]::Exists($source)) {
        throw 'pak01_dir.vpk was not found. Extract the repository ZIP and keep both files together.'
    }

    $targetDir = $env:DOTA2_TARGET_DIR
    if (-not $targetDir) {
        $targetDir = 'E:\SteamLibrary\steamapps\common\dota 2 beta\game\dota_lv'
    }
    if (-not (Test-Path -LiteralPath $targetDir -PathType Container)) {
        throw "Game folder not found: $targetDir. Drag the correct dota_lv folder onto Install.cmd."
    }
    $targetDir = (Get-Item -LiteralPath $targetDir).FullName
    $destination = Join-Path $targetDir $fileName

    $sourceHash = Get-Sha256 $source
    if ([IO.File]::Exists($destination) -and
        (Get-Sha256 $destination) -eq $sourceHash) {
        Write-Host "Already installed. No replacement needed.`n$destination"
        exit 0
    }

    if ([Diagnostics.Process]::GetProcessesByName('dota2').Length -gt 0) {
        throw 'Close Dota 2 before running Install.cmd.'
    }

    $id = [Guid]::NewGuid().ToString('N')
    $stagedFile = Join-Path $targetDir ".$fileName.$id.tmp"
    [IO.File]::Copy($source, $stagedFile)
    if ((Get-Sha256 $stagedFile) -ne $sourceHash) {
        throw 'The file failed verification after copying. Extract the repository ZIP and try again.'
    }

    $reader = [IO.BinaryReader]::new([IO.File]::OpenRead($stagedFile))
    try {
        if ($reader.BaseStream.Length -lt 12 -or $reader.ReadUInt32() -ne 0x55AA1234) {
            throw 'pak01_dir.vpk has an invalid header. Download the repository ZIP again.'
        }
        $version = $reader.ReadUInt32()
        $treeSize = $reader.ReadUInt32()
        $headerSize = @{ 1 = 12; 2 = 28 }[[int]$version]
        if (-not $headerSize -or $treeSize -eq 0 -or
            ($headerSize + $treeSize) -gt $reader.BaseStream.Length) {
            throw 'pak01_dir.vpk has an invalid header. Download the repository ZIP again.'
        }
    } finally {
        $reader.Dispose()
    }

    if ([IO.File]::Exists($destination)) {
        $stamp = [DateTime]::Now.ToString('yyyyMMdd-HHmmss')
        $backup = Join-Path $targetDir "$fileName.$stamp-$($id.Substring(0, 8)).bak"
        [IO.File]::Replace($stagedFile, $destination, $backup)
        Write-Host "Replaced $destination`nBackup: $backup"
    } else {
        [IO.File]::Move($stagedFile, $destination)
        Write-Host "Installed $destination"
    }
    exit 0
} catch {
    Write-Host "Installation failed. $($_.Exception.Message)" -ForegroundColor Red
    exit 1
} finally {
    if ($stagedFile -and [IO.File]::Exists($stagedFile)) {
        Remove-Item -LiteralPath $stagedFile -Force -ErrorAction SilentlyContinue
    }
}
