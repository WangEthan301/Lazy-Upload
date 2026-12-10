@echo off
setlocal
title Lazy Upload Installer
set "LU_SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText($env:LU_SELF); $a=$t.IndexOf('#__INSTALL'+'ER__'); $b=$t.IndexOf('#__PAYLO'+'AD__'); Invoke-Expression $t.Substring($a, $b-$a)"
echo.
pause
exit /b

#__INSTALLER__
# The part above is a batch file. It runs this PowerShell section, which
# installs the script stored below the payload marker.

# ================== EDIT YOUR ASCII ART HERE ==================
# Paste your art between the two lines below. More designs: banner-designs.txt
# Rules: plain keyboard characters only (no emoji), keep it under ~75
# characters wide, and leave the closing  '@  at the very start of its line.
$LazyArt = @'
  _                       _   _       _                 _
 | |    __ _ _____   _   | | | |_ __ | | ___   __ _  __| |
 | |   / _` |_  / | | |  | | | | '_ \| |/ _ \ / _` |/ _` |
 | |__| (_| |/ /| |_| |  | |_| | |_) | | (_) | (_| | (_| |
 |_____\__,_/___|\__, |   \___/| .__/|_|\___/ \__,_|\__,_|
                 |___/         |_|

                       _.----------._
                   _.-'              `-._
                .-'       2 0 5 5 A      `-.
              .'                            `.
             /               _                \
            /              .' '.  _            \
           _.-------------'     './ \           |
        .-'                         |            |
       /                             \           |
      |  -.  .-        ----           \          |
      |    |                           \         |
      |    |                       ,    |        |
      |    |                       ,    |       |
      |   / \                           |      /
       \                           ,    |     /
        `-._____________.-'             |   .'
                `-.     |    , ,        |.-'
                   `-._ |            _.-'
                       `------------'
'@

# COLOR MAP (optional). One letter per character, lined up with the art above.
# Letters:  g=Green  c=Cyan  o=Orange(DarkYellow)  w=White  y=Yellow  r=Red
#           m=Magenta  b=Blue  d=DarkGray  t=DarkCyan  p=DarkMagenta
# A space, a letter not in the list, or a missing line uses $LazyArtColor.
# If you paste new art and don't want colors, make this empty:  $LazyArtMap = ''
$LazyArtMap = @'
  g                       g   g       g                 g
 g g    gg g ggggg   g   g g g gg gg g g ggg   gg g  ggg g
 g g   g gg gg  g g g g  g g g g gg gg gg g g g gg gg gg g
 g gggg ggg gg gg ggg g  g ggg g ggg g g ggg g ggg g ggg g
 gggggggggggggggggggg g   gggggg gggggggggggg gggggggggggg
                 ggggg         ggg

                       cccccccccccccc
                   cccc              cccc
                ccc       wwwwwwwww      ccc
              cc                            cc
             c               o                c
            c              oo oo  o            c
           oooooooooooooooo     ooo o           c
        ooo                         o            c
       o                             o           c
      o  oo  oo        oooo           o          c
      o    o                           o         c
      o    o                       o    o        c
      o    o                       o    o       c
      o   o o                           o      c
       o                           o    o     c
        ooooooooooooooooooo             o   cc
                ccc     o    o o        occc
                   cccc o            cccc
                       cccccccccccccc
'@

# Default color for the art, plus the color of the INSTALL COMPLETE box.
# Options: Green, Cyan, Yellow, Magenta, Red, White, DarkYellow, Blue, Gray
$LazyArtColor = 'Green'
# ===============================================================

$LazyColorKey = @{ g = 'Green'; c = 'Cyan'; o = 'DarkYellow'; w = 'White'; y = 'Yellow'; r = 'Red'
                   m = 'Magenta'; b = 'Blue'; d = 'DarkGray'; t = 'DarkCyan'; p = 'DarkMagenta' }

# Prints the art, coloring each character from the color map.
function Write-LazyArt([string]$Art, [string]$Map, [string]$Default) {
    $artLines = $Art -split "`r?`n"
    $mapLines = if ($Map) { @($Map -split "`r?`n") } else { @() }
    for ($i = 0; $i -lt $artLines.Count; $i++) {
        $line = $artLines[$i]
        $m = if ($i -lt $mapLines.Count) { $mapLines[$i] } else { '' }
        $run = ''; $runColor = $null
        for ($j = 0; $j -lt $line.Length; $j++) {
            $key = if ($j -lt $m.Length) { ([string]$m[$j]).ToLower() } else { ' ' }
            $color = if ($LazyColorKey.ContainsKey($key)) { $LazyColorKey[$key] } else { $Default }
            if ($color -ne $runColor -and $run) { Write-Host $run -NoNewline -ForegroundColor $runColor; $run = '' }
            $runColor = $color; $run += $line[$j]
        }
        if ($run) { Write-Host $run -NoNewline -ForegroundColor $runColor }
        Write-Host ''
    }
}

function Show-LazyBanner([string]$Title, [string[]]$Steps, [string]$Color) {
    $w = 50
    $spaced = ($Title.ToCharArray() -join ' ')
    $left = [int][Math]::Floor(($w - $spaced.Length) / 2)
    $titleRow = '|' + (' ' * $left) + $spaced + (' ' * ($w - $left - $spaced.Length)) + '|'
    $barRow = '|  [' + ('#' * ($w - 8)) + '] OK |'
    $edge = '+' + ('-' * $w) + '+'

    Write-Host ''
    Write-LazyArt $LazyArt $LazyArtMap $Color
    Write-Host ''
    foreach ($row in @($edge, $barRow, $titleRow, $edge)) {
        Write-Host ('    ' + $row) -ForegroundColor $Color
    }
    Write-Host ''
    foreach ($s in $Steps) { Write-Host "      $s" }
}
try {
    $payMark = '#__PAYLO' + 'AD__'
    $payload = $t.Substring($t.IndexOf($payMark) + $payMark.Length).TrimStart("`r", "`n")

    # 1. Save the wrapper script.
    $dir = Join-Path $HOME 'LazyUpload'
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $target = Join-Path $dir 'LazyUpload.ps1'
    [IO.File]::WriteAllText($target, $payload)
    Write-Host "Saved $target"

    # 2. Hook it into the PowerShell profiles: Windows PowerShell 5.1, and PowerShell 7 if present.
    #    MyDocuments follows OneDrive folder redirection.
    $docs = [Environment]::GetFolderPath('MyDocuments')
    $profiles = @(Join-Path $docs 'WindowsPowerShell\profile.ps1')
    if ((Get-Command pwsh -ErrorAction SilentlyContinue) -or (Test-Path (Join-Path $docs 'PowerShell'))) {
        $profiles += Join-Path $docs 'PowerShell\profile.ps1'
    }
    $hook = '# Lazy Upload (auto-retry pros u / pros mu)' + "`r`n" +
            'if (Test-Path "$HOME\LazyUpload\LazyUpload.ps1") { . "$HOME\LazyUpload\LazyUpload.ps1" }' + "`r`n"

    foreach ($p in $profiles) {
        New-Item -ItemType Directory -Force -Path (Split-Path $p) | Out-Null
        $existing = if (Test-Path $p) { [IO.File]::ReadAllText($p) } else { '' }
        if ($existing -match 'LazyUpload\\LazyUpload\.ps1') {
            Write-Host "Already hooked: $p"
            continue
        }
        $prefix = if ($existing.Length -gt 0 -and -not $existing.EndsWith("`n")) { "`r`n" } else { '' }
        [IO.File]::AppendAllText($p, $prefix + $hook)
        Write-Host "Hooked into $p"
    }

    # 3. Allow the profile to run. Only needed if scripts are blocked; per-user, no admin.
    $cu = Get-ExecutionPolicy -Scope CurrentUser
    $lm = Get-ExecutionPolicy -Scope LocalMachine
    $gpo = @((Get-ExecutionPolicy -Scope MachinePolicy), (Get-ExecutionPolicy -Scope UserPolicy)) |
        Where-Object { $_ -ne 'Undefined' } | Select-Object -First 1
    $effective = if ($cu -ne 'Undefined') { $cu } elseif ($lm -ne 'Undefined') { $lm } else { 'Restricted' }
    if ($gpo) {
        if ($gpo -in @('Restricted', 'AllSigned')) {
            Write-Host "WARNING: Your school/org policy sets scripts to '$gpo'. The profile may not load." -ForegroundColor Yellow
        }
    } elseif ($effective -in @('Restricted', 'AllSigned')) {
        try { Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force -ErrorAction Stop } catch { }
        if ((Get-ExecutionPolicy -Scope CurrentUser) -eq 'RemoteSigned') {
            Write-Host 'Allowed PowerShell profile scripts for your user (RemoteSigned).'
        } else {
            Write-Host 'WARNING: Could not change the script execution policy. The profile may not load.' -ForegroundColor Yellow
        }
    }

    Show-LazyBanner 'INSTALL COMPLETE' @(
        '1. Close and reopen your PROS terminal',
        '2. Type  pros u  or  pros mu  like always',
        '3. Cable wiggled? Relax - it retries by itself.',
        '   (Ctrl+C to stop)',
        '',
        '            Go win some matches!'
    ) $LazyArtColor
} catch {
    Write-Host ''
    Write-Host "Install failed: $($_.Exception.Message)" -ForegroundColor Red
}

#__PAYLOAD__
# Lazy Upload - keeps retrying `pros u` / `pros mu` until the upload works.
#
# Loaded from your PowerShell profile. Defines a `pros` function that sits in
# front of the real pros.exe:
#   pros u / pros upload        -> upload, retry automatically on failure
#   pros mu / pros make-upload  -> build once; if the build fails, stop.
#                                  If it succeeds, upload with auto-retry.
#   pros mut                    -> same as mu, then open `pros terminal`
#   anything else               -> passed straight to the real pros
#
# Ctrl+C stops it at any time.
# Turn it off for one terminal:  $env:LAZY_UPLOAD_OFF = 1

function Get-LazyUploadRealPros {
    $cmd = Get-Command pros -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($cmd) { return $cmd.Source }
    return $null
}

function Write-LazyUpload([string]$Message, [string]$Color = 'Cyan') {
    Write-Host "[Lazy Upload] $Message" -ForegroundColor $Color
}

# Runs `pros upload` until it succeeds. Sets $global:LazyUploadOk.
# Called as a plain statement, never captured, so pros keeps writing straight
# to the console and its progress bar and colors still show.
function Invoke-LazyUploadRetry([string]$RealPros, [object[]]$UploadArgs) {
    $global:LazyUploadOk = $false
    $attempt = 0
    # True only while pros.exe runs. Ctrl+C then reaches pros too, and it
    # prints a Python traceback, so the finally block explains it.
    $prosRunning = $false
    try {
        while ($true) {
            $attempt++
            if ($attempt -gt 1) { Write-LazyUpload "Upload attempt $attempt..." }
            $prosRunning = $true
            & $RealPros upload @UploadArgs
            $prosRunning = $false
            if ($LASTEXITCODE -eq 0) {
                $global:LazyUploadOk = $true
                if ($attempt -eq 1) {
                    Write-LazyUpload 'Upload succeeded.' 'Green'
                } else {
                    Write-LazyUpload "Upload succeeded after $attempt attempts." 'Green'
                }
                try { [Console]::Beep(880, 120); [Console]::Beep(1320, 180) } catch { }
                return
            }
            if ($attempt -eq 1) {
                # The first failure retries right away.
                Write-LazyUpload 'Upload failed - retrying now. (Ctrl+C to stop)' 'Yellow'
            } else {
                # A retry that also failed waits 2 seconds.
                Write-LazyUpload "Upload failed again (attempt $attempt) - retrying in 2s. (Ctrl+C to stop)" 'Yellow'
                Start-Sleep -Seconds 2
            }
        }
    } finally {
        if (-not $global:LazyUploadOk) {
            Write-LazyUpload "Stopped after $attempt attempt(s). Nothing was uploaded." 'Red'
            if ($prosRunning) {
                Write-LazyUpload "Don't worry: the Python error above is just pros reacting to Ctrl+C. Nothing is broken." 'Magenta'
            }
        }
    }
}

function pros {
    $real = Get-LazyUploadRealPros
    if (-not $real) {
        Write-LazyUpload "Can't find the real PROS CLI (pros.exe). Open a PROS terminal or check that PROS is installed." 'Red'
        return
    }

    if ($env:LAZY_UPLOAD_OFF -or $args.Count -eq 0) {
        & $real @args
        return
    }

    $sub  = [string]$args[0]
    $rest = @($args | Select-Object -Skip 1)

    if ($sub -in @('u', 'upload')) {
        Invoke-LazyUploadRetry $real $rest
        return
    }

    if ($sub -in @('mu', 'make-upload', 'mut', 'make-upload-terminal')) {
        # pros mu sends -m/--make values to make; every other option goes to upload.
        $makeArgs = @(); $uploadArgs = @()
        for ($i = 0; $i -lt $rest.Count; $i++) {
            $a = [string]$rest[$i]
            if ($a -in @('-m', '--make') -and $i + 1 -lt $rest.Count) {
                $makeArgs += $rest[$i + 1]; $i++
            } elseif ($a -like '--make=*') {
                $makeArgs += $a.Substring(7)
            } else {
                $uploadArgs += $rest[$i]
            }
        }

        & $real make @makeArgs
        if ($LASTEXITCODE -ne 0) {
            Write-LazyUpload 'Build failed - NOT uploading. Fix the errors above, then run it again.' 'Red'
            return
        }
        Write-LazyUpload 'Build OK - uploading...' 'Green'

        Invoke-LazyUploadRetry $real $uploadArgs
        if ($global:LazyUploadOk -and $sub -in @('mut', 'make-upload-terminal')) {
            & $real terminal
        }
        return
    }

    & $real @args
}
