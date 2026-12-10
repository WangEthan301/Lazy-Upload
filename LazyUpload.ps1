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
