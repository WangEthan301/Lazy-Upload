# Lazy Upload

Your cable wiggled and the upload failed? With Lazy Upload, it just tries again.

## For teammates
1. Download, then Double-click **`Install-LazyUpload.cmd`**. If Windows shows "Windows protected your PC", click **More info → Run anyway**.
2. Close and reopen your PROS terminal.
3. Type `pros u` or `pros mu` like always.

- When an upload fails, it retries right away. If that retry also fails, it waits 2 s before each further try, and keeps going until the upload works.
- `pros mu` builds first. **If the build fails, nothing gets uploaded.** Fix the error and run it again.
- **Ctrl+C** stops it. If pros was in the middle of an attempt, pros prints a long Python error first. That's normal and harmless.
- To turn it off in one terminal: `$env:LAZY_UPLOAD_OFF = 1`. To remove it: download, then double-click `Uninstall-LazyUpload.cmd`.
