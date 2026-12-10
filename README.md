# Lazy Upload

Your V5 cable wiggled and the upload failed? With Lazy Upload, it just tries again.

## For teammates
1. Double-click **`Install-LazyUpload.cmd`**. If Windows shows "Windows protected your PC", click **More info → Run anyway**.
2. Close and reopen your PROS terminal.
3. Type `pros u` or `pros mu` like always.

- When an upload fails, it retries right away. If that retry also fails, it waits 2 s before each further try, and keeps going until the upload works.
- `pros mu` builds first. **If the build fails, nothing gets uploaded.** Fix the error and run it again.
- **Ctrl+C** stops it. If pros was in the middle of an attempt, pros prints a long Python error first. That's normal and harmless.
- To turn it off in one terminal: `$env:LAZY_UPLOAD_OFF = 1`. To remove it: double-click `Uninstall-LazyUpload.cmd`.
- It only works in **PowerShell** terminals, which is the VS Code default on Windows. A cmd.exe terminal won't use it.

## For maintainers
- The source is `LazyUpload.ps1`. After editing it, run `powershell -ExecutionPolicy Bypass -File build.ps1`. That re-embeds the script into `Install-LazyUpload.cmd`. Send teammates the new .cmd. Running it again updates their copy in place.
- The installer writes `%USERPROFILE%\LazyUpload\LazyUpload.ps1` and adds one guarded line to the PowerShell 5.1 profile, and to the PowerShell 7 profile if present. If scripts are blocked, it sets the per-user execution policy to RemoteSigned.
- How it works: it defines a `pros` function that shadows `pros.exe`. `u`/`upload`, `mu`/`make-upload` and `mut` get the retry logic. Every other subcommand passes straight through.
- Any non-zero exit from `pros upload` counts as a failure and is retried. That includes "no V5 found", so you can run `pros u` and then plug in. It also includes a mistyped option, so press Ctrl+C if you see the same usage error repeating.
