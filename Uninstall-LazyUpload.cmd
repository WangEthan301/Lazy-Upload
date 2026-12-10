@echo off
setlocal
title Lazy Upload Uninstaller
set "LU_SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText($env:LU_SELF); $a=$t.IndexOf('#__UNINSTALL'+'ER__'); Invoke-Expression $t.Substring($a)"
echo.
pause
exit /b

#__UNINSTALLER__
function Show-LazyBanner([string]$Title, [string]$Color) {
    $logo = @'
  _                       _   _       _                 _
 | |    __ _ _____   _   | | | |_ __ | | ___   __ _  __| |
 | |   / _` |_  / | | |  | | | | '_ \| |/ _ \ / _` |/ _` |
 | |__| (_| |/ /| |_| |  | |_| | |_) | | (_) | (_| | (_| |
 |_____\__,_/___|\__, |   \___/| .__/|_|\___/ \__,_|\__,_|
                 |___/         |_|
'@
    $w = 50
    $spaced = ($Title.ToCharArray() -join ' ')
    $left = [int][Math]::Floor(($w - $spaced.Length) / 2)
    $titleRow = '|' + (' ' * $left) + $spaced + (' ' * ($w - $left - $spaced.Length)) + '|'
    $edge = '+' + ('-' * $w) + '+'
    Write-Host ''
    Write-Host $logo -ForegroundColor $Color
    foreach ($row in @($edge, $titleRow, $edge)) { Write-Host ('    ' + $row) -ForegroundColor $Color }
    Write-Host ''
    Write-Host '      Reopen your PROS terminal. pros u / pros mu are back to normal.'
}

try {
    $docs = [Environment]::GetFolderPath('MyDocuments')
    foreach ($p in @((Join-Path $docs 'WindowsPowerShell\profile.ps1'), (Join-Path $docs 'PowerShell\profile.ps1'))) {
        if (-not (Test-Path $p)) { continue }
        $lines = [IO.File]::ReadAllLines($p)
        $kept = @($lines | Where-Object { $_ -notmatch 'LazyUpload\\LazyUpload\.ps1' -and $_ -notmatch '^# Lazy Upload \(auto-retry' })
        if ($kept.Count -ne $lines.Count) {
            [IO.File]::WriteAllLines($p, [string[]]$kept)
            Write-Host "Unhooked $p"
        }
    }
    $dir = Join-Path $HOME 'LazyUpload'
    if (Test-Path $dir) { Remove-Item -Recurse -Force $dir; Write-Host "Removed $dir" }
    Show-LazyBanner 'UNINSTALL COMPLETE' 'Cyan'
} catch {
    Write-Host "Uninstall failed: $($_.Exception.Message)" -ForegroundColor Red
}
