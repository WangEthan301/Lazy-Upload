# Re-embeds LazyUpload.ps1 into Install-LazyUpload.cmd (after the payload marker)
# and converts both .cmd files to CRLF. Run this after editing LazyUpload.ps1:
#   powershell -ExecutionPolicy Bypass -File build.ps1
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$installer = Join-Path $root 'Install-LazyUpload.cmd'
$mark = '#__PAYLO' + 'AD__'

$text = [IO.File]::ReadAllText($installer)
$i = $text.IndexOf($mark)
if ($i -lt 0) { throw "Payload marker not found in $installer" }

$payload = [IO.File]::ReadAllText((Join-Path $root 'LazyUpload.ps1'))
if ($payload.Contains($mark)) { throw 'LazyUpload.ps1 must not contain the payload marker.' }
if ($payload -match '[^\x00-\x7F]') { throw 'LazyUpload.ps1 must be plain ASCII.' }

$out = $text.Substring(0, $i) + $mark + "`n" + $payload
foreach ($f in @($installer, (Join-Path $root 'Uninstall-LazyUpload.cmd'))) {
    $c = if ($f -eq $installer) { $out } else { [IO.File]::ReadAllText($f) }
    $c = ($c -replace "`r`n", "`n") -replace "`n", "`r`n"   # cmd.exe wants CRLF
    [IO.File]::WriteAllText($f, $c, (New-Object Text.ASCIIEncoding))
}
Write-Host "Built $installer"
