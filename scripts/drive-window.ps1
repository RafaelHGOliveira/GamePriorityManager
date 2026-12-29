# Drives the real GPM window without taking the focus: PostMessage for input, PrintWindow for shots.
# Dot-source it, then for example:
#   . ./scripts/drive-window.ps1
#   Open-App <exe>; Save-Shot <png>; Send-Click 1040 30; Send-Key 0x0D; Close-App
# Coordinates are pixels inside the window. The exe keeps its games.json next to itself, so give it a
# folder of its own. Posted mouse moves do not bring up the hover texts.
Add-Type -AssemblyName System.Drawing
Add-Type @'
using System; using System.Runtime.InteropServices;
public static class GpmWindow {
 [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r);
 [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr dc, uint f);
 [DllImport("user32.dll")] public static extern IntPtr PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
 [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
 public struct R { public int L, T, Rt, B; } }
'@
[void][GpmWindow]::SetProcessDPIAware()

function Open-App([string]$Exe) {
    $script:app = Start-Process $Exe -PassThru
    $clock = [Diagnostics.Stopwatch]::StartNew()
    while ($app.MainWindowHandle -eq [IntPtr]::Zero -and $clock.Elapsed.TotalSeconds -lt 10) { Start-Sleep -Milliseconds 20; $app.Refresh() }
    $script:window = $app.MainWindowHandle
    if ($window -eq [IntPtr]::Zero) { Stop-Process $app.Id -ErrorAction SilentlyContinue; throw "$Exe opened no window in 10 s" }
    "window after $($clock.ElapsedMilliseconds) ms"
}

function Save-Shot([string]$Png) {
    $r = New-Object GpmWindow+R
    [void][GpmWindow]::GetWindowRect($window, [ref]$r)
    $image = New-Object Drawing.Bitmap ($r.Rt - $r.L), ($r.B - $r.T)
    $g = [Drawing.Graphics]::FromImage($image)
    $dc = $g.GetHdc()
    [void][GpmWindow]::PrintWindow($window, $dc, 2)
    $g.ReleaseHdc($dc)
    $image.Save($ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Png))
    $g.Dispose(); $image.Dispose()
}

function Send-Click([int]$X, [int]$Y) {
    $at = [IntPtr](($Y -shl 16) -bor $X)
    [void][GpmWindow]::PostMessageW($window, 0x200, 0, $at); Start-Sleep -Milliseconds 80
    [void][GpmWindow]::PostMessageW($window, 0x201, 1, $at); Start-Sleep -Milliseconds 60
    [void][GpmWindow]::PostMessageW($window, 0x202, 0, $at); Start-Sleep -Milliseconds 150
}

# A virtual-key code: Tab 9, Enter 0x0D, Escape 0x1B, Up 0x26, Down 0x28.
function Send-Key([int]$Key) {
    [void][GpmWindow]::PostMessageW($window, 0x100, $Key, 1)
    [void][GpmWindow]::PostMessageW($window, 0x101, $Key, 0xC0000001)
    Start-Sleep -Milliseconds 60
}

function Close-App {
    $clock = [Diagnostics.Stopwatch]::StartNew()
    [void]$app.CloseMainWindow()
    if ($app.WaitForExit(5000)) { "closed in $($clock.ElapsedMilliseconds) ms, code $($app.ExitCode)" }
    else { Stop-Process $app.Id; 'did not close in 5 s: stopped' }
}
