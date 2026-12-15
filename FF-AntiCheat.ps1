<#
=====================================================================
 FF-AntiCheat.ps1  (v3.2 - OFFLINE / AUTO-START WATCHDOG + POST-MATCH AUDIT)
 For: BlueStacks / MSI App Player Free Fire tournaments
 Run: Elevated, 64-bit Windows PowerShell (console, not ISE)

 [OFFLINE MODE] Zero data leaves your PC. All results are displayed
 locally for live moderator review.

 FLOW
   1. Pre-match scan   -> result is printed on screen (moderators read it
                          on the screen share).
   2. Watchdog starts AUTOMATICALLY right below the pre-match result
      (no ENTER needed). MatchStartTime is set at that moment.
   3. Minimize this window and play. The watchdog keeps scanning and
      records everything in an in-memory timeline.
   4. After the match: restore this window, press 'Q'.
      -> POST-MATCH AUDIT REPORT is displayed for moderators
         (pre-match score + findings, mid-match timeline, same SESSION code).

 v3.2 CHANGES (false-positive fixes from clean Windows 11 testing)
   - $BamIgnoreRegex now ignores VC_redist, WiX/Burn extractors, Python
     installers and MSI Center temp extractors.
   - Windows Store / UWP apps under C:\Program Files\WindowsApps\ are no
     longer reported as "unsigned" (package-signed, not file-signed).
   - "HD-Player.exe is not running yet" is now [INFO - CYAN], not a warning.

 WHAT THIS SCRIPT READS (and nothing else):
   - Windows Event Log: only IDs 1102 / 104 (log-cleared markers)
   - C:\Windows\Prefetch: file names/dates only (never contents)
   - BAM registry key: paths + timestamps of recently run .exe files
   - fsutil USN journal metadata
   - BlueStacks bluestacks.conf (only root / ADB flags are examined)
   - BlueStacks UserScripts folder: file NAMES only
   - Running process list, file signatures, window styles, handle table
   - Installed Store package locations (Get-AppxPackage, paths only)

 WHAT IT NEVER TOUCHES:
   - Documents, browser data, passwords, photos, chats, personal files
   - Nothing is installed. No script output is written to disk.
   - No HTTP requests, no webhooks, no network code of any kind.

 MODERATOR TIP: Note the SESSION code shown during the pre-match scan.
 The POST-MATCH report must show the SAME code. A different code means
 the script was closed and restarted during the match.
=====================================================================
#>

# ---------------------------------------------------------------
# CONFIGURATION  (organizers edit this section)
# ---------------------------------------------------------------
$WatchdogSeconds     = 10     # Mid-match scan interval
$BamLookbackHrs      = 48     # How far back to examine BAM entries
$PrefetchMinAgeMin   = 15     # Oldest prefetch file must be older than this
$MaskUserNames       = $true  # Show C:\Users\<user>\... instead of the real Windows user name

# Scan Integrity Check
$ScanTolerance       = 0.80   # Completed scans must be >= 80% of expected scans
$StallThresholdSec   = 30     # A gap longer than this between loop ticks = frozen/suspended

# Timeline verbosity: $true also logs every new SIGNED program launch as INFO (can be noisy)
$LogAllNewProcesses  = $false

# Unsigned files under these path prefixes are tolerated (e.g. a tournament tool, portable ShareX).
$UnsignedAllowList = @()

# Windows Store / UWP apps (C:\Program Files\WindowsApps\...) are signed at the PACKAGE level
# (AppxSignature), not per file, so Get-AuthenticodeSignature reports them as NotSigned.
#   $TrustWindowsApps             : $true = treat executables under WindowsApps as signed.
#   $WindowsAppsRequireRegistered : $true = the executable must ALSO sit inside the install folder
#                                   of a package registered with Windows (Get-AppxPackage). This stops
#                                   a loose .exe dropped into WindowsApps from being trusted.
#                                   If the package list cannot be read, the folder prefix alone is used.
$TrustWindowsApps             = $true
$WindowsAppsRequireRegistered = $true

# Deleted BAM entries matching any of these patterns are ignored (self-deleting installers/updaters).
$BamIgnorePatterns = @(
    # Generic updaters / installers
    'MicrosoftEdgeUpdate', 'GoogleUpdate', 'Update\.exe', 'squirrel', 'setup', 'install', 'unins',
    'chrome_installer', 'OneDriveSetup', 'dismhost', 'MpCmdRun',
    # Visual C++ redistributable bootstrappers
    'VC_redist\.(x86|x64)\.exe',
    # WiX Burn standard bootstrapper application
    'wixstdba\.exe',
    # Python installers (python-3.12.1.exe / python-3.12.1-amd64.exe)
    'python-\d+\.\d+\.\d+(-amd64)?\.exe',
    # MSI Center (self-updating Store app / extractor)
    'MSI Center\.exe',
    'AppData\\Local\\Packages\\9426MICRO-STARINTERNATIONAL',
    # WiX / Burn temp extractor folders: \{GUID}\.cr\  \{GUID}\.be\  \{GUID}\.ba\
    '\\\{[0-9A-Fa-f-]{36}\}\\\.(cr|be|ba)\\'
)
$BamIgnoreRegex = '(?i)(' + ($BamIgnorePatterns -join '|') + ')'

# Processes allowed to hold memory handles to HD-Player.exe.
#  - System / emulator helpers:
$TrustedSystemRegex   = '^(csrss|lsass|System|services|wininit|winlogon|smss|MsMpEng|svchost|WerFault|dwm|HD-.*|BlueStacks.*|BstkSVC|vmmem.*)$'
#  - Screen-share / recording / overlay software (Discord, OBS, NVIDIA, ShareX, Bandicam):
$TrustedRecorderRegex = '^(Discord|obs64|obs32|NVIDIA.*|nvcontainer|ShareX|bdcam)$'
# NOTE: a name match alone is NOT enough (a cheat can be renamed 'obs64.exe').
#       The name is honored only if the file is validly signed or is listed in
#       $UnsignedAllowList. See Test-TrustedHandleOwner.

# ---------------------------------------------------------------
# SCORING WEIGHTS
# ---------------------------------------------------------------
$W = @{
    EventLogCleared   = 60
    PrefetchEmpty     = 50
    PrefetchDisabled  = 20
    PrefetchFresh     = 40
    BamDeletedFirst   = 60
    BamDeletedExtra   = 10   # each additional (total capped at 80)
    UsnInactive       = 35
    UsnRecent         = 30
    BsRoot            = 60
    BsAdb             = 35
    VmHandle          = 70
    UnsignedProc      = 8    # each, capped at 25
    AutoHotkey        = 25
    MacroJson         = 25
    OverlayUnsigned   = 25
}

# ---------------------------------------------------------------
# 0. ENVIRONMENT CHECKS
# ---------------------------------------------------------------
$ErrorActionPreference = 'Continue'

$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "[X] Administrator rights required. Right-click PowerShell > 'Run as administrator' and run again." -ForegroundColor Red
    return
}
if (-not [Environment]::Is64BitProcess) {
    Write-Host "[X] Please use 64-bit Windows PowerShell (not 'x86')." -ForegroundColor Red
    return
}
if ($Host.Name -ne 'ConsoleHost') {
    Write-Host "[X] Please run this in a normal PowerShell console window (not ISE / VS Code terminal)." -ForegroundColor Red
    return
}

$script:ScriptStartTime = Get-Date

Clear-Host
Write-Host ('=' * 80) -ForegroundColor Green
Write-Host " [OFFLINE MODE] Zero data leaves your PC. All results are displayed locally for live moderator review." -ForegroundColor Green
Write-Host ('=' * 80) -ForegroundColor Green
Write-Host ""

# ---------------------------------------------------------------
# 1. NATIVE HELPERS (embedded C#, fully visible, no network code)
#    If you edit this block, close and reopen PowerShell before re-running.
# ---------------------------------------------------------------
if (-not ('AcNative' -as [type])) {
Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Text;

public static class AcNative
{
    [DllImport("ntdll.dll")]
    static extern int NtQuerySystemInformation(int cls, IntPtr buf, int len, out int ret);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern IntPtr OpenProcess(uint access, bool inherit, int pid);
    [DllImport("kernel32.dll")]
    static extern bool CloseHandle(IntPtr h);
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)]
    static extern uint QueryDosDevice(string dev, StringBuilder buf, int max);

    delegate bool EnumProc(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc p, IntPtr l);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll", EntryPoint = "GetWindowLongPtrW")]
    static extern IntPtr GetWindowLongPtr(IntPtr h, int idx);

    // ------------------------------------------------------------
    // QUICKEDIT PROTECTION
    // In a classic console window, clicking inside it enters "Select" mode and
    // PAUSES the script until a key is pressed. Clearing ENABLE_QUICK_EDIT_MODE
    // (0x0040) and setting ENABLE_EXTENDED_FLAGS (0x0080) prevents that.
    // The original console mode is saved so it can be restored at the end.
    // ------------------------------------------------------------
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern IntPtr GetStdHandle(int nStdHandle);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool GetConsoleMode(IntPtr h, out uint mode);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool SetConsoleMode(IntPtr h, uint mode);

    static uint _origMode;
    static bool _haveOrig;

    public static bool DisableQuickEdit()
    {
        IntPtr h = GetStdHandle(-10);                       // STD_INPUT_HANDLE
        if (h == IntPtr.Zero || h == new IntPtr(-1)) return false;
        uint mode;
        if (!GetConsoleMode(h, out mode)) return false;
        if (!_haveOrig) { _origMode = mode; _haveOrig = true; }
        const uint ENABLE_QUICK_EDIT_MODE = 0x0040, ENABLE_EXTENDED_FLAGS = 0x0080;
        mode = (mode & ~ENABLE_QUICK_EDIT_MODE) | ENABLE_EXTENDED_FLAGS;
        return SetConsoleMode(h, mode);
    }

    public static bool IsQuickEditEnabled()
    {
        IntPtr h = GetStdHandle(-10);
        uint mode;
        if (h == IntPtr.Zero || h == new IntPtr(-1) || !GetConsoleMode(h, out mode)) return false;
        return (mode & 0x0040) != 0;
    }

    public static bool RestoreConsoleMode()
    {
        if (!_haveOrig) return false;
        IntPtr h = GetStdHandle(-10);
        if (h == IntPtr.Zero || h == new IntPtr(-1)) return false;
        return SetConsoleMode(h, _origMode);
    }

    // Maps "C:" -> "\Device\HarddiskVolume3" (used to decode BAM paths)
    public static string DosDevice(string drive)
    {
        var sb = new StringBuilder(512);
        return QueryDosDevice(drive, sb, sb.Capacity) > 0 ? sb.ToString() : null;
    }

    // Returns PIDs (other than us / the target) that hold a handle to targetPid
    // with PROCESS_VM_READ (0x10) or PROCESS_VM_WRITE (0x20).
    // Technique: open the target once, find OUR handle in the system handle table
    // to learn the kernel object address, then list every other handle that
    // points to the same object.
    public static int[] FindVmHandleOwners(int targetPid)
    {
        var owners = new HashSet<int>();
        IntPtr mine = OpenProcess(0x1000 /*QUERY_LIMITED*/, false, targetPid);
        if (mine == IntPtr.Zero) return new int[0];
        int ourPid = System.Diagnostics.Process.GetCurrentProcess().Id;
        int size = 0x200000;
        IntPtr buf = Marshal.AllocHGlobal(size);
        try
        {
            int ret, st;
            // 64 = SystemExtendedHandleInformation, 0xC0000004 = length mismatch
            while ((st = NtQuerySystemInformation(64, buf, size, out ret)) == unchecked((int)0xC0000004))
            {
                Marshal.FreeHGlobal(buf);
                size = Math.Max(size * 2, ret + 0x10000);
                buf = Marshal.AllocHGlobal(size);
            }
            if (st != 0) return new int[0];

            long count = Marshal.ReadIntPtr(buf).ToInt64();
            const int header = 16, entry = 40; // x64 layout
            IntPtr obj = IntPtr.Zero;

            for (long i = 0; i < count; i++)
            {
                int b = header + (int)(i * entry);
                int pid = (int)Marshal.ReadIntPtr(buf, b + 8).ToInt64();
                IntPtr hv = Marshal.ReadIntPtr(buf, b + 16);
                if (pid == ourPid && hv == mine) { obj = Marshal.ReadIntPtr(buf, b); break; }
            }
            if (obj == IntPtr.Zero) return new int[0];

            for (long i = 0; i < count; i++)
            {
                int b = header + (int)(i * entry);
                if (Marshal.ReadIntPtr(buf, b) != obj) continue;
                int pid = (int)Marshal.ReadIntPtr(buf, b + 8).ToInt64();
                uint access = (uint)Marshal.ReadInt32(buf, b + 24);
                if (pid != ourPid && pid != targetPid && (access & 0x30) != 0) owners.Add(pid);
            }
        }
        finally { Marshal.FreeHGlobal(buf); CloseHandle(mine); }
        var res = new int[owners.Count]; owners.CopyTo(res); return res;
    }

    // Returns PIDs owning visible, topmost, layered, click-through windows
    // (typical of external ESP / overlay panels).
    public static int[] FindClickThroughOverlays()
    {
        var pids = new HashSet<int>();
        EnumWindows(delegate (IntPtr h, IntPtr l)
        {
            if (!IsWindowVisible(h)) return true;
            long ex = GetWindowLongPtr(h, -20).ToInt64();
            const long TOPMOST = 0x8, TRANSPARENT = 0x20, LAYERED = 0x80000;
            if ((ex & TOPMOST) != 0 && (ex & LAYERED) != 0 && (ex & TRANSPARENT) != 0)
            {
                uint pid; GetWindowThreadProcessId(h, out pid); pids.Add((int)pid);
            }
            return true;
        }, IntPtr.Zero);
        var res = new int[pids.Count]; pids.CopyTo(res); return res;
    }
}
'@
}

# Disable QuickEdit right away so an accidental click can never freeze the watchdog.
[void][AcNative]::DisableQuickEdit()
if ([AcNative]::IsQuickEditEnabled()) {
    Write-Host "[!] Could not disable QuickEdit. Do NOT click inside this window during the match." -ForegroundColor Yellow
} else {
    Write-Host "[+] QuickEdit disabled: clicking inside this window will not pause the script." -ForegroundColor Green
}
Write-Host ""

# ---------------------------------------------------------------
# 2. STATE, TIMELINE + UTILITY FUNCTIONS
# ---------------------------------------------------------------
$script:Findings              = New-Object System.Collections.ArrayList
$script:SigCache              = @{}
$script:AlertCount            = 0
$script:TimelineLog           = New-Object System.Collections.ArrayList
$script:MatchStartTime        = $null
$script:MatchEndTime          = $null
$script:TotalWatchdogScans    = 0
$script:HdPlayerInterruptions = 0
$script:StallEvents           = 0
$script:StallSeconds          = 0
$script:HdPids                = @()
$script:HdEverSeen            = $false
$script:HdState               = 'WAITING'
$script:LastTick              = Get-Date

# Windows Store (UWP) package state - loaded lazily on first WindowsApps path
$script:WindowsAppsRoot = ((Join-Path $env:ProgramFiles 'WindowsApps').TrimEnd('\')) + '\'
$script:AppxRoots       = $null
$script:AppxLoaded      = $false

function Get-Now { (Get-Date).ToString('yyyy-MM-dd hh:mm:ss tt') }

function Format-Span([TimeSpan]$ts) {
    return ('{0:00}:{1:00}:{2:00}' -f [int][Math]::Floor($ts.TotalHours), $ts.Minutes, $ts.Seconds)
}

# Records one chronological event. Level: INFO | WARNING | CRITICAL
function Add-Timeline([string]$Level, [string]$Category, [string]$Message) {
    [void]$script:TimelineLog.Add([pscustomobject]@{
        Time = (Get-Date); Level = $Level; Category = $Category; Message = $Message })
}

# Masks the Windows user name in paths (set $MaskUserNames = $false to show it).
function Hide-User([string]$Path) {
    if (-not $Path -or -not $MaskUserNames) { return $Path }
    return ($Path -replace '(?i)^([A-Z]:\\Users\\)[^\\]+', '${1}<user>')
}

# -Level is optional: leave empty to derive CRITICAL/WARNING from the points,
# or pass 'INFO' for a purely informational note that does not count as a problem.
function Add-Finding([string]$Category, [string]$Detail, [int]$Points, [string[]]$Items = @(), [string]$Level = '') {
    [void]$script:Findings.Add([pscustomobject]@{ Category = $Category; Detail = $Detail; Points = $Points; Items = $Items; Level = $Level })
}

# Windows Store / UWP executables are package-signed, not file-signed.
# Returns $true when the path is inside C:\Program Files\WindowsApps\ (and, if enabled,
# inside the install folder of a package that is actually registered with Windows).
function Test-WindowsAppsPath([string]$Path) {
    if (-not $Path) { return $false }
    if (-not $Path.StartsWith($script:WindowsAppsRoot, [StringComparison]::OrdinalIgnoreCase)) { return $false }
    if (-not $WindowsAppsRequireRegistered) { return $true }

    if (-not $script:AppxLoaded) {
        $script:AppxLoaded = $true
        try {
            $roots = @(Get-AppxPackage -AllUsers -ErrorAction Stop |
                       Where-Object { $_.InstallLocation } |
                       ForEach-Object { $_.InstallLocation.TrimEnd('\') + '\' })
            if ($roots.Count -gt 0) { $script:AppxRoots = $roots }
        } catch { }
    }
    # Package list unavailable -> fall back to the protected-folder prefix alone.
    if (-not $script:AppxRoots) { return $true }

    foreach ($r in $script:AppxRoots) {
        if ($Path.StartsWith($r, [StringComparison]::OrdinalIgnoreCase)) { return $true }
    }
    return $false
}

# Returns $true when the file is NOT validly signed. Cached per path.
function Test-Unsigned([string]$Path) {
    if (-not $Path -or -not (Test-Path -LiteralPath $Path)) { return $false }
    if ($script:SigCache.ContainsKey($Path)) { return $script:SigCache[$Path] }
    $bad = $true
    if ($TrustWindowsApps -and (Test-WindowsAppsPath $Path)) {
        $bad = $false    # Store / UWP package (e.g. Microsoft.StartExperiencesApp, WidgetsPlatformRuntime)
    } else {
        try { $bad = ((Get-AuthenticodeSignature -LiteralPath $Path -ErrorAction Stop).Status -ne 'Valid') } catch { $bad = $true }
    }
    foreach ($allowed in $UnsignedAllowList) { if ($Path -like "$allowed*") { $bad = $false } }
    $script:SigCache[$Path] = $bad
    return $bad
}

# High-contrast badge: [CRITICAL - RED] / [WARNING - YELLOW] / [INFO - CYAN] / [CLEAN - GREEN]
function Write-Badge([string]$Level, [string]$Text, [string[]]$Items = @()) {
    switch ($Level) {
        'CRITICAL' { $tag = '[CRITICAL - RED]';   $bg = 'Red';    $fg = 'White'; $tc = 'Red' }
        'WARNING'  { $tag = '[WARNING - YELLOW]'; $bg = 'Yellow'; $fg = 'Black'; $tc = 'Yellow' }
        'INFO'     { $tag = '[INFO - CYAN]';      $bg = 'Cyan';   $fg = 'Black'; $tc = 'Cyan' }
        default    { $tag = '[CLEAN - GREEN]';    $bg = 'Green';  $fg = 'Black'; $tc = 'Green' }
    }
    Write-Host " $tag " -NoNewline -ForegroundColor $fg -BackgroundColor $bg
    Write-Host " $Text" -ForegroundColor $tc
    foreach ($i in ($Items | Select-Object -First 10)) { Write-Host "      - $i" -ForegroundColor $tc }
    if ($Items.Count -gt 10) { Write-Host "      ... and $($Items.Count - 10) more" -ForegroundColor $tc }
}

# One timeline row: time + colored badge + category + message.
function Write-TimelineLine($e) {
    switch ($e.Level) {
        'CRITICAL' { $tag = '[CRITICAL - RED]';   $bg = 'Red';    $fg = 'White'; $tc = 'Red' }
        'WARNING'  { $tag = '[WARNING - YELLOW]'; $bg = 'Yellow'; $fg = 'Black'; $tc = 'Yellow' }
        default    { $tag = '[INFO]';             $bg = 'DarkGray'; $fg = 'White'; $tc = 'Gray' }
    }
    Write-Host (' ' + $e.Time.ToString('hh:mm:ss tt') + ' ') -NoNewline -ForegroundColor White
    Write-Host " $tag " -NoNewline -ForegroundColor $fg -BackgroundColor $bg
    Write-Host (' {0}: {1}' -f $e.Category, $e.Message) -ForegroundColor $tc
}

function Get-Level([int]$Points) { if ($Points -ge 50) { 'CRITICAL' } else { 'WARNING' } }

# Anti-spoof live header: exact local time (with seconds), IGN, team, HWID, session code.
function Show-Header([string]$Title) {
    $bar = '=' * 80
    Write-Host ''
    Write-Host $bar -ForegroundColor Cyan
    Write-Host "  FF-ANTICHEAT  |  $Title" -ForegroundColor White
    Write-Host $bar -ForegroundColor Cyan
    Write-Host "  LOCAL TIME : $(Get-Now)" -ForegroundColor Yellow
    Write-Host "  PLAYER IGN : $ign" -ForegroundColor White
    Write-Host "  TEAM       : $team" -ForegroundColor White
    Write-Host "  HWID (SHA) : $hwid" -ForegroundColor White
    Write-Host "  >>> SESSION: #$sessionCode <<<" -ForegroundColor Black -BackgroundColor Yellow
    Write-Host $bar -ForegroundColor Cyan
    Write-Host ''
}

function Write-Section([string]$Title) {
    Write-Host ''
    Write-Host (' ' + $Title) -ForegroundColor Cyan
    Write-Host (' ' + ('-' * 78)) -ForegroundColor DarkCyan
}

# Massive red alert block (word-wrapped so long paths/hashes stay readable).
function Write-AlertBlock([string[]]$Rows) {
    $w = 78; $inner = $w - 6
    $bar = '#' * $w
    Write-Host ''
    1..2 | ForEach-Object { Write-Host $bar -ForegroundColor White -BackgroundColor Red }
    $first = $true
    foreach ($r in $Rows) {
        if ($null -eq $r) { $r = '' }
        $chunks = @()
        if ($r.Length -eq 0) { $chunks = @('') }
        else { for ($i = 0; $i -lt $r.Length; $i += $inner) { $chunks += $r.Substring($i, [Math]::Min($inner, $r.Length - $i)) } }
        foreach ($c in $chunks) {
            $fg = if ($first) { 'Yellow' } else { 'White' }
            Write-Host (('##  ' + $c).PadRight($w - 2) + '##') -ForegroundColor $fg -BackgroundColor Red
        }
        $first = $false
    }
    1..2 | ForEach-Object { Write-Host $bar -ForegroundColor White -BackgroundColor Red }
    Write-Host ''
}

function Invoke-AlertBeep {
    for ($n = 0; $n -lt 3; $n++) {
        try { [console]::beep(1000, 500) } catch { }
    }
}

# Hashes the suspect immediately (before a self-deleting cleaner can remove it),
# records it in the timeline and shows the alert. Nothing is sent anywhere.
function Invoke-CheatAlert($S, [string]$Reason, [string]$Category) {
    $script:AlertCount++
    $hash = 'UNREADABLE'
    if ($S.Path) { try { $hash = (Get-FileHash -LiteralPath $S.Path -Algorithm SHA256 -ErrorAction Stop).Hash } catch { } }
    $stamp = Get-Now
    $pathShown = Hide-User $S.Path
    Add-Timeline 'CRITICAL' $Category "$Reason | $($S.Name) (PID $($S.ProcId)) | $pathShown | SHA-256 $hash"
    Write-AlertBlock @(
        '!!!  CHEAT ACTIVITY DETECTED MID-MATCH  !!!',
        '',
        "REASON  : $Reason",
        "TIME    : $stamp",
        "SESSION : #$sessionCode    PLAYER: $ign ($team)",
        "PROCESS : $($S.Name) (PID $($S.ProcId))",
        "PATH    : $pathShown",
        "SHA-256 : $hash",
        "DETAIL  : $($S.Detail)")
    Invoke-AlertBeep
}

# ---------------------------------------------------------------
# 3. REUSABLE DETECTION FUNCTIONS (pre-match AND every watchdog cycle)
# ---------------------------------------------------------------

# Decides whether a process holding a handle to HD-Player.exe is legitimate.
#   - System/emulator helpers and screen-share/recording apps are trusted by NAME,
#     but ONLY if the file is validly signed (renamed cheats are not trusted).
#   - Protected system processes whose path cannot be read are trusted by name.
function Test-TrustedHandleOwner($Proc, [string]$Path) {
    $name = $Proc.ProcessName
    $nameMatches = ($name -match $TrustedSystemRegex) -or ($name -match $TrustedRecorderRegex)
    if (-not $nameMatches) { return $false }
    if ($Path) { return (-not (Test-Unsigned $Path)) }
    return ($name -match $TrustedSystemRegex)
}

function Get-HandleSuspects {
    $out = @()
    foreach ($h in @(Get-Process -Name 'HD-Player' -ErrorAction SilentlyContinue)) {
        foreach ($ownerPid in [AcNative]::FindVmHandleOwners($h.Id)) {
            $op = Get-Process -Id $ownerPid -ErrorAction SilentlyContinue
            if (-not $op) { continue }
            $opPath = $null; try { $opPath = $op.Path } catch { }
            if (Test-TrustedHandleOwner $op $opPath) { continue }
            $start = 0; try { $start = $op.StartTime.Ticks } catch { }
            $out += [pscustomobject]@{
                Key    = "handle:$($op.ProcessName):$($op.Id):$start"
                Name   = $op.ProcessName
                ProcId = $op.Id
                Path   = $opPath
                Detail = "'$($op.ProcessName)' (PID $($op.Id)) holds VM_READ/VM_WRITE handle to HD-Player.exe (PID $($h.Id))"
            }
        }
    }
    return $out
}

# Unsigned processes owning click-through, topmost overlay windows.
# Validly signed overlays (Discord, NVIDIA, Xbox Game Bar...) pass automatically.
function Get-OverlaySuspects {
    $out = @()
    foreach ($ovPid in [AcNative]::FindClickThroughOverlays()) {
        if ($ovPid -eq $PID) { continue }
        $op = Get-Process -Id $ovPid -ErrorAction SilentlyContinue
        if (-not $op) { continue }
        $opPath = $null; try { $opPath = $op.Path } catch { }
        if ($opPath -and (Test-Unsigned $opPath)) {
            $start = 0; try { $start = $op.StartTime.Ticks } catch { }
            $out += [pscustomobject]@{
                Key    = "overlay:$($op.ProcessName):$($op.Id):$start"
                Name   = $op.ProcessName
                ProcId = $op.Id
                Path   = $opPath
                Detail = "Unsigned click-through topmost overlay: $(Hide-User $opPath)"
            }
        }
    }
    return $out
}

# Executables run in the lookback window from Temp/Downloads/AppData that no longer exist (BAM).
function Get-DeletedExes {
    $result = @()
    try {
        $devMap = @{}
        foreach ($d in (Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Name.Length -eq 1 })) {
            $dev = [AcNative]::DosDevice("$($d.Name):")
            if ($dev) { $devMap[$dev] = "$($d.Name):" }
        }
        $bamRoots = @('HKLM:\SYSTEM\CurrentControlSet\Services\bam\State\UserSettings',
                      'HKLM:\SYSTEM\CurrentControlSet\Services\bam\UserSettings')
        $cutoff = (Get-Date).AddHours(-$BamLookbackHrs)
        foreach ($root in $bamRoots) {
            if (-not (Test-Path $root)) { continue }
            foreach ($sidKey in (Get-ChildItem $root -ErrorAction SilentlyContinue)) {
                foreach ($name in $sidKey.GetValueNames()) {
                    if ($name -notmatch '^\\Device\\' -or $name -notmatch '\.exe$') { continue }
                    $bytes = $sidKey.GetValue($name)
                    if ($bytes -isnot [byte[]] -or $bytes.Length -lt 8) { continue }
                    $ran = [DateTime]::FromFileTimeUtc([BitConverter]::ToInt64($bytes, 0)).ToLocalTime()
                    if ($ran -lt $cutoff) { continue }

                    $path = $name
                    foreach ($k in $devMap.Keys) { if ($name.StartsWith($k + '\')) { $path = $devMap[$k] + $name.Substring($k.Length); break } }

                    if ($path -notmatch '(?i)\\(Temp|Downloads|AppData)\\') { continue }
                    if ($path -match $BamIgnoreRegex) { continue }
                    if (-not (Test-Path -LiteralPath $path)) {
                        $result += [pscustomobject]@{ Path = $path; Ran = $ran }
                    }
                }
            }
        }
    } catch { }
    return $result
}

# ---------------------------------------------------------------
# 4. PLAYER IDENTIFICATION + HWID + SESSION CODE
# ---------------------------------------------------------------
do { $ign  = (Read-Host "Enter your In-Game Name (IGN)").Trim() } while (-not $ign)
do { $team = (Read-Host "Enter your Team Name").Trim() }        while (-not $team)

try {
    $uuid = (Get-CimInstance Win32_ComputerSystemProduct).UUID
    $cpu  = (Get-CimInstance Win32_Processor | Select-Object -First 1).ProcessorId
    $sha  = [Security.Cryptography.SHA256]::Create()
    $hwid = ($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes("$uuid|$cpu")) | ForEach-Object { $_.ToString('x2') }) -join ''
} catch { $hwid = 'HWID_UNAVAILABLE' }

$sessionCode = '{0:D4}' -f (Get-Random -Minimum 1000 -Maximum 10000)

Show-Header 'LIVE SCAN STARTED'

# ---------------------------------------------------------------
# 5. ANTI-CLEANER / FORENSIC HISTORY CHECKS
# ---------------------------------------------------------------
Write-Host "[*] Checking event logs..." -ForegroundColor Cyan
$since = (Get-Date).AddHours(-24)
try {
    $sec = @(Get-WinEvent -FilterHashtable @{ LogName = 'Security'; Id = 1102; StartTime = $since } -ErrorAction SilentlyContinue)
    if ($sec.Count -gt 0) { Add-Finding 'EventLog' "Security log cleared (Event 1102) at $($sec[0].TimeCreated)" $W.EventLogCleared }
    $sys = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; Id = 104; StartTime = $since } -ErrorAction SilentlyContinue |
             Where-Object { $_.ProviderName -eq 'Microsoft-Windows-Eventlog' })
    if ($sys.Count -gt 0) { Add-Finding 'EventLog' "System log cleared (Event 104) at $($sys[0].TimeCreated)" $W.EventLogCleared }
} catch { }

Write-Host "[*] Checking Prefetch..." -ForegroundColor Cyan
try {
    $pfReg = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters' -ErrorAction SilentlyContinue
    if ($pfReg -and $pfReg.EnablePrefetcher -eq 0) { Add-Finding 'Prefetch' 'Prefetcher disabled in registry (EnablePrefetcher=0)' $W.PrefetchDisabled }
    $pf = @(Get-ChildItem 'C:\Windows\Prefetch' -Filter *.pf -Force -ErrorAction Stop)
    if ($pf.Count -eq 0) {
        Add-Finding 'Prefetch' 'Prefetch folder is empty (possible wipe)' $W.PrefetchEmpty
    } else {
        $oldest = $pf | Sort-Object CreationTime | Select-Object -First 1
        if ($oldest.CreationTime -gt (Get-Date).AddMinutes(-$PrefetchMinAgeMin)) {
            Add-Finding 'Prefetch' "Oldest Prefetch file is only $([int]((Get-Date) - $oldest.CreationTime).TotalMinutes) min old (possible wipe)" $W.PrefetchFresh
        }
    }
} catch { }

Write-Host "[*] Checking BAM execution history..." -ForegroundColor Cyan
$preBam      = @(Get-DeletedExes)
$preBamPaths = @($preBam | ForEach-Object { $_.Path })
if ($preBam.Count -gt 0) {
    $deletedExes = @($preBam | ForEach-Object { "$(Hide-User $_.Path)  (ran $($_.Ran.ToString('yyyy-MM-dd hh:mm tt')))" })
    $pts = [Math]::Min(80, $W.BamDeletedFirst + $W.BamDeletedExtra * ($preBam.Count - 1))
    Add-Finding 'BAM' "Self-deleted executables found: $($preBam.Count)" $pts $deletedExes
}

Write-Host "[*] Checking USN journal..." -ForegroundColor Cyan
try {
    $usn = (& fsutil usn queryjournal C: 2>&1) -join "`n"
    if ($LASTEXITCODE -ne 0) {
        Add-Finding 'USN' 'USN journal is not active on C:' $W.UsnInactive
    } elseif ($usn -match 'ID\s*:\s*0x([0-9a-fA-F]+)') {
        $created = [DateTime]::FromFileTimeUtc([Convert]::ToInt64($Matches[1], 16)).ToLocalTime()
        if ($created -gt (Get-Date).AddDays(-7) -and $created -lt (Get-Date).AddMinutes(1)) {
            Add-Finding 'USN' "USN journal was (re)created on $created" $W.UsnRecent
        }
    }
} catch { }

# ---------------------------------------------------------------
# 6. BLUESTACKS INTEGRITY + CHEAT DETECTION
# ---------------------------------------------------------------
Write-Host "[*] Checking BlueStacks configuration..." -ForegroundColor Cyan
$bsDirs = @('C:\ProgramData\BlueStacks_nxt', 'C:\ProgramData\BlueStacks_msi5', 'C:\ProgramData\BlueStacks_nxt_cn')
foreach ($dir in $bsDirs) {
    $conf = Join-Path $dir 'bluestacks.conf'
    if (Test-Path -LiteralPath $conf) {
        foreach ($line in (Get-Content -LiteralPath $conf -ErrorAction SilentlyContinue)) {
            # Only lines that enable root or ADB are inspected; FPS/RAM/CPU keys are ignored.
            if ($line -match '^(?<k>bst\.[^=]*(?:root|adb)[^=]*)="1"') {
                $key = $Matches['k']
                if ($key -match 'root') { Add-Finding 'BlueStacks' "ROOT ENABLED: $key" $W.BsRoot }
                else                    { Add-Finding 'BlueStacks' "ADB access enabled: $key" $W.BsAdb }
            }
        }
    }
    # Macro scripts: file names only, contents are never read
    $us = Join-Path $dir 'UserScripts'
    if (Test-Path -LiteralPath $us) {
        $macros = @(Get-ChildItem -LiteralPath $us -Filter *.json -File -ErrorAction SilentlyContinue)
        if ($macros.Count -gt 0) {
            Add-Finding 'Macro' "BlueStacks macro scripts present: $($macros.Count)" $W.MacroJson @($macros | Select-Object -First 5 -ExpandProperty Name)
        }
    }
}

Write-Host "[*] Auditing running processes..." -ForegroundColor Cyan
$self  = $PID
$procs = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Id -ne $self })

$unsigned = New-Object System.Collections.ArrayList
foreach ($p in $procs) {
    $path = $null; try { $path = $p.Path } catch { }
    if ($path -and (Test-Unsigned $path) -and ($unsigned -notcontains (Hide-User $path))) { [void]$unsigned.Add((Hide-User $path)) }
}
if ($unsigned.Count -gt 0) {
    $pts = [Math]::Min(25, $W.UnsignedProc * $unsigned.Count)
    Add-Finding 'UnsignedProcess' "Unsigned running programs: $($unsigned.Count)" $pts @($unsigned)
}

# Foreign memory handles on HD-Player.exe (validly signed Discord/OBS/NVIDIA/ShareX/Bandicam are ignored)
if (-not (Get-Process -Name 'HD-Player' -ErrorAction SilentlyContinue)) {
    Add-Finding 'MemoryHandle' 'HD-Player.exe is not running yet - handle check will run in the live watchdog once the emulator opens' 0 -Level 'INFO'
}
$preHandles = @(Get-HandleSuspects)
foreach ($s in $preHandles) { Add-Finding 'MemoryHandle' "$($s.Detail)  [$(Hide-User $s.Path)]" $W.VmHandle }

$ahk = @($procs | Where-Object { $_.ProcessName -like 'AutoHotkey*' })
if ($ahk.Count -gt 0) { Add-Finding 'Macro' "AutoHotkey running ($($ahk.Count) instance(s))" $W.AutoHotkey }

$preOverlays = @(Get-OverlaySuspects)
foreach ($s in $preOverlays) { Add-Finding 'Overlay' $s.Detail $W.OverlayUnsigned }

# ---------------------------------------------------------------
# 7. RISK SCORING + PRE-MATCH RESULT DISPLAY
# ---------------------------------------------------------------
$score = [Math]::Min(100, [int](($script:Findings | Measure-Object Points -Sum).Sum))
if     ($score -le 24) { $status = 'CLEAN';               $level = 'CLEAN';    $bg = 'Green';  $fg = 'Black' }
elseif ($score -le 59) { $status = 'WARNING';             $level = 'WARNING';  $bg = 'Yellow'; $fg = 'Black' }
else                   { $status = 'FLAGGED / HIGH RISK'; $level = 'CRITICAL'; $bg = 'Red';    $fg = 'White' }

$checks = [ordered]@{
    EventLog        = 'Event log wipe (Event 1102 / 104)'
    Prefetch        = 'Prefetch integrity'
    BAM             = 'Deleted executables (BAM history)'
    USN             = 'USN journal'
    BlueStacks      = 'BlueStacks root / ADB flags'
    Macro           = 'Macros (AutoHotkey / BlueStacks scripts)'
    UnsignedProcess = 'Unsigned running programs'
    MemoryHandle    = 'Memory handles on HD-Player.exe'
    Overlay         = 'Click-through overlay windows'
}

# Prints every check as a CLEAN / INFO / WARNING / CRITICAL badge (used pre-match AND in the final report).
function Write-FindingsList {
    foreach ($key in $checks.Keys) {
        $hits = @($script:Findings | Where-Object { $_.Category -eq $key })
        if ($hits.Count -eq 0) {
            Write-Badge 'CLEAN' $checks[$key]
        } else {
            foreach ($f in $hits) {
                $lvl = if ($f.Level) { $f.Level } else { Get-Level $f.Points }
                if ($lvl -eq 'INFO') {
                    Write-Badge 'INFO' ("{0}: {1}" -f $checks[$key], $f.Detail) $f.Items
                } else {
                    Write-Badge $lvl ("{0}: {1}  (+{2})" -f $checks[$key], $f.Detail, $f.Points) $f.Items
                }
            }
        }
    }
}

Show-Header 'PRE-MATCH SCAN RESULT'

Write-Host ("  RISK SCORE : {0} / 100   " -f $score) -NoNewline -ForegroundColor White
Write-Host "  $status  " -ForegroundColor $fg -BackgroundColor $bg
Write-Host ''

Write-FindingsList
Write-Host ''
Write-Host ('=' * 80) -ForegroundColor Cyan

# ---------------------------------------------------------------
# 8. LIVE WATCHDOG FUNCTIONS (watchdog runs minimized during the match)
# ---------------------------------------------------------------
function Invoke-WatchdogScan {
    $script:TotalWatchdogScans++

    # 1. Emulator state (closed / restarted / instance replaced between scans)
    $curPids = @(Get-Process -Name 'HD-Player' -ErrorAction SilentlyContinue | ForEach-Object { $_.Id })
    $hdNow   = ($curPids.Count -gt 0)
    $gone    = @($script:HdPids | Where-Object { $curPids -notcontains $_ })
    $new     = @($curPids | Where-Object { $script:HdPids -notcontains $_ })

    if ($script:HdPids.Count -gt 0 -and $gone.Count -gt 0) {
        $script:HdPlayerInterruptions++
        $what = if ($hdNow) { 'HD-Player.exe instance was restarted/replaced' } else { 'HD-Player.exe CLOSED' }
        Add-Timeline 'WARNING' 'Emulator' "$what (interruption #$($script:HdPlayerInterruptions), PID(s) gone: $($gone -join ','))"
        Write-Host ''
        Write-Badge 'WARNING' "$what at $(Get-Now)"
        try { [console]::beep(700, 300) } catch { }
    }
    if ($new.Count -gt 0) {
        if ($script:HdEverSeen) { Add-Timeline 'WARNING' 'Emulator' "HD-Player.exe started again (PID(s): $($new -join ','))" }
        else                    { Add-Timeline 'INFO'    'Emulator' "HD-Player.exe detected (PID(s): $($new -join ','))" }
    }
    if ($hdNow) { $script:HdEverSeen = $true }
    $script:HdPids  = $curPids
    $script:HdState = if ($hdNow) { 'RUNNING' } else { 'NOT RUNNING' }

    # 2. Newly launched processes
    foreach ($p in (Get-Process -ErrorAction SilentlyContinue)) {
        $key = $null; try { $key = "$($p.Id):$($p.StartTime.Ticks)" } catch { continue }
        if ($known.ContainsKey($key)) { continue }
        $known[$key] = $true
        if ($p.Id -eq $PID) { continue }

        $path = $null; try { $path = $p.Path } catch { }
        $stub = [pscustomobject]@{ Name = $p.ProcessName; ProcId = $p.Id; Path = $path; Detail = "PID $($p.Id)" }

        if ($p.ProcessName -like 'AutoHotkey*') {
            Invoke-CheatAlert $stub 'AutoHotkey launched mid-match' 'Macro'
            continue
        }
        if (-not $path) { continue }
        if (Test-Unsigned $path) {
            Invoke-CheatAlert $stub 'Unsigned executable launched mid-match' 'Process'
            continue
        }
        if ($path -match '(?i)\\(Temp|Downloads)\\') {
            Add-Timeline 'WARNING' 'Process' "Signed program launched from Temp/Downloads: $($p.ProcessName) - $(Hide-User $path)"
            continue
        }
        if ($LogAllNewProcesses) { Add-Timeline 'INFO' 'Process' "New signed program: $($p.ProcessName) - $(Hide-User $path)" }
    }

    # 3. New VM_READ / VM_WRITE handles on HD-Player.exe
    foreach ($s in @(Get-HandleSuspects)) {
        if ($alerted.ContainsKey($s.Key)) { continue }
        $alerted[$s.Key] = $true
        Invoke-CheatAlert $s 'Memory access to HD-Player.exe detected mid-match' 'MemoryHandle'
    }

    # 4. New click-through topmost overlays
    foreach ($s in @(Get-OverlaySuspects)) {
        if ($alerted.ContainsKey($s.Key)) { continue }
        $alerted[$s.Key] = $true
        Invoke-CheatAlert $s 'Unsigned overlay window detected mid-match' 'Overlay'
    }
}

function Clear-StatusLine {
    $width = 100; try { $width = $Host.UI.RawUI.WindowSize.Width } catch { }
    Write-Host ("`r" + (' ' * ($width - 1)) + "`r") -NoNewline
}

function Update-StatusLine([int]$SecondsToScan) {
    $clock = (Get-Date).ToString('hh:mm:ss tt')
    $text  = "[WATCHDOG ACTIVE - $clock] Monitoring HD-Player.exe... [$script:HdState] | #$sessionCode | Scans: $script:TotalWatchdogScans | Alerts: $script:AlertCount | Next: ${SecondsToScan}s | Q = end"
    $width = 100; try { $width = $Host.UI.RawUI.WindowSize.Width } catch { }
    if ($text.Length -gt ($width - 1)) { $text = $text.Substring(0, $width - 1) }
    $color = if ($script:AlertCount -gt 0) { 'Red' } else { 'Green' }
    Write-Host ("`r" + $text.PadRight($width - 1)) -NoNewline -ForegroundColor $color
}

# --- Scan Integrity Check -------------------------------------------------
function Get-ScanIntegrity {
    $elapsed   = ($script:MatchEndTime - $script:MatchStartTime).TotalSeconds
    $expected  = [int][Math]::Floor($elapsed / $WatchdogSeconds)
    $completed = [int]$script:TotalWatchdogScans
    $reasons   = @()
    if ($expected -ge 3 -and $completed -lt [Math]::Floor($expected * $ScanTolerance)) {
        $reasons += "Only $completed of $expected expected scans completed (minimum allowed: $([Math]::Floor($expected * $ScanTolerance)))."
    }
    if ($script:StallEvents -gt 0) {
        $reasons += "Watchdog loop froze $($script:StallEvents) time(s), $([int]$script:StallSeconds) seconds in total."
    }
    return [pscustomobject]@{
        ElapsedSeconds = $elapsed
        Expected       = $expected
        Completed      = $completed
        Suspicious     = ($reasons.Count -gt 0)
        Reasons        = $reasons
    }
}

# --- Post-match forensic re-check (catches cleaners run DURING the match) ---
function Invoke-PostMatchRecheck {
    Write-Host "[*] Running post-match forensic re-check..." -ForegroundColor Cyan
    try {
        $postBam = @(Get-DeletedExes | Where-Object { $preBamPaths -notcontains $_.Path })
        foreach ($b in $postBam) {
            Add-Timeline 'CRITICAL' 'BAM' "Executable deleted since the pre-match scan: $(Hide-User $b.Path) (last ran $($b.Ran.ToString('hh:mm:ss tt')))  [post-match re-check]"
        }
    } catch { }
    try {
        $from = $script:MatchStartTime.AddMinutes(-1)
        foreach ($e in @(Get-WinEvent -FilterHashtable @{ LogName = 'Security'; Id = 1102; StartTime = $from } -ErrorAction SilentlyContinue)) {
            Add-Timeline 'CRITICAL' 'EventLog' "Security log was CLEARED at $($e.TimeCreated.ToString('hh:mm:ss tt')) (Event 1102)  [post-match re-check]"
        }
        foreach ($e in @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; Id = 104; StartTime = $from } -ErrorAction SilentlyContinue |
                         Where-Object { $_.ProviderName -eq 'Microsoft-Windows-Eventlog' })) {
            Add-Timeline 'CRITICAL' 'EventLog' "System log was CLEARED at $($e.TimeCreated.ToString('hh:mm:ss tt')) (Event 104)  [post-match re-check]"
        }
    } catch { }
}

# --- POST-MATCH AUDIT REPORT ---------------------------------------------
function Show-PostMatchReport([string]$EndedBy, $Integrity) {
    Clear-Host
    Show-Header 'POST-MATCH AUDIT REPORT'

    # 1. Session verification
    Write-Section '1. SESSION VERIFICATION'
    Write-Host ("  Session code          : #$sessionCode   (must match the code shown at the pre-match scan)") -ForegroundColor White
    Write-Host ("  Script started        : " + $script:ScriptStartTime.ToString('yyyy-MM-dd hh:mm:ss tt')) -ForegroundColor White
    Write-Host ("  Match start time      : " + $script:MatchStartTime.ToString('yyyy-MM-dd hh:mm:ss tt')) -ForegroundColor White
    Write-Host ("  Match end time        : " + $script:MatchEndTime.ToString('yyyy-MM-dd hh:mm:ss tt')) -ForegroundColor White
    Write-Host ("  Total active duration : " + (Format-Span ($script:MatchEndTime - $script:MatchStartTime)) + "  (hh:mm:ss)") -ForegroundColor Yellow
    Write-Host ("  Ended by              : $EndedBy") -ForegroundColor White

    # 2. Pre-match score + findings
    Write-Section '2. PRE-MATCH SCAN (score + findings)'
    Write-Host ("  RISK SCORE : {0} / 100   " -f $score) -NoNewline -ForegroundColor White
    Write-Host "  $status  " -ForegroundColor $fg -BackgroundColor $bg
    Write-Host ''
    Write-FindingsList

    # 3. Scan continuity
    Write-Section '3. SCAN CONTINUITY'
    Write-Host ("  Scan interval         : every $WatchdogSeconds seconds") -ForegroundColor White
    Write-Host ("  Expected scans        : $($Integrity.Expected)") -ForegroundColor White
    Write-Host ("  Completed scans       : $($Integrity.Completed)") -ForegroundColor White
    Write-Host ("  Frozen-loop events    : $($script:StallEvents)") -ForegroundColor White
    Write-Host ''
    if ($Integrity.Suspicious) {
        Write-Badge 'CRITICAL' 'Process Suspension / Tampering Detected' $Integrity.Reasons
    } elseif ($Integrity.Expected -lt 3) {
        Write-Badge 'WARNING' 'Match was too short to judge scan continuity.'
    } else {
        Write-Badge 'CLEAN' 'Scan continuity OK - watchdog ran for the whole match.'
    }

    # 4. Emulator
    Write-Section '4. EMULATOR (HD-Player.exe)'
    Write-Host ("  Interruptions         : $($script:HdPlayerInterruptions)") -ForegroundColor White
    if ($script:HdPlayerInterruptions -gt 0) { Write-Badge 'WARNING' "BlueStacks closed or restarted $($script:HdPlayerInterruptions) time(s) during the match." }
    elseif (-not $script:HdEverSeen)         { Write-Badge 'WARNING' 'HD-Player.exe was never seen running during the match.' }
    else                                     { Write-Badge 'CLEAN' 'BlueStacks ran without interruption.' }

    # 5. Timeline
    Write-Section '5. FULL CHRONOLOGICAL TIMELINE (mid-match)'
    $ordered = @($script:TimelineLog | Sort-Object Time)
    foreach ($e in $ordered) { Write-TimelineLine $e }

    $nCrit = @($ordered | Where-Object { $_.Level -eq 'CRITICAL' }).Count
    $nWarn = @($ordered | Where-Object { $_.Level -eq 'WARNING'  }).Count
    Write-Host ''
    Write-Host (" Events: {0} total | {1} critical | {2} warning" -f $ordered.Count, $nCrit, $nWarn) -ForegroundColor White

    # 6. Verdict
    Write-Host ''
    Write-Host (' ' + ('=' * 78)) -ForegroundColor Cyan
    if ($nCrit -gt 0 -or $Integrity.Suspicious -or $score -ge 60) {
        Write-Host '  OVERALL: [CRITICAL - RED]  Review required - see flagged items above.  ' -ForegroundColor White -BackgroundColor Red
    } elseif ($nWarn -gt 0 -or $score -ge 25 -or $script:HdPlayerInterruptions -gt 0) {
        Write-Host '  OVERALL: [WARNING - YELLOW]  Moderator judgment needed.  ' -ForegroundColor Black -BackgroundColor Yellow
    } else {
        Write-Host '  OVERALL: [CLEAN - GREEN]  No suspicious activity recorded.  ' -ForegroundColor Black -BackgroundColor Green
    }
    Write-Host (' ' + ('=' * 78)) -ForegroundColor Cyan
    Write-Host ''
}

# ---------------------------------------------------------------
# 9. START THE MATCH WATCHDOG AUTOMATICALLY (no ENTER required)
#    The pre-match result above stays on screen; the watchdog banner and
#    the ticking [WATCHDOG ACTIVE] line are printed directly below it.
# ---------------------------------------------------------------

# Baseline: everything already running is "known"
$known = @{}
foreach ($p in (Get-Process -ErrorAction SilentlyContinue)) {
    try { $known["$($p.Id):$($p.StartTime.Ticks)"] = $true } catch { }
}
# Suspects already shown in the pre-match scan are not re-alerted every cycle
$alerted = @{}
foreach ($s in ($preHandles + $preOverlays)) { $alerted[$s.Key] = $true }

$script:HdPids     = @(Get-Process -Name 'HD-Player' -ErrorAction SilentlyContinue | ForEach-Object { $_.Id })
$script:HdEverSeen = ($script:HdPids.Count -gt 0)
$script:HdState    = if ($script:HdEverSeen) { 'RUNNING' } else { 'NOT RUNNING' }

$script:MatchStartTime = Get-Date
$script:LastTick       = Get-Date
Add-Timeline 'INFO' 'Session' "Match watchdog STARTED automatically (session #$sessionCode, scan every ${WatchdogSeconds}s)"
$preLevel = if ($score -ge 60) { 'CRITICAL' } elseif ($score -ge 25) { 'WARNING' } else { 'INFO' }
$realFindingCount = @($script:Findings | Where-Object { $_.Level -ne 'INFO' }).Count
Add-Timeline $preLevel 'PreMatch' "Pre-match scan result: $score / 100 ($status), $realFindingCount finding(s)"
if ($script:HdEverSeen) { Add-Timeline 'INFO' 'Emulator' "HD-Player.exe already running at match start (PID(s): $($script:HdPids -join ','))" }
else                    { Add-Timeline 'INFO' 'Emulator' 'HD-Player.exe not running yet at match start (waiting for the player to open the emulator)' }

# NOTE: no Clear-Host here - the pre-match summary must remain visible for the screen share.
Write-Host ''
Write-Host " MATCH MONITORING STARTED AUTOMATICALLY at $(Get-Now)   |   SESSION #$sessionCode " -ForegroundColor Black -BackgroundColor Green
Write-Host ''
Write-Host " 1. Moderators: read the PRE-MATCH SCAN RESULT above (scroll up if needed)." -ForegroundColor Yellow
Write-Host " 2. Player: MINIMIZE this window now and start your match in BlueStacks." -ForegroundColor Green
Write-Host " 3. Do NOT close this window. Closing it ends the audit and the session code changes." -ForegroundColor Yellow
Write-Host " 4. After the match: RESTORE this window and press 'Q' to show the audit report." -ForegroundColor Green
Write-Host ''

$endedNormally = $false
$nextScan = (Get-Date).AddSeconds($WatchdogSeconds)
try {
    Update-StatusLine $WatchdogSeconds
    while ($true) {
        Start-Sleep -Seconds 1

        # Frozen / suspended detection: this loop ticks every ~1s. A long gap means the
        # PowerShell process was suspended (or the PC slept) and just resumed.
        $nowTick = Get-Date
        $gap = ($nowTick - $script:LastTick).TotalSeconds
        if ($gap -gt $StallThresholdSec) {
            $script:StallEvents++
            $script:StallSeconds += $gap
            Add-Timeline 'CRITICAL' 'Integrity' "Watchdog was FROZEN for $([int]$gap) seconds (process suspended or PC slept) - resumed $(Get-Now)"
            $script:AlertCount++
            Clear-StatusLine
            Write-AlertBlock @(
                '!!!  WATCHDOG WAS FROZEN / SUSPENDED  !!!',
                '',
                "FROZEN FOR : $([int]$gap) seconds",
                "RESUMED AT : $(Get-Now)",
                "SESSION    : #$sessionCode    PLAYER: $ign ($team)",
                'Possible process suspension or tampering (or the PC went to sleep).')
            Invoke-AlertBeep
        }
        $script:LastTick = $nowTick

        while ([Console]::KeyAvailable) {
            if ([Console]::ReadKey($true).Key -eq 'Q') { $endedNormally = $true }
        }
        if ($endedNormally) { break }

        if ((Get-Date) -ge $nextScan) {
            Clear-StatusLine
            Invoke-WatchdogScan
            # Fixed-rate schedule; if a scan overran (or the process was frozen), do not "catch up".
            $nextScan = $nextScan.AddSeconds($WatchdogSeconds)
            if ($nextScan -le (Get-Date)) { $nextScan = (Get-Date).AddSeconds($WatchdogSeconds) }
            $script:LastTick = Get-Date    # scan duration is not counted as a freeze
        }
        $left = [Math]::Max(0, [int][Math]::Ceiling(($nextScan - (Get-Date)).TotalSeconds))
        Update-StatusLine $left
    }
}
finally {
    $script:MatchEndTime = Get-Date
    [void][AcNative]::RestoreConsoleMode()

    if ($endedNormally) { Add-Timeline 'INFO' 'Session' "Match ended - 'Q' pressed (normal)" }
    else                { Add-Timeline 'WARNING' 'Session' 'Monitoring INTERRUPTED (Ctrl+C or script error) - not a normal end' }

    Write-Host ''
    Invoke-PostMatchRecheck

    $integrity = Get-ScanIntegrity
    if ($integrity.Suspicious) {
        Add-Timeline 'CRITICAL' 'Integrity' ('Process Suspension / Tampering Detected: ' + ($integrity.Reasons -join ' '))
    }

    $endedBy = if ($endedNormally) { "'Q' key pressed by player (normal end)" } else { 'INTERRUPTED (Ctrl+C / script error)' }
    Show-PostMatchReport $endedBy $integrity
}
