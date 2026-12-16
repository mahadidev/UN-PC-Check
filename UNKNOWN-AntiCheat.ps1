<#
=====================================================================
 FF-AntiCheat.ps1  (v3.5 - OFFLINE / AUTO-START WATCHDOG, ZERO FALSE-ACCUSATION)
 For: BlueStacks / MSI App Player Free Fire tournaments
 Run: Elevated, 64-bit Windows PowerShell (console, not ISE)

 [OFFLINE MODE] Zero data leaves your PC. All results are displayed
 locally for live moderator review.

 FLOW
   1. The scan starts immediately (no typing, no prompts) and the
      PRE-MATCH result is printed on screen for moderators.
   2. The watchdog starts AUTOMATICALLY right below the pre-match result.
      MatchStartTime is set at that moment.
   3. Minimize this window and play. The watchdog keeps scanning and
      records everything in an in-memory timeline.
   4. After the match: restore this window, press 'Q'.
      -> COMPACT POST-MATCH REPORT is displayed for moderators
         (same SESSION code as pre-match), including the EXACT list of
         any WARNING / CRITICAL findings from the pre-match scan.

 v3.5 CHANGES (Chams / Wallhack / Location-Hack detection)
   - NEW: LOADED DLL MODULE INSPECTION on HD-Player.exe, in the pre-match
     scan AND in every 10-second watchdog cycle. Catches cheats that inject
     a .dll (or drop a proxy graphics DLL such as opengl32.dll) and then
     close their external handle, leaving no handle and no overlay window.
       CRITICAL (+80 pre-match / immediate CRITICAL alert mid-match) when a
       module loaded inside HD-Player.exe:
         (A) lives OUTSIDE C:\Windows\, C:\Program Files\BlueStacks*,
             C:\Program Files\MSI App Player*, C:\Program Files\Common Files\
             AND has no valid digital signature (or has a known cheat name), OR
         (B) is a graphics proxy DLL (opengl32 / d3d11 / d3d9 / dxgi / glew32)
             inside the BlueStacks / MSI folder that is NOT validly signed by
             Microsoft / BlueStacks / NVIDIA / AMD / Intel.
   - Signature results are cached (path + size + last-write time), so the
     watchdog stays fast and a swapped file is re-verified.
     Validly signed GPU / overlay DLLs (NVIDIA, AMD, Intel, Discord, OBS,
     Microsoft...) are ignored.
   - Optional organizer SHA-256 allow-list ($KnownGoodDllHashes) for any
     legitimate unsigned DLL that shows up on your reference machines.

 v3.4 FEATURES (all kept)
   - PREFETCH: if EnablePrefetcher = 0 (or the SysMain service is
     disabled/stopped) this is shown ONLY as [INFO - CYAN] (0 points) and
     the empty / fresh-wipe checks are skipped.
   - USN JOURNAL: creation dates older than 2 hours are ignored (0 points).
   - Kernel Test-Signing (TESTSIGNING) -> [CRITICAL - RED] (+60).
   - Secure Boot / Legacy BIOS -> [INFO - CYAN] only (0 points).
   - POST-MATCH REPORT prints the exact pre-match WARNING / CRITICAL findings.

 STILL DETECTED
   - AutoHotkey (running pre-match or launched mid-match)
   - Foreign VM_READ / VM_WRITE handles on HD-Player.exe
   - Unsigned click-through topmost overlay windows (ESP panels)
   - BlueStacks root / ADB flags and UserScripts macros
   - Anti-forensics: Event log clears (1102 / 104), Prefetch wipe,
     self-deleted executables (BAM), USN journal reset
   - Scan Continuity (watchdog suspended / frozen / scans missing)

 WHAT THIS SCRIPT READS (and nothing else):
   - Windows Event Log: only IDs 1102 / 104 (log-cleared markers)
   - C:\Windows\Prefetch: file names/dates only (never contents)
   - Prefetch registry setting + SysMain service state
   - BAM registry key: paths + timestamps of recently run .exe files
   - fsutil USN journal metadata
   - Boot options: SystemStartOptions registry value, bcdedit {current}
     (test-signing flag only), Confirm-SecureBootUEFI
   - BlueStacks bluestacks.conf (only root / ADB flags are examined)
   - BlueStacks UserScripts folder: file NAMES only
   - Running process list, file signatures (for handle owners, overlay
     windows and DLLs loaded inside HD-Player.exe), window styles, handle table
   - Loaded-module list of HD-Player.exe (paths + signatures; a SHA-256 is
     computed only for a DLL that is being flagged)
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
$PrefetchMinAgeMin   = 15     # Oldest prefetch file must be older than this (only checked when Prefetch is enabled)
$UsnRecentHrs        = 2      # USN journal is flagged only if (re)created within this many hours
$MaskUserNames       = $true  # Show C:\Users\<user>\... instead of the real Windows user name

# Scan Integrity Check
$ScanTolerance       = 0.80   # Completed scans must be >= 80% of expected scans
$StallThresholdSec   = 30     # A gap longer than this between loop ticks = frozen/suspended

# Unsigned files under these path prefixes are tolerated by the overlay / handle-owner checks.
$UnsignedAllowList = @('C:\Program Files\BlueStacks', 'C:\Program Files\BlueStacks_nxt', 'C:\Program Files\BlueStacks_msi2', 'C:\Program Files\MSI App Player')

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
    'AppData\\Local\\Packages\\9426MICRO-STARINTERNATIONAL', 'AppData\\Local\\Discord\\app-',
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
# LOADED-DLL INSPECTION SETTINGS (v3.5)
# ---------------------------------------------------------------
# Folders whose modules are NOT inspected at all (the "trusted" zone).
$DllSystemRoots = @('C:\Windows\', 'C:\Program Files\Common Files\', (($env:SystemRoot).TrimEnd('\') + '\'))

# Folders under C:\Windows\ that a normal user / process can write to. A DLL loaded from here is
# NOT automatically trusted: it goes through the full signature check like any other location.
$DllWinRoot = (($env:SystemRoot).TrimEnd('\') + '\')
$DllWindowsWritableSubdirs = @(
    'Temp\', 'Tasks\', 'tracing\', 'ServiceProfiles\', 'Registration\CRMLog\',
    'System32\spool\drivers\color\', 'System32\Tasks\', 'SysWOW64\Tasks\',
    'debug\WIA\', 'System32\FxsTmp\', 'System32\com\dmp\'
) | ForEach-Object { $DllWinRoot + $_ }

# Emulator install folders (PREFIX match, so BlueStacks_nxt / BlueStacks_msi2 / MSI App Player ... all count).
# Modules in here are only vetted against the graphics-proxy rule (B).
$DllEmulatorPrefixes = @('C:\Program Files\BlueStacks', 'C:\Program Files\MSI App Player')

# If BlueStacks / MSI App Player is installed elsewhere (e.g. D:\BlueStacks_nxt), the folder that holds a
# validly BlueStacks/MSI-signed HD-Player.exe is treated as an emulator folder automatically.
$TrustSignedInstallDir = $true
$EmulatorSignerRegex   = '(?i)(BlueStack|MICRO-STAR|\bMSI\b)'

# Graphics proxy DLL names (rule B). A proxy that is not signed by a trusted GPU / OS / emulator vendor is critical.
$GraphicsProxyRegex  = '(?i)^(opengl32|d3d11|d3d9|dxgi|glew32)\.dll$'
$GraphicsSignerRegex = '(?i)(Microsoft|BlueStack|NVIDIA|Advanced Micro Devices|\bAMD\b|\bIntel\b)'

# Known hook / cheat DLL file names (kept deliberately narrow to avoid false accusations).
# Only applied to DLLs loaded from OUTSIDE the trusted folders.
$KnownCheatDllRegex = '(?i)(cheat|chams|wall[-_ ]?hack|aim[-_ ]?bot|injector|inject[-_]?dll)'

# SHA-256 allow-list: organizers can list DLLs they have verified as legitimate (for example a stock
# unsigned glew32.dll shipped with your BlueStacks build). The alert block prints the SHA-256 of every flagged DLL.
$KnownGoodDllHashes = @(
    # 'PASTE-SHA256-HERE'
)

# ---------------------------------------------------------------
# SCORING WEIGHTS
# ---------------------------------------------------------------
$W = @{
    EventLogCleared   = 60
    PrefetchEmpty     = 50   # only when Prefetch is actually enabled
    PrefetchFresh     = 50   # only when Prefetch is actually enabled
    BamDeletedFirst   = 60
    BamDeletedExtra   = 10   # each additional (total capped at 80)
    UsnInactive       = 35
    UsnRecent         = 30
    TestSigning       = 60
    BsRoot            = 60
    BsAdb             = 35
    VmHandle          = 70
    InjectedDll       = 80   # v3.5: injected / proxy DLL inside HD-Player.exe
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
$script:PreMatchTime          = $null
$script:PreMatchFlagged       = @()

# Loaded-DLL inspection state (v3.5)
$script:DllSigCache   = @{}     # key: path|size|lastWriteTicks -> signature info (verified once, then reused)
$script:DllEnumState  = 'NONE'  # NONE (emulator not running) | OK | FAILED (module list unreadable)
$script:DllFailStreak = 0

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

function Get-Level([int]$Points) { if ($Points -ge 50) { 'CRITICAL' } else { 'WARNING' } }

# -Level is optional: leave empty to derive INFO (0 points) / CRITICAL / WARNING from the points,
# or pass 'INFO' / 'WARNING' / 'CRITICAL' explicitly. INFO findings never count as a problem.
function Add-Finding([string]$Category, [string]$Detail, [int]$Points, [string[]]$Items = @(), [string]$Level = '') {
    if (-not $Level) { $Level = if ($Points -le 0) { 'INFO' } else { Get-Level $Points } }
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
# Used ONLY to vet handle owners and overlay windows (never to flag ordinary programs).
function Test-Unsigned([string]$Path) {
    if (-not $Path -or -not (Test-Path -LiteralPath $Path)) { return $false }
    if ($script:SigCache.ContainsKey($Path)) { return $script:SigCache[$Path] }
    $bad = $true
    if ($TrustWindowsApps -and (Test-WindowsAppsPath $Path)) {
        $bad = $false    # Store / UWP package
    } else {
        try { $bad = ((Get-AuthenticodeSignature -LiteralPath $Path -ErrorAction Stop).Status -ne 'Valid') } catch { $bad = $true }
    }
    foreach ($allowed in $UnsignedAllowList) { if ($Path -like "$allowed*") { $bad = $false } }
    $script:SigCache[$Path] = $bad
    return $bad
}

# High-contrast badge: [CRITICAL - RED] / [WARNING - YELLOW] / [INFO - CYAN] / [CLEAN - GREEN]
# -All prints every sub-item (used for full evidence in the post-match report).
function Write-Badge([string]$Level, [string]$Text, [string[]]$Items = @(), [switch]$All) {
    switch ($Level) {
        'CRITICAL' { $tag = '[CRITICAL - RED]';   $bg = 'Red';    $fg = 'White'; $tc = 'Red' }
        'WARNING'  { $tag = '[WARNING - YELLOW]'; $bg = 'Yellow'; $fg = 'Black'; $tc = 'Yellow' }
        'INFO'     { $tag = '[INFO - CYAN]';      $bg = 'Cyan';   $fg = 'Black'; $tc = 'Cyan' }
        default    { $tag = '[CLEAN - GREEN]';    $bg = 'Green';  $fg = 'Black'; $tc = 'Green' }
    }
    Write-Host " $tag " -NoNewline -ForegroundColor $fg -BackgroundColor $bg
    Write-Host " $Text" -ForegroundColor $tc
    $shown = if ($All) { @($Items) } else { @($Items | Select-Object -First 10) }
    foreach ($i in $shown) { Write-Host "      - $i" -ForegroundColor $tc }
    if (-not $All -and $Items.Count -gt 10) { Write-Host "      ... and $($Items.Count - 10) more" -ForegroundColor $tc }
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

# Anti-spoof live header: exact local time (with seconds) and session code.
function Show-Header([string]$Title) {
    $bar = '=' * 80
    Write-Host ''
    Write-Host $bar -ForegroundColor Cyan
    Write-Host "  FF-ANTICHEAT  |  $Title" -ForegroundColor White
    Write-Host $bar -ForegroundColor Cyan
    Write-Host "  LOCAL TIME : $(Get-Now)" -ForegroundColor Yellow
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
        "SESSION : #$sessionCode",
        "PROCESS : $($S.Name) (PID $($S.ProcId))",
        "PATH    : $pathShown",
        "SHA-256 : $hash",
        "DETAIL  : $($S.Detail)")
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

# ---------------------------------------------------------------
# LOADED-DLL INSPECTION (v3.5)  - Chams / Wallhack / Location-Hack panels
# Cheats of this kind inject a DLL into HD-Player.exe (or drop a proxy graphics DLL),
# then close their external handle. The module stays loaded, so the module list shows it.
# ---------------------------------------------------------------

# Signature check with a cache keyed by path + size + last-write time:
# every distinct file is verified only once, and a file that is swapped is re-verified.
function Get-DllSignature([string]$Path) {
    $fi = $null
    try { $fi = New-Object System.IO.FileInfo($Path) } catch { }
    if (-not $fi -or -not $fi.Exists) {
        return [pscustomobject]@{ Exists = $false; Valid = $false; Status = 'FileNotFound'; Signer = ''; Hash = $null }
    }
    $key = '{0}|{1}|{2}' -f $Path.ToLowerInvariant(), $fi.Length, $fi.LastWriteTimeUtc.Ticks
    if ($script:DllSigCache.ContainsKey($key)) { return $script:DllSigCache[$key] }

    $status = 'UnknownError'; $signer = ''
    if ($TrustWindowsApps -and (Test-WindowsAppsPath $Path)) {
        $status = 'Valid'; $signer = 'Windows Store package'
    } else {
        try {
            $sg = Get-AuthenticodeSignature -LiteralPath $Path -ErrorAction Stop
            $status = [string]$sg.Status
            if ($sg.SignerCertificate) { $signer = [string]$sg.SignerCertificate.Subject }
        } catch { }
    }
    $info = [pscustomobject]@{ Exists = $true; Valid = ($status -eq 'Valid'); Status = $status; Signer = $signer; Hash = $null }
    $script:DllSigCache[$key] = $info
    return $info
}

# SHA-256 of a flagged DLL (computed once, stored in the cached signature record).
function Get-DllHash([string]$Path, $Sig) {
    if ($Sig.Hash) { return $Sig.Hash }
    $h = 'UNREADABLE'
    try { $h = (Get-FileHash -LiteralPath $Path -Algorithm SHA256 -ErrorAction Stop).Hash } catch { }
    $Sig.Hash = $h
    return $h
}

# If HD-Player.exe is validly signed by BlueStacks / MSI, the folder it runs from is an emulator folder
# (covers installs on D:\ etc.). Returns the folder with a trailing backslash, or $null.
function Get-EmulatorDir([string]$ExePath) {
    if (-not $TrustSignedInstallDir -or -not $ExePath) { return $null }
    $sig = Get-DllSignature $ExePath
    if ($sig.Valid -and ($sig.Signer -match $EmulatorSignerRegex)) {
        return ((Split-Path -Parent $ExePath).TrimEnd('\') + '\')
    }
    return $null
}

# Zone of a loaded module:
#   System   = trusted folder (C:\Windows\, Common Files)  -> not inspected (fast path, no disk access)
#   Emulator = BlueStacks / MSI folder                     -> only graphics proxy DLLs are vetted (rule B)
#   Other    = anywhere else (Desktop, Downloads, Temp, AppData, D:\ ...) -> signature required (rule A)
# World-writable sub-folders of C:\Windows (Temp, Tasks ...) are NOT trusted and count as 'Other'.
function Get-DllZone([string]$Path, [string]$HdDir) {
    foreach ($w in $DllWindowsWritableSubdirs) {
        if ($Path.StartsWith($w, [StringComparison]::OrdinalIgnoreCase)) { return 'Other' }
    }
    foreach ($r in $DllSystemRoots) {
        if ($Path.StartsWith($r, [StringComparison]::OrdinalIgnoreCase)) { return 'System' }
    }
    foreach ($p in $DllEmulatorPrefixes) {
        if ($Path.StartsWith($p, [StringComparison]::OrdinalIgnoreCase) -and $Path.IndexOf([char]'\', $p.Length) -ge 0) { return 'Emulator' }
    }
    if ($HdDir -and $Path.StartsWith($HdDir, [StringComparison]::OrdinalIgnoreCase)) { return 'Emulator' }
    return 'Other'
}

# Inspects every module loaded inside every HD-Player.exe instance.
# Sets $script:DllEnumState (NONE / OK / FAILED) for the callers.
function Get-DllSuspects {
    $out = @()
    $anyRunning = $false; $anyFail = $false

    foreach ($hd in @(Get-Process -Name 'HD-Player' -ErrorAction SilentlyContinue)) {
        $anyRunning = $true
        $mods = $null
        try { $mods = @($hd.Modules) } catch { $anyFail = $true; continue }
        if (-not $mods -or $mods.Count -eq 0) { $anyFail = $true; continue }

        $exePath = $null; try { $exePath = $hd.MainModule.FileName } catch { }
        $hdDir = Get-EmulatorDir $exePath

        foreach ($m in $mods) {
            $path = $null; try { $path = $m.FileName } catch { continue }
            if (-not $path) { continue }
            if ($path.StartsWith('\\?\')) { $path = $path.Substring(4) }
            if ($exePath -and ($path -ieq $exePath)) { continue }      # the emulator's own executable

            $zone = Get-DllZone $path $hdDir
            if ($zone -eq 'System') { continue }                       # fast path: trusted folders are never touched

            $dllName = [System.IO.Path]::GetFileName($path)
            $isProxy = ($dllName -match $GraphicsProxyRegex)
            $reason  = $null
            $sig     = $null

            if ($zone -eq 'Emulator') {
                # Rule B: graphics proxy DLL inside the BlueStacks / MSI folder must be signed by a trusted vendor.
                if (-not $isProxy) { continue }
                $sig = Get-DllSignature $path
                if (-not ($sig.Valid -and ($sig.Signer -match $GraphicsSignerRegex))) {
                    $reason = "Graphics proxy DLL '$dllName' inside the emulator folder is NOT signed by Microsoft/BlueStacks/NVIDIA/AMD/Intel (signature: $($sig.Status))"
                }
            } else {
                # Rule A: module loaded from outside the trusted folders.
                $sig = Get-DllSignature $path
                if ($dllName -match $KnownCheatDllRegex) {
                    $reason = "Known hook/cheat DLL name '$dllName' loaded from outside the trusted folders (signature: $($sig.Status))"
                } elseif ($sig.Status -eq 'FileNotFound') {
                    $reason = "Module '$dllName' loaded from outside the trusted folders but its file is missing on disk (cannot verify signature)"
                } elseif (-not $sig.Valid) {
                    $kind = if ($isProxy) { 'Graphics proxy DLL' } else { 'DLL' }
                    $reason = "Unsigned $kind '$dllName' loaded from outside the trusted folders (signature: $($sig.Status))"
                }
            }

            if (-not $reason) { continue }                              # validly signed GPU/overlay/OS DLLs end here

            $hash = Get-DllHash $path $sig
            if ($KnownGoodDllHashes -contains $hash) { continue }       # organizer-verified legitimate file

            $signerShort = if ($sig.Signer) { $sig.Signer.Substring(0, [Math]::Min(80, $sig.Signer.Length)) } else { 'none' }
            $out += [pscustomobject]@{
                Key    = "dll:$($path.ToLowerInvariant()):$($hd.Id)"
                Name   = "$dllName [DLL inside HD-Player.exe]"
                ProcId = $hd.Id
                Path   = $path
                Reason = $reason
                Hash   = $hash
                Detail = "Zone=$zone | signature=$($sig.Status) | signer=$signerShort"
            }
        }
    }

    $script:DllEnumState = if (-not $anyRunning) { 'NONE' } elseif ($anyFail) { 'FAILED' } else { 'OK' }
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
# 4. SESSION CODE  (no prompts - the scan starts immediately)
# ---------------------------------------------------------------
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

# PREFETCH (v3.4): optimized Windows builds (AtlasOS, Ghost Spectre, ReviOS...) disable Prefetch / SysMain.
# When Prefetch is disabled, an empty folder is NORMAL, so the wipe checks run ONLY if it is really enabled.
Write-Host "[*] Checking Prefetch..." -ForegroundColor Cyan
try {
    $pfReg  = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters' -ErrorAction SilentlyContinue
    $pfMode = $null
    if ($pfReg -and $null -ne $pfReg.EnablePrefetcher) { $pfMode = [int]$pfReg.EnablePrefetcher }

    $sysMain    = Get-Service -Name 'SysMain' -ErrorAction SilentlyContinue
    $sysMainOff = ($sysMain -and ($sysMain.StartType -eq 'Disabled' -or $sysMain.Status -ne 'Running'))

    if ($null -eq $pfMode) {
        Add-Finding 'Prefetch' 'Prefetcher setting could not be read - Prefetch wipe checks skipped (0 points)' 0 -Level 'INFO'
    } elseif ($pfMode -eq 0) {
        Add-Finding 'Prefetch' 'Prefetcher disabled (EnablePrefetcher=0) - common on gaming/optimized Windows builds; wipe checks skipped (0 points)' 0 -Level 'INFO'
    } elseif ($sysMainOff) {
        Add-Finding 'Prefetch' 'SysMain service is disabled/stopped (no Prefetch files are written) - common on optimized Windows; wipe checks skipped (0 points)' 0 -Level 'INFO'
    } else {
        $pf = @(Get-ChildItem 'C:\Windows\Prefetch' -Filter *.pf -Force -ErrorAction Stop)
        if ($pf.Count -eq 0) {
            Add-Finding 'Prefetch' "Prefetch folder is empty while Prefetch is ENABLED (EnablePrefetcher=$pfMode) - possible wipe" $W.PrefetchEmpty -Level 'CRITICAL'
        } else {
            $oldest = $pf | Sort-Object CreationTime | Select-Object -First 1
            if ($oldest.CreationTime -gt (Get-Date).AddMinutes(-$PrefetchMinAgeMin)) {
                $ageMin = [int]((Get-Date) - $oldest.CreationTime).TotalMinutes
                Add-Finding 'Prefetch' "Fresh Prefetch wipe: oldest Prefetch file is only $ageMin min old (created $($oldest.CreationTime.ToString('yyyy-MM-dd hh:mm:ss tt'))) while Prefetch is ENABLED (EnablePrefetcher=$pfMode)" $W.PrefetchFresh -Level 'CRITICAL'
            }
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

# USN JOURNAL (v3.4): journals created days ago are normal (Windows install / update / cleanup).
# Flag ONLY a journal (re)created within the last $UsnRecentHrs hours, or journaling completely disabled.
Write-Host "[*] Checking USN journal..." -ForegroundColor Cyan
try {
    $usn = (& fsutil usn queryjournal C: 2>&1) -join "`n"
    if ($LASTEXITCODE -ne 0) {
        Add-Finding 'USN' 'USN journal is not active on C: (journaling disabled)' $W.UsnInactive
    } elseif ($usn -match 'ID\s*:\s*0x([0-9a-fA-F]+)') {
        $created = [DateTime]::FromFileTimeUtc([Convert]::ToInt64($Matches[1], 16)).ToLocalTime()
        $ageMin  = ((Get-Date) - $created).TotalMinutes
        if ($ageMin -ge -1 -and $ageMin -le ($UsnRecentHrs * 60)) {
            Add-Finding 'USN' "USN journal was recreated on $($created.ToString('yyyy-MM-dd hh:mm:ss tt')) ($([int]$ageMin) min before the scan - within the last $UsnRecentHrs h)" $W.UsnRecent
        }
        # Older than $UsnRecentHrs hours -> ignored (0 points).
    }
} catch { }

# KERNEL TEST-SIGNING + SECURE BOOT (v3.4)
Write-Host "[*] Checking kernel test-signing and Secure Boot..." -ForegroundColor Cyan
$testSignSource = $null
try {
    $sso = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control' -Name 'SystemStartOptions' -ErrorAction Stop).SystemStartOptions
    if ($sso -match '(?i)\bTESTSIGNING\b') { $testSignSource = 'SystemStartOptions - active in the current boot' }
} catch { }
if (-not $testSignSource) {
    try {
        $bcd = (& bcdedit /enum '{current}' 2>&1) -join "`n"
        if ($LASTEXITCODE -eq 0 -and $bcd -match '(?im)^\s*testsigning\s+(Yes|On|True)\s*$') {
            $testSignSource = 'bcdedit - enabled in the boot configuration (active after the next reboot)'
        }
    } catch { }
}
if ($testSignSource) {
    Add-Finding 'TestSigning' "Windows is in kernel TEST-SIGNING mode (unsigned kernel drivers allowed) - source: $testSignSource" $W.TestSigning
}

try {
    $sb = Confirm-SecureBootUEFI -ErrorAction Stop
    if (-not $sb) {
        Add-Finding 'SecureBoot' 'Secure Boot is disabled (informational only - never penalized, 0 points)' 0 -Level 'INFO'
    }
} catch {
    Add-Finding 'SecureBoot' 'Secure Boot state unavailable (Legacy BIOS or unsupported firmware) - informational only (0 points)' 0 -Level 'INFO'
}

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

Write-Host "[*] Checking emulator memory access, loaded DLLs, macros and overlays..." -ForegroundColor Cyan
$procs = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Id -ne $PID })

# Foreign memory handles on HD-Player.exe (validly signed Discord/OBS/NVIDIA/ShareX/Bandicam are ignored)
if (-not (Get-Process -Name 'HD-Player' -ErrorAction SilentlyContinue)) {
    Add-Finding 'MemoryHandle' 'HD-Player.exe is not running yet - handle and loaded-DLL checks will run in the live watchdog once the emulator opens' 0 -Level 'INFO'
}
$preHandles = @(Get-HandleSuspects)
foreach ($s in $preHandles) { Add-Finding 'MemoryHandle' "$($s.Detail)  [$(Hide-User $s.Path)]" $W.VmHandle }

# Injected / proxy DLLs inside HD-Player.exe (v3.5): Chams / Wallhack / Location-Hack panels
$preDll = @(Get-DllSuspects)
if ($preDll.Count -gt 0) {
    $dllItems = @($preDll | ForEach-Object { "$($_.Reason) | $(Hide-User $_.Path) | SHA-256 $($_.Hash)" })
    Add-Finding 'DllInjection' "Suspicious module(s) loaded inside HD-Player.exe: $($preDll.Count)" $W.InjectedDll $dllItems -Level 'CRITICAL'
} elseif ($script:DllEnumState -eq 'FAILED') {
    Add-Finding 'DllInjection' 'HD-Player.exe loaded-module list could not be read (emulator may still be starting) - the live watchdog keeps retrying (0 points)' 0 -Level 'INFO'
}

$ahk = @($procs | Where-Object { $_.ProcessName -like 'AutoHotkey*' })
if ($ahk.Count -gt 0) { Add-Finding 'Macro' "AutoHotkey running ($($ahk.Count) instance(s))" $W.AutoHotkey }

$preOverlays = @(Get-OverlaySuspects)
foreach ($s in $preOverlays) { Add-Finding 'Overlay' $s.Detail $W.OverlayUnsigned }

# ---------------------------------------------------------------
# 7. RISK SCORING + PRE-MATCH RESULT DISPLAY
# ---------------------------------------------------------------
$score       = [Math]::Min(100, [int](($script:Findings | Measure-Object Points -Sum).Sum))
$hasCritical = (@($script:Findings | Where-Object { $_.Level -eq 'CRITICAL' }).Count -gt 0)
if     ($hasCritical -or $score -ge 60) { $status = 'FLAGGED / HIGH RISK'; $level = 'CRITICAL'; $bg = 'Red';    $fg = 'White' }
elseif ($score -ge 25)                  { $status = 'WARNING';             $level = 'WARNING';  $bg = 'Yellow'; $fg = 'Black' }
else                                    { $status = 'CLEAN';               $level = 'CLEAN';    $bg = 'Green';  $fg = 'Black' }

# Saved so the POST-MATCH report can print the exact evidence (not just a count).
$script:PreMatchTime    = Get-Date
$script:PreMatchFlagged = @($script:Findings | Where-Object { $_.Level -ne 'INFO' })

$checks = [ordered]@{
    EventLog     = 'Event log wipe (Event 1102 / 104)'
    Prefetch     = 'Prefetch integrity'
    BAM          = 'Deleted executables (BAM history)'
    USN          = 'USN journal'
    TestSigning  = 'Kernel test-signing mode'
    SecureBoot   = 'Secure Boot'
    BlueStacks   = 'BlueStacks root / ADB flags'
    Macro        = 'Macros (AutoHotkey / BlueStacks scripts)'
    MemoryHandle = 'Memory handles on HD-Player.exe'
    DllInjection = 'Injected / proxy DLLs inside HD-Player.exe'
    Overlay      = 'Click-through overlay windows'
}

# Ultra-clean findings list (pre-match only):
#   - Nothing wrong  -> ONE green line.
#   - Something wrong -> only the flagged checks are expanded (details, paths, timestamps).
#   - Purely informational notes are shown as a short [INFO - CYAN] line (0 points).
function Write-FindingsList {
    $flagged = 0
    $notes   = @()

    foreach ($key in $checks.Keys) {
        $hits = @($script:Findings | Where-Object { $_.Category -eq $key })
        $real = @($hits | Where-Object { $_.Level -ne 'INFO' })
        $info = @($hits | Where-Object { $_.Level -eq 'INFO' })

        if ($real.Count -gt 0) {
            $flagged++
            foreach ($f in $real) {
                $lvl = if ($f.Level) { $f.Level } else { Get-Level $f.Points }
                Write-Badge $lvl ("{0}: {1}  (+{2})" -f $checks[$key], $f.Detail, $f.Points) $f.Items
            }
        }
        foreach ($f in $info) { $notes += ("{0}: {1}" -f $checks[$key], $f.Detail) }
    }

    if ($flagged -eq 0) { Write-Badge 'CLEAN' 'All system & emulator checks passed.' }
    foreach ($n in $notes) { Write-Badge 'INFO' $n }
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
    }
    if ($new.Count -gt 0) {
        if ($script:HdEverSeen) { Add-Timeline 'WARNING' 'Emulator' "HD-Player.exe started again (PID(s): $($new -join ','))" }
        else                    { Add-Timeline 'INFO'    'Emulator' "HD-Player.exe detected (PID(s): $($new -join ','))" }
    }
    if ($hdNow) { $script:HdEverSeen = $true }
    $script:HdPids  = $curPids
    $script:HdState = if ($hdNow) { 'RUNNING' } else { 'NOT RUNNING' }

    # 2. AutoHotkey launched mid-match (ordinary programs are intentionally NOT inspected)
    foreach ($p in @(Get-Process -Name 'AutoHotkey*' -ErrorAction SilentlyContinue)) {
        $key = $null; try { $key = "ahk:$($p.Id):$($p.StartTime.Ticks)" } catch { continue }
        if ($alerted.ContainsKey($key)) { continue }
        $alerted[$key] = $true
        $path = $null; try { $path = $p.Path } catch { }
        $stub = [pscustomobject]@{ Name = $p.ProcessName; ProcId = $p.Id; Path = $path; Detail = "PID $($p.Id)" }
        Invoke-CheatAlert $stub 'AutoHotkey launched mid-match' 'Macro'
    }

    # 3. New VM_READ / VM_WRITE handles on HD-Player.exe
    foreach ($s in @(Get-HandleSuspects)) {
        if ($alerted.ContainsKey($s.Key)) { continue }
        $alerted[$s.Key] = $true
        Invoke-CheatAlert $s 'Memory access to HD-Player.exe detected mid-match' 'MemoryHandle'
    }

    # 4. Injected / proxy DLL modules inside HD-Player.exe (v3.5)
    #    Trusted-folder modules are skipped without touching the disk and signatures are cached,
    #    so this check costs almost nothing per cycle.
    foreach ($s in @(Get-DllSuspects)) {
        if ($alerted.ContainsKey($s.Key)) { continue }
        $alerted[$s.Key] = $true
        Invoke-CheatAlert $s "Injected / proxy DLL inside HD-Player.exe detected mid-match: $($s.Reason)" 'DllInjection'
    }
    if ($script:DllEnumState -eq 'FAILED') {
        $script:DllFailStreak++
        if ($script:DllFailStreak -eq 3) {
            Add-Timeline 'WARNING' 'DllInjection' 'HD-Player.exe module list was unreadable for 3 consecutive scans - DLL check temporarily blind (retrying every cycle)'
        }
    } elseif ($script:DllEnumState -eq 'OK') {
        $script:DllFailStreak = 0
    }

    # 5. New click-through topmost overlays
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

# --- ULTRA-CLEAN POST-MATCH REPORT ----------------------------------------
#   Session verification is always shown. The exact pre-match findings, Scan
#   Continuity and Chronological Alerts are expanded ONLY when something is
#   wrong. If everything is fine, a single [CLEAN - GREEN] line is printed.
function Show-PostMatchReport($Integrity) {
    Clear-Host
    Show-Header 'POST-MATCH AUDIT REPORT'

    # 1. Session verification
    Write-Section '1. SESSION VERIFICATION'
    Write-Host ("  Session code : #$sessionCode   (must match the pre-match scan)") -ForegroundColor White
    Write-Host ("  Match start  : " + $script:MatchStartTime.ToString('yyyy-MM-dd hh:mm:ss tt')) -ForegroundColor White
    Write-Host ("  Match end    : " + $script:MatchEndTime.ToString('yyyy-MM-dd hh:mm:ss tt')) -ForegroundColor White
    Write-Host ("  Duration     : " + (Format-Span ($script:MatchEndTime - $script:MatchStartTime)) + "  (hh:mm:ss)") -ForegroundColor Yellow

    # 2. Exact pre-match evidence (WARNING / CRITICAL only; INFO notes are not repeated)
    $preFlagged = @($script:PreMatchFlagged)
    $preCrit    = @($preFlagged | Where-Object { $_.Level -eq 'CRITICAL' }).Count
    $preWarn    = @($preFlagged | Where-Object { $_.Level -eq 'WARNING'  }).Count
    if ($preFlagged.Count -gt 0) {
        Write-Section '2. PRE-MATCH FINDINGS (EXACT EVIDENCE)'
        Write-Host ("  Pre-match scan ran at {0}  |  risk score {1} / 100  |  {2}" -f $script:PreMatchTime.ToString('yyyy-MM-dd hh:mm:ss tt'), $score, $status) -ForegroundColor White
        foreach ($f in $preFlagged) {
            $lbl = if ($checks.Contains($f.Category)) { $checks[$f.Category] } else { $f.Category }
            Write-Badge $f.Level ("{0}: {1}  (+{2})" -f $lbl, $f.Detail, $f.Points) $f.Items -All
        }
    }

    # Mid-match / post-match suspicious events (integrity events are covered by the continuity section;
    # the pre-match summary line is covered by the exact evidence above)
    $alerts = @($script:TimelineLog |
                Where-Object { $_.Level -ne 'INFO' -and $_.Category -ne 'Integrity' -and $_.Category -ne 'PreMatch' } |
                Sort-Object Time)
    $nCrit = @($alerts | Where-Object { $_.Level -eq 'CRITICAL' }).Count
    $nWarn = @($alerts | Where-Object { $_.Level -eq 'WARNING'  }).Count

    # 3. Scan continuity - shown only when tampered
    if ($Integrity.Suspicious) {
        Write-Section '3. SCAN CONTINUITY'
        Write-Badge 'CRITICAL' 'TAMPERED - Process Suspension / Tampering Detected' $Integrity.Reasons
    }

    # 4. Chronological alerts - shown only when there are any
    if ($alerts.Count -gt 0) {
        Write-Section '4. CHRONOLOGICAL ALERTS (DURING / AFTER THE MATCH)'
        foreach ($e in $alerts) { Write-TimelineLine $e }
    }

    # Overall verdict
    Write-Host ''
    Write-Host (' ' + ('=' * 78)) -ForegroundColor Cyan
    if ($nCrit -gt 0 -or $preCrit -gt 0 -or $Integrity.Suspicious -or $score -ge 60) {
        Write-Host '  OVERALL: [CRITICAL - RED]  Review required - see flagged items above.  ' -ForegroundColor White -BackgroundColor Red
    } elseif ($nWarn -gt 0 -or $preWarn -gt 0 -or $script:HdPlayerInterruptions -gt 0) {
        Write-Host '  OVERALL: [WARNING - YELLOW]  Moderator judgment needed.  ' -ForegroundColor Black -BackgroundColor Yellow
    } else {
        Write-Badge 'CLEAN' 'All system & emulator checks passed.'
    }
    Write-Host (' ' + ('=' * 78)) -ForegroundColor Cyan
    Write-Host ''
}

# ---------------------------------------------------------------
# 9. START THE MATCH WATCHDOG AUTOMATICALLY (no ENTER required)
#    The pre-match result above stays on screen; the watchdog banner and
#    the ticking [WATCHDOG ACTIVE] line are printed directly below it.
# ---------------------------------------------------------------

# Suspects already shown in the pre-match scan are not re-alerted every cycle.
$alerted = @{}
foreach ($s in ($preHandles + $preOverlays + $preDll)) { $alerted[$s.Key] = $true }
foreach ($p in $ahk) { try { $alerted["ahk:$($p.Id):$($p.StartTime.Ticks)"] = $true } catch { } }

$script:HdPids     = @(Get-Process -Name 'HD-Player' -ErrorAction SilentlyContinue | ForEach-Object { $_.Id })
$script:HdEverSeen = ($script:HdPids.Count -gt 0)
$script:HdState    = if ($script:HdEverSeen) { 'RUNNING' } else { 'NOT RUNNING' }

$script:MatchStartTime = Get-Date
$script:LastTick       = Get-Date
Add-Timeline 'INFO' 'Session' "Match watchdog STARTED automatically (session #$sessionCode, scan every ${WatchdogSeconds}s)"
$preLevel = if ($hasCritical -or $score -ge 60) { 'CRITICAL' } elseif ($score -ge 25) { 'WARNING' } else { 'INFO' }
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
                "SESSION    : #$sessionCode",
                'Possible process suspension or tampering (or the PC went to sleep).')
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

    # A never-seen emulator is logged as an alert.
    if (-not $script:HdEverSeen) {
        Add-Timeline 'WARNING' 'Emulator' 'HD-Player.exe was never seen running during the match'
    }

    $integrity = Get-ScanIntegrity
    if ($integrity.Suspicious) {
        Add-Timeline 'CRITICAL' 'Integrity' ('Process Suspension / Tampering Detected: ' + ($integrity.Reasons -join ' '))
    }

    Show-PostMatchReport $integrity
}
