# Watches (never moves) the mouse while a game window runs: where it is, whether Windows holds it inside a box (ClipCursor), and which
# window is in front. For "my mouse left the game" (Alan 2026-12-21).  powershell -File tools/mouse_watch.ps1 [seconds] [out.csv]
# Records positions and program names only: no keys, no window titles.
param([int]$Seconds = 60, [string]$Out = "")
Add-Type @"
using System; using System.Runtime.InteropServices;
public class MW { public struct P { public int X, Y; } public struct R { public int L, T, Ri, B; }
[StructLayout(LayoutKind.Sequential)] public struct CI { public int cb, flags; public IntPtr cur; public P at; }
[DllImport("user32.dll")] public static extern bool GetCursorPos(out P p); [DllImport("user32.dll")] public static extern bool GetClipCursor(out R r);
[DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow(); [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
[DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r); [DllImport("user32.dll")] public static extern bool GetCursorInfo(ref CI c); [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
[DllImport("user32.dll")] public static extern short GetAsyncKeyState(int k); }
"@
[void][MW]::SetProcessDPIAware(); $names = @{}; $rows = New-Object System.Collections.Generic.List[string]; $rows.Add("ms,x,y,shown,clip,front,win,inside,button")
$sw = [Diagnostics.Stopwatch]::StartNew(); $last = ""
while ($sw.Elapsed.TotalSeconds -lt $Seconds) {
  $p = New-Object MW+P; $c = New-Object MW+R; $w = New-Object MW+R; $id = [uint32]0; $ci = New-Object MW+CI; $ci.cb = [Runtime.InteropServices.Marshal]::SizeOf($ci)
  [void][MW]::GetCursorPos([ref]$p); [void][MW]::GetClipCursor([ref]$c); [void][MW]::GetCursorInfo([ref]$ci); $h = [MW]::GetForegroundWindow(); [void][MW]::GetWindowThreadProcessId($h, [ref]$id); [void][MW]::GetWindowRect($h, [ref]$w)
  if (-not $names.ContainsKey($id)) { $names[$id] = try { (Get-Process -Id $id -ErrorAction Stop).ProcessName } catch { "?" } }
  $in = $p.X -ge $w.L -and $p.X -lt $w.Ri -and $p.Y -ge $w.T -and $p.Y -lt $w.B
  $b = ([MW]::GetAsyncKeyState(1) -band 0x8000) -ne 0 -or ([MW]::GetAsyncKeyState(2) -band 0x8000) -ne 0
  $row = "$($p.X),$($p.Y),$($ci.flags),$($c.L):$($c.T):$($c.Ri):$($c.B),$($names[$id]),$($w.L):$($w.T):$($w.Ri):$($w.B),$in,$b"
  if ($row -ne $last) { $rows.Add("$([int]$sw.ElapsedMilliseconds),$row"); $last = $row }
  Start-Sleep -Milliseconds 8
}
if ($Out) { [IO.File]::WriteAllLines($Out, $rows) } else { $rows }
