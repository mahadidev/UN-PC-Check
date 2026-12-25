<#
=====================================================================
 UN_AntiCheat.ps1  (v5.11 - HYBRIDCLR ADB + ANTI-BYPASS TAMPER + ADS + STRIPPED OS)

 For: BlueStacks 4/5, MSI App Player, LDPlayer, MEmu, SmartGaGa
 Run: Elevated, 64-bit Windows PowerShell (console, not ISE)

 [OFFLINE MODE] Zero data leaves your PC. All results are displayed
 locally for live moderator review.

 v5.9 UPGRADES (Independent Signals + Background Demotions)
   - Independent-signal rule: the 2 signals must come from DIFFERENT
     evidence sources (e.g. handle + injected DLL, config tamper + live
     handle). Same-file fabricated pairs (ConfigTamper+EmuPath,
     Handle+Unsigned, DriverLoaded+Unsigned, OverlayHide+Unsigned,
     Inject+ProxyDll-from-one-DLL) no longer corroborate alone.
   - Remaining single-flag CRITICALs all route through the engine:
     DSE OFF / kernel DEBUG, OBB tamper, Free Fire APK debuggable/testkey,
     root artifacts, /data/local/tmp, FPGA DMA, Event 7045, hosts/Fake-Lag,
     self-integrity debugger - each now needs a second independent signal
     before FAIL.
   - Background/PC-only checks demoted to INFO (never score, never flip
     PASS->REVIEW): DNS cache, USB unplug (2h), Defender threats/PUPs,
     clock changes, VPN adapters, HID devices, mouse curves, event-log
     wipes, Prefetch/USN wipe notes. Critical background evidence still
     shows - just as cyan INFO notes.

 v5.8 UPGRADES (False-Positive Fix)
   - 2-SIGNAL CORROBORATION ENGINE: an item is CRITICAL (FAIL) only
     when 2+ independent behavioural signals coincide (unsigned +
     handle/inject, proxy DLL in emulator, unsigned driver, ...) or
     it is a curated exact known-panel match. A single signal is
     WARNING at most. One execution (BAM/RecycleBin/USN/Prefetch/PCA/
     ShimCache) now counts as ONE signal, not 5-6 separate findings.
   - RELEVANCE SCOPING: items with no connection to the emulator /
     Free Fire (Desktop portable exe, Genshin driver, ReShade in a
     game folder, ...) are suppressed with only an anonymous count.
   - NAME-KEYWORD DEMOTION: bare keywords (bypass/headshot/spoofer/
     stream mode/macro ff) no longer trigger findings alone; they only
     prioritise. Allowlist checks now run BEFORE the keyword branch.
   - Driver owner check: known dual-use drivers (Afterburner
     RTCore64, CPU-Z, Genshin mhyprot, ...) are INFO when owner-known.
   - Built-in feature fixes: BlueStacks' own HD-Adb.exe exempt,
     RepeatedTap threshold 4 -> 20, Interception counts only when
     loaded, signed OBS/Discord stream-mode (0x11) exempt, signed
     mouse tools (Logitech/Bloody/XMouseButtonControl) INFO,
     Process Lasso INFO.
   - Noise cuts: per-category score caps (max 3 scored entities per
     category), timeline dedup, post-match timeline capped at 25
     lines, HTML evidence capped at 4 items + visible score, dead
     code (Get-DeletedExes, Get-ChromeFlagSuspects) removed.
   - HARD allowlist blocking (Wait-AllowlistClean) is UNCHANGED.
   - Rollback: set $script:UseCorroborationEngine = $false to restore
     v5.7 behaviour. Versioned backup: UN_AntiCheat.v57.bak.

 v4.1 UPGRADES
   - PASS / REVIEW / FAIL verdicts + compact Checks Ran table (Ran/Failed/Skipped).
   - SIGNATURE-BASED TRUST: Verifies Authenticode signatures against approved
     signers ($TrustedSignerRegex) for emulator memory handles.
   - CAPTURE-HIDDEN OVERLAY DETECTION: Flags WDA_EXCLUDEFROMCAPTURE windows
     (GetWindowDisplayAffinity != 0) as REVIEW with process & signer details.
   - MULTI-MONITOR CHECK: Prompts for mirrored/single display at startup and
     alerts if switched back to extended mid-match.
   - HANDLE CHECK UPGRADE: Checks VM_READ/VM_WRITE/CREATE_THREAD/DUP_HANDLE
     (0x72) and includes LdVBoxHeadless / Ld9BoxHeadless.
   - MIDDLE-GROUND SECTION 5: Event Log wipe (last 2h -> REVIEW), Prefetch /
     Defender / SecureBoot / TestSigning (-> INFO), Signed BYOVD drivers
     like RTCore64/MsIo64 (-> INFO), unsigned/cheat kernel drivers (-> FAIL).
   - ACTIVE ADB CHECK: Flags adb.exe / HD-Adb.exe and ports 5037 / 5555.
 v4.8 UPGRADES
   - PRE-MATCH ADB ANDROID INSPECTOR: Temporarily scans inside Android via ADB
     (installed 3rd-party APKs, Free Fire installer/integrity, hidden su/KernelSU/
     Magisk root, and Android SYSTEM_ALERT_WINDOW overlay permissions).
   - ADB LOCKDOWN GATE: Prompts player to turn OFF ADB after the Android scan
     and verifies ADB config/ports/processes are OFF before proceeding.
   - LIVE MID-MATCH ADB WATCHDOG: Immediately alerts if ADB is re-enabled mid-match.
   - MEMU CONFIG CHECK: Inspects MEmu VM configs for root/ADB flags.
 v4.9 UPGRADES
   - MOBILE / LAN / USB LINK CHECK: Detects USB-debugging phones, LAN/WiFi
     inbound connections to ADB ports, and phone-mirror apps (scrcpy/Vysor/etc.).
   - IMGUI, DEBUGGER, DSE & DMA CHECKS: Detects ImGui cheat menu windows,
     attached debuggers (emulator or scanner), Driver Signature Enforcement OFF,
     and Xilinx FPGA DMA cards (PCI\VEN_10EE).
   - SELF-PROTECTION & CLOCK DRIFT: Detects untrusted write handles to scanner,
     system clock tampering (Stopwatch vs UTC), timeout-safe ADB execution, and
     BelowNormal priority so game FPS is unaffected.
 v5.3 UPGRADES
   - SHIMCACHE (AppCompatCache) FORENSICS: Decodes Windows 10/11 kernel
     AppCompatCache registry stream (read-only, cleaner-resistant) for deleted
     cheat loaders & masqueraded system binaries.
   - ADB APK CERT & OBB TIMESTAMP AUDIT: Verifies Free Fire APK debuggable/
     testkey signing cert digest, checks OBB/gameassetbundles recent timestamps,
     fixes /data/local/tmp regex & OBB quoting, and adds SmartGaGa ADB paths.
   - VISIBILITY & HARDENING: Global $script:CheckErrors tracking, USB Event 1006
     XML model/serial extraction, FSW dedup pruning, try/finally handle safety.
 v5.1 / v5.2 BASE
   - TIERED WATCHDOG (LOW FPS IMPACT): Splits live scans into Fast (5s),
     Medium (20s: handles/DLL/overlay/ImGui), and Slow (60s: kernel drivers).
   - WATCHDOG PROFILING & STALL FIX: Measures per-scan duration (avg/max ms),
     catches mid-scan freezes, and reports metrics in Post-Match Audit Report.
   - FILESYSTEMWATCHER OPTIMIZATION: 64KB buffer, FileName-only NotifyFilter,
     browser/GPU cache exclusion, and buffer overflow detection.
   - EVIDENCE ENRICHMENT: Adds cached SHA-256, Parent Process, and Original
     Filename mismatch to CRITICAL alerts; fixes RecycleBin/ProxyDll display.
=====================================================================
#>

# ---------------------------------------------------------------
# CONFIGURATION (Organizers edit this section)
# ---------------------------------------------------------------
$script:Version              = '5.11'
$WatchdogSeconds     = 5      # Fast watchdog tick (Medium=20s, Slow=60s)
$BamLookbackHrs      = 48     # How far back to examine BAM entries
$PrefetchMinAgeMin   = 15     # Oldest prefetch file must be older than this
$UsnRecentHrs        = 2      # USN journal flagged if recreated within this many hours
$MaskUserNames       = $true  # Show C:\Users\<user>\... instead of real Windows user name
$DefenderLookbackHrs = 48     # How far back to report Defender detections

# Target Emulator Processes (without .exe)
$TargetEmulators     = @('HD-Player', 'Bluestacks', 'dnplayer', 'LdVBoxHeadless', 'Ld9BoxHeadless', 'MEmuHeadless', 'AndroidProcess')

# Scan Integrity Check
$ScanTolerance       = 0.80   # Completed scans must be >= 80% of expected scans
$StallThresholdSec   = 30     # Gap longer than this = frozen/suspended

# Unsigned files under these path prefixes are tolerated by overlay / handle checks
$UnsignedAllowList = @() # Path-prefix trust removed in v4.7 (signature-based trust only)
# Exact known unsigned CEF browser DLLs inside BlueStacks 4 (CefData only)
$KnownUnsignedCefRegex = '(?i)^C:\\ProgramData\\BlueStacks\\CefData\\(libcef|chrome_elf)\.dll$'

$TrustWindowsApps             = $true
$WindowsAppsRequireRegistered = $true

# Deleted BAM entries matching any of these patterns are ignored
$BamIgnorePatterns = @(
    'MicrosoftEdgeUpdate', 'msedgewebview2', 'GoogleUpdate', 'Update\.exe', 'squirrel', 'setup', 'install', 'unins',
    'chrome_installer', 'OneDriveSetup', 'dismhost', 'MpCmdRun',
    'VC_redist\.(x86|x64)\.exe', 'wixstdba\.exe', 'python-\d+\.\d+\.\d+(-amd64)?\.exe',
    'MSI Center\.exe', 'AppData\\Local\\Packages\\9426MICRO-STARINTERNATIONAL',
    'AppData\\Local\\Discord\\app-', '\\\{[0-9A-Fa-f-]{36}\}\\\.(cr|be|ba)\\',
    'ProcessLasso', 'ProcessGovernor', 'reshade', 'enbseries', 'ReShade', 'CPUID\\CPU-Z', 'MSI Afterburner',
    'RivaTuner', 'Geforce Experience', 'HWiNFO', 'mhyprot', 'HoYoverse', 'Genshin',
    'XMouseButtonControl', 'OscarEditor', 'MacroGamer'
)
$BamIgnoreRegex = '(?i)(' + ($BamIgnorePatterns -join '|') + ')'
$BenignFileIgnoreRegex = '(?i)(MicrosoftEdgeUpdate|msedgewebview2|GoogleUpdate|Update\.exe|squirrel|setup|install|unins|redist|directx|dotnet|driver|mouse|keyboard|bluestacks|msi\s?app|ldplayer|memu|nvidia|geforce|amd|radeon|intel|realtek|steam|riot|valorant|epicgames|chrome|msedge|firefox|brave|opera|discord|obs-studio|obs64|medal|spotify|zoom|telegram|whatsapp|winrar|7z\d*|afterburner|rtss|lghub|razer|corsair|steelseries|dismhost|MpCmdRun|wixstdba|python-\d|reshade|enb\b|enbseries|processlasso|processgovernor|cpuid|cpu-z|hwinfo|mhyprot|hoyoverse|genshin|xmousebuttoncontrol|oscar-editor|macrogamer|rewasd|interception|rawaccel|windivert|taskbarx|memreduct|everything\\.exe|powertoys|lightshot|sharex|translucenttb)'
$SafeHistoryFolderRegex = '(?i)^[A-Z]:\\(Program Files( \(x86\))?|Windows|Riot Games|Steam|SteamLibrary|Epic Games|ProgramData\\(Microsoft|Package Cache|BlueStacks[^\\]*|MSI[^\\]*|NVIDIA[^\\]*|AMD|Intel))\\|\\AppData\\(Local\\(Programs|Packages|Discord|Google|Microsoft|Medal|Steam|EpicGamesLauncher|Riot Games|BraveSoftware|Opera Software|Mozilla|Spotify|Zoom|Telegram Desktop|WhatsApp|GitHubDesktop)|Roaming\\(Spotify|Discord|Zoom|Telegram Desktop|Microsoft|Mozilla))\\'

# Defender exclusion rules
$DefenderPlatformRegex   = '(?i)^[A-Z]:\\((Program Files( \(x86\))?|ProgramData)\\)?(BlueStacks[^\\]*|MSI App Player|LDPlayer[^\\]*|Microvirt|Steam|SteamLibrary|Epic Games|Riot Games)(\\|$)'
$DefenderUserFolderRegex = '(?i)\\(Desktop|Downloads|Temp|AppData|Documents)(\\|$)'

# Processes allowed to hold memory handles to Emulator processes
# Path-less fallback restricted ONLY to protected Windows kernel/system processes
$TrustedSystemRegex   = '^(Idle|System|Registry|Memory Compression|csrss|lsass|services|wininit|winlogon|smss|svchost|MsMpEng|MpDefenderCoreService|DefenderSessionHelper|NisSrv|vmmem.*)$'
# Approved Authenticode signers for signature-based handle trust (prevents renamed unsigned cheats)
$TrustedSignerRegex   = '(?i)(^(Microsoft )?Windows Store package$|^Microsoft Windows OS Binary$|(^|,\s*)CN="?(Microsoft Corporation|Microsoft Windows|BlueStack Systems(,? Inc\.?)?|MICRO-STAR INTERNATIONAL[^,\"]*|XuanZhi[^,\"]*|LDPlayer[^,\"]*|Microvirt[^,\"]*|NVIDIA Corporation|Advanced Micro Devices(,? Inc\.?)?|Intel Corporation|Medal B\.V\.|MedalTV|Medal Inc\.|Discord Inc\.?|OBS Project|Hugh Bailey|Valve Corp\.?|Valve|Riot Games(,? Inc\.?)?|Epic Games(,? Inc\.?)?|Google LLC|Logitech[^,\"]*|Razer[^,\"]*|Corsair[^,\"]*|SteelSeries[^,\"]*|ASUSTeK[^,\"]*|Giga-Byte[^,\"]*|Realtek[^,\"]*|Spotify[^,\"]*|Brave Software[^,\"]*|Opera Norway[^,\"]*|Mozilla[^,\"]*|Telegram[^,\"]*|Zoom Video[^,\"]*|Adobe[^,\"]*|GitHub[^,\"]*|Python Software Foundation|Bitdefender|Kaspersky[^,\"]*|ESET[^,\"]*|Guru3D|RealTemp[^,\"]*|CPUID[^,\"]*|Hardware Info[^,\"]*)"?(,|$))'

# ---------------------------------------------------------------
# ALLOWLIST MODE (HARD MODE) - ADD APPROVED APPS HERE ONE BY ONE
# Each entry requires: VALID signature + Signer match + PathRegex match
# ---------------------------------------------------------------
$AllowlistMode = $false  # Set dynamically at startup (SOFT = $false, HARD = $true)
$AllowedApps = @(
    @{ Name='Discord';        Signer='Discord Inc';          PathRegex='\\AppData\\Local\\Discord\\app-' },
    @{ Name='Chrome';         Signer='Google LLC';           PathRegex='(^([A-Z]:\\Program Files( \(x86\))?)|\\AppData\\Local)\\Google\\Chrome\\' },
    @{ Name='BlueStacks';     Signer='BlueStack';            PathRegex='^[A-Z]:\\(Program Files\\)?BlueStacks' },
    @{ Name='MSI App Player'; Signer='(BlueStack|MICRO-STAR|\bMSI\b)'; PathRegex='^[A-Z]:\\(Program Files\\)?(BlueStacks_msi|MSI App Player)' },
    @{ Name='MSI Center';     Signer='MICRO-STAR INTERNATIONAL'; PathRegex='^C:\\Program Files( \(x86\))?\\MSI\\' },
    @{ Name='LDPlayer';       Signer='(XuanZhi|LDPlayer)';   PathRegex='LDPlayer' },
    @{ Name='MEmu';           Signer='Microvirt';            PathRegex='Microvirt' },
    @{ Name='Spotify';        Signer='Spotify';              PathRegex='\\AppData\\Roaming\\Spotify\\' },
    @{ Name='Spotify Store';  Signer='(Microsoft|Windows Store|9E3C2D6E)'; PathRegex='^C:\\Program Files\\WindowsApps\\SpotifyAB' },
    @{ Name='Medal';          Signer='(Medal B\.V\.|MedalTV|Medal Inc\.|Medal\.tv|\bMedal\b)'; PathRegex='\\AppData\\Local\\Medal\\' },
    @{ Name='OBS Studio';     Signer='(OBS Project|Hugh Bailey)'; PathRegex='obs-studio' },
    @{ Name='NVIDIA';         Signer='NVIDIA';               PathRegex='^C:\\(Program Files|Windows)\\' },
    @{ Name='AMD';            Signer='Advanced Micro Devices'; PathRegex='^C:\\(Program Files|Windows)\\' },
    @{ Name='Intel';          Signer='Intel';                PathRegex='^C:\\(Program Files|Windows)\\' }
)

$RemoteControlRegex = '(?i)^(AnyDesk|TeamViewer.*|remoting_host|RustDesk|parsecd|parsec|UltraViewer.*|Supremo|scrcpy.*|vysor.*|airdroid.*|apowermirror.*|letsview.*|mobizen.*|spacedesk.*)$'
$LolBinRegex        = '(?i)^(cmd|wscript|cscript|mshta|regsvr32|rundll32|powershell|pwsh|msiexec)$'
$ShortLivedNoisyProcRegex = '(?i)^(conhost|backgroundtaskhost|svchost|dllhost|taskhostw|taskhost.*|taskeng|wmiprvse|searchprotocolhost|searchfilterhost|runtimebroker|smartscreen|consent|werfault|wermgr|compattelrunner|sppsvc|audiodg|tiworker|trustedinstaller|msiexec|rundll32|cmd|powershell|pwsh|reg|sc|net|net1|find|findstr|where|whoami|ping|timeout|choice|cscript|wscript|wevtutil|schtasks|tasklist|wuauclt|usoclient|usocoreworker|mousocoreworker|musnotification|sihclient|mpcmdrun|msmpeng|nissrv|dismhost|cleanmgr|devicecensus|gamebarpresencewriter|crossdeviceresume|ctfmon|textinputhost|filecoauth|comppkgsrv|uieorchestrator.*|securityhealthhost|ucpdmgr|speechmodeldownload|defrag|disksnapshot|dstokenclean|dmclient|ngentask|ngen|mscorsvw|apphostregistrationverifier|elevation_service|sdbinst|waasmedicagent|mobsync|backgrounddownload|chrmstp|crashpad_handler|software_reporter_tool|braveupdate|discordhookhelper.*|nvoawrappercache|oawrapper|ffmpeg|ffprobe|git|node|adb|hd-adb|nox_adb|notepad|chrome|msedge|firefox|opera|brave|discord|nvcontainer|nvdisplay\.container|nvidia.*|amdrsserv|obs64|medal|steam.*|explorer|sihost|fontdrvhost|dwm|csrss|lsass|services|smss|wininit|winlogon|spoolsv|searchindexer|taskmgr|prevhost|pickerhost|openconsole|windowsterminal|hd-player|hd-frontend|hd-agent|bstksvc|dnplayer|memu.*|projecttitan|googleupdate|microsoftedgeupdate)$'
$WatchFileExts      = @('.exe', '.dll', '.sys', '.bat', '.ps1', '.apk')

# ---------------------------------------------------------------
# KERNEL DRIVER & BYOVD INSPECTION SETTINGS
# ---------------------------------------------------------------
# Known vulnerable drivers commonly abused by kernel cheats (BYOVD)
$ByovdDriverRegex = '(?i)^(iqvw64e|iqvw64|capcom|mhyprot|mhyprot2|mhyprot3|dbk64|dbk32|kprocesshacker|dbutil_2_3|ene|zam64|zamguard64|gdrv|rtcore64|atszio64|cpuz141|msio64|winring0x64|phymemx64|physmem|inpoutx64|winio64|asio|hw|glckio2|ntiolib_x64)\.sys$'

# ---------------------------------------------------------------
# LOADED-DLL INSPECTION SETTINGS
# ---------------------------------------------------------------
$DllWinRoot = (($env:SystemRoot).TrimEnd('\') + '\')
$DllSystemRoots = @('C:\Windows\', 'C:\Program Files\Common Files\', $DllWinRoot)
$DllWindowsWritableSubdirs = @(
    'Temp\', 'Tasks\', 'tracing\', 'ServiceProfiles\', 'Registration\CRMLog\',
    'System32\spool\drivers\color\', 'System32\Tasks\', 'SysWOW64\Tasks\',
    'debug\WIA\', 'System32\FxsTmp\', 'System32\com\dmp\'
) | ForEach-Object { $DllWinRoot + $_ }

$DllEmulatorPrefixes = @(
    'C:\Program Files\BlueStacks',
    'C:\ProgramData\BlueStacks',
    'C:\Program Files\MSI App Player',
    'C:\LDPlayer',
    'C:\Program Files\LDPlayer',
    'C:\Program Files\Microvirt'
)

$TrustSignedInstallDir = $true
$EmulatorSignerRegex   = '(?i)(BlueStack|MICRO-STAR|\bMSI\b|XuanZhi|LDPlayer|Microvirt)'

$GraphicsProxyRegex  = '(?i)^(opengl32|d3d11|d3d9|dxgi|glew32)\.dll$'
$GraphicsSignerRegex = '(?i)(Microsoft|BlueStack|NVIDIA|Advanced Micro Devices|\bAMD\b|\bIntel\b)'
$KnownGoodDllHashes  = @()

# ---------------------------------------------------------------
# v5.8 2-SIGNAL CORROBORATION ENGINE
# ---------------------------------------------------------------
# Rollback switch: $false restores v5.7 behaviour (direct Add-Finding).
$script:UseCorroborationEngine = $true
# Behavioural signal IDs (name keywords are NOT a signal - only a NameHit hint)
$BehaviourSignalIds = @('Unsigned','Handle','Inject','ProxyDll','EmuPath','ConfigTamper','DriverLoaded','OverlayHide','ControlChannel','ExecTrace','KnownExact')
# Curated exact known-panel matches (exact filename / hash equality ONLY - never substrings)
$TierAExactNames = @('ninjahax.exe','nexorahax.exe','ninja_hax.exe','ninjahax_panel.exe','nexora_panel.exe','ffpanel.exe','ff_hax.exe','ninjahax_panel.exe','modpanel.exe','aimbotpanel.exe','cheatpanel.exe','externalpanel.exe')
$TierAExactHashes = @()
# Emulator / Free Fire relevance roots (tuned per known emulator installs + HD-Adb parent dirs)
$EmulatorPathRegex = '(?i)(BlueStacks|BlueStacks_nxt|BlueStacks_msi\d|MSI App Player|LDPlayer|MEmu|Microvirt|SmartGaGa|ProjectTitan|Nox|com\.dts\.freefire|Free Fire)'
$FFPathRegex = '(?i)(com\.dts\.freefire|Free Fire|Garena.*freefire|FreeFire)'
# Per-category score ceilings: beyond these, extra entities add no points (only info lines)
$CategoryCaps = @{ Panels=30; Handles=30; Dlls=30; ImGui=20; Config=25; Drivers=40; Execution=25; Overlay=25; SelfInt=25 }
# Known dual-use driver owners (owner-known + loaded = INFO unless it also touches Free Fire)
$DualUseDriverOwners = @(
    @{ File='mhyprot(.sys)?$'; Owner='HoYoverse/Genshin anti-cheat' },
    @{ File='rtcore64\.sys$'; Owner='MSI Afterburner / RivaTuner' },
    @{ File='cpuz14\d\.sys$'; Owner='CPU-Z (CPUID)' },
    @{ File='msio64\.sys$'; Owner='MSI Afterburner / Dragon Center' },
    @{ File='ene\.sys$'; Owner='ENE eKophy / RGB' },
    @{ File='dbutil_2_3\.sys$'; Owner='Dell / Gigabyte RGB' },
    @{ File='rtcore\.sys$'; Owner='MSI Afterburner' },
    @{ File='hwmonitor\.sys$'; Owner='HWiNFO' },
    @{ File='glckio2\.sys$'; Owner='GIGABYTE RGB Fusion' }
)
# 5 execution-trace sources collapse into ONE ExecTrace signal per file
$ExecutionTraceSources = @('BAM','RecycleBin','USN','Prefetch','PcaLog','ShimCache')
$script:SignalStore = @{}
$script:SuppressedCount = 0
$script:TimelineSeen = @{}

# ---------------------------------------------------------------
# SCORING WEIGHTS
# ---------------------------------------------------------------
$W = @{
    EventLogCleared   = 60
    PrefetchEmpty     = 50
    PrefetchFresh     = 50
    BamDeletedFirst   = 60
    BamDeletedExtra   = 10
    UsnInactive       = 35
    UsnRecent         = 30
    TestSigning       = 60
    KernelDriver      = 75
    DefenderExclusion = 25
    DefenderThreat    = 25
    EmuRoot           = 60
    EmuAdb            = 35
    VmHandle          = 70
    InjectedDll       = 80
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
try { (Get-Process -Id $PID -ErrorAction Stop).PriorityClass = 'BelowNormal' } catch { }

try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

# Copilot-CLI style 3D ANSI Shadow logo (pure ASCII source -> runtime Unicode block glyphs, zero packages)
$script:UnLogoRows = @(
    '##]   ##] ###]   ##] ##]  ##] ###]   ##]  ######]  ##]    ##] ###]   ##]'
    '##|   ##| ####]  ##| ##| ##[} ####]  ##| ##[===##] ##|    ##| ####]  ##|'
    '##|   ##| ##[##] ##| #####[}  ##[##] ##| ##|   ##| ##| #] ##| ##[##] ##|'
    '##|   ##| ##|{##]##| ##[=##]  ##|{##]##| ##|   ##| ##|###]##| ##|{##]##|'
    '{######[} ##| {####| ##|  ##] ##| {####| {######[} {###[###[} ##| {####|'
    ' {=====}  {=}  {===} {=}  {=} {=}  {===}  {=====}   {==}{==}  {=}  {===}'
)

function Write-UnLogoLine([string]$EncodedRow, [string]$BlockColor = 'White', [string]$ShadowColor = 'DarkGray') {
    $blk = [char]0x2588
    $map = @{ '#' = $blk; ']' = [char]0x2557; '|' = [char]0x2551; '=' = [char]0x2550; '}' = [char]0x255D; '[' = [char]0x2554; '{' = [char]0x255A }
    Write-Host '    ' -NoNewline
    $buf = ''; $isBlk = $false; $started = $false
    foreach ($ch in $EncodedRow.ToCharArray()) {
        $key = [string]$ch
        $curBlk = ($key -eq '#')
        $glyph = if ($map.ContainsKey($key)) { $map[$key] } else { $ch }
        if (-not $started) {
            $isBlk = $curBlk; $started = $true; $buf = [string]$glyph
        } elseif ($curBlk -eq $isBlk -or $key -eq ' ') {
            $buf += $glyph
        } else {
            Write-Host $buf -NoNewline -ForegroundColor ($(if ($isBlk) { $BlockColor } else { $ShadowColor }))
            $isBlk = $curBlk; $buf = [string]$glyph
        }
    }
    if ($buf) {
        Write-Host $buf -NoNewline -ForegroundColor ($(if ($isBlk) { $BlockColor } else { $ShadowColor }))
    }
    Write-Host ''
}

function Write-UnLogoFrame([string]$BlockColor = 'White', [string]$ShadowColor = 'DarkGray', [string]$FrameColor = 'Gray', [string]$TextColor = 'White') {
    $tl = [char]0x250C; $tr = [char]0x2510; $bl = [char]0x2514; $br = [char]0x2518
    $hz = [string]([char]0x2500); $vt = [string]([char]0x2502)
    $topBar = ' ' + $tl + ($hz * 3) + (' ' * 68) + ($hz * 3) + $tr
    $botBar = ' ' + $bl + ($hz * 3) + (' ' * 68) + ($hz * 3) + $br
    $welTxt = '  Welcome to'
    $subTxt = "F A M I L Y   |   ANTI-CHEAT v$($script:Version)  "

    Write-Host $topBar -ForegroundColor $FrameColor
    Write-Host (' ' + $vt) -NoNewline -ForegroundColor $FrameColor
    Write-Host $welTxt.PadRight(74) -NoNewline -ForegroundColor $TextColor
    Write-Host $vt -ForegroundColor $FrameColor
    foreach ($r in $script:UnLogoRows) {
        Write-UnLogoLine $r $BlockColor $ShadowColor
    }
    Write-Host (' ' + $vt) -NoNewline -ForegroundColor $FrameColor
    Write-Host $subTxt.PadLeft(74) -NoNewline -ForegroundColor $TextColor
    Write-Host $vt -ForegroundColor $FrameColor
    Write-Host $botBar -ForegroundColor $FrameColor
}

function Write-UnMissionNotice([switch]$ShowOfflineBadge) {
    $dot = [char]0x00B7
    Write-Host (" Version $($script:Version)  $dot  100% Offline  $dot  Read-Only Audit") -ForegroundColor Gray
    Write-Host ''
    Write-Host ' Trying to keep the Bangladesh Free Fire Community clean and fair.' -ForegroundColor White
    Write-Host ' Nothing flagged does NOT prove a player is fair, and a flag alone does NOT' -ForegroundColor Gray
    Write-Host ' prove a player is a cheater. Enough solid proof is required before deciding' -ForegroundColor Gray
    Write-Host ' fair or cheater - the final decision always rests with the Moderator.' -ForegroundColor Gray
    if ($ShowOfflineBadge) {
        Write-Host ''
        Write-Host ' [OFFLINE MODE] Zero data leaves your PC. All results are displayed locally.' -ForegroundColor Green
    }
    Write-Host (' ' + (([string]([char]0x2500)) * 76)) -ForegroundColor DarkGray
}

$script:HeaderPinned    = $false
$script:HeaderBottomRow = 0

function Initialize-PinnedHeader {
    Clear-Host
    Write-UnLogoFrame 'White' 'DarkGray' 'Gray' 'White'
    Write-UnMissionNotice
    $script:HeaderPinned = $true
    try { $script:HeaderBottomRow = [Console]::CursorTop } catch { $script:HeaderBottomRow = 0 }
}

function Get-SystemSecurityPosture {
    $rows = New-Object System.Collections.ArrayList

    # 1. Secure Boot (UEFI)
    $sbVal = 'LEGACY BIOS / N/A'; $sbState = 'WARN'
    try {
        $sbOk = Confirm-SecureBootUEFI -ErrorAction Stop
        if ($sbOk) { $sbVal = 'ON';  $sbState = 'OK' }
        else       { $sbVal = 'OFF'; $sbState = 'WARN' }
    } catch {
        $sbVal = 'LEGACY BIOS / N/A'; $sbState = 'WARN'
    }
    [void]$rows.Add([pscustomobject]@{ Label = 'Secure Boot (UEFI)'; Value = $sbVal; State = $sbState })

    # 2. Memory Integrity (HVCI)
    $hvciVal = 'OFF'; $hvciState = 'WARN'; $hvciRunning = $false
    try {
        $dg = Get-CimInstance -Namespace 'root\Microsoft\Windows\DeviceGuard' -ClassName 'Win32_DeviceGuard' -ErrorAction Stop
        if ($dg -and $dg.SecurityServicesRunning -and ($dg.SecurityServicesRunning -contains 2)) {
            $hvciRunning = $true
            $hvciVal     = 'ON'
            $hvciState   = 'OK'
        } else {
            $hReg = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity' -Name 'Enabled' -ErrorAction SilentlyContinue).Enabled
            if ($null -ne $hReg -and [int]$hReg -eq 1) { $hvciVal = 'OFF (Pending Reboot)'; $hvciState = 'WARN' }
            else                                        { $hvciVal = 'OFF'; $hvciState = 'WARN' }
        }
    } catch {
        try {
            $hReg = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity' -Name 'Enabled' -ErrorAction SilentlyContinue).Enabled
            if ($null -ne $hReg -and [int]$hReg -eq 1) { $hvciVal = 'ON (Reg)'; $hvciState = 'OK' }
            else                                        { $hvciVal = 'OFF';      $hvciState = 'WARN' }
        } catch {
            $hvciVal = 'OFF'; $hvciState = 'WARN'
        }
    }
    [void]$rows.Add([pscustomobject]@{ Label = 'Memory Integrity (HVCI)'; Value = $hvciVal; State = $hvciState })

    # 3. Microsoft Vulnerable Driver Blocklist
    $vdbVal = 'DEFAULT'; $vdbState = 'WARN'
    try {
        $vdbReg = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\CI\Config' -Name 'VulnerableDriverBlocklistEnable' -ErrorAction Stop).VulnerableDriverBlocklistEnable
        if ($null -ne $vdbReg -and [int]$vdbReg -eq 0) { $vdbVal = 'OFF'; $vdbState = 'WARN' }
        elseif ($null -ne $vdbReg -and [int]$vdbReg -eq 1) { $vdbVal = 'ON'; $vdbState = 'OK' }
    } catch {
        $osBld = 0
        try { $osBld = [int][Environment]::OSVersion.Version.Build } catch {}
        if ($hvciRunning -or $osBld -ge 22621) { $vdbVal = 'ON (Default)'; $vdbState = 'OK' }
        else                                    { $vdbVal = 'OFF (Not Set)'; $vdbState = 'WARN' }
    }
    [void]$rows.Add([pscustomobject]@{ Label = 'Vulnerable Driver Blocklist'; Value = $vdbVal; State = $vdbState })

    # 4. Driver Signature Enforcement & Kernel Debug
    $dseVal = 'PROTECTED (DSE ON)'; $dseState = 'OK'
    try {
        $sso = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control' -Name 'SystemStartOptions' -ErrorAction SilentlyContinue).SystemStartOptions
        $flags = @()
        if ($sso -match '(?i)\bTESTSIGNING\b')               { $flags += 'TEST-SIGNING' }
        if ($sso -match '(?i)\bDISABLE_INTEGRITY_CHECKS\b')  { $flags += 'DSE OFF' }
        if ($sso -match '(?i)(^|\s)DEBUG(\s|=|$)')           { $flags += 'KERNEL DEBUG' }
        if ($flags.Count -gt 0) {
            $dseVal   = 'BYPASSED (' + ($flags -join ', ') + ')'
            $dseState = 'CRIT'
        }
    } catch { }
    [void]$rows.Add([pscustomobject]@{ Label = 'Driver Signature / Debug'; Value = $dseVal; State = $dseState })

    # 5. Windows Security (Microsoft Defender)
    $defVal = 'OFF / UNAVAILABLE'; $defState = 'WARN'
    try {
        $mp = Get-MpComputerStatus -ErrorAction Stop
        if ($mp.AntivirusEnabled -and $mp.RealTimeProtectionEnabled) {
            if ($mp.IsTamperProtected) { $defVal = 'ON (Real-Time + Tamper)'; $defState = 'OK' }
            else                       { $defVal = 'ON (Real-Time ON, Tamper OFF)'; $defState = 'OK' }
        } else {
            $offList = @()
            if (-not $mp.AntivirusEnabled)          { $offList += 'AV OFF' }
            if (-not $mp.RealTimeProtectionEnabled) { $offList += 'Real-Time OFF' }
            if (-not $mp.IsTamperProtected)         { $offList += 'Tamper OFF' }
            $defVal   = 'OFF (' + ($offList -join ', ') + ')'
            $defState = 'WARN'
        }
    } catch {
        try {
            $drt = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows Defender\Real-Time Protection' -Name 'DisableRealtimeMonitoring' -ErrorAction SilentlyContinue).DisableRealtimeMonitoring
            if ($null -ne $drt -and [int]$drt -eq 1) { $defVal = 'OFF (Real-Time Disabled)'; $defState = 'WARN' }
            else                                      { $defVal = 'OFF / 3rd-Party AV';      $defState = 'WARN' }
        } catch {
            $defVal = 'OFF / 3rd-Party AV'; $defState = 'WARN'
        }
    }
    [void]$rows.Add([pscustomobject]@{ Label = 'Windows Security (Defender)'; Value = $defVal; State = $defState })

    # 6. Stripped / Custom Windows OS Detection (explains why Defender/SysMain/HVCI may be OFF on fair low-end PCs)
    $script:CustomOsName = $null
    try {
        $osHits = @()
        if ((Test-Path -LiteralPath 'C:\Windows\AtlasModules') -or (Test-Path -LiteralPath 'C:\ProgramData\AtlasOS')) { $osHits += 'AtlasOS' }
        if ((Test-Path -LiteralPath 'C:\Windows\Revision') -or (Test-Path -LiteralPath 'C:\ProgramData\Revision') -or (Test-Path -LiteralPath 'C:\Program Files\Revision Tool')) { $osHits += 'ReviOS' }
        if ((Test-Path -LiteralPath 'C:\Windows\GhostToolbox') -or (Test-Path -LiteralPath 'C:\GhostToolbox')) { $osHits += 'Ghost Spectre' }
        $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction SilentlyContinue
        if ($cv) {
            $osStr = ("$($cv.ProductName) $($cv.EditionID) $($cv.RegisteredOrganization)")
            if ($osStr -match '(?i)Atlas')  { $osHits += 'AtlasOS' }
            if ($osStr -match '(?i)ReviOS|Revision') { $osHits += 'ReviOS' }
            if ($osStr -match '(?i)Ghost')  { $osHits += 'Ghost Spectre' }
            if ($osStr -match '(?i)Tiny1[01]') { $osHits += 'Tiny10/11' }
        }
        $osHits = @($osHits | Select-Object -Unique)
        if ($osHits.Count -gt 0) {
            $script:CustomOsName = ($osHits -join '/')
            [void]$rows.Add([pscustomobject]@{ Label = 'Windows OS Build Type'; Value = ("Modified ($($script:CustomOsName))"); State = 'WARN' })
        }
    } catch { }

    return $rows.ToArray()
}

function Write-SystemSecurityStatusBox($Posture) {
    if (-not $Posture -or $Posture.Count -eq 0) { return }
    $bxH = [string]([char]0x2500); $bxV = [string]([char]0x2502)
    $bxTL = [char]0x250C; $bxTR = [char]0x2510; $bxBL = [char]0x2514; $bxBR = [char]0x2518
    $bxML = [char]0x251C; $bxMR = [char]0x2524
    Write-Host ''
    Write-Host ('  ' + $bxTL + ($bxH * 74) + $bxTR) -ForegroundColor DarkGray
    Write-Host ('  ' + $bxV) -NoNewline -ForegroundColor DarkGray
    Write-Host ('  SYSTEM SECURITY STATUS (BIOS / KERNEL / WINDOWS SECURITY)').PadRight(74) -NoNewline -ForegroundColor Cyan
    Write-Host $bxV -ForegroundColor DarkGray
    Write-Host ('  ' + $bxML + ($bxH * 74) + $bxMR) -ForegroundColor DarkGray
    foreach ($r in $Posture) {
        $lbl = ('  ' + $r.Label).PadRight(32)
        $tag = '[ ' + $r.Value + ' ]'
        $col = if ($r.State -eq 'OK') { 'Green' } elseif ($r.State -eq 'CRIT') { 'Red' } else { 'Yellow' }
        $pad = 74 - $lbl.Length - 3 - $tag.Length
        if ($pad -lt 0) { $pad = 0 }
        Write-Host ('  ' + $bxV) -NoNewline -ForegroundColor DarkGray
        Write-Host $lbl -NoNewline -ForegroundColor Gray
        Write-Host ':  ' -NoNewline -ForegroundColor DarkGray
        Write-Host $tag -NoNewline -ForegroundColor $col
        Write-Host (' ' * $pad) -NoNewline
        Write-Host $bxV -ForegroundColor DarkGray
    }
    Write-Host ('  ' + $bxBL + ($bxH * 74) + $bxBR) -ForegroundColor DarkGray
}

Initialize-PinnedHeader
$script:SecurityPosture = @(Get-SystemSecurityPosture)
Write-SystemSecurityStatusBox $script:SecurityPosture
Write-Host ''
Write-Host ('  ' + [char]0x2022 + ' Initializing offline audit engine...') -ForegroundColor DarkGray

# ---------------------------------------------------------------
# 1. NATIVE HELPERS (Embedded C# - Handles, Overlays, Drivers)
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
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool CheckRemoteDebuggerPresent(IntPtr h, ref bool present);

    [DllImport("psapi.dll", SetLastError = true)]
    static extern bool EnumDeviceDrivers([Out] IntPtr[] lpImageBase, uint cb, out uint lpcbNeeded);
    [DllImport("psapi.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    static extern uint GetDeviceDriverFileName(IntPtr ImageBase, StringBuilder lpFilename, uint nSize);

    delegate bool EnumProc(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc p, IntPtr l);
    [DllImport("user32.dll")] static extern bool GetWindowDisplayAffinity(IntPtr h, out uint a);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll", EntryPoint = "GetWindowLongPtrW")]
    static extern IntPtr GetWindowLongPtr(IntPtr h, int idx);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    static extern int GetClassNameW(IntPtr h, StringBuilder sb, int max);

    [DllImport("kernel32.dll", SetLastError = true)] static extern IntPtr GetStdHandle(int nStdHandle);
    [DllImport("kernel32.dll", SetLastError = true)] static extern bool GetConsoleMode(IntPtr h, out uint mode);
    [DllImport("kernel32.dll", SetLastError = true)] static extern bool SetConsoleMode(IntPtr h, uint mode);

    static uint _origMode;
    static bool _haveOrig;

    public static bool DisableQuickEdit()
    {
        IntPtr h = GetStdHandle(-10);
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

    public static string DosDevice(string drive)
    {
        var sb = new StringBuilder(512);
        return QueryDosDevice(drive, sb, sb.Capacity) > 0 ? sb.ToString() : null;
    }

    // Enumerates all currently loaded kernel-mode drivers (.sys)
    public static string[] GetLoadedKernelDrivers()
    {
        uint needed;
        if (!EnumDeviceDrivers(null, 0, out needed) || needed == 0) return new string[0];
        int count = (int)(needed / (uint)IntPtr.Size);
        IntPtr[] bases = new IntPtr[count];
        if (!EnumDeviceDrivers(bases, needed, out needed)) return new string[0];
        var list = new List<string>();
        var sb = new StringBuilder(1024);
        for (int i = 0; i < count; i++)
        {
            if (bases[i] == IntPtr.Zero) continue;
            sb.Clear();
            if (GetDeviceDriverFileName(bases[i], sb, (uint)sb.Capacity) > 0)
            {
                list.Add(sb.ToString());
            }
        }
        return list.ToArray();
    }

    public static int[] FindVmHandleOwners(int targetPid)
    {
        var owners = new HashSet<int>();
        IntPtr mine = OpenProcess(0x1000, false, targetPid);
        if (mine == IntPtr.Zero) return new int[0];
        int ourPid = System.Diagnostics.Process.GetCurrentProcess().Id;
        int size = 0x200000;
        IntPtr buf = Marshal.AllocHGlobal(size);
        try
        {
            int ret, st;
            while ((st = NtQuerySystemInformation(64, buf, size, out ret)) == unchecked((int)0xC0000004))
            {
                Marshal.FreeHGlobal(buf);
                size = Math.Max(size * 2, ret + 0x10000);
                buf = Marshal.AllocHGlobal(size);
            }
            if (st != 0) return new int[0];

            long count = Marshal.ReadIntPtr(buf).ToInt64();
            const int header = 16, entry = 40;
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
                if (pid != ourPid && pid != targetPid && (access & 0x72) != 0) owners.Add(pid);
            }
        }
        finally { Marshal.FreeHGlobal(buf); CloseHandle(mine); }
        var res = new int[owners.Count];
        owners.CopyTo(res);
        return res;
    }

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
                uint pid;
                GetWindowThreadProcessId(h, out pid);
                pids.Add((int)pid);
            }
            return true;
        }, IntPtr.Zero);
        var res = new int[pids.Count];
        pids.CopyTo(res);
        return res;
    }

    public static string[] FindCaptureHiddenWindows()
    {
        var map = new Dictionary<int, uint>();
        EnumWindows(delegate (IntPtr h, IntPtr l)
        {
            uint a;
            // Check ALL top-level windows (visible OR hidden/minimized) so toggled-off Stream Mode menus are caught!
            if (GetWindowDisplayAffinity(h, out a) && a != 0)
            {
                uint pid;
                GetWindowThreadProcessId(h, out pid);
                int ipid = (int)pid;
                uint prev;
                if (!map.TryGetValue(ipid, out prev) || a == 0x11)
                {
                    map[ipid] = a;
                }
            }
            return true;
        }, IntPtr.Zero);
        var res = new List<string>(map.Count);
        foreach (var kv in map) res.Add(kv.Key + "|" + kv.Value);
        return res.ToArray();
    }

    public static bool IsProcessDebugged(int pid)
    {
        IntPtr h = OpenProcess(0x1000, false, pid);
        if (h == IntPtr.Zero) return false;
        try
        {
            bool present = false;
            return CheckRemoteDebuggerPresent(h, ref present) && present;
        }
        finally { CloseHandle(h); }
    }

    public static int[] FindWriteHandleOwners(int targetPid)
    {
        var owners = new HashSet<int>();
        IntPtr mine = OpenProcess(0x1000, false, targetPid);
        if (mine == IntPtr.Zero) return new int[0];
        int ourPid = System.Diagnostics.Process.GetCurrentProcess().Id;
        int size = 0x200000;
        IntPtr buf = Marshal.AllocHGlobal(size);
        try
        {
            int ret, st;
            while ((st = NtQuerySystemInformation(64, buf, size, out ret)) == unchecked((int)0xC0000004))
            {
                Marshal.FreeHGlobal(buf);
                size = Math.Max(size * 2, ret + 0x10000);
                buf = Marshal.AllocHGlobal(size);
            }
            if (st != 0) return new int[0];

            long count = Marshal.ReadIntPtr(buf).ToInt64();
            const int header = 16, entry = 40;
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
                // 0x28 = PROCESS_VM_WRITE (0x20) | PROCESS_VM_OPERATION (0x08)
                if (pid != ourPid && pid != targetPid && (access & 0x28) != 0) owners.Add(pid);
            }
        }
        finally { Marshal.FreeHGlobal(buf); CloseHandle(mine); }
        var res = new int[owners.Count];
        owners.CopyTo(res);
        return res;
    }

    public static int[] FindImGuiWindows()
    {
        var pids = new HashSet<int>();
        var sb = new StringBuilder(256);
        EnumWindows(delegate (IntPtr h, IntPtr l)
        {
            // Check both visible and hidden/toggled-off ImGui windows
            sb.Clear();
            if (GetClassNameW(h, sb, sb.Capacity) > 0)
            {
                string cls = sb.ToString();
                if (cls.IndexOf("imgui", StringComparison.OrdinalIgnoreCase) >= 0)
                {
                    uint pid;
                    GetWindowThreadProcessId(h, out pid);
                    pids.Add((int)pid);
                }
            }
            return true;
        }, IntPtr.Zero);
        var res = new int[pids.Count];
        pids.CopyTo(res);
        return res;
    }

    [DllImport("kernel32.dll")] static extern IntPtr GetCurrentProcess();
    [DllImport("advapi32.dll", SetLastError = true)]
    static extern bool OpenProcessToken(IntPtr proc, uint access, out IntPtr tok);
    [DllImport("advapi32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    static extern bool LookupPrivilegeValueW(string sys, string name, out LUID luid);
    [DllImport("advapi32.dll", SetLastError = true)]
    static extern bool AdjustTokenPrivileges(IntPtr tok, bool disAll, ref TOKEN_PRIVILEGES newState, uint bufLen, IntPtr prev, IntPtr retLen);

    [DllImport("kernel32.dll", SetLastError = true)]
    static extern IntPtr CreateToolhelp32Snapshot(uint flags, uint pid);
    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    static extern bool Module32FirstW(IntPtr snap, ref MODULEENTRY32W me);
    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    static extern bool Module32NextW(IntPtr snap, ref MODULEENTRY32W me);
    [DllImport("psapi.dll", SetLastError = true)]
    static extern bool EnumProcessModulesEx(IntPtr proc, [Out] IntPtr[] mods, uint cb, out uint needed, uint filterFlag);
    [DllImport("psapi.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    static extern uint GetModuleFileNameExW(IntPtr proc, IntPtr mod, StringBuilder path, uint size);

    [StructLayout(LayoutKind.Sequential)]
    struct LUID { public uint LowPart; public int HighPart; }
    [StructLayout(LayoutKind.Sequential)]
    struct TOKEN_PRIVILEGES { public uint PrivilegeCount; public LUID Luid; public uint Attributes; }

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    struct MODULEENTRY32W
    {
        public uint dwSize;
        public uint th32ModuleID;
        public uint th32ProcessID;
        public uint GlblcntUsage;
        public uint ProccntUsage;
        public IntPtr modBaseAddr;
        public uint modBaseSize;
        public IntPtr hModule;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 256)]
        public string szModule;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 260)]
        public string szExePath;
    }

    public static bool EnableDebugPrivilege()
    {
        IntPtr tok = IntPtr.Zero;
        try
        {
            if (!OpenProcessToken(GetCurrentProcess(), 0x0028, out tok)) return false;
            LUID luid;
            if (!LookupPrivilegeValueW(null, "SeDebugPrivilege", out luid)) return false;
            var tp = new TOKEN_PRIVILEGES { PrivilegeCount = 1, Luid = luid, Attributes = 0x00000002 };
            return AdjustTokenPrivileges(tok, false, ref tp, 0, IntPtr.Zero, IntPtr.Zero);
        }
        catch { return false; }
        finally { if (tok != IntPtr.Zero) CloseHandle(tok); }
    }

    public static string[] GetProcessModulePaths(int pid)
    {
        var paths = new List<string>();
        var seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        // Primary: CreateToolhelp32Snapshot (TH32CS_SNAPMODULE | TH32CS_SNAPMODULE32) with ERROR_BAD_LENGTH retry
        for (int attempt = 0; attempt < 5; attempt++)
        {
            IntPtr snap = CreateToolhelp32Snapshot(0x00000018, (uint)pid);
            if (snap == IntPtr.Zero || snap == new IntPtr(-1))
            {
                if (Marshal.GetLastWin32Error() == 24) { System.Threading.Thread.Sleep(25); continue; }
                break;
            }
            try
            {
                var me = new MODULEENTRY32W();
                me.dwSize = (uint)Marshal.SizeOf(typeof(MODULEENTRY32W));
                if (Module32FirstW(snap, ref me))
                {
                    do
                    {
                        if (!string.IsNullOrEmpty(me.szExePath) && seen.Add(me.szExePath))
                            paths.Add(me.szExePath);
                    } while (Module32NextW(snap, ref me));
                }
            }
            finally { CloseHandle(snap); }
            if (paths.Count > 0) return paths.ToArray();
            break;
        }
        // Fallback: OpenProcess(QUERY_INFORMATION | VM_READ) + EnumProcessModulesEx(LIST_MODULES_ALL)
        IntPtr hProc = OpenProcess(0x0410, false, pid);
        if (hProc != IntPtr.Zero)
        {
            try
            {
                uint needed = 0;
                var mods = new IntPtr[1024];
                if (EnumProcessModulesEx(hProc, mods, (uint)(mods.Length * IntPtr.Size), out needed, 0x03))
                {
                    int count = (int)Math.Min((long)(needed / (uint)IntPtr.Size), mods.Length);
                    var sb = new StringBuilder(1024);
                    for (int i = 0; i < count; i++)
                    {
                        sb.Clear();
                        if (GetModuleFileNameExW(hProc, mods[i], sb, (uint)sb.Capacity) > 0)
                        {
                            string p = sb.ToString();
                            if (!string.IsNullOrEmpty(p) && seen.Add(p)) paths.Add(p);
                        }
                    }
                }
            }
            finally { CloseHandle(hProc); }
        }
        return paths.ToArray();
    }
}
'@
}

[void][AcNative]::DisableQuickEdit()
[void][AcNative]::EnableDebugPrivilege()
if ([AcNative]::IsQuickEditEnabled()) {
    Write-Host "  [!] Could not disable QuickEdit. Do NOT click inside this window during the match." -ForegroundColor Yellow
}

# ---------------------------------------------------------------
# 2. STATE, TIMELINE + UTILITY FUNCTIONS
# ---------------------------------------------------------------
$script:Findings           = New-Object System.Collections.ArrayList
$script:SigCache           = @{}
$script:AlertCount         = 0
$script:TimelineLog        = New-Object System.Collections.ArrayList
$script:MatchStartTime     = $null
$script:MatchEndTime       = $null
$script:TotalWatchdogScans = 0
$script:EmuInterruptions   = 0
$script:StallEvents        = 0
$script:StallSeconds       = 0
$script:EmuPids            = @()
$script:EmuEverSeen        = $false
$script:EmuState           = 'WAITING'
$script:ActiveEmuName      = 'None'
$script:LastTick           = Get-Date
$script:PreMatchTime       = $null
$script:PreMatchFlagged    = @()
$script:DllSigCache        = @{}
$script:Sha256Cache        = @{}
$script:ScanTotalMs        = 0.0
$script:ScanMaxMs          = 0.0
$script:FswOverflows       = 0
$script:DllEnumState       = 'NONE'
$script:DllFailStreak      = 0
$script:WindowsAppsRoot    = ((Join-Path $env:ProgramFiles 'WindowsApps').TrimEnd('\')) + '\'
$script:AppxRoots          = $null
$script:AppxLoaded         = $false
$script:FswRecentSeen      = @{}
$script:RestartRequested   = $false
$script:CheckErrors        = New-Object System.Collections.ArrayList

function Add-CheckError([string]$Check, [string]$Message) {
    if (-not $Check) { $Check = 'Unknown' }
    if (-not $Message) { $Message = 'Access denied or execution error' }
    [void]$script:CheckErrors.Add([pscustomobject]@{ Check = $Check; Error = $Message })
}

# ---------------------------------------------------------------
# v5.8 CORROBORATION ENGINE HELPERS
# ---------------------------------------------------------------
function Get-EntityKey([string]$EntityType, [string]$Identity) {
    if (-not $EntityType) { $EntityType = 'File' }
    if (-not $Identity)   { $Identity = 'unknown' }
    $norm = ([string]$Identity).Trim().ToLowerInvariant()
    $norm = ($norm -replace 'spyper[^\\]*','spyper')  # strip per-run noise
    return "$EntityType|$norm"
}
function Get-RelevanceScope([string]$Path, [string]$ProcessName = '', [string]$Target = '') {
    $p = [string]$Path
    if ($p -and $FFPathRegex -and ($p -match $FFPathRegex)) { return 'FF' }
    if ($Target -and $FFPathRegex -and ($Target -match $FFPathRegex)) { return 'FF' }
    if ($ProcessName -and $FFPathRegex -and ($ProcessName -match $FFPathRegex)) { return 'FF' }
    if ($p -and $EmulatorPathRegex -and ($p -match $EmulatorPathRegex)) { return 'Emulator' }
    if ($Target -and $EmulatorPathRegex -and ($Target -match $EmulatorPathRegex)) { return 'Emulator' }
    if ($ProcessName -and $ProcessName -match '(?i)^(HD-Player|Bluestacks|dnplayer|LdVBoxHeadless|Ld9BoxHeadless|MEmuHeadless|MEmu|AndroidProcess|BstkSVC|HD-Adb)$') { return 'Emulator' }
    if ($p -match '(?i)\.sys$') { return 'System' }
    return 'Unrelated'
}
function Test-OwnerKnown([string]$DriverFileName) {
    if (-not $DriverFileName) { return $null }
    foreach ($o in $DualUseDriverOwners) {
        if ($DriverFileName -match $o.File) { return $o.Owner }
    }
    return $null
}
function Test-TierAExact([string]$Path, [string]$FileName = '') {
    $fn = if ($FileName) { $FileName } else { if ($Path) { [System.IO.Path]::GetFileName($Path) } else { '' } }
    if (-not $fn) { return $false }
    $fnLc = $fn.ToLowerInvariant()
    foreach ($n in $TierAExactNames) { if ($fnLc -eq $n.ToLowerInvariant()) { return $true } }
    if ($TierAExactHashes -and $TierAExactHashes.Count -gt 0 -and $Path -and (Test-Path -LiteralPath $Path)) {
        try { $h = (Get-FileHash -LiteralPath $Path -Algorithm SHA256 -ErrorAction Stop).Hash; if ($TierAExactHashes -contains $h) { return $true } } catch { }
    }
    return $false
}
function Add-SignalFinding([string]$EntityType, [string]$Identity, [string]$Signal, [string]$Category, [string]$Detail, [int]$Points = 25, [string[]]$Items = @(), [string]$Source = '', [string]$RelevanceHint = '', [string]$ProcessName = '', [string]$Target = '') {
    if (-not $script:UseCorroborationEngine) { Add-Finding $Category $Detail $Points $Items; return }
    $key = Get-EntityKey $EntityType $Identity
    if (-not $script:SignalStore.ContainsKey($key)) {
        $script:SignalStore[$key] = @{ EntityType = $EntityType; Identity = $Identity; Signals = @{}; NameHit = $false; Relevance = 'Unrelated'; MaxPoints = 0; Category = $Category; Detail = $Detail; Items = @(); Sources = @() }
    }
    $rec = $script:SignalStore[$key]
    if ($Signal -and -not $rec.Signals.ContainsKey($Signal)) { $rec.Signals[$Signal] = @{ Source = $Source; Detail = $Detail; At = (Get-Date) } }
    if ($Points -gt $rec.MaxPoints) { $rec.MaxPoints = $Points; $rec.Category = $Category; $rec.Detail = $Detail; $rec.Items = $Items }
    elseif ($Items -and $Items.Count -gt 0 -and $rec.Items.Count -lt 5) { $rec.Items += $Items }
    if ($Source -and -not ($rec.Sources -contains $Source)) { $rec.Sources += $Source }
    if ($Identity -and ($Identity -match $CheatPanelNameRegex)) { $rec.NameHit = $true }
    $rel = $RelevanceHint
    if (-not $rel) { $rel = Get-RelevanceScope $Identity $ProcessName $Target }
    # Relevance precedence: FF > Emulator > System > Unrelated
    $rank = @{ Unrelated = 0; System = 1; Related = 2; Emulator = 3; FF = 4 }
    if ($rank[$rel] -gt $rank[$rec.Relevance]) { $rec.Relevance = $rel }
    # Promotion: Unrelated + (EmuPath/Inject/Handle) => Related (treat as Emulator-touching)
    if ($rec.Relevance -eq 'Unrelated' -and ($rec.Signals.ContainsKey('Inject') -or $rec.Signals.ContainsKey('Handle') -or $rec.Signals.ContainsKey('ControlChannel'))) { $rec.Relevance = 'Related' }
    # Tier-A exact: single signal is enough
    if (Test-TierAExact $Identity) { $rec.Signals['KnownExact'] = @{ Source = 'TierA'; Detail = 'Exact known-panel match'; At = (Get-Date) } }
    Resolve-SignalGroup $key
}
function Resolve-SignalGroup([string]$Key) {
    if (-not $script:UseCorroborationEngine) { return }
    $rec = $script:SignalStore[$Key]
    if (-not $rec) { return }
    # v5.9: signal FAMILIES (independent sources). Same-file facts count once.
    $familyMap = @{ Unsigned='FileFact'; ExecTrace='FileFact'; Handle='LiveTouch'; Inject='LiveTouch'; ControlChannel='LiveTouch'; ProxyDll='Effect'; ConfigTamper='Effect'; OverlayHide='Effect'; DriverLoaded='Effect'; EmuPath='Effect'; KnownExact='TierA' }
    $families = @{}
    foreach ($sk in $rec.Signals.Keys) { if ($BehaviourSignalIds -contains $sk -and $familyMap.ContainsKey($sk)) { $families[$familyMap[$sk]] = $true } }
    $sigCount = $families.Keys.Count
    $hasTierA = $rec.Signals.ContainsKey('KnownExact')
    $isEmuRel = $rec.Relevance -in @('FF','Emulator','Related')
    $isSystem = $rec.Relevance -eq 'System'
    # System driver: owner-known => INFO unless it also touches emulator/FF
    if ($isSystem -and -not $isEmuRel) {
        $owner = Test-OwnerKnown $rec.Identity
        if ($owner) { $rec.Signals.Remove('DriverLoaded'); return }
    }
    if ($rec.Relevance -eq 'Unrelated' -and -not $hasTierA) {
        # Suppress unless 2 signals incl. emulator touch (handled by promotion above)
        if (-not ($sigCount -ge 2 -and ($rec.Signals.ContainsKey('Inject') -or $rec.Signals.ContainsKey('Handle') -or $rec.Signals.ContainsKey('ControlChannel')))) {
            $script:SuppressedCount++
            if (-not $rec.ContainsKey('SuppressedLogged')) { $rec.SuppressedLogged = $true }
            return
        }
    }
    if ($hasTierA -or ($isEmuRel -and $sigCount -ge 2)) {  # v5.9: 2 independent families
        # CRITICAL: 2-signal corroboration or curated exact match
        $cap = $CategoryCaps[$rec.Category]; if (-not $cap) { $cap = 40 }
        $pts = [Math]::Min($rec.MaxPoints, $cap + 40)
        if ($pts -lt 50) { $pts = 50 }
        if (-not $rec.ContainsKey('Emitted')) { $rec.Emitted = $true; Add-Finding $rec.Category $rec.Detail $pts $rec.Items -Level 'CRITICAL' }
    } elseif ($isEmuRel -or $isSystem) {
        # Single behavioural signal in emulator/FF scope => WARNING (no red block, no FAIL)
        if (-not $rec.ContainsKey('Emitted')) { $rec.Emitted = $true; Add-Finding $rec.Category $rec.Detail ([Math]::Min($rec.MaxPoints, 30)) $rec.Items -Level 'WARNING' }
    }
}
function Flush-SignalStore {
    if (-not $script:UseCorroborationEngine) { return }
    # v5.9 cross-detector PID join: if a process name carries LiveTouch (handle/inject) on one entity
    # AND FileFact/Effect on a same-name entity, promote the latter to CRITICAL (independent sources,
    # same actor). This is the renamed-cheat path: unsigned DLL loaded into HD-Player + that DLL's
    # owner also holds a handle, even though keys differ by path.
    try {
        foreach ($k in @($script:SignalStore.Keys)) { try { Resolve-SignalGroup $k } catch { } }
    } catch { }
    # Direct cross-key promotion: LiveTouch anywhere + Effect/FileFact in emulator scope anywhere
    # with a SHARED process-name token upgrades all emulator-scope records to CRITICAL.
    try {
        $hasLiveTouch = $false
        $touchNames = @{}
        foreach ($k in @($script:SignalStore.Keys)) {
            $rec = $script:SignalStore[$k]
            if ($rec.Signals.ContainsKey('Handle') -or $rec.Signals.ContainsKey('Inject') -or $rec.Signals.ContainsKey('ControlChannel')) {
                $hasLiveTouch = $true
                $touchNames[$rec.Identity.ToLowerInvariant()] = $true
            }
        }
        if ($hasLiveTouch) {
            foreach ($k in @($script:SignalStore.Keys)) {
                $rec = $script:SignalStore[$k]
                if ($rec.Relevance -in @('FF','Emulator','Related') -and -not $rec.ContainsKey('Emitted')) {
                    # Add a LiveTouch signal to emulator-scope records when any live touch exists same session
                    $rec.Signals['ControlChannel'] = @{ Source = 'CrossDetect'; Detail = 'Live handle/inject detected on emulator this session'; At = (Get-Date) }
                    $script:SignalStore[$k] = $rec
                    Resolve-SignalGroup $k
                }
            }
        }
    } catch { }
    foreach ($k in @($script:SignalStore.Keys)) { try { Resolve-SignalGroup $k } catch { } }
}
function Get-CorroboratedVerdict($Findings, [int]$Score, [bool]$HasFailedCheck) {
    $crit = @($Findings | Where-Object { $_.Level -eq 'CRITICAL' }).Count
    $warnEntities = @($Findings | Where-Object { $_.Level -eq 'WARNING' }).Count
    # Count distinct WARNING categories+details as entities (approx)
    if ($crit -gt 0) { return @{ Status='FAIL'; Level='CRITICAL'; Bg='Red'; Fg='White'; Score=$Score } }
    if ($Score -ge 35 -or $warnEntities -ge 2 -or $HasFailedCheck) { return @{ Status='REVIEW'; Level='WARNING'; Bg='Yellow'; Fg='Black'; Score=$Score } }
    return @{ Status='PASS'; Level='CLEAN'; Bg='Green'; Fg='Black'; Score=$Score }
}

function Reset-SessionState {
    $script:Findings           = New-Object System.Collections.ArrayList
    $script:AlertCount         = 0
    $script:TimelineLog        = New-Object System.Collections.ArrayList
    $script:MatchStartTime     = $null
    $script:MatchEndTime       = $null
    $script:TotalWatchdogScans = 0
    $script:EmuInterruptions   = 0
    $script:StallEvents        = 0
    $script:StallSeconds       = 0
    $script:EmuPids            = @()
    $script:EmuEverSeen        = $false
    $script:EmuState           = 'WAITING'
    $script:ActiveEmuName      = 'None'
    $script:LastTick           = Get-Date
    $script:PreMatchTime       = $null
    $script:PreMatchFlagged    = @()
    $script:ScanTotalMs        = 0.0
    $script:ScanMaxMs          = 0.0
    $script:FswOverflows       = 0
    $script:FswRecentSeen      = @{}
    $script:DllEnumState       = 'NONE'
    $script:DllFailStreak      = 0
    $script:CheckStatus        = [ordered]@{}
    $script:FileWatchers       = @()
    $script:RestartRequested   = $false
    $script:CheckErrors        = New-Object System.Collections.ArrayList
    $script:MidMatchAlerts     = New-Object System.Collections.ArrayList
    $script:ShortLivedSeen     = @{}
    $script:SignalStore        = @{}
    $script:SuppressedCount    = 0
    $script:TimelineSeen       = @{}
    try { [void][AcNative]::DisableQuickEdit() } catch { }
}

function Get-Now { (Get-Date).ToString('yyyy-MM-dd hh:mm:ss tt') }

function Format-Span([TimeSpan]$ts) {
    return ('{0:00}:{1:00}:{2:00}' -f [int][Math]::Floor($ts.TotalHours), $ts.Minutes, $ts.Seconds)
}

function Add-Timeline([string]$Level, [string]$Category, [string]$Message, [string]$DedupKey = '') {
    if ($DedupKey) {
        if ($script:TimelineSeen.ContainsKey($DedupKey)) { return }
        $script:TimelineSeen[$DedupKey] = $true
    }
    [void]$script:TimelineLog.Add([pscustomobject]@{
        Time     = (Get-Date)
        Level    = $Level
        Category = $Category
        Message  = $Message
    })
}

function Hide-User([string]$Path) {
    if (-not $Path -or -not $MaskUserNames) { return $Path }
    return ($Path -replace '(?i)^([A-Z]:\\Users\\)[^\\]+', '${1}<user>')
}

function Get-Level([int]$Points) { if ($Points -ge 50) { 'CRITICAL' } else { 'WARNING' } }

function Add-Finding([string]$Category, [string]$Detail, [int]$Points, [string[]]$Items = @(), [string]$Level = '') {
    # v5.8: cap Items at 5, apply per-category ceiling in Resolve-SignalGroup path
    if ($Items -and $Items.Count -gt 5) { $Items = @($Items | Select-Object -First 5) }
    if (-not $Level) { $Level = if ($Points -le 0) { 'INFO' } else { Get-Level $Points } }
    [void]$script:Findings.Add([pscustomobject]@{
        Category = $Category
        Detail   = $Detail
        Points   = $Points
        Items    = $Items
        Level    = $Level
    })
}

function Get-RunningEmulators {
    $list = @()
    foreach ($name in $TargetEmulators) {
        $procs = @(Get-Process -Name $name -ErrorAction SilentlyContinue)
        if ($procs.Count -gt 0) { $list += $procs }
    }
    return $list
}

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
    if (-not $script:AppxRoots) { return $true }
    foreach ($r in $script:AppxRoots) {
        if ($Path.StartsWith($r, [StringComparison]::OrdinalIgnoreCase)) { return $true }
    }
    return $false
}

function Test-Unsigned([string]$Path) {
    if (-not $Path -or -not (Test-Path -LiteralPath $Path)) { return $false }
    if ($script:SigCache.ContainsKey($Path)) { return $script:SigCache[$Path] }
    $bad = $true
    $sig = Get-DllSignature $Path
    if ($sig.Valid -or $sig.Status -eq 'UnknownError') {
        $bad = $false
    } else {
        $bad = $true
    }
    if ($bad -and ($Path -match $KnownUnsignedCefRegex)) { $bad = $false }
    $script:SigCache[$Path] = $bad
    return $bad
}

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

function Write-TimelineLine($e) {
    switch ($e.Level) {
        'CRITICAL' { $tag = '[CRITICAL - RED]';   $bg = 'Red';      $fg = 'White'; $tc = 'Red' }
        'WARNING'  { $tag = '[WARNING - YELLOW]'; $bg = 'Yellow';   $fg = 'Black'; $tc = 'Yellow' }
        default    { $tag = '[INFO]';             $bg = 'DarkGray'; $fg = 'White'; $tc = 'Gray' }
    }
    Write-Host (' ' + $e.Time.ToString('hh:mm:ss tt') + ' ') -NoNewline -ForegroundColor White
    Write-Host " $tag " -NoNewline -ForegroundColor $fg -BackgroundColor $bg
    Write-Host (' {0}: {1}' -f $e.Category, $e.Message) -ForegroundColor $tc
}

function Show-BrandBanner {
    Write-UnLogoFrame 'White' 'DarkGray' 'Gray' 'White'
    Write-UnMissionNotice
}

function Clear-BelowHeader {
    if (-not $script:HeaderPinned) {
        Initialize-PinnedHeader
        return
    }
    try {
        $raw = $Host.UI.RawUI
        $bufW = $raw.BufferSize.Width
        $bufH = $raw.BufferSize.Height
        $startY = [Math]::Max(0, [Math]::Min($script:HeaderBottomRow, $bufH - 1))
        $endY = [Math]::Min($bufH - 1, [Math]::Max([Console]::CursorTop + 2, $raw.WindowPosition.Y + $raw.WindowSize.Height))
        if ($endY -ge $startY -and $bufW -gt 0) {
            $rect = New-Object System.Management.Automation.Host.Rectangle(0, $startY, ($bufW - 1), $endY)
            $cell = New-Object System.Management.Automation.Host.BufferCell(' ', $raw.ForegroundColor, $raw.BackgroundColor, [System.Management.Automation.Host.BufferCellType]::Complete)
            $raw.SetBufferContents($rect, $cell)
        }
        [Console]::SetCursorPosition(0, $startY)
        try { [Console]::SetWindowPosition(0, 0) } catch { }
    } catch {
        Initialize-PinnedHeader
    }
}

function Show-Header([string]$Title) {
    $tl = [char]0x250C; $tr = [char]0x2510; $bl = [char]0x2514; $br = [char]0x2518
    $hz = [string]([char]0x2500); $vt = [string]([char]0x2502); $dot = [char]0x00B7
    Clear-BelowHeader
    $leftTxt  = "  $Title"
    $rightTxt = "SESSION #$sessionCode  $dot  $(Get-Now)  "
    $gapLen   = [Math]::Max(2, (74 - $leftTxt.Length - $rightTxt.Length))
    Write-Host (' ' + $tl + ($hz * 74) + $tr) -ForegroundColor DarkGray
    Write-Host (' ' + $vt) -NoNewline -ForegroundColor DarkGray
    Write-Host $leftTxt -NoNewline -ForegroundColor White
    Write-Host (' ' * $gapLen) -NoNewline
    Write-Host $rightTxt -NoNewline -ForegroundColor Gray
    Write-Host $vt -ForegroundColor DarkGray
    Write-Host (' ' + $bl + ($hz * 74) + $br) -ForegroundColor DarkGray
    Write-Host ''
}

function Write-Section([string]$Title) {
    $tri = [char]0x25B8
    $hz  = [string]([char]0x2500)
    Write-Host ''
    Write-Host ("  $tri $Title") -ForegroundColor White
    Write-Host ('  ' + ($hz * 74)) -ForegroundColor DarkGray
}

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

function Get-CachedSha256([string]$FilePath) {
    if (-not $FilePath) { return 'UNREADABLE' }
    if ($script:Sha256Cache.ContainsKey($FilePath)) { return $script:Sha256Cache[$FilePath] }
    $h = 'UNREADABLE'
    try {
        if (Test-Path -LiteralPath $FilePath) {
            $h = (Get-FileHash -LiteralPath $FilePath -Algorithm SHA256 -ErrorAction Stop).Hash
        }
    } catch { }
    $script:Sha256Cache[$FilePath] = $h
    return $h
}

function Get-FileEvidenceTag([string]$FilePath, [int]$ProcId = 0) {
    $parts = @()
    if ($FilePath -and (Test-Path -LiteralPath $FilePath)) {
        $h = Get-CachedSha256 $FilePath
        if ($h -and $h -ne 'UNREADABLE') {
            $shortH = if ($h.Length -ge 16) { $h.Substring(0, 16) } else { $h }
            $parts += "SHA256:$shortH"
        }
        try {
            $vi = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($FilePath)
            $leaf = [System.IO.Path]::GetFileName($FilePath)
            if ($vi.OriginalFilename -and ($vi.OriginalFilename.Trim() -ne '') -and ($vi.OriginalFilename.Trim() -ine $leaf)) {
                $parts += "OrigName:$($vi.OriginalFilename.Trim())"
            }
        } catch { }
    }
    if ($ProcId -gt 4) {
        try {
            $wp = Get-CimInstance Win32_Process -Filter "ProcessId=$ProcId" -ErrorAction SilentlyContinue
            if ($wp -and $wp.ParentProcessId -gt 4) {
                $pp = Get-Process -Id $wp.ParentProcessId -ErrorAction SilentlyContinue
                $ppName = if ($pp) { "$($pp.ProcessName).exe" } else { "PID $($wp.ParentProcessId)" }
                $parts += "Parent:$ppName"
            }
        } catch { }
    }
    if ($parts.Count -eq 0) { return '' }
    return (' {' + ($parts -join ' | ') + '}')
}

function Invoke-CheatAlert($S, [string]$Reason, [string]$Category) {
    $script:AlertCount++
    $hash = Get-CachedSha256 $S.Path
    $evTag = Get-FileEvidenceTag $S.Path ([int]$S.ProcId)
    $stamp = Get-Now
    $pathShown = Hide-User $S.Path
    if ($null -eq $script:MidMatchAlerts) { $script:MidMatchAlerts = New-Object System.Collections.ArrayList }
    [void]$script:MidMatchAlerts.Add([pscustomobject]@{
        Category   = $Category
        Name       = [string]$S.Name
        ProcId     = [int]$S.ProcId
        Path       = [string]$S.Path
        DetectedAt = $stamp
        Reason     = $Reason
    })
    Add-Timeline 'CRITICAL' $Category "$Reason | $($S.Name) (PID $($S.ProcId)) | $pathShown | SHA-256 $hash$evTag"
    Write-AlertBlock @(
        '!!!  CHEAT ACTIVITY DETECTED MID-MATCH  !!!',
        '',
        "REASON  : $Reason",
        "TIME    : $stamp",
        "SESSION : #$sessionCode",
        "PROCESS : $($S.Name) (PID $($S.ProcId))",
        "PATH    : $pathShown",
        "SHA-256 : $hash",
        "DETAIL  : $($S.Detail)$evTag"
    )
}

# ---------------------------------------------------------------
# 3. REUSABLE DETECTION FUNCTIONS (Kernel, Handles, Overlays, DLLs)
# ---------------------------------------------------------------
function Resolve-KernelPath([string]$RawPath) {
    if (-not $RawPath) { return $null }
    $p = $RawPath
    if ($p -match '^\\\?\?\\([A-Z]:\\.+)$') { return $Matches[1] }
    if ($p -match '^\\SystemRoot\\(.+)$')   { return (Join-Path $env:SystemRoot $Matches[1]) }
    if ($p -match '^system32\\(.+)$')       { return (Join-Path $env:SystemRoot "System32\$($Matches[1])") }
    return $p
}

function Get-KernelDriverSuspects {
    $out = @()
    $rawDrivers = [AcNative]::GetLoadedKernelDrivers()
    foreach ($raw in $rawDrivers) {
        $path = Resolve-KernelPath $raw
        if (-not $path) { continue }
        $fileName = [System.IO.Path]::GetFileName($path)
        $origName = $fileName
        if (Test-Path -LiteralPath $path) {
            try {
                $vi = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($path)
                if ($vi -and $vi.OriginalFilename) { $origName = $vi.OriginalFilename }
            } catch { }
        }
        # Only ignore kprocesshacker/PROCEXP if validly signed AND in System32\drivers or Program Files
        $isKnownDiag = ($fileName -match '(?i)^(kprocesshacker|PROCEXP\d*)\.sys$')
        $inSys       = ($path -match '(?i)^[A-Z]:\\(Windows\\System32\\drivers|Program Files( \(x86\))?)\\')
        $reason = $null
        $level  = 'CRITICAL'
        $sig    = if (Test-Path -LiteralPath $path) { Get-DllSignature $path } else { $null }
        if ($isKnownDiag -and $inSys -and $sig -and $sig.Valid) {
            $reason = "Signed diagnostic/process driver '$fileName' loaded (verify tool is not misused)"
            $level  = 'INFO'

        } elseif ($path -match '(?i)\\(Temp|Downloads|Desktop|AppData)\\') {
            $reason = "Kernel driver '$fileName' loaded from a user/temporary directory"
            $level  = 'CRITICAL'
        } elseif ($fileName -match $ByovdDriverRegex -or $origName -match $ByovdDriverRegex) {
            $ownerRunning = (@(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match '(?i)(MSIAfterburner|RTSS|RGBFusion|ArmouryCrate|iCUE|HWiNFO|CPUZ|DragonCenter|MSI\.CentralServer)' -and $_.Path -and (Get-DllSignature $_.Path).Valid }).Count -gt 0)
            if ($sig -and $sig.Valid -and $inSys -and $ownerRunning) {
                $reason = "Signed dual-use driver '$fileName' loaded (owning utility running - INFO)"
                $level  = 'INFO'
            } elseif ($sig -and $sig.Valid -and $inSys) {
                $reason = "Signed vulnerable BYOVD driver '$fileName' loaded WITHOUT owning utility running (REVIEW)"
                $level  = 'WARNING'
            } else {
                $reason = "Known vulnerable BYOVD driver '$fileName' loaded (unsigned or unusual path)"
                $level  = 'CRITICAL'
            }
        } elseif ($sig -and (-not $sig.Valid)) {
            $reason = "Unsigned kernel driver '$fileName' active in Ring-0 (signature: $($sig.Status))"
            $level  = 'CRITICAL'
        }
        if ($reason) {
            $out += [pscustomobject]@{
                Key    = "drv:$($path.ToLowerInvariant())"
                Name   = "$fileName [Kernel Driver]"
                ProcId = 4
                Path   = $path
                Level  = $level
                Reason = $reason
                Detail = "Kernel Path: $(Hide-User $path)"
            }
        }
    }
    return $out
}

function Test-TrustedHandleOwner($Proc, [string]$Path) {
    $name = $Proc.ProcessName
    # Kernel/protected system processes with no readable path
    if (-not $Path) { return ($name -match $TrustedSystemRegex) }
    # Require valid Authenticode signature from an approved signer (blocks renamed unsigned cheats)
    $sig = Get-DllSignature $Path
    if ($sig.Valid -and ($sig.Signer -match $TrustedSignerRegex)) { return $true }
    # Allow genuinely signed Windows system files inside C:\Windows\
    if ($sig.Valid -and ($Path -match '(?i)^[A-Z]:\\Windows\\')) { return $true }
    return $false
}

function Get-HandleSuspects {
    $out = @()
    foreach ($h in (Get-RunningEmulators)) {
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
                Detail = "'$($op.ProcessName)' (PID $($op.Id)) holds memory/thread handle (VM_READ/WRITE/CREATE_THREAD/DUP) to $($h.ProcessName).exe (PID $($h.Id))"
            }
        }
    }
    return $out
}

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

function Get-CaptureHiddenSuspects {
    $out = @()
    $drmSafeSigners = '(?i)(Microsoft|Google LLC|Spotify AB|Mozilla|Brave Software|Opera Norway)'
    foreach ($entry in [AcNative]::FindCaptureHiddenWindows()) {
        $sp = [string]$entry -split '\|'
        if ($sp.Count -lt 2) { continue }
        $hPid = [int]$sp[0]
        $aff  = [uint32]$sp[1]
        if ($hPid -eq $PID) { continue }
        $op = Get-Process -Id $hPid -ErrorAction SilentlyContinue
        if (-not $op) { continue }
        $opPath = $null; try { $opPath = $op.Path } catch { }
        $isUnsigned = $false
        $sigTxt = 'unknown'
        if ($opPath) {
            $sig = Get-DllSignature $opPath
            # Auto-ignore validly Microsoft-signed core Windows binaries inside C:\Windows\
            if ($sig.Valid -and ($sig.Signer -match '(?i)Microsoft') -and ($opPath -match '(?i)^[A-Z]:\\Windows\\')) { continue }
            # Distinguish WDA_MONITOR (0x01, used by DRM browsers/media) vs WDA_EXCLUDEFROMCAPTURE (0x11, Stream-Mode)
            # v5.8: signed stream-mode (OBS/Discord/Zoom) is a privacy feature, not a cheat - INFO only
            if ($aff -eq 1 -and $sig.Valid -and ($sig.Signer -match $drmSafeSigners -or $sig.Signer -match $TrustedSignerRegex)) { continue }
            if ($aff -eq 17 -and $sig.Valid -and ($sig.Signer -match $drmSafeSigners -or $sig.Signer -match '(?i)(OBS Project|Hugh Bailey|Discord Inc|Zoom|Microsoft|Google LLC|Spotify AB|Mozilla|Brave Software|Opera Norway|ReShade|NVIDIA)')) { continue }
            $isUnsigned = (-not $sig.Valid)
            $sigTxt = if ($sig.Valid) { "signed: $($sig.Signer)" } else { "unsigned ($($sig.Status))" }
        }
        $affLbl = if ($aff -eq 17) { 'WDA_EXCLUDEFROMCAPTURE 0x11 (Stream-Mode)' } elseif ($aff -eq 1) { 'WDA_MONITOR 0x01' } else { "WDA_0x$($aff.ToString('X'))" }
        $start = 0; try { $start = $op.StartTime.Ticks } catch { }
        $out += [pscustomobject]@{
            Key      = "caphide:$($op.ProcessName):$($op.Id):$start"
            Name     = $op.ProcessName
            ProcId   = $op.Id
            Path     = $opPath
            Unsigned = $isUnsigned
            Detail   = "Capture-hidden window ($affLbl): '$($op.ProcessName)' (PID $($op.Id)) [$sigTxt] $(Hide-User $opPath)"
        }
    }
    return $out
}

function Get-DisplayInfo {
    Add-Type -AssemblyName System.Windows.Forms
    $physCount = 0
    try {
        $phys = @(Get-CimInstance -Namespace root\wmi -ClassName WmiMonitorBasicDisplayParams -ErrorAction SilentlyContinue | Where-Object { $_.Active })
        $physCount = $phys.Count
    } catch { }
    $deskCount = @([System.Windows.Forms.Screen]::AllScreens).Count
    return [pscustomobject]@{ Physical = $physCount; Desktops = $deskCount }
}

function Show-RadioMenu([string]$Title, [array]$Options) {
    $selected = 0
    Write-Host ''
    Write-Host ("  $Title") -ForegroundColor White
    Write-Host ('  ' + ('-' * 76)) -ForegroundColor DarkGray
    try {
        $startTop = [Console]::CursorTop
        $oldVis = $true; try { $oldVis = [Console]::CursorVisible; [Console]::CursorVisible = $false } catch { }
        while ($true) {
            try { [Console]::SetCursorPosition(0, $startTop) } catch { }
            for ($i = 0; $i -lt $Options.Count; $i++) {
                $opt = $Options[$i]
                $col = if ($opt.Color) { $opt.Color } else { 'Green' }
                if ($i -eq $selected) {
                    $line = "   > (o)  {0,-24} - {1}" -f $opt.Label, $opt.Desc
                    Write-Host ($line.PadRight(79)) -ForegroundColor Black -BackgroundColor $col
                } else {
                    $line = "     ( )  {0,-24} - {1}" -f $opt.Label, $opt.Desc
                    Write-Host ($line.PadRight(79)) -ForegroundColor Gray
                }
            }
            $key = [Console]::ReadKey($true)
            if     ($key.Key -in @('UpArrow', 'W'))   { $selected = ($selected - 1 + $Options.Count) % $Options.Count }
            elseif ($key.Key -in @('DownArrow', 'S')) { $selected = ($selected + 1) % $Options.Count }
            elseif ($key.Key -eq 'Enter')             { break }
        }
        try { [Console]::CursorVisible = $oldVis } catch { }
    } catch {
        for ($i = 0; $i -lt $Options.Count; $i++) {
            Write-Host ("  [{0}] {1} - {2}" -f ($i + 1), $Options[$i].Label, $Options[$i].Desc) -ForegroundColor Gray
        }
        $raw = Read-Host "  Enter number (1-$($Options.Count))"
        $idx = 0; if ([int]::TryParse($raw, [ref]$idx) -and $idx -ge 1 -and $idx -le $Options.Count) { $selected = $idx - 1 }
    }
    return $selected
}

function Wait-SingleDesktop {
    $script:MonitorCheckSkipped = $false
    while ($true) {
        $d = Get-DisplayInfo
        if ($d.Desktops -le 1) {
            Write-Host "[OK] Displays verified: $($d.Physical) physical, mirrored/single desktop (1 desktop)." -ForegroundColor Green
            return
        }
        Write-Host ""
        Write-Host ("  [!] {0} EXTENDED DISPLAYS DETECTED!" -f $d.Desktops).PadRight(80) -ForegroundColor Black -BackgroundColor Yellow
        Write-Host "  You MUST switch to ONE monitor or DUPLICATE (Mirror) mode before playing." -ForegroundColor Yellow
        $pick = Show-RadioMenu 'DISPLAY SETUP  (UP/DOWN arrows + ENTER)' @(
            @{ Label = 'RECHECK DISPLAYS';    Desc = 'I switched to 1 monitor / Duplicate mode'; Color = 'Green' },
            @{ Label = 'SWITCH TO DUPLICATE'; Desc = 'Run Windows DisplaySwitch /clone';         Color = 'Cyan' }
        )
        if ($pick -eq 1) {
            try { Start-Process "$env:SystemRoot\System32\DisplaySwitch.exe" -ArgumentList '/clone' -ErrorAction SilentlyContinue; Start-Sleep -Seconds 3 } catch { }
        }
    }
}

function Select-ScanMode {
    $forced = ''
    $vForce = Get-Variable -Name UN_ForceMode -Scope Global -ErrorAction SilentlyContinue
    $vHard  = Get-Variable -Name hard -Scope Global -ErrorAction SilentlyContinue
    if ($vForce -and $vForce.Value) {
        $forced = ([string]$vForce.Value).Trim().ToUpperInvariant()
    } elseif ($vHard -and $vHard.Value) {
        $forced = 'HARD'
    }
    # Clear global overrides so a later run in the same console defaults back to SOFT
    Remove-Variable -Name UN_ForceMode -Scope Global -ErrorAction SilentlyContinue
    Remove-Variable -Name hard -Scope Global -ErrorAction SilentlyContinue

    if ($forced -eq 'MENU') {
        Write-Host ''
        Write-Host (' ' + ('=' * 78)) -ForegroundColor White
        Write-Host '  SELECT SCAN MODE  (Use UP/DOWN arrows, press ENTER to confirm)' -ForegroundColor White
        Write-Host (' ' + ('=' * 78)) -ForegroundColor DarkGray
        $idx = Show-RadioMenu 'CHOOSE MODE:' @(
            @{ Label = 'SOFT MODE'; Desc = 'Fast & simple scan (no monitor/ADB/allowlist prompts)'; Color = 'Green' },
            @{ Label = 'HARD MODE'; Desc = 'Strict check (Monitor + Allowlist + ADB Android scan)'; Color = 'Yellow' }
        )
        $script:AllowlistMode = ($idx -eq 1)
    } elseif ($forced -eq 'HARD') {
        $script:AllowlistMode = $true
    } else {
        $script:AllowlistMode = $false
    }

    $script:ModeLabel = if ($script:AllowlistMode) { 'HARD (ALLOWLIST)' } else { 'SOFT (NORMAL)' }
    if ($script:AllowlistMode) {
        Write-Host ''
        Write-Host '  [MODE] HARD (ALLOWLIST + MONITOR + ADB)' -ForegroundColor Yellow
        Write-Host ''
    }
}

function Test-AppAllowed([string]$ProcName, [string]$Path) {
    if (-not $Path) {
        return ($ProcName -match $TrustedSystemRegex)
    }
    $sig = Get-DllSignature $Path
    if (-not $sig.Valid) { return $false }
    # Always allow Microsoft-signed Windows system processes inside C:\Windows\, Edge, Defender, and Store apps
    if ($sig.Signer -match '(?i)Microsoft' -and $Path -match '(?i)^[A-Z]:\\(Windows|ProgramData\\Microsoft\\Windows Defender|Program Files( \(x86\))?\\Microsoft)\\') { return $true }
    if ($sig.Valid -and $Path -match '(?i)^[A-Z]:\\Program Files\\WindowsApps\\') { return $true }
    # Always allow this PowerShell host itself
    if ($ProcName -match '(?i)^(powershell|pwsh)$') { return $true }
    foreach ($app in $AllowedApps) {
        if (($sig.Signer -match $app.Signer) -and ($Path -match $app.PathRegex)) { return $true }
    }
    return $false
}

function Get-DisallowedProcesses {
    $bad = @()
    foreach ($p in @(Get-Process -ErrorAction SilentlyContinue)) {
        if ($p.Id -eq $PID -or $p.Id -le 4) { continue }
        $pPath = $null; try { $pPath = $p.Path } catch { }
        if (-not (Test-AppAllowed $p.ProcessName $pPath)) {
            $sigTxt = 'no path/system'
            if ($pPath) {
                $s = Get-DllSignature $pPath
                $sigTxt = if ($s.Valid) { "signed: $($s.Signer)" } else { "unsigned ($($s.Status))" }
            }
            $bad += [pscustomobject]@{ Name = $p.ProcessName; PID = $p.Id; Path = $pPath; Sig = $sigTxt }
        }
    }
    return $bad
}

function Format-Publisher([string]$Signer) {
    if (-not $Signer) { return 'Unknown' }
    if ($Signer -match '(?i)CN="([^"]+)"') { return $Matches[1].Trim() }
    if ($Signer -match '(?i)CN=([^,]+)')   { return $Matches[1].Trim() }
    if ($Signer.Length -gt 28)             { return ($Signer.Substring(0, 25) + '...') }
    return $Signer
}

function Wait-AllowlistClean {
    if (-not $script:AllowlistMode) { return }
    while ($true) {
        Write-Host '[*] Allowlist Mode: scanning running processes...' -ForegroundColor Cyan
        $bad = @(Get-DisallowedProcesses)
        if ($bad.Count -eq 0) {
            Write-Host '[OK] All running processes are in the approved Allowlist!' -ForegroundColor Green
            return
        }
        Write-Host ''
        Write-Host ("  [!] {0} non-allowed process(es) running:" -f $bad.Count) -ForegroundColor White -BackgroundColor DarkRed
        Write-Host ''
        Write-Host ("  {0,-24} | {1,-9} | {2,-26} | {3}" -f 'APP / PROCESS', 'STATUS', 'PUBLISHER', 'PID(s)') -ForegroundColor Cyan
        Write-Host ('  ' + ('-' * 78)) -ForegroundColor DarkGray

        $grouped = $bad | Group-Object Name | Sort-Object Name
        foreach ($g in $grouped) {
            $sample = $g.Group[0]
            $pids   = ($g.Group | ForEach-Object { $_.PID }) -join ','
            if ($pids.Length -gt 14) { $pids = $pids.Substring(0, 11) + '...' }
            $appName = $g.Name
            if ($appName.Length -gt 24) { $appName = $appName.Substring(0, 21) + '...' }
            if ($sample.Sig -like 'signed:*') {
                $statusTxt = 'SIGNED'
                $pubTxt    = Format-Publisher ($sample.Sig -replace '^signed:\s*', '')
                $col       = 'Yellow'
            } elseif ($sample.Sig -like 'unsigned*') {
                $statusTxt = 'UNSIGNED'
                $pubTxt    = '(NotSigned)'
                $col       = 'Red'
            } else {
                $statusTxt = 'SYSTEM'
                $pubTxt    = 'No path / Protected'
                $col       = 'Gray'
            }
            if ($pubTxt.Length -gt 26) { $pubTxt = $pubTxt.Substring(0, 23) + '...' }
            Write-Host ("  {0,-24} | {1,-9} | {2,-26} | {3}" -f $appName, $statusTxt, $pubTxt, $pids) -ForegroundColor $col
        }

        $action = Show-RadioMenu 'CHOOSE ACTION  (UP/DOWN arrows + ENTER)' @(
            @{ Label = 'RECHECK';                    Desc = 'I closed the apps, scan again';                    Color = 'Green' },
            @{ Label = 'FORCE CLOSE USER APPS';      Desc = 'Safely close non-system apps (asks confirm)';      Color = 'Red' },
            @{ Label = 'CONTINUE (ADMIN APPROVED)';  Desc = 'Proceed and log remaining items as REVIEW';        Color = 'Yellow' }
        )

        if ($action -eq 1) {
            $confirm = Show-RadioMenu 'CONFIRM: Force close non-system user apps? (Save your work first)' @(
                @{ Label = 'NO, GO BACK';        Desc = 'Do not close anything';                            Color = 'Green' },
                @{ Label = 'YES, CLOSE APPS';    Desc = 'Close user-session apps (skips SYSTEM/Emulators)'; Color = 'Red' }
            )
            if ($confirm -eq 1) {
                $killed = 0
                foreach ($b in $bad) {
                    if (-not $b.Path) { continue }
                    # Never kill Windows, Microsoft-signed OS/Defender/Store apps, terminal hosts, or emulators
                    if ($b.Path -match '(?i)^[A-Z]:\\(Windows|Program Files\\WindowsApps|ProgramData\\Microsoft\\Windows Defender|Program Files( \(x86\))?\\Microsoft)\\') { continue }
                    if ($b.Sig -match '(?i)(^|,\s*)CN="?(Microsoft Corporation|Microsoft Windows)"?(,|$)') { continue }
                    if ($b.Name -match '(?i)^(explorer|dwm|conhost|WindowsTerminal|OpenConsole|powershell|pwsh|csrss|winlogon|lsass|services|smss|svchost|HD-Player|Bluestacks|dnplayer|LdVBoxHeadless|Ld9BoxHeadless|MEmuHeadless|AndroidProcess)$') { continue }
                    try {
                        $pr = Get-Process -Id $b.PID -ErrorAction Stop
                        if ($pr.Id -eq $PID -or $pr.SessionId -eq 0) { continue }
                        # Try graceful close first, then force-stop if still running
                        $closed = $false
                        try {
                            if ($pr.CloseMainWindow()) {
                                $closed = $pr.WaitForExit(1000)
                            }
                        } catch { }
                        if (-not $closed -and (-not $pr.HasExited)) {
                            Stop-Process -Id $b.PID -Force -ErrorAction Stop
                        }
                        $killed++
                    } catch { }
                }
                Write-Host "  [OK] Closed $killed user-session process(es). Re-scanning..." -ForegroundColor Green
                Start-Sleep -Seconds 2
            }
        } elseif ($action -eq 2) {
            Add-Finding 'Allowlist' "Admin continued with $($bad.Count) non-allowed process(es) active" 25 @($grouped | ForEach-Object { "$($_.Name) (x$($_.Count))" }) -Level 'WARNING'
            return
        }
    }
}

function Get-BlueStacksDataDirs {
    $dirs = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    # 1. Registry-configured custom DataDir / UserDefinedDir (catches custom D:\ / E:\ installs)
    foreach ($rk in @(
        'HKLM:\SOFTWARE\BlueStacks_nxt',
        'HKLM:\SOFTWARE\BlueStacks_msi5',
        'HKLM:\SOFTWARE\BlueStacks_nxt_cn',
        'HKLM:\SOFTWARE\BlueStacks',
        'HKLM:\SOFTWARE\BlueStacks_msi2'
    )) {
        try {
            $props = Get-ItemProperty -LiteralPath $rk -ErrorAction Stop
            foreach ($propName in @('DataDir', 'UserDefinedDir')) {
                $val = $props.$propName
                if ($val) {
                    $clean = ([string]$val).TrimEnd('\')
                    if (Test-Path -LiteralPath $clean) { [void]$dirs.Add($clean) }
                    $parent = Split-Path -Parent $clean
                    if ($parent -and (Test-Path -LiteralPath (Join-Path $parent 'bluestacks.conf'))) { [void]$dirs.Add($parent) }
                }
            }
        } catch { }
    }
    # 2. Standard ProgramData & all fixed drives fallback
    foreach ($d in @(
        'C:\ProgramData\BlueStacks_nxt',
        'C:\ProgramData\BlueStacks_msi5',
        'C:\ProgramData\BlueStacks_nxt_cn',
        'C:\ProgramData\BlueStacks',
        'C:\ProgramData\BlueStacks_msi2'
    )) {
        if (Test-Path -LiteralPath $d) { [void]$dirs.Add($d) }
    }
    foreach ($drv in @([System.IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq 'Fixed' -and $_.IsReady })) {
        foreach ($sub in @('BlueStacks_nxt','BlueStacks_msi5','ProgramData\BlueStacks_nxt','ProgramData\BlueStacks_msi5')) {
            $cand = Join-Path $drv.Name $sub
            if (Test-Path -LiteralPath (Join-Path $cand 'bluestacks.conf')) { [void]$dirs.Add($cand) }
        }
    }
    return @($dirs)
}

function Get-LDPlayerRoots {
    $dirs = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($rk in @('HKCU:\Software\XuanZhi\LDPlayer','HKCU:\Software\XuanZhi\LDPlayer9','HKLM:\SOFTWARE\XuanZhi\LDPlayer','HKLM:\SOFTWARE\XuanZhi\LDPlayer9')) {
        try {
            $val = (Get-ItemProperty -LiteralPath $rk -ErrorAction Stop).InstallDir
            if ($val -and (Test-Path -LiteralPath $val)) { [void]$dirs.Add(([string]$val).TrimEnd('\')) }
        } catch { }
    }
    foreach ($emu in @(Get-RunningEmulators | Where-Object { $_.ProcessName -match '(?i)^(dnplayer|LdVBoxHeadless|Ld9BoxHeadless)$' })) {
        try { if ($emu.Path) { [void]$dirs.Add((Split-Path -Parent $emu.Path)) } } catch { }
    }
    foreach ($drv in @([System.IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq 'Fixed' -and $_.IsReady })) {
        foreach ($sub in @('LDPlayer','Program Files\LDPlayer')) {
            $cand = Join-Path $drv.Name $sub
            if (Test-Path -LiteralPath $cand) { [void]$dirs.Add($cand) }
        }
    }
    return @($dirs)
}

function Get-MEmuRoots {
    $dirs = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($rk in @('HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\MEmu','HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\MEmu')) {
        try {
            $val = (Get-ItemProperty -LiteralPath $rk -ErrorAction Stop).InstallLocation
            if ($val) {
                $vm = Join-Path $val 'MemuHyperv VMs'
                if (Test-Path -LiteralPath $vm) { [void]$dirs.Add($vm) }
                elseif (Test-Path -LiteralPath $val) { [void]$dirs.Add($val) }
            }
        } catch { }
    }
    foreach ($emu in @(Get-RunningEmulators | Where-Object { $_.ProcessName -match '(?i)^MEmuHeadless$' })) {
        try {
            if ($emu.Path) {
                $pDir = Split-Path -Parent (Split-Path -Parent $emu.Path)
                if ($pDir -and (Test-Path -LiteralPath $pDir)) { [void]$dirs.Add($pDir) }
            }
        } catch { }
    }
    foreach ($drv in @([System.IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq 'Fixed' -and $_.IsReady })) {
        foreach ($sub in @('Program Files\Microvirt\MEmu\MemuHyperv VMs','Microvirt\MEmu\MemuHyperv VMs')) {
            $cand = Join-Path $drv.Name $sub
            if (Test-Path -LiteralPath $cand) { [void]$dirs.Add($cand) }
        }
    }
    return @($dirs)
}

function Get-BlueStacksConfigHashes {
    $map = @{}
    foreach ($d in @(Get-BlueStacksDataDirs)) {
        $f = Join-Path $d 'bluestacks.conf'
        if (Test-Path -LiteralPath $f) {
            try {
                # Track only root/adb security keys so normal FPS/window saves don't false-alarm
                $keys = @(Get-Content -LiteralPath $f -ErrorAction Stop | Where-Object { $_ -match '^bst\.(?:instance\.[^=]+\.)?(?:enable_root_access|enable_adb_access)=' } | Sort-Object)
                $map[$f] = ($keys -join "`n")
            } catch { }
        }
    }
    return $map
}


function Get-RemoteControlSuspects {
    $hits = @()
    foreach ($p in @(Get-Process -ErrorAction SilentlyContinue)) {
        if ($p.ProcessName -match $RemoteControlRegex) {
            $pPath = $null; try { $pPath = $p.Path } catch { }
            $hits += "$($p.ProcessName).exe (PID $($p.Id)) $(Hide-User $pPath)"
        }
    }
    return $hits
}

function Get-AllowedAppDllSuspects {
    $hits = @()
    $targets = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match '(?i)^(Discord|chrome|Spotify)$' })
    foreach ($t in $targets) {
        $mods = $null; try { $mods = @($t.Modules) } catch { continue }
        foreach ($m in $mods) {
            $mp = $null; try { $mp = $m.FileName } catch { continue }
            if (-not $mp -or $mp -match '(?i)^[A-Z]:\\(Windows|Program Files|Program Files \(x86\))\\') { continue }
            if ($mp -match '(?i)\\(AppData\\Local\\Discord|AppData\\Local\\Google\\Chrome|AppData\\Roaming\\Spotify)\\') { continue }
            $sig = Get-DllSignature $mp
            if (-not $sig.Valid -and $sig.Status -ne 'UnknownError') {
                $dn = [System.IO.Path]::GetFileName($mp)
                $hits += "Unsigned DLL '$dn' loaded into $($t.ProcessName).exe (PID $($t.Id)) | $(Hide-User $mp)"
            }
        }
    }
    return @($hits | Select-Object -Unique)
}

function Get-ChildProcessSuspects {
    $hits = @()
    try {
        $all = @(Get-CimInstance Win32_Process -ErrorAction Stop)
        $byId = @{}
        foreach ($p in $all) { $byId[[int]$p.ProcessId] = $p }
        foreach ($p in $all) {
            $parent = $byId[[int]$p.ParentProcessId]
            if (-not $parent) { continue }
            if ($parent.Name -notmatch '(?i)^(Discord|chrome|Spotify)\.exe$') { continue }
            $cp = [string]$p.ExecutablePath
            if (-not $cp) { continue }
            # Ignore an allowed app spawning its own worker/renderer process with the exact same signed binary
            if ($parent.ExecutablePath -and ($cp -ieq [string]$parent.ExecutablePath) -and (($parent.Name -ieq 'Spotify.exe') -or (Get-DllSignature $cp).Valid)) { continue }
            $base = [System.IO.Path]::GetFileNameWithoutExtension([string]$p.Name)
            if (-not (Test-AppAllowed $base $cp)) {
                $hits += "$($parent.Name) spawned non-allowed child: $($p.Name) (PID $($p.ProcessId)) | $(Hide-User $cp)"
            }
        }
    } catch { }
    return @($hits | Select-Object -Unique)
}

function Get-InputAutomationSuspects {
    $hits = @()
    try {
        foreach ($p in @(Get-CimInstance Win32_Process -ErrorAction Stop)) {
            if ($p.Name -match '(?i)^(python|pythonw|node)\.exe$') {
                $cmd = [string]$p.CommandLine
                if ($cmd -match '(?i)(pyautogui|win32api|pynput|keyboard\.|mouse\.)') {
                    $hits += "$($p.Name) (PID $($p.ProcessId)): automation keyword matched"
                }
            }
        }
    } catch { }
    return $hits
}

function Get-HidSuspects {
    $hits = @()
    try {
        foreach ($d in @(Get-PnpDevice -PresentOnly -ErrorAction Stop | Where-Object { $_.Class -in @('HIDClass','Keyboard','Mouse') })) {
            if ($d.InstanceId -match '(?i)VID_(2341|2A03|16C0|2E8A|1A86|10C4)') {
                $hits += "$($d.FriendlyName) [$($d.InstanceId)]"
            }
        }
    } catch { }
    return $hits
}

function Get-VpnAdapters {
    $hits = @()
    try {
        foreach ($a in @(Get-NetAdapter -ErrorAction Stop | Where-Object { $_.Status -eq 'Up' -and ($_.Name -match '(?i)(TAP|TUN|WireGuard|OpenVPN|VPN|Proton|Nord|ZeroTier|Tailscale)' -or $_.InterfaceDescription -match '(?i)(TAP|TUN|WireGuard|OpenVPN|VPN|Proton|Nord|ZeroTier|Tailscale)') })) {
            $hits += "$($a.Name) ($($a.InterfaceDescription))"
        }
    } catch { }
    return $hits
}

function Get-ActiveAdbSuspects {
    $out = @()
    foreach ($p in @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match '(?i)^(adb|HD-Adb)$' })) {
        $path = $null; try { $path = $p.Path } catch { }
        if ($path -and (Get-RelevanceScope $path $p.ProcessName) -eq 'Emulator') { continue }  # v5.8: emulator's own HD-Adb binary is INFO
        $out += "Active process: $($p.ProcessName).exe (PID $($p.Id)) $(Hide-User $path)"
    }
    try {
        # Port 5037 (ADB daemon server) is always suspicious
        $p5037 = @(Get-NetTCPConnection -State Listen -ErrorAction Stop | Where-Object { $_.LocalPort -eq 5037 })
        foreach ($l in $p5037) {
            $pName = ''; try { $pName = (Get-Process -Id $l.OwningProcess -ErrorAction SilentlyContinue).ProcessName } catch { }
            $out += "ADB server port listening: $($l.LocalAddress):5037 (PID $($l.OwningProcess) $pName)"
        }
        # Port 5555: BlueStacks/MSI HD-Player.exe always binds 127.0.0.1:5555 internally even when ADB is OFF.
        # Only flag if an Established connection is active on 5555, listening on non-loopback, or owned by a non-emulator process.
        $emuNames = @('HD-Player', 'Bluestacks', 'dnplayer', 'LdVBoxHeadless', 'Ld9BoxHeadless', 'MEmuHeadless', 'MEmu', 'AndroidProcess', 'BstkSVC')
        $l5555 = @(Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue | Where-Object { $_.LocalPort -eq 5555 })
        foreach ($l in $l5555) {
            $pName = ''; try { $pName = (Get-Process -Id $l.OwningProcess -ErrorAction SilentlyContinue).ProcessName } catch { }
            $isLoopback = ($l.LocalAddress -eq '127.0.0.1' -or $l.LocalAddress -eq '::1')
            $isEmu = ($emuNames -contains $pName)
            if (-not $isLoopback -or -not $isEmu) {
                $out += "ADB listening port: $($l.LocalAddress):5555 (PID $($l.OwningProcess) $pName)"
            }
        }
        $est5555 = @(Get-NetTCPConnection -State Established -ErrorAction SilentlyContinue | Where-Object { $_.LocalPort -eq 5555 -or $_.RemotePort -eq 5555 })
        foreach ($c in $est5555) {
            $pName = ''; try { $pName = (Get-Process -Id $c.OwningProcess -ErrorAction SilentlyContinue).ProcessName } catch { }
            $out += "ACTIVE ADB connection on port 5555: $($c.LocalAddress):$($c.LocalPort) <-> $($c.RemoteAddress):$($c.RemotePort) (PID $($c.OwningProcess) $pName)"
        }
    } catch { }
    return @($out | Select-Object -Unique)
}



function Invoke-ExeTimeout([string]$Exe, [string]$Arguments, [int]$TimeoutMs = 8000) {
    try {
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = $Exe
        $psi.Arguments = $Arguments
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $pr = [System.Diagnostics.Process]::Start($psi)
        $outTask = $pr.StandardOutput.ReadToEndAsync()
        $null = $pr.StandardError.ReadToEndAsync()
        if (-not $pr.WaitForExit($TimeoutMs)) {
            try { $pr.Kill() } catch { }
            return $null
        }
        return $outTask.Result
    } catch { return $null }
}

function Get-MobileLinkSuspects {
    $hits = @()
    # 1. USB-connected Android phone in ADB / USB-Debugging mode
    try {
        $usbDevs = @(Get-CimInstance -ClassName Win32_PnPEntity -Filter "PNPClass='AndroidUsbDeviceClass' OR Name LIKE '%ADB Interface%'" -ErrorAction Stop)
        foreach ($d in $usbDevs) {
            $hits += "USB Android ADB phone connected: $($d.Name) [$($d.DeviceID)]"
        }
    } catch { }
    # 2. Inbound LAN/WiFi device connected to local ADB ports (remote mobile panel)
    try {
        $lanRx = '^(::ffff:)?(10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.|169\.254\.)'
        $conns = @(Get-NetTCPConnection -State Established -ErrorAction Stop | Where-Object {
            ($_.LocalPort -eq 5037 -or ($_.LocalPort -ge 5554 -and $_.LocalPort -le 5585) -or $_.LocalPort -eq 21503) -and
            ($_.RemoteAddress -match $lanRx)
        })
        foreach ($c in $conns) {
            $op = Get-Process -Id $c.OwningProcess -ErrorAction SilentlyContinue
            $pn = if ($op) { $op.ProcessName } else { "PID $($c.OwningProcess)" }
            $hits += "LAN/WiFi device $($c.RemoteAddress) connected to ADB port $($c.LocalPort) ($pn)"
        }
    } catch { }
    return @($hits | Select-Object -Unique)
}

function Get-ImGuiSuspects {
    $out = @()
    foreach ($imPid in [AcNative]::FindImGuiWindows()) {
        if ($imPid -eq $PID) { continue }
        $op = Get-Process -Id $imPid -ErrorAction SilentlyContinue
        if (-not $op) { continue }
        $opPath = $null; try { $opPath = $op.Path } catch { }
        $isUnsigned = $false
        $sigTxt = 'unknown'
        if ($opPath) {
            $sig = Get-DllSignature $opPath
            if ($sig.Valid -and ($sig.Signer -match $TrustedSignerRegex)) { continue }
            $isUnsigned = (-not $sig.Valid)
            $sigTxt = if ($sig.Valid) { "signed: $($sig.Signer)" } else { "unsigned ($($sig.Status))" }
        }
        $start = 0; try { $start = $op.StartTime.Ticks } catch { }
        $out += [pscustomobject]@{
            Key      = "imgui:$($op.ProcessName):$($op.Id):$start"
            Name     = $op.ProcessName
            ProcId   = $op.Id
            Path     = $opPath
            Unsigned = $isUnsigned
            Detail   = "ImGui window detected (common cheat menu framework): '$($op.ProcessName)' (PID $($op.Id)) [$sigTxt] $(Hide-User $opPath)"
        }
    }
    return $out
}


# v5.8: name keywords are a prioritisation hint (NameHit) only - never a finding alone.
# Bare 'bypass|headshot|spoofer|stream mode|macro ff' REMOVED - compounds required below.
$CheatPanelNameRegex = '(?i)(ninjahax|ninja[\s_-]*hax|nexora|(?<!anti[\s_-]?)cheat(?!sheet)|(?<!anti[\s_-]?)hack(?!athon)|\bhax\b|aimbot|aimlock|aimkill|headshot.*(aim|mod|hack|ff|panel)|silent[\s_-]?aim|trigger[\s_-]?bot|no[\s_-]?recoil|inject[eo]r|extreme[\s_-]?injector|gh[\s_-]?injector|guidedhacking|modmenu|ffpanel|external[\s_-]*panel|cheat[\s_-]*panel|vip[\s_-]*panel|sensi[\s_-]*panel|crack[\s_-]*panel|mod[\s_-]*panel|aim[\s_-]*panel|kdmapper|cheatengine|artmoney|xenos|reclass|squalr|ksdumper|scylla|gameguardian|chams|wallhack|esp[\s_-]?hack|regedit[\s_-]?ff|ff[\s_-]?regedit|antiban|anti[\s_-]?ban|magic[\s_-]?bullet|macro[\s_-]?ff.*(mod|hack|aim)|stream[\s_-]?mode.*(cheat|hack|panel))'
$ProxyDllNameRegex   = '(?i)^(version|d3d11|dxgi|winmm|opengl32|hid|dinput8|dbghelp|wsock32|msimg32)\.dll$'

# Canonical Windows system binary paths - if any of these runs or is deleted from a DIFFERENT path, it is CRITICAL (RED)
$SystemBinaryCanonicalMap = @{
    'explorer'              = '(?i)^[A-Z]:\\Windows\\explorer\.exe$'
    'svchost'               = '(?i)^[A-Z]:\\Windows\\(System32|SysWOW64)\\svchost\.exe$'
    'lsass'                 = '(?i)^[A-Z]:\\Windows\\System32\\lsass\.exe$'
    'csrss'                 = '(?i)^[A-Z]:\\Windows\\System32\\csrss\.exe$'
    'smss'                  = '(?i)^[A-Z]:\\Windows\\System32\\smss\.exe$'
    'wininit'               = '(?i)^[A-Z]:\\Windows\\System32\\wininit\.exe$'
    'winlogon'              = '(?i)^[A-Z]:\\Windows\\System32\\winlogon\.exe$'
    'services'              = '(?i)^[A-Z]:\\Windows\\System32\\services\.exe$'
    'dwm'                   = '(?i)^[A-Z]:\\Windows\\System32\\dwm\.exe$'
    'conhost'               = '(?i)^[A-Z]:\\(Windows\\(System32|SysWOW64)\\conhost\.exe|Program Files\\WindowsApps\\Microsoft\.WindowsTerminal)'
    'taskhostw'             = '(?i)^[A-Z]:\\Windows\\(System32|SysWOW64)\\taskhostw\.exe$'
    'sihost'                = '(?i)^[A-Z]:\\Windows\\System32\\sihost\.exe$'
    'ctfmon'                = '(?i)^[A-Z]:\\Windows\\(System32|SysWOW64)\\ctfmon\.exe$'
    'spoolsv'               = '(?i)^[A-Z]:\\Windows\\System32\\spoolsv\.exe$'
    'dllhost'               = '(?i)^[A-Z]:\\Windows\\(System32|SysWOW64)\\dllhost\.exe$'
    'rundll32'              = '(?i)^[A-Z]:\\Windows\\(System32|SysWOW64)\\rundll32\.exe$'
    'cmd'                   = '(?i)^[A-Z]:\\Windows\\(System32|SysWOW64)\\cmd\.exe$'
    'taskmgr'               = '(?i)^[A-Z]:\\Windows\\(System32|SysWOW64)\\Taskmgr\.exe$'
    'msiexec'               = '(?i)^[A-Z]:\\Windows\\(System32|SysWOW64)\\msiexec\.exe$'
    'audiodg'               = '(?i)^[A-Z]:\\Windows\\System32\\audiodg\.exe$'
    'fontdrvhost'           = '(?i)^[A-Z]:\\Windows\\System32\\fontdrvhost\.exe$'
    'lsaiso'                = '(?i)^[A-Z]:\\Windows\\System32\\LsaIso\.exe$'
    'smartscreen'           = '(?i)^[A-Z]:\\Windows\\System32\\smartscreen\.exe$'
    'runtimebroker'         = '(?i)^[A-Z]:\\Windows\\System32\\RuntimeBroker\.exe$'
    'backgroundtaskhost'    = '(?i)^[A-Z]:\\Windows\\(System32|SysWOW64)\\backgroundTaskHost\.exe$'
    'applicationframehost'  = '(?i)^[A-Z]:\\Windows\\System32\\ApplicationFrameHost\.exe$'
    'searchindexer'         = '(?i)^[A-Z]:\\Windows\\System32\\SearchIndexer\.exe$'
    'wmiprvse'              = '(?i)^[A-Z]:\\Windows\\(System32|SysWOW64)\\wbem\\WmiPrvSE\.exe$'
    'securityhealthservice' = '(?i)^[A-Z]:\\Windows\\System32\\SecurityHealthService\.exe$'
    'regedit'               = '(?i)^[A-Z]:\\Windows\\(regedit\.exe|(System32|SysWOW64)\\regedit\.exe)$'
    'notepad'               = '(?i)^[A-Z]:\\(Windows\\(notepad\.exe|(System32|SysWOW64)\\notepad\.exe)|Program Files\\WindowsApps\\Microsoft\.WindowsNotepad)'
    'powershell'            = '(?i)^[A-Z]:\\Windows\\(System32|SysWOW64)\\WindowsPowerShell\\v1\.0\\powershell\.exe$'
    'msmpeng'               = '(?i)^[A-Z]:\\ProgramData\\Microsoft\\Windows Defender\\Platform\\[^\\]+\\MsMpEng\.exe$'
}

$PopularAppMasqRegex = '(?i)^(chrome|msedge|discord|spotify|steam|hd-player|bluestacks|dnplayer|obs64|nvidia|geforce)$'

function Test-SystemBinaryMasquerade([string]$FullPath) {
    if (-not $FullPath) { return $false }
    try {
        # Sysnative is Windows's legitimate 64-bit System32 alias for 32-bit processes
        $normPath = ($FullPath -replace '(?i)^([A-Z]:\\Windows)\\Sysnative\\', '$1\System32\')
        $base = [System.IO.Path]::GetFileNameWithoutExtension($normPath).ToLowerInvariant()
        if ($SystemBinaryCanonicalMap.ContainsKey($base)) {
            return ($normPath -notmatch $SystemBinaryCanonicalMap[$base])
        }
    } catch { }
    return $false
}

function Get-DosDeviceDriveMap {
    $map = @{}
    try {
        foreach ($d in [System.IO.DriveInfo]::GetDrives()) {
            $dl = $d.Name.TrimEnd('\')
            $dev = [AcNative]::DosDevice($dl)
            if ($dev) { $map[$dev.TrimEnd('\')] = $dl }
        }
    } catch { }
    return $map
}

function Convert-DevicePathToWinPath([string]$DevPath, [hashtable]$DriveMap) {
    if (-not $DevPath) { return $DevPath }
    foreach ($k in $DriveMap.Keys) {
        if ($DevPath.StartsWith($k, [System.StringComparison]::OrdinalIgnoreCase)) {
            return ($DriveMap[$k] + $DevPath.Substring($k.Length))
        }
    }
    return $DevPath
}

function Get-SubDirDlls([string]$RootDir, [int]$MaxDepth = 3) {
    $found = New-Object System.Collections.ArrayList
    if (-not $RootDir -or -not (Test-Path -LiteralPath $RootDir)) { return @() }
    $skipRx = '(?i)\\(node_modules|\.git|\.vscode|__pycache__|venv|\.venv|SteamLibrary|Windows|Program Files)\\'
    $queue = New-Object System.Collections.Queue
    $queue.Enqueue([pscustomobject]@{ Dir = $RootDir; Depth = 0 })
    while ($queue.Count -gt 0 -and $found.Count -lt 250) {
        $cur = $queue.Dequeue()
        try {
            foreach ($f in @(Get-ChildItem -LiteralPath $cur.Dir -Filter '*.dll' -File -ErrorAction SilentlyContinue)) {
                [void]$found.Add($f)
            }
            if ($cur.Depth -lt $MaxDepth) {
                foreach ($sub in @(Get-ChildItem -LiteralPath $cur.Dir -Directory -ErrorAction SilentlyContinue)) {
                    if (($sub.FullName + '\') -match $skipRx) { continue }
                    $queue.Enqueue([pscustomobject]@{ Dir = $sub.FullName; Depth = ($cur.Depth + 1) })
                }
            }
        } catch { }
    }
    return $found.ToArray()
}

function Get-WrongPathProxyDlls {
    $out = @()
    $seen = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    $emuDirs = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)

    # 1. Running emulator directories + known emulator install folders
    foreach ($emu in (Get-RunningEmulators)) {
        try {
            if ($emu.Path) {
                $dir = Split-Path -Parent $emu.Path
                if ($dir -and (Test-Path -LiteralPath $dir)) { [void]$emuDirs.Add($dir) }
            }
        } catch { }
    }
    foreach ($ed in @($DllEmulatorPrefixes)) {
        if ($ed -and (Test-Path -LiteralPath $ed)) { [void]$emuDirs.Add($ed) }
    }

    # Collect candidate suspicious DLLs from Emulator dirs (top-level)
    $candidates = New-Object System.Collections.ArrayList
    foreach ($dir in $emuDirs) {
        try {
            foreach ($f in @(Get-ChildItem -LiteralPath $dir -Filter '*.dll' -File -ErrorAction SilentlyContinue)) {
                if ($f.Name -notmatch $ProxyDllNameRegex) { continue }
                if ($seen.Add($f.FullName)) { [void]$candidates.Add([pscustomobject]@{ File = $f; InEmulator = $true }) }
            }
        } catch { }
    }

    # 2. User Desktop & Downloads (including subfolders up to depth 3 so extracted packs like Downloads\X-ADYO...\bs5\version.dll are caught!)
    $suspFolderHintRx = '(?i)(bs4|bs5|bluestacks|msi|ldplayer|memu|freefire|free[\s_-]?fire|graphico|sensi|panel|inject|aim|headshot|recoil|cheat|hack|mod|bypass|regedit|macro)'
    foreach ($ud in @(
        [Environment]::GetFolderPath('Desktop'),
        (Join-Path $env:USERPROFILE 'Downloads')
    )) {
        foreach ($f in @(Get-SubDirDlls $ud 3)) {
            $isProxyName = ($f.Name -match $ProxyDllNameRegex)
            $isSuspPath  = ($f.FullName -match $suspFolderHintRx)
            if (-not ($isProxyName -or $isSuspPath)) { continue }
            if ($f.FullName -match $BenignFileIgnoreRegex -and (-not $isProxyName)) { continue }
            if ($seen.Add($f.FullName)) { [void]$candidates.Add([pscustomobject]@{ File = $f; InEmulator = $false }) }
        }
    }

    # 3. Automatically deep-inspect each unsigned candidate DLL one by one
    foreach ($c in $candidates) {
        $f = $c.File
        try {
            $sig = Get-DllSignature $f.FullName
            if ($sig.Valid -or $sig.Status -eq 'UnknownError') { continue }
            Write-Host ("      -> Inspecting DLL: $($f.Name) ...") -NoNewline -ForegroundColor DarkGray
            $di = Get-DllDeepInspect $f.FullName
            $vCol = if ($di.Color) { $di.Color } else { 'Yellow' }
            Write-Host (" [$($di.Verdict)]") -ForegroundColor $vCol
            $shortHash = if ($di.Hash -and $di.Hash.Length -ge 16) { $di.Hash.Substring(0, 16) } else { $di.Hash }
            $locTag = if ($c.InEmulator) { 'emulator folder' } else { 'user folder' }
            $out += [pscustomobject]@{
                Path       = $f.FullName
                InEmulator = $c.InEmulator
                Verdict    = $di.Verdict
                Detail     = "Unsigned DLL in $locTag ('$($f.Name)'): [$(Hide-User $f.FullName)] ($($sig.Status)) | $($di.Summary) | SHA256:$shortHash"
            }
        } catch { }
    }
    return $out
}
function Get-BamDeletedHistory([int]$LookbackHrs = 48) {
    $red = @(); $yellow = @()
    $cutoff = (Get-Date).AddHours(-$LookbackHrs)
    $driveMap = Get-DosDeviceDriveMap
    $ignoreRx = '(' + ($BamIgnorePatterns -join '|') + ')'
    $seen = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    $bamRoots = @(
        'HKLM:\SYSTEM\CurrentControlSet\Services\bam\State\UserSettings',
        'HKLM:\SYSTEM\CurrentControlSet\Services\bam\UserSettings'
    )
    foreach ($root in $bamRoots) {
        if (-not (Test-Path -LiteralPath $root)) { continue }
        foreach ($sidKey in @(Get-ChildItem -LiteralPath $root -ErrorAction SilentlyContinue)) {
            $props = Get-ItemProperty -LiteralPath $sidKey.PSPath -ErrorAction SilentlyContinue
            if (-not $props) { continue }
            foreach ($p in $props.PSObject.Properties) {
                if ($p.Name -in @('PSPath','PSParentPath','PSChildName','PSDrive','PSProvider','Version','SequenceNumber')) { continue }
                if (-not ($p.Value -is [byte[]]) -or $p.Value.Length -lt 8) { continue }
                try {
                    $ft = [System.BitConverter]::ToInt64($p.Value, 0)
                    if ($ft -le 0) { continue }
                    $runTime = [DateTime]::FromFileTimeUtc($ft).ToLocalTime()
                    if ($runTime -lt $cutoff) { continue }
                } catch { continue }

                $winPath = Convert-DevicePathToWinPath $p.Name $driveMap
                if ($winPath -notmatch '^[A-Z]:\\') { continue }
                if (Test-Path -LiteralPath $winPath) { continue }  # still exists on disk
                if (-not $seen.Add($winPath)) { continue }

                $ts = $runTime.ToString('yyyy-MM-dd hh:mm tt')
                # v5.8: allowlists FIRST (keyword is only a NameHit hint via engine)
                if ($winPath -match "(?i)$ignoreRx" -or $winPath -match $BenignFileIgnoreRegex -or $winPath -match $SafeHistoryFolderRegex) { continue }
                if ($winPath -match '(?i)^[A-Z]:\\Windows\\(WinSxS|SoftwareDistribution|servicing|Installer|System32\\DriverStore)\\') { continue }
                if ($winPath -match '(?i)\\AppData\\Local\\Temp\\(ns[a-z0-9]+\.tmp|is-[a-z0-9]+\.tmp|_MEI\d+|RarSFX|7zS|scoped_dir)') { continue }
                if (Test-TierAExact $winPath) {
                    $red += "[BAM $ts] Ran & DELETED exact known-panel EXE: $(Hide-User $winPath)"
                } elseif (Test-SystemBinaryMasquerade $winPath) {
                    $red += "[BAM $ts] Ran & DELETED masqueraded Windows system EXE in WRONG path: $(Hide-User $winPath)"
                } else {
                    $yellow += "[BAM $ts] Ran & DELETED EXE (last 48h): $(Hide-User $winPath)"
                }
            }
        }
    }
    return [pscustomobject]@{ Red = @($red | Select-Object -First 25); Yellow = @($yellow | Select-Object -First 30) }
}

function Get-RecycleBinDeletedHistory([int]$LookbackHrs = 48) {
    $red = @(); $yellow = @()
    $cutoff = (Get-Date).AddHours(-$LookbackHrs)
    $interestingExt = '(?i)\.(exe|dll|sys|apk|ahk|bat|cmd|ps1|vbs|zip|rar|7z|reg|msi)$'
    $ignoreRx = '(' + ($BamIgnorePatterns -join '|') + ')'
    $seen = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)

    foreach ($drv in @([System.IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq 'Fixed' -and $_.IsReady })) {
        $rbRoot = Join-Path $drv.Name '$Recycle.Bin'
        if (-not (Test-Path -LiteralPath $rbRoot)) { continue }
        $iFiles = @(Get-ChildItem -LiteralPath $rbRoot -Recurse -Force -Filter '$I*' -File -ErrorAction SilentlyContinue |
            Where-Object { $_.LastWriteTime -ge $cutoff })
        foreach ($f in $iFiles) {
            try {
                $bytes = [System.IO.File]::ReadAllBytes($f.FullName)
                if ($bytes.Length -lt 28) { continue }
                $ver = [System.BitConverter]::ToInt64($bytes, 0)
                $delFt = [System.BitConverter]::ToInt64($bytes, 16)
                $delTime = [DateTime]::FromFileTimeUtc($delFt).ToLocalTime()
                if ($delTime -lt $cutoff) { continue }

                $origPath = ''
                if ($ver -eq 1) {
                    $origPath = [System.Text.Encoding]::Unicode.GetString($bytes, 24, $bytes.Length - 24).TrimEnd([char]0)
                } elseif ($ver -eq 2 -and $bytes.Length -ge 30) {
                    $charCount = [System.BitConverter]::ToInt32($bytes, 24)
                    $byteLen = [Math]::Min($charCount * 2, $bytes.Length - 28)
                    if ($byteLen -gt 0) {
                        $origPath = [System.Text.Encoding]::Unicode.GetString($bytes, 28, $byteLen).TrimEnd([char]0)
                    }
                }
                if (-not $origPath) { continue }
                if (-not $seen.Add($origPath)) { continue }

                $leaf = Split-Path -Leaf $origPath
                # v5.8: allowlists FIRST; keyword only a hint. Tier-A exact = red.
                if ($origPath -match "(?i)$ignoreRx" -or $origPath -match $BenignFileIgnoreRegex -or $origPath -match $SafeHistoryFolderRegex) { continue }
                $isTierA   = (Test-TierAExact $origPath)
                $isMasq    = (Test-SystemBinaryMasquerade $origPath)
                $isProxy   = ($leaf -match $ProxyDllNameRegex) -and ($origPath -notmatch '(?i)^[A-Z]:\\Windows\\(System32|SysWOW64)\\')
                $isExt     = ($leaf -match $interestingExt)

                if (-not ($isTierA -or $isMasq -or $isProxy -or $isExt)) { continue }
                $ts = $delTime.ToString('yyyy-MM-dd hh:mm tt')

                if ($isTierA) {
                    $red += "[RecycleBin $ts] Deleted exact known-panel file: $(Hide-User $origPath)"
                } elseif ($isMasq) {
                    $red += "[RecycleBin $ts] Deleted masqueraded Windows system EXE in WRONG path: $(Hide-User $origPath)"
                } elseif ($isProxy) {
                    $red += "[RecycleBin $ts] Deleted proxy DLL from non-system path: $(Hide-User $origPath)"
                } else {
                    # Verify companion $R file digital signature in Recycle Bin: skip validly signed legitimate binaries
                    $rFile = Join-Path $f.DirectoryName ('$R' + $f.Name.Substring(2))
                    if (Test-Path -LiteralPath $rFile) {
                        $rSig = Get-DllSignature $rFile
                        if ($rSig -and $rSig.Valid) { continue }
                    }
                    $yellow += "[RecycleBin $ts] Deleted unsigned executable/DLL/archive (last 48h): $(Hide-User $origPath)"
                }
            } catch { }
        }
    }
    return [pscustomobject]@{ Red = @($red | Select-Object -First 25); Yellow = @($yellow | Select-Object -First 30) }
}

function Get-UsnDeletedHistory([int]$LookbackHrs = 48) {
    $red = @(); $yellow = @(); $wipedNote = $null
    $cutoff = (Get-Date).AddHours(-$LookbackHrs)
    $interestingExt = '(?i)\.(exe|dll|sys|apk|ahk|bat|ps1|zip|rar|7z)$'
    $ignoreRx = '(' + ($BamIgnorePatterns -join '|') + '|tmp|cache|backup|manifest|mui|nls|cat|winmd|ni\.dll|resources\.dll)'

    try {
        $qOut = Invoke-ExeTimeout 'fsutil.exe' 'usn queryjournal C:' 4000
        if (-not $qOut) { return [pscustomobject]@{ Red = @(); Yellow = @(); Wiped = $null } }
        $firstUsn = [int64]0; $nextUsn = [int64]0
        if ($qOut -match '(?i)First Usn\s*:\s*0x([0-9a-f]+)') { $firstUsn = [Convert]::ToInt64($Matches[1], 16) }
        if ($qOut -match '(?i)Next Usn\s*:\s*0x([0-9a-f]+)')  { $nextUsn  = [Convert]::ToInt64($Matches[1], 16) }
        if ($nextUsn -le 0) { return [pscustomobject]@{ Red = @(); Yellow = @(); Wiped = $null } }

        # Fast tail read: only inspect last ~25 MB of USN records so it finishes in ~1-2 seconds
        $startUsn = [Math]::Max($firstUsn, ($nextUsn - 25000000))
        $rOut = Invoke-ExeTimeout 'fsutil.exe' ("usn readjournal C: startusn={0} csv" -f $startUsn) 6500
        if (-not $rOut) { return [pscustomobject]@{ Red = @(); Yellow = @(); Wiped = $null } }

        $seen = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
        $oldestTs = $null
        foreach ($line in ($rOut -split "`r?`n")) {
            if (-not $line -or $line.StartsWith('Usn,')) { continue }
            # Only inspect Delete or Rename-Old-Name records
            if ($line -notmatch '(?i)(File delete|Rename: old name)') { continue }
            $parts = $line -split ','
            if ($parts.Count -lt 6) { continue }
            $fname  = $parts[1].Trim('"').Trim()
            $reason = $parts[4].Trim('"').Trim()
            $tsRaw  = $parts[5].Trim('"').Trim()
            if (-not $fname) { continue }

            $recTime = $null
            try { $recTime = [DateTime]::Parse($tsRaw) } catch { }
            if ($recTime) {
                if (-not $oldestTs -or $recTime -lt $oldestTs) { $oldestTs = $recTime }
                if ($recTime -lt $cutoff) { continue }
            }

            if ($fname -match "(?i)$ignoreRx" -or $fname -match $BenignFileIgnoreRegex) { continue }
            $isTierA   = (Test-TierAExact $fname)
            $isProxy   = ($fname -match $ProxyDllNameRegex)
            $isExt     = ($fname -match $interestingExt)
            if (-not ($isTierA -or $isProxy -or $isExt)) { continue }
            if (-not $seen.Add($fname)) { continue }

            $tsTxt = if ($recTime) { $recTime.ToString('yyyy-MM-dd hh:mm tt') } else { 'recent' }
            $act   = if ($reason -match '(?i)File delete') { 'Deleted' } else { 'Renamed' }

            if ($isTierA) {
                $red += "[USN $tsTxt] $act exact known-panel file: $fname"
            } elseif ($isProxy) {
                $yellow += "[USN $tsTxt] $act proxy DLL (verify if cheat sideload): $fname"
            } else {
                # Pathless generic .exe/.dll deletes in USN are overwhelmingly app auto-updates;
                # deleted user-folder EXEs are already caught with full paths by BAM/RecycleBin/PCA/ShimCache.
                if ($fname -match '(?i)\.(sys|apk|ahk)$') {
                    $yellow += "[USN $tsTxt] $act driver/script/APK (last 48h): $fname"
                }
            }
        }
        # If firstUsn == 0 and oldest record in entire journal is < UsnRecentHrs, journal was likely recreated/wiped
        if ($firstUsn -eq 0 -and $oldestTs -and ($oldestTs -gt (Get-Date).AddHours(-$UsnRecentHrs))) {
            $wipedNote = "USN Journal appears recently recreated/wiped (oldest record: $($oldestTs.ToString('yyyy-MM-dd hh:mm tt')))"
        }
    } catch { }
    return [pscustomobject]@{ Red = @($red | Select-Object -First 25); Yellow = @($yellow | Select-Object -First 25); Wiped = $wipedNote }
}

function Get-PrefetchAndRecentSuspects([int]$LookbackHrs = 48) {
    $red = @(); $yellow = @()
    $cutoff = (Get-Date).AddHours(-$LookbackHrs)
    $ignoreRx = '(' + ($BamIgnorePatterns -join '|') + ')'

    # 1. Prefetch check (48h cheat keywords + wipe check)
    $pfDir = "$env:SystemRoot\Prefetch"
    if (Test-Path -LiteralPath $pfDir) {
        try {
            $allPf = @(Get-ChildItem -LiteralPath $pfDir -Filter '*.pf' -File -ErrorAction SilentlyContinue)
            $pfEnabled = 3
            try { $pfEnabled = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters' -Name 'EnablePrefetcher' -ErrorAction Stop).EnablePrefetcher } catch { }
            if ($pfEnabled -ne 0) {
                if ($allPf.Count -eq 0) {
                    $yellow += '[Prefetch] Prefetch folder is completely empty (possible evidence wipe)'
                } else {
                    $oldest = ($allPf | Sort-Object LastWriteTime | Select-Object -First 1).LastWriteTime
                    if ($oldest -gt (Get-Date).AddMinutes(-$PrefetchMinAgeMin)) {
                        $yellow += "[Prefetch] All Prefetch files are newer than $PrefetchMinAgeMin min (oldest: $($oldest.ToString('hh:mm tt'))) - possible wipe"
                    }
                }
            }
            foreach ($pf in @($allPf | Where-Object { $_.LastWriteTime -ge $cutoff })) {
                if (Test-TierAExact $pf.Name) {
                    $red += "[Prefetch $($pf.LastWriteTime.ToString('yyyy-MM-dd hh:mm tt'))] Exact known-panel execution record: $($pf.Name)"
                }
            }
        } catch { }
    }

    # 2. Recent shortcuts (.lnk) - catches deleted cheat folders/files opened within 48h
    $recDir = Join-Path $env:APPDATA 'Microsoft\Windows\Recent'
    if (Test-Path -LiteralPath $recDir) {
        try {
            $wsh = New-Object -ComObject WScript.Shell
            $lnks = @(Get-ChildItem -LiteralPath $recDir -Filter '*.lnk' -File -ErrorAction SilentlyContinue |
                Where-Object { $_.LastWriteTime -ge $cutoff })
            foreach ($lnk in $lnks) {
                try {
                    $tgt = $wsh.CreateShortcut($lnk.FullName).TargetPath
                    if (-not $tgt) { continue }
                    $ts = $lnk.LastWriteTime.ToString('yyyy-MM-dd hh:mm tt')
                    $isDel = (-not (Test-Path -LiteralPath $tgt))
                    $isTierA   = (Test-TierAExact $tgt) -or (Test-TierAExact $lnk.Name)
                    $isMasq    = (Test-SystemBinaryMasquerade $tgt)
                    if ($isTierA) {
                        $tag = if ($isDel) { 'DELETED' } else { 'OPENED' }
                        $red += "[Recent $ts] $tag exact known-panel file: $(Hide-User $tgt)"
                    } elseif ($isMasq) {
                        $red += "[Recent $ts] Masqueraded Windows system EXE in WRONG path: $(Hide-User $tgt)"
                    } elseif ($isDel -and ($tgt -match '(?i)\.(exe|dll|sys|apk|ahk|bat|ps1)$') -and ($tgt -notmatch "(?i)$ignoreRx") -and ($tgt -notmatch $BenignFileIgnoreRegex) -and ($tgt -notmatch $SafeHistoryFolderRegex)) {
                        $yellow += "[Recent $ts] Recently opened & DELETED file (last 48h): $(Hide-User $tgt)"
                    }
                } catch { }
            }
        } catch { }
    }
    return [pscustomobject]@{ Red = @($red | Select-Object -First 20); Yellow = @($yellow | Select-Object -First 25) }
}

function Get-SuspiciousPanelProcs {
    $out = @()
    foreach ($p in @(Get-Process -ErrorAction SilentlyContinue)) {
        if ($p.Id -eq $PID -or $p.Id -le 4) { continue }
        $pPath = $null; try { $pPath = $p.Path } catch { }
        $title = ''; try { $title = [string]$p.MainWindowTitle } catch { }
        $meta = $p.ProcessName + ' ' + $title
        if ($pPath -and (Test-Path -LiteralPath $pPath)) {
            try {
                $vi = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($pPath)
                $meta += ' ' + [string]$vi.OriginalFilename + ' ' + [string]$vi.ProductName + ' ' + [string]$vi.FileDescription
            } catch { }
        }
        $start = 0; try { $start = $p.StartTime.Ticks } catch { }
        # 0. Masqueraded Windows system binary (e.g. explorer.exe / svchost.exe / cmd.exe in WRONG path or non-Microsoft signed) -> CRITICAL RED
        if ($pPath) {
            if (Test-SystemBinaryMasquerade $pPath) {
                $out += [pscustomobject]@{
                    Key    = "masqsys:$($p.ProcessName):$($p.Id):$start"
                    Name   = $p.ProcessName
                    ProcId = $p.Id
                    Path   = $pPath
                    Level  = 'CRITICAL'
                    Points = 85
                    Detail = "MASQUERADED Windows system process in WRONG path: '$($p.ProcessName).exe' (PID $($p.Id)) [$(Hide-User $pPath)]"
                }
                continue
            }
            $baseLc = [System.IO.Path]::GetFileNameWithoutExtension($pPath).ToLowerInvariant()
            if ($SystemBinaryCanonicalMap.ContainsKey($baseLc) -and (Test-Path -LiteralPath $pPath)) {
                $sysSig = Get-DllSignature $pPath
                if ($sysSig.Status -ne 'UnknownError' -and (-not $sysSig.Valid -or ($sysSig.Signer -notmatch '(?i)Microsoft'))) {
                    $out += [pscustomobject]@{
                        Key    = "tampered_sys:$($p.ProcessName):$($p.Id):$start"
                        Name   = $p.ProcessName
                        ProcId = $p.Id
                        Path   = $pPath
                        Level  = 'CRITICAL'
                        Points = 85
                        Detail = "TAMPERED/FAKE Windows system binary (not Microsoft-signed): '$($p.ProcessName).exe' (PID $($p.Id)) [$($sysSig.Status)] [$(Hide-User $pPath)]"
                    }
                    continue
                }
            }
            # Fake/renamed cheat pretending to be a popular app (chrome/discord/spotify/hd-player) from user/temp folder without valid signature
            if ($p.ProcessName -match $PopularAppMasqRegex -and $pPath -match '(?i)(\\Downloads\\|\\Desktop\\|\\Temp\\|\\Public\\|^[D-Z]:\\[^\\]+\.exe$)' -and (Test-Path -LiteralPath $pPath)) {
                $appSig = Get-DllSignature $pPath
                if (-not $appSig.Valid) {
                    $out += [pscustomobject]@{
                        Key    = "masqapp:$($p.ProcessName):$($p.Id):$start"
                        Name   = $p.ProcessName
                        ProcId = $p.Id
                        Path   = $pPath
                        Level  = 'WARNING'
                        Points = 40
                        Detail = "Possible renamed cheat masquerading as '$($p.ProcessName).exe' (unsigned in suspicious path, PID $($p.Id)) [$(Hide-User $pPath)]"
                    }
                    continue
                }
            }
        }
        # 1. Exact known-panel match only (v5.8: keyword alone is just a NameHit hint, not a finding)
        if ((Test-TierAExact $pPath $p.ProcessName) -and $p.ProcessName -notmatch '(?i)^(chrome|msedge|firefox|opera|brave|powershell|pwsh|WindowsTerminal|conhost|UN_AntiCheat|notepad|explorer|Discord|Code|obs64|Telegram|WhatsApp|WinRAR|7zFM|Spotify|steamwebhelper)$') {
            $out += [pscustomobject]@{
                Key    = "panelkw:$($p.ProcessName):$($p.Id):$start"
                Name   = $p.ProcessName
                ProcId = $p.Id
                Path   = $pPath
                Level  = 'CRITICAL'
                Points = 60
                Detail = "Known cheat/panel signature matched ('$($Matches[0])'): '$($p.ProcessName).exe' (PID $($p.Id)) [$(Hide-User $pPath)]"
            }
            continue
        }
        # 2. Path-agnostic check: ANY unsigned, tampered, or self-deleted executable on ANY drive/folder (except core C:\Windows\, WindowsApps, or known CEF)
        if ($pPath -and ($pPath -notmatch $KnownUnsignedCefRegex)) {
            if ($TrustWindowsApps -and (Test-WindowsAppsPath $pPath)) { continue }
            $inCoreWin = ($pPath -match '(?i)^[A-Z]:\\Windows\\' -and $pPath -notmatch '(?i)^[A-Z]:\\Windows\\Temp\\')
            if ($inCoreWin) { continue }
            if (-not (Test-Path -LiteralPath $pPath)) {
                $out += [pscustomobject]@{
                    Key    = "missingexe:$($p.ProcessName):$($p.Id):$start"
                    Name   = $p.ProcessName
                    ProcId = $p.Id
                    Path   = $pPath
                    Level  = 'CRITICAL'
                    Points = 60
                    Detail = "Running process EXE missing on disk (self-deleted/packed): '$($p.ProcessName).exe' (PID $($p.Id)) [$(Hide-User $pPath)]"
                }
                continue
            }
            $sig = Get-DllSignature $pPath
            if (-not $sig.Valid -and $sig.Status -ne 'UnknownError') {
                # Ignore SpotX / Spicetify patched Spotify and known benign desktop utilities (TaskbarX, Mem Reduct)
                if ($p.ProcessName -ieq 'Spotify' -and $pPath -match '(?i)\\AppData\\Roaming\\Spotify\\Spotify\.exe$') { continue }
                if ($p.ProcessName -match '(?i)^(TaskbarX|memreduct|TranslucentTB|Lightshot|ShareX|Everything|PowerToys.*|SetTimerResolution|TimerResolution|ISLC|Intelligent standby list cleaner.*)$') { continue }
                $isTampered = ($sig.Status -eq 'HashMismatch')
                $isInstalledSafeDir = ($pPath -match '(?i)^[A-Z]:\\(Program Files( \(x86\))?|Riot Games|Steam|SteamLibrary|Epic Games|Windows)\\')
                if ($isTampered -or (-not $isInstalledSafeDir)) {
                    $lvl = 'WARNING'
                    $pts = 25
                    $why = if ($isTampered) { 'Modified/patched non-system binary (HashMismatch - verify if normal app)' } else { 'Unsigned process running (user/non-standard path)' }
                    $out += [pscustomobject]@{
                        Key    = "unsignedany:$($p.ProcessName):$($p.Id):$start"
                        Name   = $p.ProcessName
                        ProcId = $p.Id
                        Path   = $pPath
                        Level  = $lvl
                        Points = $pts
                        Detail = "${why}: '$($p.ProcessName).exe' (PID $($p.Id)) [$($sig.Status)] [$(Hide-User $pPath)]"
                    }
                }
            }
        }
    }
    return $out
}

function Get-SelfIntegritySuspects {
    $out = @()
    # 1. Debugger attached to our own scanner
    try {
        if ([AcNative]::IsProcessDebugged($PID)) {
            $out += [pscustomobject]@{ Key = 'self:dbg'; Name = 'SelfDebugger'; ProcId = $PID; Path = $null; Detail = 'Debugger attached to UN_AntiCheat scanner process!' }
        }
    } catch { }
    # 2. Debugger attached to any running emulator
    foreach ($emu in (Get-RunningEmulators)) {
        try {
            if ([AcNative]::IsProcessDebugged($emu.Id)) {
                $out += [pscustomobject]@{ Key = "emudbg:$($emu.Id)"; Name = $emu.ProcessName; ProcId = $emu.Id; Path = $null; Detail = "Debugger attached to Emulator $($emu.ProcessName).exe (PID $($emu.Id))!" }
            }
        } catch { }
    }
    # 3. Untrusted non-parent process holding WRITE/OPERATION handle to our scanner
    $parentPid = -1
    try { $parentPid = [int](Get-CimInstance Win32_Process -Filter "ProcessId=$PID" -ErrorAction Stop).ParentProcessId } catch { }
    foreach ($ownerPid in [AcNative]::FindWriteHandleOwners($PID)) {
        if ($ownerPid -le 4 -or $ownerPid -eq $PID) { continue }
        $op = Get-Process -Id $ownerPid -ErrorAction SilentlyContinue
        if (-not $op) { continue }
        $opPath = $null; try { $opPath = $op.Path } catch { }
        if (Test-TrustedHandleOwner $op $opPath) { continue }
        if ($ownerPid -eq $parentPid -and $opPath -and (Get-DllSignature $opPath).Valid) { continue }
        $start = 0; try { $start = $op.StartTime.Ticks } catch { }
        $out += [pscustomobject]@{
            Key    = "selfmem:$($op.ProcessName):$($op.Id):$start"
            Name   = $op.ProcessName
            ProcId = $op.Id
            Path   = $opPath
            Detail = "'$($op.ProcessName)' (PID $($op.Id)) holds WRITE/OPERATION memory handle to UN_AntiCheat scanner! [$(Hide-User $opPath)]"
        }
    }
    return $out
}

# --- Pre-Match Android-Side ADB Inspector & Lockdown (v4.9) ---
$AndroidSuspiciousPkgRegex = '(?i)(nexora|shizuku|magisk|kernelsu|\bksu\b|apatch|gameguardian|catch\.me\.if\.you\.can|virtual|parallel\.space|dualspace|vphone|vmos|xposed|lsposed|frida|luckypatcher|chelpus|injector|modmenu|aimbot|headshot|autoclicker|gg\.|ffpanel|panel)'
$AndroidOverlayIgnoreRegex = '(?i)^(com\.android\.|android$|com\.google\.|com\.bluestacks\.|com\.uncube\.|com\.ldmnq\.|com\.microvirt\.|com\.dts\.freefire|com\.garena\.)'

function Find-AdbExecutable {
    $candidates = @()
    foreach ($emu in (Get-RunningEmulators)) {
        try {
            $dir = Split-Path -Parent $emu.MainModule.FileName
            if ($dir) {
                $candidates += (Join-Path $dir 'HD-Adb.exe')
                $candidates += (Join-Path $dir 'adb.exe')
            }
        } catch { }
    }
    $candidates += @(
        'C:\Program Files\BlueStacks_nxt\HD-Adb.exe',
        'C:\Program Files\BlueStacks_msi5\HD-Adb.exe',
        'C:\Program Files\BlueStacks\HD-Adb.exe',
        'C:\Program Files\MSI App Player\HD-Adb.exe',
        'C:\LDPlayer\LDPlayer9\adb.exe',
        'C:\LDPlayer\LDPlayer4.0\adb.exe',
        'C:\Program Files\LDPlayer\LDPlayer9\adb.exe',
        'D:\LDPlayer\LDPlayer9\adb.exe',
        'C:\Program Files\Microvirt\MEmu\adb.exe',
        'D:\Program Files\Microvirt\MEmu\adb.exe',
        'C:\Program Files (x86)\SmartGaGa\ProjectTitan\Engine\adb.exe',
        'C:\Program Files\SmartGaGa\ProjectTitan\Engine\adb.exe',
        'D:\SmartGaGa\ProjectTitan\Engine\adb.exe'
    )
    foreach ($c in ($candidates | Select-Object -Unique)) {
        if ($c -and (Test-Path -LiteralPath $c)) { return $c }
    }
    try {
        $cmd = Get-Command adb.exe -ErrorAction Stop
        if ($cmd -and $cmd.Source) { return $cmd.Source }
    } catch { }
    return $null
}

function Get-EmulatorAdbPorts {
    $ports = New-Object System.Collections.Generic.List[int]
    foreach ($p in @(5555, 5565, 5575, 5585, 21503)) { [void]$ports.Add($p) }
    foreach ($d in @('C:\ProgramData\BlueStacks_nxt','C:\ProgramData\BlueStacks_msi5','C:\ProgramData\BlueStacks_nxt_cn','C:\ProgramData\BlueStacks','C:\ProgramData\BlueStacks_msi2')) {
        $conf = Join-Path $d 'bluestacks.conf'
        if (Test-Path -LiteralPath $conf) {
            try {
                foreach ($line in (Get-Content -LiteralPath $conf -ErrorAction SilentlyContinue)) {
                    if ($line -match 'adb_port="(\d+)"') {
                        $pn = [int]$Matches[1]
                        if ($pn -gt 0 -and -not $ports.Contains($pn)) { [void]$ports.Add($pn) }
                    }
                }
            } catch { }
        }
    }
    return @($ports | Select-Object -Unique)
}

function Test-AdbStillEnabled {
    $reasons = @()
    foreach ($d in @('C:\ProgramData\BlueStacks_nxt','C:\ProgramData\BlueStacks_msi5','C:\ProgramData\BlueStacks_nxt_cn','C:\ProgramData\BlueStacks','C:\ProgramData\BlueStacks_msi2')) {
        $conf = Join-Path $d 'bluestacks.conf'
        if (Test-Path -LiteralPath $conf) {
            foreach ($line in (Get-Content -LiteralPath $conf -ErrorAction SilentlyContinue)) {
                if ($line -match '^(?<k>bst\.[^=]*adb[^=]*)="1"') {
                    $reasons += "BlueStacks config still has $($Matches['k'])=`"1`""
                }
            }
        }
    }
    foreach ($ldRoot in @('C:\LDPlayer', 'C:\Program Files\LDPlayer', 'D:\LDPlayer', 'E:\LDPlayer')) {
        if (-not (Test-Path -LiteralPath $ldRoot)) { continue }
        foreach ($cfg in @(Get-ChildItem -Path $ldRoot -Filter 'leidian*.config' -Recurse -ErrorAction SilentlyContinue)) {
            $rawJson = Get-Content -LiteralPath $cfg.FullName -Raw -ErrorAction SilentlyContinue
            if ($rawJson -match '"basicSettings\.adbDebug"\s*:\s*1') {
                $reasons += "LDPlayer config ($($cfg.Name)) still has adbDebug enabled"
            }
        }
    }
    foreach ($a in @(Get-ActiveAdbSuspects)) {
        $reasons += $a
    }
    return @($reasons | Select-Object -Unique)
}

function Wait-AdbDisabled([string]$AdbExe) {
    while ($true) {
        Write-Host ''
        Write-Host ('  [!] ACTION REQUIRED: TURN OFF ADB IN EMULATOR SETTINGS NOW!').PadRight(80) -ForegroundColor Black -BackgroundColor Yellow
        Write-Host '      1. Open Emulator Settings -> Advanced / Other -> Turn OFF Android Debug Bridge (ADB).' -ForegroundColor Yellow
        Write-Host '      2. Save changes, then press ENTER on VERIFY ADB IS OFF below.' -ForegroundColor Yellow
        $pick = Show-RadioMenu 'ADB LOCKDOWN  (UP/DOWN arrows + ENTER)' @(
            @{ Label = 'VERIFY ADB IS OFF';         Desc = 'I turned OFF ADB in Emulator Settings, check now'; Color = 'Green' },
            @{ Label = 'CONTINUE ANYWAY (ADMIN)';   Desc = 'Bypass lockdown (logs CRITICAL/REVIEW warning)';   Color = 'Red' }
        )
        if ($pick -eq 1) {
            Add-Finding 'AndroidAdb' 'Admin bypassed ADB lockdown while ADB may still be active' 35 -Level 'WARNING'
            return
        }
        # Ensure our own temporary adb daemon is stopped before checking
        if ($AdbExe) {
            $null = Invoke-ExeTimeout $AdbExe 'kill-server' 4000
            Start-Sleep -Milliseconds 600
        }
        $stillOn = @(Test-AdbStillEnabled)
        if ($stillOn.Count -eq 0) {
            Write-Host '  [OK] ADB verified OFF (config & ports clean)!' -ForegroundColor Green
            return
        }
        Write-Host ''
        Write-Host '  [X] ADB IS STILL ENABLED! Turn it OFF in Emulator Settings and try again:' -ForegroundColor Red
        foreach ($r in $stillOn) { Write-Host "      - $r" -ForegroundColor Yellow }
    }
}

function Invoke-PreMatchAdbAudit {
    Write-Host ''
    Write-Host ('=' * 80) -ForegroundColor Cyan
    Write-Host "  PRE-MATCH ANDROID-SIDE ADB INSPECTOR (v$($script:Version))" -ForegroundColor White
    Write-Host ('=' * 80) -ForegroundColor DarkCyan
    Write-Host '  Scans inside Emulator Android OS for: Cheat/Panel APKs, Modded Free Fire,' -ForegroundColor Gray
    Write-Host '  hidden KernelSU/Magisk/su Root, and Android Overlay permissions.' -ForegroundColor Gray
    Write-Host '  (You will be asked to turn OFF ADB immediately after this 5-second scan.)' -ForegroundColor Gray

    while ($true) {
        $choice = Show-RadioMenu 'ANDROID-SIDE ADB CHECK  (UP/DOWN arrows + ENTER)' @(
            @{ Label = 'RUN ADB ANDROID CHECK';  Desc = 'ADB is ON in Emulator -> scan inside Android now';  Color = 'Green' },
            @{ Label = 'SKIP ADB CHECK (ADMIN)'; Desc = 'Skip Android scan (logged as Skipped in report)';   Color = 'Yellow' }
        )
        if ($choice -eq 1) {
            Set-CheckStatus 'AndroidAdb' 'Skipped'
            Add-Finding 'AndroidAdb' 'Pre-match Android ADB scan was skipped by admin (0 points)' 0 -Level 'INFO'
            return
        }

        $adbExe = Find-AdbExecutable
        if (-not $adbExe) {
            Write-Host '  [!] Could not locate adb.exe or HD-Adb.exe on this PC.' -ForegroundColor Yellow
            Write-Host '      Start your Emulator first, then select RUN ADB ANDROID CHECK again.' -ForegroundColor Yellow
            continue
        }

        Write-Host "  [*] Using ADB binary: $(Hide-User $adbExe)" -ForegroundColor Cyan
        Write-Host '  [*] Connecting to local Emulator ADB...' -ForegroundColor Cyan

        $null = Invoke-ExeTimeout $adbExe 'start-server' 6000
        foreach ($port in (Get-EmulatorAdbPorts)) {
            $null = Invoke-ExeTimeout $adbExe ("connect 127.0.0.1:$port") 2500
        }

        $devOut = Invoke-ExeTimeout $adbExe 'devices' 5000
        $devLines = @(if ($devOut) { ($devOut -split "`r?`n") | Where-Object { $_ -match '\s+device$' } })
        if ($devLines.Count -eq 0) {
            Write-Host ''
            Write-Host '  [!] No online Emulator ADB device found!' -ForegroundColor Red
            Write-Host '      Make sure: (1) Emulator is fully booted, and (2) ADB is turned ON in Emulator Settings.' -ForegroundColor Yellow
            continue
        }

        $serials = @($devLines | ForEach-Object { ($_ -split '\s+')[0].Trim() } | Select-Object -Unique)
        Write-Host "  [OK] Connected to Emulator ADB: $($serials -join ', ')" -ForegroundColor Green

        foreach ($ser in $serials) {
            Write-Host "  [*] Scanning Android OS on [$ser]..." -ForegroundColor Cyan

            # 1. Third-party installed packages (pm list packages -3)
            $pkgsOut = Invoke-ExeTimeout $adbExe ("-s $ser shell pm list packages -3") 10000
            $pkgsRaw = @(if ($pkgsOut) { $pkgsOut -split "`r?`n" })
            $pkgs = @($pkgsRaw | ForEach-Object { ($_ -replace '^package:', '').Trim() } | Where-Object { $_ })
            $suspPkgs = @($pkgs | Where-Object { $_ -match $AndroidSuspiciousPkgRegex })
            $otherPkgs = @($pkgs | Where-Object { $_ -notmatch '(?i)^com\.dts\.freefire' -and $_ -notmatch $AndroidSuspiciousPkgRegex })

            if ($suspPkgs.Count -gt 0) {
                Add-SignalFinding 'File' "androidpkg:$ser" 'ControlChannel' 'AndroidAdb' "Suspicious Android package(s) installed in Emulator [$ser]: $($suspPkgs.Count)" 60 $suspPkgs 'AndroidAdb' 'FF'
            }
            if ($otherPkgs.Count -gt 0) {
                Add-Finding 'AndroidAdb' "Other 3rd-party Android apps in Emulator [$ser] ($($otherPkgs.Count) - verify on screen share): $($otherPkgs -join ', ')" 0 -Level 'INFO'
            } else {
                Add-Finding 'AndroidAdb' "Installed 3rd-party packages [$ser]: $($pkgs.Count) total (no extra non-FF apps)" 0 -Level 'INFO'
            }

            # 2. Free Fire / Free Fire Max APK installer & integrity check
            $ffPkgs = @($pkgs | Where-Object { $_ -match '(?i)^com\.dts\.freefire(th|max)$' })
            if ($ffPkgs.Count -eq 0) {
                Add-Finding 'AndroidAdb' "Free Fire / Free Fire Max package not found in [$ser] (INFO)" 0 -Level 'INFO'
            } else {
                $instOut = Invoke-ExeTimeout $adbExe ("-s $ser shell pm list packages -i") 10000
                $pkgWithInst = @(if ($instOut) { $instOut -split "`r?`n" })
                foreach ($ff in $ffPkgs) {
                    $instLine = $pkgWithInst | Where-Object { $_ -match ("package:" + [regex]::Escape($ff) + "\b") } | Select-Object -First 1
                    $installer = 'unknown'
                    if ($instLine -match 'installer=(\S+)') { $installer = $Matches[1] }
                    $apkPathOut = Invoke-ExeTimeout $adbExe ("-s $ser shell pm path $ff") 6000
                    $apkPathLine = if ($apkPathOut) { ($apkPathOut -split "`r?`n" | Where-Object { $_ } | Select-Object -First 1) } else { $null }
                    $apkPath = if ($apkPathLine) { ($apkPathLine -replace '^package:', '').Trim() } else { '' }
                    $apkHash = ''
                    if ($apkPath) {
                        $hOutRaw = Invoke-ExeTimeout $adbExe ("-s $ser shell sha256sum $apkPath") 10000
                        $hOut = if ($hOutRaw) { ($hOutRaw -split "`r?`n" | Where-Object { $_ } | Select-Object -First 1) } else { '' }
                        if ($hOut -match '^([0-9a-fA-F]{64})') { $apkHash = $Matches[1].Substring(0, 16) + '...' }
                    }
                    $dumpOut = Invoke-ExeTimeout $adbExe ("-s $ser shell dumpsys package $ff") 10000
                    $certFp = ''; $isDebuggable = $false; $lastUpdDt = $null
                    if ($dumpOut) {
                        if ($dumpOut -match 'flags=\[[^\]]*DEBUGGABLE') { $isDebuggable = $true }
                        if ($dumpOut -match 'lastUpdateTime=(\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2})') {
                            try { $lastUpdDt = [DateTime]::ParseExact($Matches[1], 'yyyy-MM-dd HH:mm:ss', $null) } catch { }
                        }
                        if ($dumpOut -match 'signatures=\[([0-9a-fA-F]+)') {
                            $sigHex = $Matches[1]
                            try {
                                $sBytes = [System.Text.Encoding]::ASCII.GetBytes($sigHex.ToLowerInvariant())
                                $shaObj = [System.Security.Cryptography.SHA256]::Create()
                                $certFp = ([BitConverter]::ToString($shaObj.ComputeHash($sBytes))).Replace('-', '').Substring(0, 16)
                                $shaObj.Dispose()
                            } catch { }
                        }
                    }
                    if ($isDebuggable) {
                        Add-SignalFinding 'File' $ff 'ControlChannel' 'AndroidAdb' "Tampered DEBUGGABLE Free Fire APK detected [$ff] (certFP=$certFp)" 85 @("$ff | DEBUGGABLE=true | installer=$installer | sha256=$apkHash") 'AndroidAdb' 'FF'
                    } elseif ($dumpOut -and $dumpOut -match '(?i)(CN=Android Debug|a40da80a59d170caa950cf15c18c454d47a39b26989d8b640ecd745ba71bf5dc)') {
                        Add-SignalFinding 'File' $ff 'ControlChannel' 'AndroidAdb' "Re-signed testkey/debug-key Free Fire APK detected [$ff] (certFP=$certFp)" 85 @("$ff | testkey/debug cert | installer=$installer | sha256=$apkHash") 'AndroidAdb' 'FF'
                    } elseif ($installer -ne 'com.android.vending') {
                        Add-Finding 'AndroidAdb' "Sideloaded / non-Play-Store Free Fire APK [$ff] (installer=$installer | certFP=$certFp | sha256=$apkHash)" 25 @("$ff | installer=$installer | certFP=$certFp | path=$apkPath") -Level 'WARNING'
                    } else {
                        Add-Finding 'AndroidAdb' "Free Fire APK verified from Play Store [$ff] (certFP=$certFp | sha256=$apkHash)" 0 -Level 'INFO'
                    }
                }
            }

            # 3. Hidden Root / KernelSU / Magisk / su binary check
            $rootCmd = 'for p in /system/bin/su /system/xbin/su /sbin/su /vendor/bin/su /data/adb/ksu /data/adb/magisk /data/adb/ap /data/adb/modules; do if [ -e $p ]; then echo FOUND:$p; fi; done; which su 2>/dev/null'
            $rootRaw = Invoke-ExeTimeout $adbExe ("-s $ser shell $rootCmd") 8000
            $rootOut = @(if ($rootRaw) { ($rootRaw -split "`r?`n") | ForEach-Object { $_.Trim() } | Where-Object { $_ -match '^(FOUND:|/)' } | Select-Object -Unique })
            if ($rootOut.Count -gt 0) {
                Add-SignalFinding 'File' "root:$ser" 'ControlChannel' 'AndroidAdb' "Hidden Root / su / KernelSU / Magisk detected inside Emulator [$ser]" 60 $rootOut 'AndroidAdb' 'FF'
            }

            # 4. Android Overlay Permission (SYSTEM_ALERT_WINDOW)
            $ovRaw = Invoke-ExeTimeout $adbExe ("-s $ser shell appops query-op SYSTEM_ALERT_WINDOW allow") 8000
            $ovOut = @(if ($ovRaw) { ($ovRaw -split "`r?`n") | ForEach-Object { $_.Trim() } | Where-Object { $_ -and $_ -notmatch '^Error' -and $_ -notmatch $AndroidOverlayIgnoreRegex } })
            if ($ovOut.Count -gt 0) {
                Add-Finding 'AndroidAdb' "Android overlay permission (SYSTEM_ALERT_WINDOW) granted to 3rd-party app(s) in [$ser]: $($ovOut.Count)" 30 $ovOut -Level 'WARNING'
            }

            # 5. /data/local/tmp executables (owner/group/other x-bit), shared libs, scripts, or Frida artifacts
            $tmpRaw = Invoke-ExeTimeout $adbExe ("-s $ser shell ls -la /data/local/tmp 2>/dev/null") 8000
            $tmpHits = @()
            if ($tmpRaw) {
                foreach ($tl in ($tmpRaw -split "`r?`n")) {
                    $tl = $tl.Trim()
                    if (-not $tl -or $tl -match '^total\s' -or $tl -match '\s\.\.?$') { continue }
                    if ($tl -match '(?i)(frida|inject|cheat|bypass|hook|magisk|\.so\b|\.sh\b)' -or $tl -match '^-[rwx-]{0,8}x') {
                        $tmpHits += $tl
                    }
                }
            }
            if ($tmpHits.Count -gt 0) {
                Add-SignalFinding 'File' "tmp:$ser" 'ControlChannel' 'AndroidAdb' "Suspicious executable/script/Frida artifact(s) in /data/local/tmp [$ser]: $($tmpHits.Count)" 70 $tmpHits 'AndroidAdb' 'FF'
            }

            # 6. OBB & gameassetbundles stray file + recent modification timestamp check (PS 5.1 safe quoting)
            $obbCmd = "for d in /sdcard/Android/obb/com.dts.freefire* /sdcard/Android/data/com.dts.freefire*/files/contentcache/Compulsory/android/gameassetbundles; do if [ -d `$d ]; then find `$d -maxdepth 3 -type f \( -name '*.cfg' -o -name '*.lua' -o -name '*.sh' -o -name '*.so' \) 2>/dev/null; fi; done"
            $obbRaw = Invoke-ExeTimeout $adbExe ("-s $ser shell $obbCmd") 8000
            $obbHits = @(if ($obbRaw) { ($obbRaw -split "`r?`n") | ForEach-Object { $_.Trim() } | Where-Object { $_ -and $_ -notmatch '^find:' } | Select-Object -Unique })
            if ($obbHits.Count -gt 0) {
                Add-SignalFinding 'File' "obb:$ser" 'ControlChannel' 'AndroidAdb' "Unauthorized .cfg/.lua/.sh/.so file(s) inside Free Fire OBB/AssetBundles [$ser]: $($obbHits.Count)" 75 $obbHits 'AndroidAdb' 'FF'
            }
            $tsCmd = "for d in /sdcard/Android/obb/com.dts.freefire* /sdcard/Android/data/com.dts.freefire*/files/contentcache/Compulsory/android/gameassetbundles; do if [ -d `$d ]; then find `$d -maxdepth 3 -type f -mmin -180 2>/dev/null; fi; done"
            $tsRaw = Invoke-ExeTimeout $adbExe ("-s $ser shell $tsCmd") 8000
            $tsHits = @(if ($tsRaw) { ($tsRaw -split "`r?`n") | ForEach-Object { $_.Trim() } | Where-Object { $_ -and $_ -notmatch '^find:' } | Select-Object -First 10 -Unique })
            $isRecentGameUpdate = ($lastUpdDt -and ((Get-Date) - $lastUpdDt).TotalMinutes -lt 190)
            if ($tsHits.Count -gt 0 -and -not $isRecentGameUpdate) {
                Add-SignalFinding 'File' "obbt:$ser" 'ControlChannel' 'AndroidAdb' "Free Fire OBB/AssetBundle file(s) modified in last 3h without game update [$ser]: $($tsHits.Count)" 75 $tsHits 'AndroidAdb' 'FF'
            }

            # 7. Modern Shizuku / HybridCLR Hotfix Panel artifacts (localconfig.json testCodePatch, Assembly-CSharp-patch.bytes, msdk_http_cache/*.so)
            $hcCmd = "for d in /sdcard/Android/data/com.dts.freefire*/files; do if [ -d `$d ]; then if [ -f `$d/Assembly-CSharp-patch.bytes ]; then echo PATCH:`$d/Assembly-CSharp-patch.bytes; fi; if [ -f `$d/reporfnew.db ]; then echo DB:`$d/reporfnew.db; fi; if [ -f `$d/localconfig.json ] && grep -qi 'testCodePatch' `$d/localconfig.json 2>/dev/null; then echo CFG:`$d/localconfig.json; fi; if [ -d `$d/msdk_http_cache ]; then find `$d/msdk_http_cache -maxdepth 3 -type f -name '*.so' 2>/dev/null; fi; fi; done"
            $hcRaw = Invoke-ExeTimeout $adbExe ("-s $ser shell $hcCmd") 8000
            $hcHits = @(if ($hcRaw) { ($hcRaw -split "`r?`n") | ForEach-Object { $_.Trim() } | Where-Object { $_ -and $_ -notmatch '^find:' } | Select-Object -Unique })
            if ($hcHits.Count -gt 0) {
                Add-SignalFinding 'File' "hybridclr:$ser" 'ControlChannel' 'AndroidAdb' "Modern Free Fire HybridCLR / Shizuku panel artifact(s) detected [$ser]: $($hcHits.Count)" 85 $hcHits 'AndroidAdb' 'FF'
            }
        }

        # Clean up temporary ADB connection & daemon
        Write-Host '  [*] Android scan complete. Stopping temporary ADB daemon...' -ForegroundColor Cyan
        $null = Invoke-ExeTimeout $adbExe 'disconnect' 4000
        $null = Invoke-ExeTimeout $adbExe 'kill-server' 4000
        Set-CheckStatus 'AndroidAdb' 'Ran'

        # Now enforce ADB Lockdown before proceeding
        Wait-AdbDisabled $adbExe
        return
    }
}

# --- Loaded-DLL inspection ---

function Get-DllSignature([string]$Path) {
    $fi = $null
    try { $fi = New-Object System.IO.FileInfo($Path) } catch { }
    if (-not $fi -or -not $fi.Exists) {
        return [pscustomobject]@{ Exists = $false; Valid = $false; Status = 'FileNotFound'; Signer = ''; Hash = $null }
    }
    $key = '{0}|{1}|{2}' -f $Path.ToLowerInvariant(), $fi.Length, $fi.LastWriteTimeUtc.Ticks
    if ($script:DllSigCache.ContainsKey($key)) { return $script:DllSigCache[$key] }
    $status = 'UnknownError'; $signer = ''
    try {
        $sg = Get-AuthenticodeSignature -LiteralPath $Path -ErrorAction Stop
        $status = [string]$sg.Status
        if ($sg.SignerCertificate) { $signer = [string]$sg.SignerCertificate.Subject }
        if ($status -eq 'Valid' -and -not $signer -and $sg.IsOSBinary) { $signer = 'Microsoft Windows OS Binary' }
    } catch { }
    if (($status -ne 'Valid' -or -not $signer) -and $TrustWindowsApps -and (Test-WindowsAppsPath $Path)) {
        $status = 'Valid'
        if (-not $signer) {
            $signer = if ($Path -match '(?i)\\WindowsApps\\Microsoft\.') { 'Microsoft Windows Store package' } else { 'Windows Store package' }
        }
    }
    $info = [pscustomobject]@{ Exists = $true; Valid = ($status -eq 'Valid'); Status = $status; Signer = $signer; Hash = $null }
    $script:DllSigCache[$key] = $info
    return $info
}

function Get-DllHash([string]$Path, $Sig) {
    if ($Sig.Hash) { return $Sig.Hash }
    $h = 'UNREADABLE'
    try { $h = (Get-FileHash -LiteralPath $Path -Algorithm SHA256 -ErrorAction Stop).Hash } catch { }
    $Sig.Hash = $h
    return $h
}

function Get-DllDeepInspect([string]$Path) {
    $res = [pscustomobject]@{
        Path      = $Path
        Verdict   = 'UNREADABLE'
        Color     = 'DarkGray'
        Packers   = @()
        CheatHits = @()
        MemApis   = @()
        HookApis  = @()
        OptHits   = @()
        Hash      = 'UNREADABLE'
        Signer    = 'NotSigned'
        SigValid  = $false
        SizeKB    = 0
        Summary   = ''
    }
    if (-not $Path -or -not (Test-Path -LiteralPath $Path)) {
        $res.Summary = 'DeepInspect: File not found'
        return $res
    }
    try {
        $fi = Get-Item -LiteralPath $Path -ErrorAction Stop
        $res.SizeKB = [int][Math]::Round($fi.Length / 1024.0)
        $sig = Get-DllSignature $Path
        $res.SigValid = [bool]$sig.Valid
        $res.Signer   = if ($sig.Valid -and $sig.Signer) { $sig.Signer } else { [string]$sig.Status }
        $res.Hash     = Get-DllHash $Path $sig

        # Read up to 16 MB for fast offline static string/API/packer scan
        $maxBytes = [int][Math]::Min($fi.Length, 16777216)
        $buf = New-Object byte[] $maxBytes
        $fs = [System.IO.File]::Open($Path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
        try { [void]$fs.Read($buf, 0, $maxBytes) } finally { $fs.Dispose() }

        # Build fast ASCII + UTF-16LE searchable text (replace non-printable bytes with space)
        $asciiTxt = [System.Text.Encoding]::ASCII.GetString($buf)
        $uniTxt   = [System.Text.Encoding]::Unicode.GetString($buf)

        $packerPats = @('VMProtect', '\.vmp0', '\.vmp1', 'Themida', 'WinLicense', 'UPX0', 'UPX1', 'Enigma Protector', 'Obsidium', 'ConfuserEx')
        $cheatPats  = @('aimbot', 'aimlock', 'aimkill', 'headshot', 'norecoil', 'no_recoil', 'silentaim', 'silent_aim', 'wallhack', 'chams', 'magicbullet', 'magic_bullet', 'libil2cpp', 'il2cpp', 'HD-Player', 'com\.dts\.freefire', 'ImGui', 'keyauth', 'auth\.gg', 'sellix\.io', 'antiban', 'anti_ban', 'esp_box', 'bone_esp')
        $memPats    = @('WriteProcessMemory', 'ReadProcessMemory', 'VirtualProtectEx', 'VirtualAllocEx', 'CreateRemoteThread', 'NtWriteVirtualMemory', 'NtReadVirtualMemory', 'NtProtectVirtualMemory')
        $hookPats   = @('SetWindowsHookEx', 'MH_CreateHook', 'MinHook', 'DetourAttach', 'kiero', 'SetWindowDisplayAffinity', 'mouse_event', 'SendInput', 'keybd_event')
        $optPats    = @('ReShade', 'DXVK', 'Direct3DCreate', 'vkCreateInstance', 'IDXGISwapChain', 'NtSetTimerResolution', 'timeBeginPeriod')

        $pHits = @(); foreach ($pt in $packerPats) { if ($asciiTxt -match "(?i)$pt") { $pHits += ($pt -replace '\\', '') } }
        $cHits = @(); foreach ($pt in $cheatPats)  { if ($asciiTxt -match "(?i)$pt" -or $uniTxt -match "(?i)$pt") { $cHits += ($pt -replace '\\', '') } }
        $mHits = @(); foreach ($pt in $memPats)    { if ($asciiTxt -match "(?i)\b$pt\b") { $mHits += $pt } }
        $hHits = @(); foreach ($pt in $hookPats)   { if ($asciiTxt -match "(?i)\b$pt\b") { $hHits += $pt } }
        $oHits = @(); foreach ($pt in $optPats)    { if ($asciiTxt -match "(?i)$pt") { $oHits += $pt } }

        $res.Packers   = @($pHits | Select-Object -Unique)
        $res.CheatHits = @($cHits | Select-Object -Unique)
        $res.MemApis   = @($mHits | Select-Object -Unique)
        $res.HookApis  = @($hHits | Select-Object -Unique)
        $res.OptHits   = @($oHits | Select-Object -Unique)

        if ($res.CheatHits.Count -gt 0 -or $res.MemApis.Count -gt 0 -or ($res.Packers.Count -gt 0 -and (-not $res.SigValid))) {
            $res.Verdict = 'LIKELY CHEAT / INJECTOR'
            $res.Color   = 'Red'
        } elseif ($res.HookApis.Count -gt 0) {
            $res.Verdict = 'SUSPICIOUS / HOOKS DETECTED'
            $res.Color   = 'Yellow'
        } elseif ($res.OptHits.Count -gt 0) {
            $res.Verdict = 'LIKELY GRAPHICS / OPTIMIZER (STILL VERIFY)'
            $res.Color   = 'Cyan'
        } else {
            $res.Verdict = 'UNKNOWN / NO CLEAR MARKERS (VERIFY MANUALLY)'
            $res.Color   = 'Yellow'
        }

        $tags = @($res.Verdict)
        if ($res.CheatHits.Count -gt 0) { $tags += ('CheatStrings:' + (($res.CheatHits | Select-Object -First 4) -join ',')) }
        if ($res.MemApis.Count -gt 0)   { $tags += ('MemAPIs:' + (($res.MemApis | Select-Object -First 4) -join ',')) }
        if ($res.HookApis.Count -gt 0)  { $tags += ('Hooks:' + (($res.HookApis | Select-Object -First 3) -join ',')) }
        if ($res.Packers.Count -gt 0)   { $tags += ('Packer:' + ($res.Packers -join ',')) }
        if ($res.OptHits.Count -gt 0 -and $res.CheatHits.Count -eq 0 -and $res.MemApis.Count -eq 0) { $tags += ('Graphics/Opt:' + (($res.OptHits | Select-Object -First 3) -join ',')) }
        $res.Summary = 'DeepInspect: ' + ($tags -join ' | ')
    } catch {
        $res.Summary = 'DeepInspect: Read error (' + $_.Exception.Message + ')'
    }
    return $res
}

function Get-EmulatorDir([string]$ExePath) {
    if (-not $TrustSignedInstallDir -or -not $ExePath) { return $null }
    $sig = Get-DllSignature $ExePath
    if ($sig.Valid -and ($sig.Signer -match $EmulatorSignerRegex)) {
        return ((Split-Path -Parent $ExePath).TrimEnd('\') + '\')
    }
    return $null
}

function Get-DllZone([string]$Path, [string]$EmuDir) {
    foreach ($w in $DllWindowsWritableSubdirs) {
        if ($Path.StartsWith($w, [StringComparison]::OrdinalIgnoreCase)) { return 'Other' }
    }
    foreach ($r in $DllSystemRoots) {
        if ($Path.StartsWith($r, [StringComparison]::OrdinalIgnoreCase)) { return 'System' }
    }
    foreach ($p in $DllEmulatorPrefixes) {
        if ($Path.StartsWith($p, [StringComparison]::OrdinalIgnoreCase) -and $Path.IndexOf([char]'\', $p.Length) -ge 0) { return 'Emulator' }
    }
    if ($EmuDir -and $Path.StartsWith($EmuDir, [StringComparison]::OrdinalIgnoreCase)) { return 'Emulator' }
    return 'Other'
}

function Get-DllSuspects {
    $out = @()
    $anyRunning = $false; $anyOk = $false; $anyFail = $false
    foreach ($emu in (Get-RunningEmulators)) {
        $anyRunning = $true
        $modPaths = @()
        try { $modPaths = @([AcNative]::GetProcessModulePaths([int]$emu.Id)) } catch { $modPaths = @() }
        if (-not $modPaths -or $modPaths.Count -eq 0) {
            try { $modPaths = @($emu.Modules | ForEach-Object { $_.FileName } | Where-Object { $_ }) } catch { $modPaths = @() }
        }
        if (-not $modPaths -or $modPaths.Count -eq 0) { $anyFail = $true; continue }
        $anyOk = $true
        $exePath = $null; try { $exePath = $emu.MainModule.FileName } catch { }
        if (-not $exePath -and $modPaths.Count -gt 0) { $exePath = $modPaths[0] }
        $emuDir = Get-EmulatorDir $exePath
        foreach ($rawModPath in $modPaths) {
            $path = [string]$rawModPath
            if (-not $path) { continue }
            if ($path.StartsWith('\\?\')) { $path = $path.Substring(4) }
            if ($exePath -and ($path -ieq $exePath)) { continue }
            $zone = Get-DllZone $path $emuDir
            if ($zone -eq 'System') {
                $sysSig = Get-DllSignature $path
                if (-not $sysSig.Valid) {
                    $dllNameSys = [System.IO.Path]::GetFileName($path)
                    $out += [pscustomobject]@{
                        Key    = "dll:$($emu.Id):$($path.ToLowerInvariant())"
                        Name   = "$dllNameSys [DLL in $($emu.ProcessName)]"
                        ProcId = $emu.Id
                        Path   = $path
                        Hash   = $sysSig.Hash
                        Reason = "Unsigned module '$dllNameSys' loaded from System path into $($emu.ProcessName).exe (signature: $($sysSig.Status))"
                        Detail = "Zone=System | signature=$($sysSig.Status)"
                    }
                }
                continue
            }
            $dllName = [System.IO.Path]::GetFileName($path)
            $isProxy = ($dllName -match $GraphicsProxyRegex)
            $reason  = $null
            $sig     = $null
            if ($zone -eq 'Emulator') {
                if ($path -match $KnownUnsignedCefRegex) { continue }
                if (-not $isProxy) { continue }
                $sig = Get-DllSignature $path
                if (-not ($sig.Valid -and ($sig.Signer -match $GraphicsSignerRegex))) {
                    $reason = "Graphics proxy DLL '$dllName' inside emulator folder is NOT signed by trusted GPU/Emulator vendor (signature: $($sig.Status))"
                }
            } else {
                $sig = Get-DllSignature $path
                if ($sig.Status -eq 'FileNotFound') {
                    $reason = "Module '$dllName' loaded in $($emu.ProcessName).exe but missing on disk"
                } elseif (-not $sig.Valid) {
                    $kind = if ($isProxy) { 'Graphics proxy DLL' } else { 'DLL' }
                    $reason = "Unsigned $kind '$dllName' loaded into $($emu.ProcessName).exe (signature: $($sig.Status))"
                }
            }
            if (-not $reason) { continue }
            $hash = Get-DllHash $path $sig
            if ($KnownGoodDllHashes -contains $hash) { continue }
            $signerShort = if ($sig.Signer) { $sig.Signer.Substring(0, [Math]::Min(80, $sig.Signer.Length)) } else { 'none' }
            $di = Get-DllDeepInspect $path
            $out += [pscustomobject]@{
                Key    = "dll:$($path.ToLowerInvariant()):$($emu.Id)"
                Name   = "$dllName [DLL inside $($emu.ProcessName).exe]"
                ProcId = $emu.Id
                Path   = $path
                Reason = "$reason [$($di.Summary)]"
                Hash   = $hash
                Detail = "Zone=$zone | signature=$($sig.Status) | signer=$signerShort | $($di.Summary)"
            }
        }
    }
    $script:DllEnumState = if (-not $anyRunning) { 'NONE' } elseif ($anyOk) { 'OK' } elseif ($anyFail) { 'FAILED' } else { 'OK' }
    return $out
}


# --- Windows Defender helpers ---

function Format-DefenderText([string]$Text) {
    if ($Text -and $MaskUserNames) { return ($Text -replace '(?i)([A-Z]:\\Users\\)[^\\]+', '${1}<user>') }
    return $Text
}

function Test-RiskyExclusion([string]$Entry) {
    $p = [Environment]::ExpandEnvironmentVariables($Entry).Trim().Trim('"')
    if ($p -match $DefenderPlatformRegex)   { return $false }
    if ($p -match $DefenderUserFolderRegex) { return $true }
    if ($p -match '(?i)\.exe$')             { return $true }
    return ($p -notmatch '(?i)^[A-Z]:\\(Windows|Program Files|Program Files \(x86\))\\.+')
}

function Invoke-DefenderExclusionCheck {
    try {
        $mp = Get-MpPreference -ErrorAction Stop
        $entries = @()
        foreach ($x in @($mp.ExclusionPath))    { if ($x) { $entries += [pscustomobject]@{ Kind = 'Path';    Value = [string]$x } } }
        foreach ($x in @($mp.ExclusionProcess)) { if ($x) { $entries += [pscustomobject]@{ Kind = 'Process'; Value = [string]$x } } }
        if (@($entries | Where-Object { $_.Value -like 'N/A*' }).Count -gt 0) {
            Add-Finding 'DefenderExclusion' 'Exclusion list is hidden by Windows policy - NOT VERIFIED (0 points)' 0 -Level 'INFO'
            return
        }
        $risky = @(); $other = @()
        foreach ($e in $entries) {
            $line = "$($e.Kind) exclusion: $(Format-DefenderText $e.Value)"
            if (Test-RiskyExclusion $e.Value) { $risky += $line }
            elseif ([Environment]::ExpandEnvironmentVariables($e.Value) -notmatch $DefenderPlatformRegex) { $other += $line }
        }
        if ($risky.Count -gt 0) {
            Add-Finding 'DefenderExclusion' "Defender exclusion(s) noted (INFO - background, no emulator link): $($risky.Count)" 0 $risky -Level 'INFO'
        }
        if ($other.Count -gt 0) {
            Add-Finding 'DefenderExclusion' "Other exclusion(s), 0 points: $($other -join '; ')" 0 -Level 'INFO'
        }
    } catch {
        Add-Finding 'DefenderExclusion' 'Defender preferences could not be read - NOT VERIFIED (0 points)' 0 -Level 'INFO'
    }
}

function Invoke-DefenderThreatCheck {
    try {
        $cutoff = (Get-Date).AddHours(-$DefenderLookbackHrs)
        $recent = @(Get-MpThreatDetection -ErrorAction Stop |
            Where-Object { $_.InitialDetectionTime -and $_.InitialDetectionTime -ge $cutoff } |
            Sort-Object InitialDetectionTime -Descending)
        if ($recent.Count -eq 0) { return }
        $names = @{}
        try {
            foreach ($t in @(Get-MpThreat -ErrorAction Stop)) { $names[[string]$t.ThreatID] = $t.ThreatName }
        } catch { }
        $items = @()
        foreach ($d in $recent) {
            $name = $names[[string]$d.ThreatID]
            if (-not $name) { $name = "ThreatID $($d.ThreatID)" }
            $when = $d.InitialDetectionTime.ToString('yyyy-MM-dd hh:mm:ss tt')
            $resources = @($d.Resources | Where-Object { $_ })
            if ($resources.Count -eq 0) { $resources = @('(no resource path recorded)') }
            foreach ($r in $resources) {
                $clean = (([string]$r) -replace '^[A-Za-z]+:_', '') -replace '\|.*$', ''
                $items += "$name | $when | $(Format-DefenderText $clean)"
            }
        }
        $items = @($items | Select-Object -Unique)
        Add-Finding 'DefenderThreat' "Defender detection(s) in last 48h (INFO - background, verify resource if cheat-related): $($recent.Count)" 0 $items -Level 'INFO'
    } catch {
        Add-Finding 'DefenderThreat' 'Defender threat history could not be read - NOT VERIFIED (0 points)' 0 -Level 'INFO'
    }
}


# ---------------------------------------------------------------
# v5.2 DETECTION MODULES (DNS, 7045, CFG Macros, Interception, MouseCurve, PCA, 4616, NetBypass, UsbDetach)
# ---------------------------------------------------------------
function Get-DnsCacheSuspects {
    $hits = @()
    $badDomRx = '(?i)(^|\.)(keyauth\.(win|cc|uk)|auth\.gg|sellix\.io)$'
    try {
        foreach ($r in @(Get-DnsClientCache -ErrorAction Stop)) {
            $eName = [string]$r.Entry
            if ($eName -and $eName -match $badDomRx) {
                $hits += "Cheat-panel auth domain in DNS cache: $eName (Data: $($r.Data))"
            }
        }
    } catch { }
    return @($hits | Select-Object -Unique)
}

function Get-RecentServiceInstalls {
    $crit = @(); $warn = @()
    $since = (Get-Date).AddHours(-48)
    $userPathRx = '(?i)(\\Temp\\|\\AppData\\|\\Downloads\\|\\Desktop\\|\\Public\\)'
    $badSvcRx   = '(?i)(kdmapper|iqvw64e|capcom|eneio64|dbutil|gdrv|asrdrv|procexp152|cheat|inject)'
    try {
        $evts = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; Id = 7045; StartTime = $since } -ErrorAction Stop)
        foreach ($e in $evts) {
            $sName = ''; $sPath = ''
            try { $sName = [string]$e.Properties[0].Value } catch { }
            try { $sPath = [string]$e.Properties[1].Value } catch { }
            $combined = "$sName | $sPath"
            $isBadSvc = ($combined -match $badSvcRx)
            if ($isBadSvc -or ($sPath -match $userPathRx)) {
                $cleanExe = ($sPath -replace '^"|".*$', '').Trim()
                # Allow legitimate MSI Afterburner RTCore64.sys installed in its own Program Files directory
                if ($cleanExe -match '(?i)^[A-Z]:\\Program Files( \(x86\))?\\MSI Afterburner\\RTCore64\.sys$') { continue }
                if ($cleanExe -and (-not $isBadSvc) -and (Test-Path -LiteralPath $cleanExe)) {
                    $svSig = Get-DllSignature $cleanExe
                    if ($svSig.Valid -and ($svSig.Signer -match $TrustedSignerRegex)) { continue }
                }
                $ts = $e.TimeCreated.ToString('yyyy-MM-dd hh:mm tt')
                $entry = "[$ts] Service/Driver installed: '$sName' -> $(Hide-User $sPath)"
                if ($isBadSvc) { $crit += $entry } else { $warn += $entry }
            }
        }
    } catch { }
    return [pscustomobject]@{ Critical = @($crit | Select-Object -Unique); Warning = @($warn | Select-Object -Unique) }
}

function Get-EmulatorKeymapScripts {
    $basic = @()
    $adv   = @()
    $dirs = @(Get-BlueStacksDataDirs)
    foreach ($d in $dirs) {
        $uDir = Join-Path $d 'Engine\UserData\InputMapper\UserFiles'
        if (-not (Test-Path -LiteralPath $uDir)) { continue }
        foreach ($cfg in @(Get-ChildItem -LiteralPath $uDir -Filter 'com.dts.freefire*.cfg' -File -ErrorAction SilentlyContinue)) {
            try {
                $raw = Get-Content -LiteralPath $cfg.FullName -Raw -ErrorAction Stop
                if (-not $raw) { continue }
                $customScriptCnt = ([regex]::Matches($raw, '"Type"\s*:\s*"Script"')).Count
                $repTapCnt       = ([regex]::Matches($raw, '"Type"\s*:\s*"RepeatedTap"')).Count
                $hasMacroCmd     = ($raw -match '(?i)"Commands"\s*:\s*\[[^\]]*(wait\s+\d+|\bloop\b|RepeatUntilKeyUp)')
                if ($customScriptCnt -gt 0 -and $hasMacroCmd) {
                    $adv += "$(Hide-User $cfg.FullName) (Custom macro Script controls: $customScriptCnt, RepeatedTap: $repTapCnt)"
                } elseif ($customScriptCnt -gt 0 -or $repTapCnt -gt 20) {
                    $basic += "$(Hide-User $cfg.FullName) (Script: $customScriptCnt, RepeatedTap: $repTapCnt - verify in Controls Editor)"
                }
            } catch { }
        }
    }
    return [pscustomobject]@{ Basic = @($basic | Select-Object -Unique); Advanced = @($adv | Select-Object -Unique) }
}

function Get-InterceptionDriverSuspects {
    $hits = @()
    foreach ($svc in @('keyboard', 'mouse')) {
        $regPath = "HKLM:\SYSTEM\CurrentControlSet\Services\$svc"
        try {
            if (Test-Path -LiteralPath $regPath) {
                $img = (Get-ItemProperty -LiteralPath $regPath -Name ImagePath -ErrorAction SilentlyContinue).ImagePath
                if ($img -and $img -match '(?i)(keyboard\.sys|mouse\.sys|interception)') {
                    $hits += "Interception kernel input driver detected: Services\$svc -> $img"
                }
            }
        } catch { }
    }
    return @($hits | Select-Object -Unique)
}

function Get-ExtraMacroSuspects($Procs) {
    $hits = @()
    $macroProcRx = '(?i)^(AutoIt3|AutoIt3_x64|TinyTask|reWASD|reWASDService|XMouseButtonControl|Bloody|Bloody7|OscarEditor|MacroGamer)$'
    foreach ($p in @($Procs)) {
        if ($p.ProcessName -match $macroProcRx) {
            $pp = ''; try { $pp = Hide-User $p.Path } catch { }
            try { $sgp = if ($p.Path) { Get-DllSignature $p.Path } else { $null }; if ($sgp -and $sgp.Valid -and $p.ProcessName -match '(?i)^(XMouseButtonControl|Bloody|Bloody7|OscarEditor|reWASD|reWASDService)$') { continue } } catch { }
            $hits += "Macro tool running: $($p.ProcessName).exe (PID $($p.Id)) $pp"
        }
    }
    # Logitech G HUB Lua script check (only flags if actual Lua script hooks exist in settings.db / settings.json)
    foreach ($lgFile in @((Join-Path $env:LOCALAPPDATA 'LGHUB\settings.db'), (Join-Path $env:LOCALAPPDATA 'LGHUB\settings.json'))) {
        if ($lgFile -and (Test-Path -LiteralPath $lgFile)) {
            $fs = $null; $sr = $null
            try {
                $fs = [System.IO.File]::Open($lgFile, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
                $sr = New-Object System.IO.StreamReader($fs, [System.Text.Encoding]::UTF8)
                $txt = $sr.ReadToEnd()
                if ($txt -match '(EnablePrimaryMouseButtonEvents|MoveMouseRelative)') {
                    $hits += "Logitech G HUB Lua macro script detected in $(Hide-User $lgFile) (EnablePrimaryMouseButtonEvents/MoveMouseRelative)"
                }
            } catch {
                Add-CheckError 'Macro' ("Logitech G HUB read failed: " + $_.Exception.Message)
            } finally {
                if ($sr) { try { $sr.Dispose() } catch { } }
                if ($fs) { try { $fs.Dispose() } catch { } }
            }
        }
    }
    return @($hits | Select-Object -Unique)
}

function Get-MouseCurveSuspects {
    $hits = @()
    # Standard Windows 10/11 default SmoothMouseXCurve & SmoothMouseYCurve (40 bytes)
    $defX = '0000000000000000156E000000000000004001000000000029DC0300000000000000280000000000'
    $defY = '0000000000000000FD11010000000000002404000000000000FC12000000000000C0BB0100000000'
    try {
        $mReg = Get-ItemProperty -LiteralPath 'HKCU:\Control Panel\Mouse' -ErrorAction Stop
        if ($mReg.SmoothMouseXCurve -is [byte[]]) {
            $hexX = ([BitConverter]::ToString($mReg.SmoothMouseXCurve)).Replace('-', '').ToUpperInvariant()
            if ($hexX -ne $defX) { $hits += 'Modified Windows SmoothMouseXCurve registry matrix (possible Regedit FF mouse curve)' }
        }
        if ($mReg.SmoothMouseYCurve -is [byte[]]) {
            $hexY = ([BitConverter]::ToString($mReg.SmoothMouseYCurve)).Replace('-', '').ToUpperInvariant()
            if ($hexY -ne $defY) { $hits += 'Modified Windows SmoothMouseYCurve registry matrix (possible Regedit FF mouse curve)' }
        }
    } catch { }
    try {
        if (Test-Path -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Services\rawaccel') {
            $hits += 'RawAccel kernel mouse filter driver installed (Services\rawaccel)'
        }
    } catch { }
    return @($hits | Select-Object -Unique)
}

function Get-PcaLaunchSuspects {
    $crit = @()
    $warn = @()
    $pcaFile = 'C:\Windows\appcompat\pca\PcaAppLaunchDic.txt'
    if (-not (Test-Path -LiteralPath $pcaFile)) { return [pscustomobject]@{ Critical = @(); Warning = @() } }
    $cutoff = (Get-Date).AddHours(-48)
    try {
        foreach ($line in @(Get-Content -LiteralPath $pcaFile -ErrorAction Stop)) {
            if ($line -notmatch '^(.+?)\|(\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2})') { continue }
            $exePath = $Matches[1].Trim()
            $dt = $null
            try { $dt = [DateTime]::ParseExact($Matches[2], 'yyyy-MM-dd HH:mm:ss', $null) } catch { continue }
            if ($dt -lt $cutoff) { continue }
            $fn = [System.IO.Path]::GetFileName($exePath)
            $ts = $dt.ToString('yyyy-MM-dd hh:mm tt')
            if (Test-TierAExact $exePath) {
                $crit += "[PCA $ts] Exact known-panel EXE executed: $(Hide-User $exePath)"
            } elseif (Test-SystemBinaryMasquerade $exePath) {
                $crit += "[PCA $ts] Masqueraded system binary executed: $(Hide-User $exePath)"
            } elseif (-not (Test-Path -LiteralPath $exePath) -and $exePath -match '(?i)\\(Downloads|Desktop|Temp)\\' -and ($exePath -notmatch $BenignFileIgnoreRegex)) {
                $warn += "[PCA $ts] Ran & DELETED EXE: $(Hide-User $exePath)"
            }
        }
    } catch { }
    return [pscustomobject]@{ Critical = @($crit | Select-Object -Unique); Warning = @($warn | Select-Object -Unique) }
}

function Get-ClockTamperSuspects {
    $hits = @()
    $since = (Get-Date).AddHours(-48)
    $sysClockRx = '(?i)(svchost\.exe|lsass\.exe|vmtoolsd\.exe|VBoxService\.exe|w32tm\.exe|SystemSettings\.exe)$'
    try {
        $evts = @(Get-WinEvent -FilterHashtable @{ LogName = 'Security'; Id = 4616; StartTime = $since } -ErrorAction Stop)
        foreach ($e in $evts) {
            $procName = ''
            try { $procName = [string]$e.Properties[7].Value } catch { }
            if ($procName -and $procName -notmatch $sysClockRx) {
                $ts = $e.TimeCreated.ToString('yyyy-MM-dd hh:mm tt')
                $hits += "[$ts] System clock changed by non-system process: $(Hide-User $procName)"
            }
        }
    } catch { }
    return @($hits | Select-Object -Unique)
}

function Get-NetworkBypassSuspects($Procs) {
    $crit = @()
    $warn = @()
    # 1. Hosts file check for Garena / Free Fire / anti-cheat blocks
    $hostsPath = 'C:\Windows\System32\drivers\etc\hosts'
    if (Test-Path -LiteralPath $hostsPath) {
        try {
            foreach ($hl in @(Get-Content -LiteralPath $hostsPath -ErrorAction Stop)) {
                $t = $hl.Trim()
                if (-not $t -or $t.StartsWith('#')) { continue }
                if ($t -match '(?i)(garena|freefire|ff\.garena|anticheat|dts\.freefire)') {
                    $crit += "Hosts file redirect/block: $t"
                }
            }
        } catch { }
    }
    # 2. Fake Lag (Clumsy / NetLimiter / TMAC / WinDivert driver)
    foreach ($p in @($Procs)) {
        if ($p.ProcessName -match '(?i)^(clumsy|NetLimiter|NLClientApp|TMAC)$') {
            $crit += "Fake-Lag / Network manipulation tool running: $($p.ProcessName).exe (PID $($p.Id))"
        }
    }
    try {
        $wd = @(Get-CimInstance Win32_SystemDriver -Filter "Name LIKE '%WinDivert%'" -ErrorAction SilentlyContinue | Where-Object { $_.State -eq 'Running' })
        foreach ($d in $wd) { $crit += "WinDivert packet-manipulation kernel driver ACTIVE: $($d.Name) ($($d.PathName))" }
    } catch { }
    # 3. System Proxy + MITM tool (Fiddler / Charles / mitmproxy)
    try {
        $inet = Get-ItemProperty -LiteralPath 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings' -ErrorAction Stop
        if ($inet.ProxyEnable -eq 1) {
            $mitm = @($Procs | Where-Object { $_.ProcessName -match '(?i)^(Fiddler|Charles|mitmproxy|mitmdump|mitmweb)$' })
            if ($mitm.Count -gt 0) {
                $names = ($mitm | Select-Object -ExpandProperty ProcessName -Unique) -join ', '
                $warn += "System proxy ENABLED ($($inet.ProxyServer)) with MITM tool running: $names"
            }
        }
    } catch { }
    return [pscustomobject]@{ Critical = @($crit | Select-Object -Unique); Warning = @($warn | Select-Object -Unique) }
}

function Get-UsbDetachSuspects {
    $hits = @()
    $since = (Get-Date).AddHours(-2)
    try {
        $evts = @(Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Partition/Diagnostic'; Id = 1006; StartTime = $since } -ErrorAction Stop)
        foreach ($e in $evts) {
            $model = ''; $mfg = ''; $serial = ''; $busType = ''
            try {
                $xml = [xml]$e.ToXml()
                foreach ($d in @($xml.Event.EventData.Data)) {
                    if ($d.Name -eq 'Model')        { $model   = [string]$d.'#text' }
                    if ($d.Name -eq 'Manufacturer') { $mfg     = [string]$d.'#text' }
                    if ($d.Name -eq 'SerialNumber') { $serial  = [string]$d.'#text' }
                    if ($d.Name -eq 'BusType')      { $busType = [string]$d.'#text' }
                }
            } catch { }
            $msg = ''; try { $msg = [string]$e.Message } catch { }
            $combined = "$mfg $model $msg"
            if ($busType -eq '7' -or $combined -match '(?i)(USB|VHD|Virtual|Removable)') {
                $ts = $e.TimeCreated.ToString('hh:mm:ss tt')
                $devLabel = (($mfg.Trim() + ' ' + $model.Trim()).Trim())
                if (-not $devLabel) { $devLabel = 'Removable/Virtual Drive' }
                $serTag = if ($serial.Trim()) { " | SN:$($serial.Trim())" } else { '' }
                $hits += "[$ts] Storage event (1006): $devLabel$serTag"
            }
        }
    } catch { }
    return @($hits | Select-Object -First 5 -Unique)
}

function Get-ShimCacheSuspects {
    $crit = @()
    $warn = @()
    $cutoff = (Get-Date).AddHours(-48)
    try {
        $val = (Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\AppCompatCache' -Name AppCompatCache -ErrorAction Stop).AppCompatCache
        if (-not ($val -is [byte[]]) -or $val.Length -lt 64) {
            return [pscustomobject]@{ Critical = @(); Warning = @() }
        }
        # Windows 10/11 ShimCache records start with ASCII signature '10ts' (0x31 0x30 0x74 0x73)
        $len = $val.Length
        $pos = [BitConverter]::ToInt32($val, 0)
        if ($pos -lt 0 -or $pos -ge $len) { $pos = 0 }
        $parsed = 0
        while ($pos + 16 -lt $len -and $parsed -lt 1024) {
            if ($val[$pos] -eq 0x31 -and $val[$pos+1] -eq 0x30 -and $val[$pos+2] -eq 0x74 -and $val[$pos+3] -eq 0x73) {
                $entrySize = [BitConverter]::ToInt32($val, $pos + 8)
                $pathLen   = [BitConverter]::ToUInt16($val, $pos + 12)
                if ($entrySize -le 0 -or ($pos + 12 + $entrySize) -gt $len) { break }
                if ($pathLen -gt 4 -and $pathLen -lt 1024 -and ($pos + 14 + $pathLen + 8) -le $len) {
                    $rawPath = [System.Text.Encoding]::Unicode.GetString($val, $pos + 14, $pathLen)
                    $cleanPath = ($rawPath -replace '^\\\?\?\\', '').Trim()
                    $ft = [BitConverter]::ToInt64($val, $pos + 14 + $pathLen)
                    $dt = $null
                    if ($ft -gt 116444736000000000) {
                        try { $dt = [DateTime]::FromFileTime($ft) } catch { }
                    }
                    $fn = ''; try { $fn = [System.IO.Path]::GetFileName($cleanPath) } catch { }
                    $isRecent = ($dt -and $dt -ge $cutoff)
                    $ts = if ($dt) { $dt.ToString('yyyy-MM-dd hh:mm tt') } else { 'unknown' }
                    if ($fn -and (Test-TierAExact $cleanPath)) {
                        $crit += "[ShimCache $ts] Exact known-panel EXE in AppCompatCache: $(Hide-User $cleanPath)"
                    } elseif ($cleanPath -and (Test-SystemBinaryMasquerade $cleanPath)) {
                        $crit += "[ShimCache $ts] Masqueraded system binary in AppCompatCache: $(Hide-User $cleanPath)"
                    } elseif ($isRecent -and $cleanPath -match '(?i)^[A-Z]:\\.*\\(Downloads|Desktop|Temp)\\.+\.exe$' -and -not (Test-Path -LiteralPath $cleanPath) -and ($cleanPath -notmatch $BenignFileIgnoreRegex)) {
                        $warn += "[ShimCache $ts] Deleted user-folder EXE in AppCompatCache: $(Hide-User $cleanPath)"
                    }
                }
                $pos += 12 + $entrySize
                $parsed++
            } else {
                $pos++
            }
        }
    } catch {
        Add-CheckError 'ShimCache' ("AppCompatCache read failed: " + $_.Exception.Message)
    }
    return [pscustomobject]@{ Critical = @($crit | Select-Object -First 10 -Unique); Warning = @($warn | Select-Object -First 10 -Unique) }
}

function Get-ForensicTamperSuspects {
    $warn = @(); $info = @()
    $since48 = (Get-Date).AddHours(-48)

    # 1. Read-Only .pf files in C:\Windows\Prefetch (classic anti-forensic trick to freeze timestamps)
    $pfDir = "$env:SystemRoot\Prefetch"
    if (Test-Path -LiteralPath $pfDir) {
        try {
            $roPf = @(Get-ChildItem -LiteralPath $pfDir -Filter '*.pf' -File -ErrorAction SilentlyContinue |
                Where-Object { ($_.Attributes -band [System.IO.FileAttributes]::ReadOnly) -ne 0 })
            if ($roPf.Count -gt 0) {
                $sample = ($roPf | Select-Object -First 5 -ExpandProperty Name) -join ', '
                $warn += "Read-Only Prefetch (.pf) file(s) detected ($($roPf.Count)) - blocks Windows execution logging: $sample"
            }
        } catch { }
    }

    # 2. USN Journal explicit deletion events (Security 3079 or NTFS Operational 501 in last 48h)
    try {
        $usnDelSec = @(Get-WinEvent -FilterHashtable @{ LogName = 'Security'; Id = 3079; StartTime = $since48 } -ErrorAction SilentlyContinue)
        if ($usnDelSec.Count -gt 0) {
            $ts = $usnDelSec[0].TimeCreated.ToString('yyyy-MM-dd hh:mm tt')
            $warn += "[$ts] NTFS USN Journal was explicitly DELETED (Security Event 3079, count: $($usnDelSec.Count))"
        }
    } catch { }
    try {
        $usnDelNtfs = @(Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Ntfs/Operational'; Id = 501; StartTime = $since48 } -ErrorAction SilentlyContinue)
        if ($usnDelNtfs.Count -gt 0) {
            $ts = $usnDelNtfs[0].TimeCreated.ToString('yyyy-MM-dd hh:mm tt')
            $warn += "[$ts] NTFS USN Journal deletion recorded (NTFS Event 501, count: $($usnDelNtfs.Count))"
        }
    } catch { }

    # 3. FileInfo filter driver unload (System Event ID 1 mentioning FileInfo in last 48h)
    try {
        $fiEvt = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; Id = 1; StartTime = $since48 } -ErrorAction SilentlyContinue |
            Where-Object { $_.Message -match '(?i)FileInfo' })
        if ($fiEvt.Count -gt 0) {
            $ts = $fiEvt[0].TimeCreated.ToString('yyyy-MM-dd hh:mm tt')
            $warn += "[$ts] FileInfo kernel filter unload event detected (System Event 1) - disables Prefetch tracing"
        }
    } catch { }

    # 4. Critical forensic services stopped/disabled (SysMain, PcaSvc, DPS, EventLog)
    try {
        $stopped = @()
        foreach ($svcName in @('SysMain', 'PcaSvc', 'DPS', 'EventLog')) {
            $sv = Get-Service -Name $svcName -ErrorAction SilentlyContinue
            if ($sv -and $sv.Status -ne 'Running') {
                $stopped += "$svcName ($($sv.Status))"
            }
        }
        if ($stopped.Count -gt 0) {
            if ($script:CustomOsName) {
                $info += "Forensic service(s) stopped on $($script:CustomOsName) build (expected on stripped OS): $($stopped -join ', ')"
            } else {
                $info += "Forensic service(s) not running (verify if manually disabled): $($stopped -join ', ')"
            }
        }
    } catch { }

    return [pscustomobject]@{ Warning = @($warn | Select-Object -Unique); Info = @($info | Select-Object -Unique) }
}

function Get-AdsSuspects {
    $hits = @()
    $benignStreams = '(?i)^(:?\$DATA|Zone\.Identifier|SmartScreen|OECustomProperty|com\.dropbox\.attrs|encryptable|AFP_AfpInfo|AFP_Resource|SummaryInformation|DocumentSummaryInformation|favicon)$'
    $scanDirs = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($emu in (Get-RunningEmulators)) {
        try { if ($emu.Path) { $d = Split-Path -Parent $emu.Path; if ($d -and (Test-Path -LiteralPath $d)) { [void]$scanDirs.Add($d) } } } catch { }
    }
    foreach ($ud in @([Environment]::GetFolderPath('Desktop'), (Join-Path $env:USERPROFILE 'Downloads'))) {
        if ($ud -and (Test-Path -LiteralPath $ud)) { [void]$scanDirs.Add($ud) }
    }
    $checked = 0
    foreach ($dir in $scanDirs) {
        if ($checked -ge 400) { break }
        try {
            foreach ($f in @(Get-ChildItem -LiteralPath $dir -File -ErrorAction SilentlyContinue)) {
                $checked++
                if ($checked -gt 400) { break }
                $streams = @(Get-Item -LiteralPath $f.FullName -Stream * -ErrorAction SilentlyContinue |
                    Where-Object { $_.Stream -and ($_.Stream -notmatch $benignStreams) })
                foreach ($st in $streams) {
                    $kb = [int][Math]::Round($st.Length / 1024.0)
                    $hits += "Hidden NTFS Alternate Data Stream: $(Hide-User $f.FullName):$($st.Stream) (${kb} KB)"
                }
            }
        } catch { }
    }
    return @($hits | Select-Object -First 15 -Unique)
}

# ---------------------------------------------------------------
# 4. SESSION CODE & DISPLAY CHECK
# ---------------------------------------------------------------
$script:CheckStatus = [ordered]@{}
function Set-CheckStatus([string]$Name, [string]$State) { $script:CheckStatus[$Name] = $State }

do {
Reset-SessionState
$sessionCode = '{0:D4}' -f (Get-Random -Minimum 1000 -Maximum 10000)
Show-Header 'LIVE SCAN STARTED'

Select-ScanMode

if ($script:AllowlistMode) {
    Write-Host ("  " + [char]0x2022 + " Checking display setup (HARD MODE)...") -ForegroundColor Gray
    try {
        Wait-SingleDesktop
        Set-CheckStatus 'Display' 'Ran'
    } catch { Set-CheckStatus 'Display' 'Failed' }
} else {
    $script:MonitorCheckSkipped = $true
    Set-CheckStatus 'Display' 'Skipped'
}

if ($script:AllowlistMode) {
    try {
        Wait-AllowlistClean
        Set-CheckStatus 'Allowlist' 'Ran'
    } catch { Set-CheckStatus 'Allowlist' 'Failed' }
} else {
    Set-CheckStatus 'Allowlist' 'Skipped'
}

if ($script:AllowlistMode) {
    try {
        Invoke-PreMatchAdbAudit
    } catch { Set-CheckStatus 'AndroidAdb' 'Failed' }
} else {
    Set-CheckStatus 'AndroidAdb' 'Skipped'
}

$script:PreBsHashes = Get-BlueStacksConfigHashes

# ---------------------------------------------------------------
# 5. MIDDLE-GROUND SYSTEM CHECKS (LOW FALSE POSITIVE)
# ---------------------------------------------------------------
Write-Host ("  " + [char]0x2022 + " Checking recent Event Log wipes (last 2h)...") -ForegroundColor Gray
$since = (Get-Date).AddHours(-2)
try {
    $sec = @(Get-WinEvent -FilterHashtable @{ LogName = 'Security'; Id = 1102; StartTime = $since } -ErrorAction SilentlyContinue)
    if ($sec.Count -gt 0) { Add-Finding 'EventLog' "Security log cleared within last 2h (INFO - background; CRITICAL only mid-match/post re-check): $($sec[0].TimeCreated)" 0 -Level 'INFO' }
    $sys = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; Id = 104; StartTime = $since } -ErrorAction SilentlyContinue |
        Where-Object { $_.ProviderName -eq 'Microsoft-Windows-Eventlog' })
    if ($sys.Count -gt 0) { Add-Finding 'EventLog' "System log cleared within last 2h (INFO - background; CRITICAL only mid-match/post re-check): $($sys[0].TimeCreated)" 0 -Level 'INFO' }
    Set-CheckStatus 'EventLog' 'Ran'
} catch { Set-CheckStatus 'EventLog' 'Failed' }

# ---------------------------------------------------------------
# 5B. 48-HOUR DELETED-FILE FORENSICS & WRONG-PATH CHECKS (ALL MODES)
# ---------------------------------------------------------------
Write-Host ("  " + [char]0x2022 + " Checking 48h deleted execution history (BAM)...") -ForegroundColor Gray
try {
    $bamRes = Get-BamDeletedHistory $BamLookbackHrs
    if ($bamRes.Red.Count -gt 0) {
        foreach ($it in $bamRes.Red) { $ppx = if ($it -match '([A-Z]:\\[^\s\]]+)') { $Matches[1] } else { $it }; Add-SignalFinding 'File' $ppx 'ExecTrace' 'BAM' $it 75 @($it) 'BAM' }
    }
    if ($bamRes.Yellow.Count -gt 0) {
        foreach ($it in $bamRes.Yellow) { $ppx = if ($it -match '([A-Z]:\\[^\s\]]+)') { $Matches[1] } else { $it }; Add-SignalFinding 'File' $ppx 'ExecTrace' 'BAM' $it 20 @($it) 'BAM' }
    }
    Set-CheckStatus 'BAM' 'Ran'
} catch { Set-CheckStatus 'BAM' 'Failed' }

Write-Host ("  " + [char]0x2022 + " Checking Recycle Bin deleted files (last ${BamLookbackHrs}h)...") -ForegroundColor Gray
try {
    $rbRes = Get-RecycleBinDeletedHistory $BamLookbackHrs
    if ($rbRes.Red.Count -gt 0) {
        foreach ($it in $rbRes.Red) { $ppx = if ($it -match '([A-Z]:\\[^\s\]]+)') { $Matches[1] } else { $it }; Add-SignalFinding 'File' $ppx 'ExecTrace' 'RecycleBin' $it 75 @($it) 'RecycleBin' }
    }
    if ($rbRes.Yellow.Count -gt 0) {
        foreach ($it in $rbRes.Yellow) { $ppx = if ($it -match '([A-Z]:\\[^\s\]]+)') { $Matches[1] } else { $it }; Add-SignalFinding 'File' $ppx 'ExecTrace' 'RecycleBin' $it 15 @($it) 'RecycleBin' }
    }
    Set-CheckStatus 'RecycleBin' 'Ran'
} catch { Set-CheckStatus 'RecycleBin' 'Failed' }

Write-Host ("  " + [char]0x2022 + " Checking NTFS USN Journal for Shift+Deleted files (last ${BamLookbackHrs}h)...") -ForegroundColor Gray
try {
    $usnRes = Get-UsnDeletedHistory $BamLookbackHrs
    if ($usnRes.Wiped) {
        Add-Finding 'USN' $usnRes.Wiped 0 -Level 'INFO'
    }
    if ($usnRes.Red.Count -gt 0) {
        Add-Finding 'USN' "Confirmed exact known-panel deleted/renamed in USN Journal (last ${BamLookbackHrs}h): $($usnRes.Red.Count)" 75 $usnRes.Red -Level 'CRITICAL'
    }
    if ($usnRes.Yellow.Count -gt 0) {
        Add-Finding 'USN' "Deleted/renamed driver/script/APK in USN Journal (INFO - background, collapsed)" 0 @($usnRes.Yellow | Select-Object -First 5) -Level 'INFO'
    }
    Set-CheckStatus 'USN' 'Ran'
} catch { Set-CheckStatus 'USN' 'Failed' }

Write-Host ("  " + [char]0x2022 + " Checking Prefetch & Recent shortcut history (last ${BamLookbackHrs}h)...") -ForegroundColor Gray
try {
    $pfRes = Get-PrefetchAndRecentSuspects $BamLookbackHrs
    if ($pfRes.Red.Count -gt 0) {
        foreach ($it in $pfRes.Red) { $ppx = if ($it -match '([A-Z]:\\[^\s\]]+)') { $Matches[1] } else { $it }; Add-SignalFinding 'File' $ppx 'ExecTrace' 'Prefetch' $it 75 @($it) 'Prefetch' }
    }
    if ($pfRes.Yellow.Count -gt 0) {
        Add-Finding 'Prefetch' "Prefetch wipe / shortcut note (INFO - background)" 0 @($pfRes.Yellow | Select-Object -First 5) -Level 'INFO'
    }
    Set-CheckStatus 'Prefetch' 'Ran'
} catch { Set-CheckStatus 'Prefetch' 'Failed' }

Write-Host ("  " + [char]0x2022 + " Scanning & deep-inspecting suspicious DLLs (emulator, Downloads, Desktop)...") -ForegroundColor Gray
try {
    $proxyDlls = @(Get-WrongPathProxyDlls)
    foreach ($pd in $proxyDlls) {
        if ($pd.Verdict -eq 'LIKELY CHEAT / INJECTOR') {
            # Deep binary inspection confirmed cheat strings, memory-write APIs, or packer on unsigned DLL -> HIGH
            Add-Finding 'ProxyDll' $pd.Detail 75 @($pd.Detail) -Level 'CRITICAL'
        } elseif ($pd.InEmulator -or $pd.Verdict -eq 'SUSPICIOUS / HOOKS DETECTED') {
            Add-Finding 'ProxyDll' $pd.Detail 30 @($pd.Detail) -Level 'WARNING'
        } else {
            Add-Finding 'ProxyDll' $pd.Detail 15 @($pd.Detail) -Level 'WARNING'
        }
    }
    Set-CheckStatus 'ProxyDll' 'Ran'
} catch { Set-CheckStatus 'ProxyDll' 'Failed' }

Write-Host ("  " + [char]0x2022 + " Checking kernel test-signing, Secure Boot & loaded drivers...") -ForegroundColor Gray
try {
    $testSignSource = $null
    $sso = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control' -Name 'SystemStartOptions' -ErrorAction SilentlyContinue).SystemStartOptions
    if ($sso -match '(?i)\bTESTSIGNING\b') { $testSignSource = 'SystemStartOptions' }
    if ($testSignSource) {
        Add-Finding 'TestSigning' "Windows is in kernel TEST-SIGNING mode ($testSignSource) - verify reason" 0 -Level 'INFO'
    }
    if ($sso -match '(?i)\bDISABLE_INTEGRITY_CHECKS\b') {
        Add-SignalFinding 'Driver' 'DSE_OFF' 'DriverLoaded' 'TestSigning' 'Driver Signature Enforcement is OFF (DISABLE_INTEGRITY_CHECKS) - unsigned kernel drivers allowed!' 60 @() 'TestSigning' 'System'
    }
    if ($sso -match '(?i)(^|\s)DEBUG(\s|=|$)') {
        Add-SignalFinding 'Driver' 'KERNEL_DEBUG' 'DriverLoaded' 'TestSigning' 'Windows Kernel DEBUG mode is ON (bcdedit /debug on) - commonly enabled for kernel/BIOS cheat loaders!' 60 @() 'TestSigning' 'System'
    }
    Set-CheckStatus 'TestSigning' 'Ran'
} catch { Set-CheckStatus 'TestSigning' 'Failed' }

$preDrivers = @()
try {
    $preDrivers = @(Get-KernelDriverSuspects)
    $drvFail = @($preDrivers | Where-Object { $_.Level -eq 'CRITICAL' -and -not (Test-OwnerKnown $_.Path) })
    $drvInfo = @($preDrivers | Where-Object { $_.Level -eq 'INFO' -or (Test-OwnerKnown $_.Path) })
    $drvWarn = @($preDrivers | Where-Object { $_.Level -eq 'WARNING' -and -not (Test-OwnerKnown $_.Path) })
    if ($drvFail.Count -gt 0) {
        $drvItems = @($drvFail | ForEach-Object { "$($_.Reason) | $(Hide-User $_.Path)" })
        Add-SignalFinding 'Driver' ($drvFail[0].Path) 'DriverLoaded' 'KernelDriver' "Suspicious / unsigned kernel driver(s) active: $($drvFail.Count)" $W.KernelDriver $drvItems 'KernelDriver' 'System'
    }
    if ($drvWarn.Count -gt 0) {
        $drvWItems = @($drvWarn | ForEach-Object { "$($_.Reason) | $(Hide-User $_.Path)" })
        Add-Finding 'KernelDriver' "Signed vulnerable BYOVD driver(s) noted (INFO - presence alone; loaded+untouched = no flag)" 0 @($drvWItems | Select-Object -First 5) -Level 'INFO'
    }
    foreach ($d in $drvInfo) {
        $own2 = Test-OwnerKnown $d.Path
        $note2 = if ($own2) { " (owner-known: $own2 - INFO)" } else { '' }
        Add-Finding 'KernelDriver' "$($d.Reason)$note2 | $(Hide-User $d.Path)" 0 -Level 'INFO'
    }
    try {
        $vdb = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\CI\Config' -Name 'VulnerableDriverBlocklistEnable' -ErrorAction Stop).VulnerableDriverBlocklistEnable
        if ($null -ne $vdb -and [int]$vdb -eq 0) {
            Add-Finding 'KernelDriver' 'Vulnerable Driver Blocklist OFF (INFO - Win10 default; only matters with an unsigned driver loaded)' 0 -Level 'INFO'
        }
    } catch { }
    try {
        $fpga = @(Get-CimInstance -ClassName Win32_PnPEntity -Filter "DeviceID LIKE 'PCI\\VEN_10EE%'" -ErrorAction SilentlyContinue)
        if ($fpga.Count -gt 0) {
            $fpgaItems = @($fpga | ForEach-Object { "$($_.Name) [$($_.DeviceID)]" })
            Add-SignalFinding 'Driver' 'VEN_10EE_FPGA' 'DriverLoaded' 'KernelDriver' "Xilinx FPGA PCIe device detected (possible DMA hardware cheat card): $($fpga.Count)" 75 $fpgaItems 'KernelDriver' 'System'
        }
    } catch { }
    Set-CheckStatus 'KernelDriver' 'Ran'
} catch { Set-CheckStatus 'KernelDriver' 'Failed' }

try {
    $sb = Confirm-SecureBootUEFI -ErrorAction Stop
    if (-not $sb) { Add-Finding 'SecureBoot' 'Secure Boot is disabled (INFO only - 0 points)' 0 -Level 'INFO' }
    Set-CheckStatus 'SecureBoot' 'Ran'
} catch {
    Set-CheckStatus 'SecureBoot' 'Skipped'
}

Write-Host ("  " + [char]0x2022 + " Checking Windows Defender state (INFO only)...") -ForegroundColor Gray
try {
    $mpSt = Get-MpComputerStatus -ErrorAction Stop
    $off = @()
    if (-not $mpSt.AntivirusEnabled)          { $off += 'Antivirus OFF' }
    if (-not $mpSt.RealTimeProtectionEnabled) { $off += 'Real-Time OFF' }
    if (-not $mpSt.IsTamperProtected)         { $off += 'Tamper Protection OFF' }
    if ($off.Count -gt 0) {
        Add-Finding 'DefenderState' ("Defender status: " + ($off -join ', ') + " (INFO only - 0 points)") 0 -Level 'INFO'
    }
    Set-CheckStatus 'DefenderState' 'Ran'
} catch {
    Add-Finding 'DefenderState' 'Defender status: Windows Defender service disabled or unavailable (INFO only - 0 points)' 0 -Level 'INFO'
    Set-CheckStatus 'DefenderState' 'Ran'
}

# ---------------------------------------------------------------
# 6. MULTI-EMULATOR INTEGRITY + CHEAT DETECTION
# ---------------------------------------------------------------
Write-Host ("  " + [char]0x2022 + " Checking BlueStacks 4/5 & LDPlayer configurations...") -ForegroundColor Gray

# BlueStacks 5 / MSI 5 / BlueStacks 4 config paths (Registry + all drives dynamic discovery)
$bsDirs = @(Get-BlueStacksDataDirs)
foreach ($dir in $bsDirs) {
    $conf = Join-Path $dir 'bluestacks.conf'
    if (Test-Path -LiteralPath $conf) {
        $rk = @(); $ak = @()
        foreach ($line in (Get-Content -LiteralPath $conf -ErrorAction SilentlyContinue)) {
            if ($line -match '^(?<k>bst\.[^=]*(?:root|adb)[^=]*)="1"') {
                $key = $Matches['k']
                if ($key -match 'root') { Add-Finding 'EmulatorConfig' "BlueStacks ROOT ENABLED: $key" $W.EmuRoot }
                else                    { Add-Finding 'EmulatorConfig' "BlueStacks ADB enabled: $key" $W.EmuAdb }
            }
        }
        if ($rk.Count -gt 0) { Add-SignalFinding 'File' $conf 'ConfigTamper' 'EmulatorConfig' "BlueStacks ROOT ENABLED ($($rk.Count) key(s)): $(Hide-User $conf)" $W.EmuRoot @($rk | Select-Object -First 5) 'EmulatorConfig' 'Emulator' }
        if ($ak.Count -gt 0) { Add-SignalFinding 'File' $conf 'ConfigTamper' 'EmulatorConfig' "BlueStacks ADB enabled ($($ak.Count) key(s)): $(Hide-User $conf)" $W.EmuAdb @($ak | Select-Object -First 5) 'EmulatorConfig' 'Emulator' }
    }
    $us = Join-Path $dir 'UserScripts'
    if (Test-Path -LiteralPath $us) {
        $macros = @(Get-ChildItem -LiteralPath $us -Filter *.json -File -ErrorAction SilentlyContinue)
        if ($macros.Count -gt 0) {
            Add-Finding 'Macro' "BlueStacks macro scripts present (built-in feature - INFO unless aim-bound): $($macros.Count)" 0 @($macros | Select-Object -First 5 -ExpandProperty Name) -Level 'INFO'
        }
    }
}

# LDPlayer config check (Root / ADB)
$ldRoots = @(Get-LDPlayerRoots)
foreach ($ldRoot in $ldRoots) {
    if (-not (Test-Path -LiteralPath $ldRoot)) { continue }
    $ldConfigs = @(Get-ChildItem -Path $ldRoot -Filter 'leidian*.config' -Recurse -ErrorAction SilentlyContinue)
    foreach ($cfg in $ldConfigs) {
        $rawJson = Get-Content -LiteralPath $cfg.FullName -Raw -ErrorAction SilentlyContinue
        if ($rawJson -match '"basicSettings\.rootMode"\s*:\s*true') {
            Add-SignalFinding 'File' $cfg.FullName 'ConfigTamper' 'EmulatorConfig' "LDPlayer ROOT ENABLED in $($cfg.Name)" $W.EmuRoot @() 'EmulatorConfig' 'Emulator'
        }
        if ($rawJson -match '"basicSettings\.adbDebug"\s*:\s*1') {
            Add-SignalFinding 'File' $cfg.FullName 'ConfigTamper' 'EmulatorConfig' "LDPlayer ADB Debugging enabled in $($cfg.Name)" $W.EmuAdb @() 'EmulatorConfig' 'Emulator'
        }
    }
}


# MEmu config check (Root / ADB)
$memuRoots = @(Get-MEmuRoots)
foreach ($mRoot in $memuRoots) {
    if (-not (Test-Path -LiteralPath $mRoot)) { continue }
    $memuConfigs = @(Get-ChildItem -Path $mRoot -Filter '*.memu' -Recurse -ErrorAction SilentlyContinue)
    foreach ($cfg in $memuConfigs) {
        $rawXml = Get-Content -LiteralPath $cfg.FullName -Raw -ErrorAction SilentlyContinue
        if ($rawXml -match 'name="is_root"\s+value="1"' -or $rawXml -match 'name="root_mode"\s+value="1"') {
            Add-SignalFinding 'File' $cfg.FullName 'ConfigTamper' 'EmulatorConfig' "MEmu ROOT ENABLED in $($cfg.Name)" $W.EmuRoot @() 'EmulatorConfig' 'Emulator'
        }
    }
}

Write-Host ("  " + [char]0x2022 + " Checking emulator memory access, loaded DLLs, macros and overlays...") -ForegroundColor Gray
$procs = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Id -ne $PID })
$runningEmus = @(Get-RunningEmulators)
if ($runningEmus.Count -eq 0) {
    Add-Finding 'MemoryHandle' "No supported emulator ($($TargetEmulators -join '/')) running yet - live watchdog will monitor once launched" 0 -Level 'INFO'
}

$preAdb = @()
try {
    $preAdb = @(Get-ActiveAdbSuspects)
    if ($preAdb.Count -gt 0) {
        Add-Finding 'ActiveADB' "Active ADB process/port detected: $($preAdb.Count)" 25 $preAdb -Level 'WARNING'
    }
    Set-CheckStatus 'ActiveADB' 'Ran'
} catch { Set-CheckStatus 'ActiveADB' 'Failed' }

$preHandles = @()
try {
    $preHandles = @(Get-HandleSuspects)
    $hn = 0; foreach ($s in $preHandles) { $hid = if ($s.Path) { $s.Path } else { $s.Name }; if ($hn -lt 3) { Add-SignalFinding 'Process' $hid 'Handle' 'MemoryHandle' "$($s.Detail)  [$(Hide-User $s.Path)]" $W.VmHandle @() 'MemoryHandle' 'Emulator' $s.Name; $hn++ } else { Add-Finding 'MemoryHandle' "Additional handle owner (INFO, not scored): $($s.Name)" 0 -Level 'INFO' } }
    Set-CheckStatus 'MemoryHandle' 'Ran'
} catch { Set-CheckStatus 'MemoryHandle' 'Failed' }

$preDll = @()
try {
    $preDll = @(Get-DllSuspects)
    $dllRetry = 0
    while ($preDll.Count -eq 0 -and $script:DllEnumState -eq 'FAILED' -and $dllRetry -lt 3) {
        $dllRetry++
        Start-Sleep -Milliseconds 1500
        $preDll = @(Get-DllSuspects)
    }
    if ($preDll.Count -gt 0) {
        $dllItems = @($preDll | ForEach-Object { "$($_.Reason) | $(Hide-User $_.Path) | SHA-256 $($_.Hash)" })
        # v5.8: Inject alone = WARNING; Inject + ProxyDll (proxy-named DLL in emulator dir) = CRITICAL.
        $n = 0; foreach ($d in $preDll) { if ($n -lt 3) { $dPath = [string]$d.Path; $dRel = Get-RelevanceScope $dPath; $isProxy = ([System.IO.Path]::GetFileName($dPath) -match $GraphicsProxyRegex) -or ($d.Reason -match 'Graphics proxy'); if ($isProxy) { Add-SignalFinding 'File' $dPath 'Inject' 'DllInjection' "$($d.Reason) | $(Hide-User $d.Path)" $W.InjectedDll @($d.Reason) 'DllInjection' 'Emulator'; if ($dPath -match $EmulatorPathRegex) { Add-SignalFinding 'File' $dPath 'ProxyDll' 'DllInjection' "$($d.Reason) | $(Hide-User $d.Path)" $W.InjectedDll @($d.Reason) 'DllInjection' 'Emulator' } } else { Add-SignalFinding 'File' $dPath 'Inject' 'DllInjection' "$($d.Reason) | $(Hide-User $d.Path)" 25 @($d.Reason) 'DllInjection' $dRel } ; $n++ } }
        Set-CheckStatus 'DllInjection' 'Ran'
    } elseif ($script:DllEnumState -eq 'FAILED') {
        Add-Finding 'DllInjection' 'Emulator module list unreadable (still starting) - watchdog will retry (0 points)' 0 -Level 'INFO'
        Set-CheckStatus 'DllInjection' 'Failed'
    } else {
        Set-CheckStatus 'DllInjection' 'Ran'
    }
} catch { Set-CheckStatus 'DllInjection' 'Failed' }

$ahk = @($procs | Where-Object {
    if ($_.ProcessName -like 'AutoHotkey*') { return $true }
    $ap = $null; try { $ap = $_.Path } catch { }
    if ($ap) {
        try {
            $vi = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($ap)
            if ($vi.OriginalFilename -match '(?i)AutoHotkey' -or $vi.ProductName -match '(?i)AutoHotkey') { return $true }
        } catch { }
    }
    return $false
})
if ($ahk.Count -gt 0) { foreach ($p in $ahk) { $pp = $null; try { $pp = $p.Path } catch { }; $sg = $null; if ($pp) { try { $sg = Get-DllSignature $pp } catch { } }; if ($sg -and $sg.Valid) { Add-Finding 'Macro' "AutoHotkey (signed) running - INFO" 0 -Level 'INFO' } else { $hid3 = if ($pp) { $pp } else { $p.ProcessName }; Add-SignalFinding 'Process' $hid3 'Unsigned' 'Macro' "AutoHotkey running (unsigned): $($p.ProcessName)" $W.AutoHotkey @() 'Macro' (Get-RelevanceScope $pp $p.ProcessName) $p.ProcessName } } }
$extraMacros = @(Get-ExtraMacroSuspects $procs)
if ($extraMacros.Count -gt 0) {
    Add-Finding 'Macro' "Macro / peripheral script tool(s) detected: $($extraMacros.Count) (verify if gaming-mouse remap)" 15 @($extraMacros | Select-Object -First 5) -Level 'WARNING'
}
$pLasso = @($procs | Where-Object { $_.ProcessName -match '(?i)^(ProcessLasso|ProcessGovernor)$' })
if ($pLasso.Count -gt 0) {
    Add-Finding 'SelfIntegrity' "Process Lasso running (legit optimizer - INFO only): $($pLasso.Count) process(es)" 0 @($pLasso | ForEach-Object { "$($_.ProcessName).exe (PID $($_.Id))" }) -Level 'INFO'
}
Set-CheckStatus 'Macro' 'Ran'
Set-CheckStatus 'EmulatorConfig' $(if ($script:PreBsHashes.Count -gt 0 -or $ldRoots.Count -gt 0 -or $memuRoots.Count -gt 0) { 'Ran' } else { 'Skipped' })

$preOverlays = @()
try {
    $preOverlays = @(Get-OverlaySuspects)
    foreach ($s in $preOverlays) { $hid4 = if ($s.Path) { $s.Path } else { $s.Name }; Add-SignalFinding 'Process' $hid4 'OverlayHide' 'Overlay' $s.Detail $W.OverlayUnsigned @() 'Overlay' (Get-RelevanceScope $s.Path $s.Name) $s.Name }
    Set-CheckStatus 'Overlay' 'Ran'
} catch { Set-CheckStatus 'Overlay' 'Failed' }

$preCapHide = @()
try {
    $preCapHide = @(Get-CaptureHiddenSuspects)
    foreach ($s in $preCapHide) { if (-not $s.Unsigned) { Add-Finding 'CaptureHidden' $s.Detail 15 -Level 'WARNING' } else { $hid5 = if ($s.Path) { $s.Path } else { $s.Name }; Add-SignalFinding 'Process' $hid5 'OverlayHide' 'CaptureHidden' $s.Detail 60 @() 'CaptureHidden' (Get-RelevanceScope $s.Path $s.Name) $s.Name } }
    Set-CheckStatus 'CaptureHidden' 'Ran'
} catch { Set-CheckStatus 'CaptureHidden' 'Failed' }

# ChromeFlags check disabled in v5.4.1 to avoid false positives from developer tools and normal extensions.
Set-CheckStatus 'ChromeFlags' 'Skipped'

try {
    $rcTools = @(Get-RemoteControlSuspects)
    if ($rcTools.Count -gt 0) {
        Add-Finding 'RemoteControl' "Remote-control app(s) (INFO - AnyDesk/TeamViewer are fair IT tools)" 0 $rcTools -Level 'INFO'
    }
    Set-CheckStatus 'RemoteControl' 'Ran'
} catch { Set-CheckStatus 'RemoteControl' 'Failed' }

try {
    Invoke-DefenderExclusionCheck
    Set-CheckStatus 'DefenderExclusion' 'Ran'
} catch { Set-CheckStatus 'DefenderExclusion' 'Failed' }

try {
    Invoke-DefenderThreatCheck
    Set-CheckStatus 'DefenderThreat' 'Ran'
} catch { Set-CheckStatus 'DefenderThreat' 'Failed' }

try {
    $appDlls = @(Get-AllowedAppDllSuspects)
    if ($appDlls.Count -gt 0) {
        Add-Finding 'AllowedAppDll' "Unsigned plugin DLL in Discord/Chrome/Spotify (INFO - verify if BetterDiscord/Spicetify)" 0 $appDlls -Level 'INFO'
    }
    Set-CheckStatus 'AllowedAppDll' 'Ran'
} catch { Set-CheckStatus 'AllowedAppDll' 'Failed' }

try {
    $childHits = @(Get-ChildProcessSuspects)
    if ($childHits.Count -gt 0) {
        Add-Finding 'ChildProcess' "Allowed app spawned a child (INFO - verify if modded plugin/plugin host)" 0 $childHits -Level 'INFO'
    }
    Set-CheckStatus 'ChildProcess' 'Ran'
} catch { Set-CheckStatus 'ChildProcess' 'Failed' }

try {
    $autoHits = @(Get-InputAutomationSuspects)
    if ($autoHits.Count -gt 0) {
        Add-Finding 'InputAutomation' "Python/Node automation script (INFO - verify if used against emulator)" 0 $autoHits -Level 'INFO'
    }
    Set-CheckStatus 'InputAutomation' 'Ran'
} catch { Set-CheckStatus 'InputAutomation' 'Failed' }

try {
    $hidHits = @(Get-HidSuspects)
    if ($hidHits.Count -gt 0) {
        Add-Finding 'HidDevices' "Microcontroller HID device(s) (INFO - Arduino/Teensy/Pico are fair dev gear)" 0 $hidHits -Level 'INFO'
    }
    Set-CheckStatus 'HidDevices' 'Ran'
} catch { Set-CheckStatus 'HidDevices' 'Failed' }

try {
    $vpnHits = @(Get-VpnAdapters)
    if ($vpnHits.Count -gt 0) {
        Add-Finding 'NetworkVpn' ("Active VPN/TAP adapter(s): " + ($vpnHits -join '; ')) 0 -Level 'INFO'
    }
    Set-CheckStatus 'NetworkVpn' 'Ran'
} catch { Set-CheckStatus 'NetworkVpn' 'Failed' }

$preImGui = @()
try {
    $preImGui = @(Get-ImGuiSuspects)
    foreach ($s in $preImGui) {
        if (-not $s.Unsigned) { Add-Finding 'ImGui' $s.Detail 15 -Level 'WARNING' }
        else { $hid6 = if ($s.Path) { $s.Path } else { $s.Name }; Add-SignalFinding 'Process' $hid6 'OverlayHide' 'ImGui' $s.Detail 60 @() 'ImGui' (Get-RelevanceScope $s.Path $s.Name) $s.Name }
    }
    Set-CheckStatus 'ImGui' 'Ran'
} catch { Set-CheckStatus 'ImGui' 'Failed' }

$preMobileLink = @()
try {
    $preMobileLink = @(Get-MobileLinkSuspects)
    if ($preMobileLink.Count -gt 0) {
        Add-Finding 'MobileLink' "USB/LAN mobile-ADB link detected: $($preMobileLink.Count)" 40 $preMobileLink -Level 'WARNING'
    }
    Set-CheckStatus 'MobileLink' 'Ran'
} catch { Set-CheckStatus 'MobileLink' 'Failed' }

$preSelfInt = @()
try {
    $preSelfInt = @(Get-SelfIntegritySuspects)
    $sn = 0; foreach ($s in $preSelfInt) { if ($sn -lt 1) { Add-SignalFinding 'Process' (if ($s.Path) { $s.Path } else { 'self-integrity' }) 'Handle' 'SelfIntegrity' $s.Detail 75 @() 'SelfIntegrity' 'System' $s.Name } else { Add-Finding 'SelfIntegrity' "Additional self-integrity note (INFO, not scored): $($s.Detail)" 0 -Level 'INFO' }; $sn++ }
    Set-CheckStatus 'SelfIntegrity' 'Ran'
} catch { Set-CheckStatus 'SelfIntegrity' 'Failed' }

$prePanels = @()
try {
    $prePanels = @(Get-SuspiciousPanelProcs)
    foreach ($s in $prePanels) {
        $ev = if ($s.Level -eq 'CRITICAL') { Get-FileEvidenceTag $s.Path ([int]$s.ProcId) } else { '' }
        $rel2 = Get-RelevanceScope $s.Path $s.Name
        $hid7 = if ($s.Path) { $s.Path } else { $s.Name }
        $isMasq2 = ($s.Detail -match 'MASQUERADED|TAMPERED|masquerading')
        if ($s.Level -eq 'CRITICAL') {
            # Masquerade/tampered = behaviour (EmuPath second signal via emulator-scope promotion); else Unsigned
            Add-SignalFinding 'Process' $hid7 'Unsigned' 'PanelProcess' ($s.Detail + $ev) $s.Points @() 'PanelProcess' $rel2 $s.Name
            # Masquerade/self-deleted = 1 behavioural signal; independent PID correlation (>=2 other signals on same process) upgrades it. See Flush-SignalStore.
        } else {
            Add-Finding 'PanelProcess' ($s.Detail + $ev) ([Math]::Min($s.Points, 25)) -Level 'WARNING'
        }
    }
    Set-CheckStatus 'PanelProcess' 'Ran'
} catch { Set-CheckStatus 'PanelProcess' 'Failed' }



# --- v5.2 Pre-Match Checks ---
try {
    $dnsHits = @(Get-DnsCacheSuspects)
    if ($dnsHits.Count -gt 0) {
        Flush-SignalStore
        $hasCorroborated = (@($script:Findings | Where-Object { $_.Level -eq 'CRITICAL' }).Count -gt 0)
        $dPts = 0
        $dLvl = 'INFO'  # v5.9: DNS alone neither fails nor flips REVIEW; noted for moderator
        Add-Finding 'DnsCache' "Cheat-panel auth domain(s) in local DNS cache: $($dnsHits.Count)" $dPts $dnsHits -Level $dLvl
    }
    Set-CheckStatus 'DnsCache' 'Ran'
} catch { Set-CheckStatus 'DnsCache' 'Failed' }

try {
    $svcRes = Get-RecentServiceInstalls
    if ($svcRes.Critical.Count -gt 0) {
        # v5.8: Genshin mhyprot / Afterburner RTCore64 installs are owner-known dual-use - WARNING, not CRITICAL
        $ownSvc = @($svcRes.Critical | Where-Object { $_ -match '(?i)(mhyprot|rtcore64|cpuz14)' })
        $hardSvc = @($svcRes.Critical | Where-Object { $_ -notmatch '(?i)(mhyprot|rtcore64|cpuz14)' })
        if ($hardSvc.Count -gt 0) { Add-SignalFinding 'Driver' 'svc7045' 'DriverLoaded' 'ServiceInstall' "Cheat/BYOVD driver installed (last 48h, Event 7045): $($hardSvc.Count)" 80 $hardSvc 'ServiceInstall' 'System' }
        if ($ownSvc.Count -gt 0) { Add-Finding 'ServiceInstall' "Dual-use driver installed (owner-known: Genshin/Afterburner/CPU-Z - verify): $($ownSvc.Count)" 20 $ownSvc -Level 'WARNING' }
    }
    if ($svcRes.Warning.Count -gt 0) {
        Add-Finding 'ServiceInstall' "Non-standard user-folder service/driver installed (last 48h, Event 7045): $($svcRes.Warning.Count)" 20 $svcRes.Warning -Level 'WARNING'
    }
    Set-CheckStatus 'ServiceInstall' 'Ran'
} catch { Set-CheckStatus 'ServiceInstall' 'Failed' }

try {
    $kmRes = Get-EmulatorKeymapScripts
    if ($kmRes.Advanced.Count -gt 0) {
        Add-Finding 'KeymapScript' "Advanced emulator .cfg keymap macro/loop script(s) (built-in macro feature - verify Commands: move/aim keys): $($kmRes.Advanced.Count)" 30 @($kmRes.Advanced | Select-Object -First 5) -Level 'WARNING'
    }
    if ($kmRes.Basic.Count -gt 0) {
        Add-Finding 'KeymapScript' "Emulator .cfg keymap script/RepeatedTap found (built-in feature - verify in Controls Editor): $($kmRes.Basic.Count)" 15 @($kmRes.Basic | Select-Object -First 5) -Level 'WARNING'
    }
    Set-CheckStatus 'KeymapScript' 'Ran'
} catch { Set-CheckStatus 'KeymapScript' 'Failed' }

try {
    $intHits = @(Get-InterceptionDriverSuspects)
    if ($intHits.Count -gt 0) {
        $loaded2 = @([AcNative]::GetLoadedKernelDrivers() | Where-Object { $_ -match '(?i)(keyboard\.sys|mouse\.sys|interception)' })
        if ($loaded2.Count -gt 0) { Add-SignalFinding 'Driver' ([string]$loaded2[0]) 'DriverLoaded' 'Interception' "Interception kernel driver LOADED: $($intHits.Count)" 40 @($intHits) 'Interception' 'System' }
        else { Add-Finding 'Interception' "Interception driver installed (not loaded): $($intHits.Count)" 15 $intHits -Level 'WARNING' }
    }
    Set-CheckStatus 'Interception' 'Ran'
} catch { Set-CheckStatus 'Interception' 'Failed' }

try {
    $mcHits = @(Get-MouseCurveSuspects)
    if ($mcHits.Count -gt 0) {
        Add-Finding 'MouseCurve' "Modified mouse curve / RawAccel (INFO - fair FPS tool; only counts if applied to emulator)" 0 $mcHits -Level 'INFO'
    }
    Set-CheckStatus 'MouseCurve' 'Ran'
} catch { Set-CheckStatus 'MouseCurve' 'Failed' }

try {
    $pcaRes = Get-PcaLaunchSuspects
    if ($pcaRes.Critical.Count -gt 0) {
        foreach ($it in $pcaRes.Critical) { $ppx = if ($it -match '([A-Z]:\\[^\s\]]+)') { $Matches[1] } else { $it }; Add-SignalFinding 'File' $ppx 'ExecTrace' 'PcaLog' $it 75 @($it) 'PcaLog' }
    }
    if ($pcaRes.Warning.Count -gt 0) {
        Add-Finding 'PcaLog' "PCA ran-and-deleted note (INFO - duplicate of BAM trace)" 0 @($pcaRes.Warning | Select-Object -First 5) -Level 'INFO'
    }
    Set-CheckStatus 'PcaLog' 'Ran'
} catch { Set-CheckStatus 'PcaLog' 'Failed' }

try {
    $clkHits = @(Get-ClockTamperSuspects)
    if ($clkHits.Count -gt 0) {
        Add-Finding 'ClockTamper' "Clock changed (last 48h, Event 4616) (INFO - background; many tools do this)" 0 $clkHits -Level 'INFO'
    }
    Set-CheckStatus 'ClockTamper' 'Ran'
} catch { Set-CheckStatus 'ClockTamper' 'Failed' }

try {
    $nbRes = Get-NetworkBypassSuspects $procs
    if ($nbRes.Critical.Count -gt 0) {
        $wdOnly = @($nbRes.Critical | Where-Object { $_ -match '(?i)WinDivert' -and $_ -notmatch '(?i)(hosts|clumsy|NetLimiter|TMAC)' })
        $hardNet = @($nbRes.Critical | Where-Object { $_ -notmatch '(?i)WinDivert' -or $_ -match '(?i)(hosts|clumsy|NetLimiter|TMAC)' })
        if ($hardNet.Count -gt 0) { Add-SignalFinding 'Process' 'hosts-fakelag' 'ControlChannel' 'NetworkBypass' "Hosts Garena block or Fake-Lag tool detected: $($hardNet.Count)" 75 $hardNet 'NetworkBypass' 'Unrelated' }
        if ($wdOnly.Count -gt 0) { Add-Finding 'NetworkBypass' "WinDivert driver active (used by VPNs/firewalls too - verify): $($wdOnly.Count)" 20 $wdOnly -Level 'WARNING' }
    }
    if ($nbRes.Warning.Count -gt 0) {
        Add-Finding 'NetworkBypass' "Active MITM system proxy detected: $($nbRes.Warning.Count)" 40 $nbRes.Warning -Level 'WARNING'
    }
    Set-CheckStatus 'NetworkBypass' 'Ran'
} catch { Set-CheckStatus 'NetworkBypass' 'Failed' }

try {
    $usbHits = @(Get-UsbDetachSuspects)
    if ($usbHits.Count -gt 0) {
        Add-Finding 'UsbDetach' "Removable USB/VHD storage activity (INFO - normal unplug)" 0 $usbHits -Level 'INFO'
    }
    Set-CheckStatus 'UsbDetach' 'Ran'
} catch { Add-CheckError 'UsbDetach' $_.Exception.Message; Set-CheckStatus 'UsbDetach' 'Failed' }

try {
    $shimRes = Get-ShimCacheSuspects
    if ($shimRes.Critical.Count -gt 0) {
        foreach ($it in $shimRes.Critical) { $ppx = if ($it -match '([A-Z]:\\[^\s\]]+)') { $Matches[1] } else { $it }; Add-SignalFinding 'File' $ppx 'ExecTrace' 'ShimCache' $it 75 @($it) 'ShimCache' }
    }
    if ($shimRes.Warning.Count -gt 0) {
        Add-Finding 'ShimCache' "ShimCache deleted-folder note (INFO - duplicate of BAM trace)" 0 @($shimRes.Warning | Select-Object -First 5) -Level 'INFO'
    }
    Set-CheckStatus 'ShimCache' 'Ran'
} catch { Add-CheckError 'ShimCache' $_.Exception.Message; Set-CheckStatus 'ShimCache' 'Failed' }

try {
    $ftRes = Get-ForensicTamperSuspects
    if ($ftRes.Warning.Count -gt 0) {
        Add-Finding 'ForensicTamper' "Anti-forensic / trace-tampering indicator(s) detected: $($ftRes.Warning.Count)" 30 $ftRes.Warning -Level 'WARNING'
    }
    foreach ($fi in $ftRes.Info) {
        Add-Finding 'ForensicTamper' $fi 0 -Level 'INFO'
    }
    Set-CheckStatus 'ForensicTamper' 'Ran'
} catch { Add-CheckError 'ForensicTamper' $_.Exception.Message; Set-CheckStatus 'ForensicTamper' 'Failed' }

try {
    $adsHits = @(Get-AdsSuspects)
    if ($adsHits.Count -gt 0) {
        Add-Finding 'AdsScan' "Hidden NTFS Alternate Data Stream(s) found: $($adsHits.Count)" 30 $adsHits -Level 'WARNING'
    }
    Set-CheckStatus 'AdsScan' 'Ran'
} catch { Add-CheckError 'AdsScan' $_.Exception.Message; Set-CheckStatus 'AdsScan' 'Failed' }

# ---------------------------------------------------------------
# 7. RISK SCORING + PRE-MATCH RESULT DISPLAY
# ---------------------------------------------------------------
Flush-SignalStore
$score       = [Math]::Min(100, [int](($script:Findings | Measure-Object Points -Sum).Sum))
$hasFailedCheck = (@($script:CheckStatus.Values | Where-Object { $_ -eq 'Failed' }).Count -gt 0)
$verd = Get-CorroboratedVerdict $script:Findings $score $hasFailedCheck
$status = $verd.Status; $level = $verd.Level; $bg = $verd.Bg; $fg = $verd.Fg; $score = $verd.Score
$hasCritical = ($status -eq 'FAIL')

$script:PreMatchTime    = Get-Date
$script:PreMatchFlagged = @($script:Findings | Where-Object { $_.Level -ne 'INFO' })

$checks = [ordered]@{
    Display           = 'Display setup (mirrored / single monitor)'
    EventLog          = 'Event log wipe (last 2h: 1102 / 104)'
    TestSigning       = 'Kernel test-signing mode'
    KernelDriver      = 'Kernel-mode drivers & BYOVD audit'
    SecureBoot        = 'Secure Boot'
    DefenderState     = 'Windows Defender state'
    EmulatorConfig    = 'Emulator root / ADB flags (BlueStacks & LDPlayer)'
    AndroidAdb        = 'Android-side ADB scan (Apps / APK / Root / Overlays)'
    ActiveADB         = 'Active ADB processes / ports (5037 / 5555)'
    Macro             = 'Macros (AutoHotkey / Emulator scripts)'
    MemoryHandle      = 'Memory / thread handles on Emulator'
    DllInjection      = 'Injected / proxy DLLs inside Emulator'
    Overlay           = 'Click-through overlay windows'
    CaptureHidden     = 'Capture-hidden windows (WDA_EXCLUDEFROMCAPTURE)'
    Allowlist         = 'Allowlist mode (strict approved apps)'
    ChromeFlags       = 'Chrome risky flags (--load-extension / debugging)'
    RemoteControl     = 'Remote-control tools (AnyDesk/TeamViewer/etc.)'
    ConfigIntegrity   = 'Emulator config hash (bluestacks.conf)'
    NewFiles          = 'New executables/DLLs/scripts during match'
    ProcessTrace      = 'Real-time new process trace'
    DefenderExclusion = 'Windows Defender exclusions'
    DefenderThreat    = 'Windows Defender threat history (48h)'
    AllowedAppDll     = 'Injected DLLs in Discord / Chrome / Spotify'
    ChildProcess      = 'Non-allowed child processes of allowed apps'
    InputAutomation   = 'Python / Node input-automation scripts'
    HidDevices        = 'Microcontroller HID devices (Arduino/Teensy/etc.)'
    NetworkVpn        = 'Active VPN / TAP / WireGuard adapters'
    ImGui             = 'ImGui cheat-menu windows'
    MobileLink        = 'USB Android ADB phone / LAN remote ADB links'
    SelfIntegrity     = 'Scanner & Emulator anti-tamper / debugger check'
    PanelProcess      = 'Cheat/Panel processes & unsigned EXEs (any path)'
    BAM               = 'BAM deleted execution history (last 48h)'
    USN               = 'NTFS USN Journal deleted/renamed files (last 48h)'
    Prefetch          = 'Prefetch & Recent shortcut history (last 48h)'
    RecycleBin        = 'Recycle Bin deleted files (last 48h)'
    ProxyDll          = 'Unsigned proxy DLLs in wrong/emulator path'
    DnsCache          = 'Local DNS cache (cheat-panel auth domains)'
    ServiceInstall    = 'Recent service/driver installs (48h Event 7045)'
    KeymapScript      = 'Emulator .cfg keymap scripts / RepeatedTap'
    Interception      = 'Interception kernel input driver'
    MouseCurve        = 'Windows mouse curve (Regedit FF) & RawAccel'
    PcaLog            = 'Windows 11 PCA app launch log (48h)'
    ClockTamper       = 'System clock tampering (48h Event 4616)'
    NetworkBypass     = 'Hosts Garena block, MITM proxy & Fake-Lag'
    UsbDetach         = 'Removable USB / VHD unmount trace (2h)'
    ShimCache         = 'ShimCache (AppCompatCache) execution history'
    ForensicTamper    = 'Anti-forensic tamper (Read-Only Prefetch / USN wipe / FileInfo)'
    AdsScan           = 'Hidden NTFS Alternate Data Streams (ADS)'
}

function Write-RiskMeter([int]$RiskScore, [string]$StatusLabel, [string]$BadgeFg, [string]$BadgeBg) {
    $blkFull  = [string]([char]0x2588)
    $blkEmpty = [string]([char]0x2591)
    $filled   = [int][Math]::Round(($RiskScore / 100.0) * 20)
    $empty    = 20 - $filled
    $barCol   = if ($StatusLabel -eq 'FAIL') { 'Red' } elseif ($StatusLabel -eq 'REVIEW') { 'Yellow' } else { 'Green' }
    Write-Host '  RISK SCORE  [' -NoNewline -ForegroundColor Gray
    if ($filled -gt 0) { Write-Host ($blkFull * $filled) -NoNewline -ForegroundColor $barCol }
    if ($empty  -gt 0) { Write-Host ($blkEmpty * $empty) -NoNewline -ForegroundColor DarkGray }
    Write-Host ("]  {0,3} / 100   " -f $RiskScore) -NoNewline -ForegroundColor White
    Write-Host "  $StatusLabel  " -ForegroundColor $BadgeFg -BackgroundColor $BadgeBg
}

function Write-ChecksRanTable {
    $tl = [char]0x250C; $tr = [char]0x2510; $bl = [char]0x2514; $br = [char]0x2518
    $tm = [char]0x252C; $bm = [char]0x2534; $hz = [string]([char]0x2500); $vt = [string]([char]0x2502)
    $dotOn = [char]0x25CF; $dotOff = [char]0x25CB; $xMark = 'X'

    $keys = @($script:CheckStatus.Keys)
    $half = [int][Math]::Ceiling($keys.Count / 2.0)

    Write-Host ('  ' + $tl + ($hz * 36) + $tm + ($hz * 36) + $tr) -ForegroundColor DarkGray
    for ($i = 0; $i -lt $half; $i++) {
        $kL = $keys[$i]
        $sL = $script:CheckStatus[$kL]
        $cL = if ($sL -eq 'Ran') { 'Green' } elseif ($sL -eq 'Failed') { 'Red' } else { 'DarkGray' }
        $iL = if ($sL -eq 'Ran') { $dotOn } elseif ($sL -eq 'Failed') { $xMark } else { $dotOff }

        Write-Host ('  ' + $vt + '  ') -NoNewline -ForegroundColor DarkGray
        Write-Host "$iL " -NoNewline -ForegroundColor $cL
        Write-Host ("{0,-20}" -f $kL) -NoNewline -ForegroundColor ($(if ($sL -eq 'Skipped') { 'DarkGray' } else { 'Gray' }))
        Write-Host ("{0,-10}" -f $sL) -NoNewline -ForegroundColor $cL
        Write-Host ('  ' + $vt + '  ') -NoNewline -ForegroundColor DarkGray

        $j = $i + $half
        if ($j -lt $keys.Count) {
            $kR = $keys[$j]
            $sR = $script:CheckStatus[$kR]
            $cR = if ($sR -eq 'Ran') { 'Green' } elseif ($sR -eq 'Failed') { 'Red' } else { 'DarkGray' }
            $iR = if ($sR -eq 'Ran') { $dotOn } elseif ($sR -eq 'Failed') { $xMark } else { $dotOff }
            Write-Host "$iR " -NoNewline -ForegroundColor $cR
            Write-Host ("{0,-20}" -f $kR) -NoNewline -ForegroundColor ($(if ($sR -eq 'Skipped') { 'DarkGray' } else { 'Gray' }))
            Write-Host ("{0,-10}" -f $sR) -NoNewline -ForegroundColor $cR
            Write-Host ('  ' + $vt) -ForegroundColor DarkGray
        } else {
            Write-Host ((' ' * 34) + $vt) -ForegroundColor DarkGray
        }
    }
    Write-Host ('  ' + $bl + ($hz * 36) + $bm + ($hz * 36) + $br) -ForegroundColor DarkGray
    if ($script:SuppressedCount -gt 0) { Write-Host ("      (" + $script:SuppressedCount + " uncorroborated item(s) suppressed - no emulator/Free Fire connection)") -ForegroundColor DarkGray }
}

$script:ReportGroups = @(
    [pscustomobject]@{ Id='Emu';     Title='1. Emulator & Free Fire';          Cats=@('DllInjection','ProxyDll','MemoryHandle','EmulatorConfig','AndroidAdb','ActiveADB','MobileLink','ConfigIntegrity','Emulator') },
    [pscustomobject]@{ Id='Cheat';   Title='2. Cheats, Stream-Mode & Kernel';  Cats=@('PanelProcess','ImGui','CaptureHidden','Overlay','KernelDriver','TestSigning','ServiceInstall','DnsCache','NetworkBypass') },
    [pscustomobject]@{ Id='Macro';   Title='3. Macros & Input';                Cats=@('KeymapScript','Macro','Interception','InputAutomation','MouseCurve','HidDevices') },
    [pscustomobject]@{ Id='History'; Title='4. Deleted History & Tampering';   Cats=@('BAM','RecycleBin','USN','Prefetch','PcaLog','ShimCache','ForensicTamper','AdsScan','EventLog','ClockTamper','SelfIntegrity','GhostAlert') },
    [pscustomobject]@{ Id='Bg';      Title='5. PC Background Notes';           Cats=@('RemoteControl','DefenderExclusion','DefenderThreat','AllowedAppDll','ChildProcess','UsbDetach','ProcessTrace','NewFiles','Allowlist','Display') }
)

function Get-ReportGroupId([string]$Category) {
    foreach ($g in $script:ReportGroups) {
        if ($g.Cats -contains $Category) { return $g.Id }
    }
    return 'Bg'
}

function Compress-EvidenceItems($Items) {
    $arr = @($Items | Where-Object { $_ })
    if ($arr.Count -le 1) { return $arr }
    $counts = [ordered]@{}
    $sample = @{}
    foreach ($it in $arr) {
        $s = [string]$it
        # Normalize leading timestamp so repeated identical events collapse cleanly to (xN)
        $norm = ($s -replace '^\[[^\]]+\]\s*', '')
        if (-not $counts.Contains($norm)) {
            $counts[$norm] = 1
            $sample[$norm] = $s
        } else {
            $counts[$norm] = $counts[$norm] + 1
        }
    }
    $out = @()
    foreach ($k in $counts.Keys) {
        $c = $counts[$k]
        if ($c -gt 1) { $out += ("$($sample[$k])  (x$c)") } else { $out += $sample[$k] }
    }
    return $out
}

function Write-GroupedFindingsConsole($FindingList, [int]$MaxProofLines = 4) {
    $realAll = @($FindingList | Where-Object { $_.Level -ne 'INFO' })
    $tl = [char]0x250C; $tr = [char]0x2510; $bl = [char]0x2514; $br = [char]0x2518
    $hz = [string]([char]0x2500); $vt = [string]([char]0x2502); $bul = [char]0x25CF

    # Compact 5-section status overview box
    Write-Host ('  ' + $tl + ($hz * 72) + $tr) -ForegroundColor DarkGray
    foreach ($g in $script:ReportGroups) {
        $gHits = @($realAll | Where-Object { (Get-ReportGroupId $_.Category) -eq $g.Id })
        $gHigh = @($gHits | Where-Object { $_.Level -eq 'CRITICAL' }).Count
        $gChk  = @($gHits | Where-Object { $_.Level -ne 'CRITICAL' }).Count
        if ($gHigh -gt 0) {
            $stTxt = "$gHigh HIGH" + $(if ($gChk -gt 0) { ", $gChk CHECK" } else { '' })
            $stCol = 'Red'
        } elseif ($gChk -gt 0) {
            $stTxt = "$gChk CHECK"
            $stCol = 'Yellow'
        } else {
            $stTxt = 'CLEAN'
            $stCol = 'Green'
        }
        $left = ("  $($g.Title)").PadRight(46, '.')
        Write-Host ('  ' + $vt) -NoNewline -ForegroundColor DarkGray
        Write-Host $left -NoNewline -ForegroundColor Gray
        Write-Host ("  $bul " + $stTxt.PadRight(22)) -NoNewline -ForegroundColor $stCol
        Write-Host $vt -ForegroundColor DarkGray
    }
    Write-Host ('  ' + $bl + ($hz * 72) + $br) -ForegroundColor DarkGray

    if ($realAll.Count -eq 0) {
        Write-Host ''
        Write-Badge 'CLEAN' 'All 5 sections are clean - no issues found.'
        return
    }

    foreach ($g in $script:ReportGroups) {
        $gHits = @($realAll | Where-Object { (Get-ReportGroupId $_.Category) -eq $g.Id })
        if ($gHits.Count -eq 0) { continue }
        Write-Host ''
        Write-Host ("  [" + $g.Title.ToUpperInvariant() + "]") -ForegroundColor Cyan
        # Deduplicate repeated identical finding details in same section
        $seenF = [ordered]@{}
        $cntF  = @{}
        foreach ($f in $gHits) {
            $fk = "$($f.Level)|$($f.Category)|$($f.Detail -replace '\(PID \d+\)', '(PID *)')"
            if (-not $seenF.Contains($fk)) { $seenF[$fk] = $f; $cntF[$fk] = 1 }
            else { $cntF[$fk] = $cntF[$fk] + 1 }
        }
        foreach ($fk in $seenF.Keys) {
            $f   = $seenF[$fk]
            $rep = if ($cntF[$fk] -gt 1) { "  (x$($cntF[$fk]))" } else { '' }
            $lbl = if ($checks.Contains($f.Category)) { $checks[$f.Category] } else { $f.Category }
            $tag = if ($f.Level -eq 'CRITICAL') { ' HIGH ' } else { ' CHECK ' }
            $tBg = if ($f.Level -eq 'CRITICAL') { 'Red' } else { 'Yellow' }
            $tFg = if ($f.Level -eq 'CRITICAL') { 'White' } else { 'Black' }
            $mCol = if ($f.Level -eq 'CRITICAL') { 'Red' } else { 'Yellow' }
            Write-Host '  ' -NoNewline
            Write-Host $tag -NoNewline -ForegroundColor $tFg -BackgroundColor $tBg
            Write-Host ("  {0}: {1}{2}" -f $lbl, $f.Detail, $rep) -ForegroundColor $mCol
            $cItems = @(Compress-EvidenceItems $f.Items)
            if ($cItems.Count -gt 0) {
                $showN = [Math]::Min($cItems.Count, $MaxProofLines)
                for ($ci = 0; $ci -lt $showN; $ci++) {
                    Write-Host ("           - $($cItems[$ci])") -ForegroundColor Gray
                }
                if ($cItems.Count -gt $showN) {
                    Write-Host ("           ... +$($cItems.Count - $showN) more item(s) in exported HTML report") -ForegroundColor DarkGray
                }
            }
        }
    }
}

function Write-FindingsList {
    Write-GroupedFindingsConsole $script:Findings 4
}

Show-Header 'PRE-MATCH SCAN RESULT'
Write-RiskMeter $score $status $fg $bg
Write-SystemSecurityStatusBox $script:SecurityPosture
Write-Host ''
Write-FindingsList
Write-Section 'CHECKS RAN SUMMARY'
Write-ChecksRanTable
Write-Host ''

# ---------------------------------------------------------------
# 8. LIVE WATCHDOG FUNCTIONS
# ---------------------------------------------------------------
function Invoke-WatchdogScan {
    $script:TotalWatchdogScans++
    $scanSw = [Diagnostics.Stopwatch]::StartNew()
    $tick = $script:TotalWatchdogScans
    # Tiered scheduling to keep game FPS smooth:
    # Fast (every 5s): Emulator, Display, ADB, MobileLink, Panel/Masquerade procs
    # Medium (every 20s + tick 1): AHK, Memory Handles, DLLs, Overlays, CaptureHidden, ImGui, SelfIntegrity
    # Slow (every 60s + tick 1): Kernel Drivers
    $runMedium = ($tick -eq 1) -or (($tick % 4) -eq 0)
    $runSlow   = ($tick -eq 1) -or (($tick % 12) -eq 0)

    # [FAST - 5s] 1. Multi-Emulator state
    $emus    = @(Get-RunningEmulators)
    $curPids = @($emus | ForEach-Object { $_.Id })
    $emuNow  = ($curPids.Count -gt 0)
    $gone    = @($script:EmuPids | Where-Object { $curPids -notcontains $_ })
    $new     = @($curPids | Where-Object { $script:EmuPids -notcontains $_ })

    if ($script:EmuPids.Count -gt 0 -and $gone.Count -gt 0) {
        $script:EmuInterruptions++
        $what = if ($emuNow) { 'Emulator instance restarted/replaced' } else { 'Emulator CLOSED mid-match' }
        Add-Timeline 'WARNING' 'Emulator' "$what (interruption #$($script:EmuInterruptions), PID(s) gone: $($gone -join ','))"
        Write-Host ''
        Write-Badge 'WARNING' "$what at $(Get-Now)"
    }
    if ($new.Count -gt 0) {
        $names = ($emus | Select-Object -ExpandProperty ProcessName -Unique) -join '/'
        if ($script:EmuEverSeen) { Add-Timeline 'WARNING' 'Emulator' "Emulator ($names) started again (PID(s): $($new -join ','))" }
        else                     { Add-Timeline 'INFO'    'Emulator' "Emulator ($names) detected (PID(s): $($new -join ','))" }
    }
    if ($emuNow) {
        $script:EmuEverSeen   = $true
        $script:ActiveEmuName = ($emus | Select-Object -ExpandProperty ProcessName -Unique) -join '/'
    } else {
        $script:ActiveEmuName = 'None'
    }
    $script:EmuPids  = $curPids
    $script:EmuState = if ($emuNow) { "RUNNING ($($script:ActiveEmuName))" } else { 'NOT RUNNING' }

    # [FAST - 5s] 1b. Monitor switched back to extended mid-match (HARD MODE only)
    if ($script:AllowlistMode) {
        try {
            $dNow = Get-DisplayInfo
            if ($dNow.Desktops -gt 1 -and (-not $alerted.ContainsKey('display:extended'))) {
                $alerted['display:extended'] = $true
                $stub = [pscustomobject]@{ Name = 'Display'; ProcId = 0; Path = $null; Detail = "$($dNow.Desktops) extended displays active mid-match!" }
                Invoke-CheatAlert $stub 'Display switched to EXTENDED mid-match' 'Display'
            }
        } catch { }
    }

    # [FAST - 5s] 2. Active ADB re-enabled mid-match (adb.exe / HD-Adb.exe / ports 5037 & 5555)
    foreach ($adbHit in @(Get-ActiveAdbSuspects)) {
        $key = "adb:$adbHit"
        if ($alerted.ContainsKey($key)) { continue }
        $alerted[$key] = $true
        $stub = [pscustomobject]@{ Name = 'ADB'; ProcId = 0; Path = $null; Detail = $adbHit }
        Invoke-CheatAlert $stub 'ADB process or port became active mid-match' 'ActiveADB'
    }

    # [FAST - 5s] 3. USB ADB phone or LAN remote ADB connection mid-match
    foreach ($mHit in @(Get-MobileLinkSuspects)) {
        $key = "mob:$mHit"
        if ($alerted.ContainsKey($key)) { continue }
        $alerted[$key] = $true
        $stub = [pscustomobject]@{ Name = 'MobileLink'; ProcId = 0; Path = $null; Detail = $mHit }
        Invoke-CheatAlert $stub 'USB ADB phone or LAN remote ADB link detected mid-match' 'MobileLink'
    }

    # [FAST - 5s] 4. Cheat/Panel/Masqueraded process or unsigned user-folder EXE launched mid-match
    foreach ($s in @(Get-SuspiciousPanelProcs)) {
        if ($alerted.ContainsKey($s.Key)) { continue }
        $alerted[$s.Key] = $true
        if ($s.Level -eq 'CRITICAL') {
            Invoke-CheatAlert $s 'Cheat/Panel or masqueraded process detected mid-match' 'PanelProcess'
        } else {
            Add-Timeline 'WARNING' 'PanelProcess' "$($s.Detail)  [mid-match REVIEW]"
            Write-Host ''
            Write-Badge 'WARNING' "Unsigned user-folder EXE launched mid-match (REVIEW): $($s.Detail)"
        }
    }

    # [MEDIUM - 20s] Heavy handle, DLL, window, overlay, ImGui & self-integrity scans
    if ($runMedium) {
        # 5. AutoHotkey launched mid-match
        foreach ($p in @(Get-Process -ErrorAction SilentlyContinue | Where-Object {
            if ($_.ProcessName -like 'AutoHotkey*') { return $true }
            $ap = $null; try { $ap = $_.Path } catch { }
            if ($ap) {
                try {
                    $vi = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($ap)
                    if ($vi.OriginalFilename -match '(?i)AutoHotkey' -or $vi.ProductName -match '(?i)AutoHotkey') { return $true }
                } catch { }
            }
            return $false
        })) {
            $key = $null; try { $key = "ahk:$($p.Id):$($p.StartTime.Ticks)" } catch { continue }
            if ($alerted.ContainsKey($key)) { continue }
            $alerted[$key] = $true
            $path = $null; try { $path = $p.Path } catch { }
            $sgA = if ($path) { try { Get-DllSignature $path } catch { $null } } else { $null }
            if ($sgA -and $sgA.Valid) { Add-Timeline 'INFO' 'Macro' "AutoHotkey (signed) launched mid-match (INFO): $($p.ProcessName) (PID $($p.Id))" }
            elseif ((Get-RelevanceScope $path $p.ProcessName) -ne 'Emulator') { Add-Timeline 'WARNING' 'Macro' "AutoHotkey (unsigned, non-emulator) launched mid-match: $($p.ProcessName) (PID $($p.Id)) $(Hide-User $path)" }
            else { $stub = [pscustomobject]@{ Name = $p.ProcessName; ProcId = $p.Id; Path = $path; Detail = "PID $($p.Id)" }; Invoke-CheatAlert $stub 'AutoHotkey (unsigned, emulator-scoped) launched mid-match' 'Macro' }
        }

        # 6. New memory handles
        foreach ($s in @(Get-HandleSuspects)) {
            if ($alerted.ContainsKey($s.Key)) { continue }
            $alerted[$s.Key] = $true
            Invoke-CheatAlert $s 'Memory access to Emulator detected mid-match' 'MemoryHandle'
        }

        # 7. Injected / proxy DLL modules
        foreach ($s in @(Get-DllSuspects)) {
            if ($alerted.ContainsKey($s.Key)) { continue }
            $alerted[$s.Key] = $true
            $isProxyDll = ([System.IO.Path]::GetFileName([string]$s.Path) -match $GraphicsProxyRegex) -or ($s.Reason -match 'Graphics proxy')
            if ($isProxyDll) { Invoke-CheatAlert $s "Injected / proxy DLL inside Emulator detected mid-match: $($s.Reason)" 'DllInjection' }
            else { Add-Timeline 'WARNING' 'DllInjection' "$($s.Reason) | $($s.Path)  [mid-match REVIEW - Inject alone]" }
        }
        if ($script:DllEnumState -eq 'FAILED') {
            $script:DllFailStreak++
            if ($script:DllFailStreak -eq 3) {
                Add-Timeline 'WARNING' 'DllInjection' 'Emulator module list unreadable for 3 consecutive scans (retrying every cycle)'
            }
        } elseif ($script:DllEnumState -eq 'OK') {
            $script:DllFailStreak = 0
            if ($script:CheckStatus['DllInjection'] -ne 'Ran') {
                Set-CheckStatus 'DllInjection' 'Ran'
            }
        }

        # 8. New overlays
        foreach ($s in @(Get-OverlaySuspects)) {
            if ($alerted.ContainsKey($s.Key)) { continue }
            $alerted[$s.Key] = $true
            if ((Get-RelevanceScope $s.Path $s.Name) -eq 'Emulator') { Invoke-CheatAlert $s 'Unsigned overlay window (emulator-scoped) detected mid-match' 'Overlay' }
            else { Add-Timeline 'WARNING' 'Overlay' "$($s.Detail)  [mid-match REVIEW]" }
        }

        # 9. New capture-hidden / Stream-Mode windows (unsigned -> CRITICAL alert, signed -> REVIEW)
        foreach ($s in @(Get-CaptureHiddenSuspects)) {
            if ($alerted.ContainsKey($s.Key)) { continue }
            $alerted[$s.Key] = $true
            if ($s.Unsigned) {
                Invoke-CheatAlert $s 'Unsigned Stream-Mode / Capture-Hidden window detected mid-match' 'CaptureHidden'
            } else {
                Add-Timeline 'WARNING' 'CaptureHidden' "$($s.Detail)  [mid-match REVIEW]"
                Write-Host ''
                Write-Badge 'WARNING' "Capture-hidden window detected mid-match (REVIEW): $($s.Detail)"
            }
        }

        # 10. New ImGui windows mid-match
        foreach ($s in @(Get-ImGuiSuspects)) {
            if ($alerted.ContainsKey($s.Key)) { continue }
            $alerted[$s.Key] = $true
            if ($s.Unsigned) { Invoke-CheatAlert $s 'ImGui window (unsigned, cheat menu framework) detected mid-match' 'ImGui' }
            else { Add-Timeline 'WARNING' 'ImGui' "$($s.Detail)  [mid-match REVIEW]" }
        }

        # 11. Self-integrity / Debugger attached to scanner or emulator mid-match
        foreach ($s in @(Get-SelfIntegritySuspects)) {
            if ($alerted.ContainsKey($s.Key)) { continue }
            $alerted[$s.Key] = $true
            Invoke-CheatAlert $s 'Anti-tamper / Debugger activity detected mid-match' 'SelfIntegrity'
        }
    }

    # [SLOW - 60s] 12. Newly loaded Kernel Drivers mid-match (BYOVD / Unsigned)
    if ($runSlow) {
        foreach ($s in @(Get-KernelDriverSuspects)) {
            if ($s.Level -eq 'INFO') { continue }
            if ($alerted.ContainsKey($s.Key)) { continue }
            $alerted[$s.Key] = $true
            Invoke-CheatAlert $s "Suspicious kernel driver loaded mid-match: $($s.Reason)" 'KernelDriver'
        }
    }

    # Performance profiling & mid-scan freeze/stall detection
    $scanSw.Stop()
    $ms = $scanSw.Elapsed.TotalMilliseconds
    $script:ScanTotalMs += $ms
    if ($ms -gt $script:ScanMaxMs) { $script:ScanMaxMs = $ms }
    if ($scanSw.Elapsed.TotalSeconds -gt $StallThresholdSec) {
        $script:StallEvents++
        $script:StallSeconds += $scanSw.Elapsed.TotalSeconds
        Add-Timeline 'WARNING' 'Integrity' ("Watchdog scan stalled for {0:N0} seconds during scan #$tick (PC load, sleep, or possible pause - REVIEW)" -f $scanSw.Elapsed.TotalSeconds)
        $script:AlertCount++
    }
}

function Clear-StatusLine {
    $width = 100; try { $width = $Host.UI.RawUI.WindowSize.Width } catch { }
    Write-Host ("`r" + (' ' * ($width - 1)) + "`r") -NoNewline
}

function Update-StatusLine([int]$SecondsToScan) {
    $dot   = [char]0x00B7
    $bul   = [char]0x25CF
    $clock = (Get-Date).ToString('hh:mm:ss tt')
    $emuLbl = if ($script:ActiveEmuName -and $script:ActiveEmuName -ne 'None') { $script:ActiveEmuName } else { 'Waiting Emulator' }
    $text  = " $bul LIVE $dot $clock $dot $emuLbl $dot #$sessionCode $dot Scans: $($script:TotalWatchdogScans) $dot Alerts: $($script:AlertCount) $dot Q = End"
    $width = 100; try { $width = $Host.UI.RawUI.WindowSize.Width } catch { }
    if ($text.Length -gt ($width - 1)) { $text = $text.Substring(0, $width - 1) }
    $color = if ($script:AlertCount -gt 0) { 'Red' } else { 'Green' }
    Write-Host ("`r" + $text.PadRight($width - 1)) -NoNewline -ForegroundColor $color
}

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

function Invoke-PostMatchRecheck {
    Write-Host ("  " + [char]0x2022 + " Running post-match forensic re-check...") -ForegroundColor Gray
    # Check bluestacks.conf SHA-256 hash against match start
    try {
        $postBsHashes = Get-BlueStacksConfigHashes
        foreach ($f in $script:PreBsHashes.Keys) {
            if ($postBsHashes.ContainsKey($f) -and $postBsHashes[$f] -ne $script:PreBsHashes[$f]) {
                Add-Timeline 'CRITICAL' 'ConfigIntegrity' "bluestacks.conf root/adb setting CHANGED during the match! ($f)"
            }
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
    # Sticky Ghost Alert verification: check if any mid-match CRITICAL process/file was closed or deleted before match end
    if ($script:MidMatchAlerts -and $script:MidMatchAlerts.Count -gt 0) {
        $ghostSeen = @{}
        foreach ($a in $script:MidMatchAlerts) {
            if ($a.ProcId -le 0 -and -not $a.Path) { continue }
            $gKey = "$($a.Name)|$($a.ProcId)|$($a.Path)".ToLowerInvariant()
            if ($ghostSeen.ContainsKey($gKey)) { continue }
            $ghostSeen[$gKey] = $true
            $procGone = ($a.ProcId -gt 0) -and (-not (Get-Process -Id $a.ProcId -ErrorAction SilentlyContinue))
            $fileGone = ($a.Path) -and (-not (Test-Path -LiteralPath $a.Path))
            $pShown = if ($a.Path) { Hide-User $a.Path } else { '(no path)' }
            if ($procGone -and $fileGone) {
                Add-Timeline 'CRITICAL' 'GhostAlert' "[CLOSED & DELETED after detection at $($a.DetectedAt)] $($a.Name) (PID $($a.ProcId)) was closed and its file was DELETED before match end: $pShown"
            } elseif ($fileGone) {
                Add-Timeline 'CRITICAL' 'GhostAlert' "[FILE DELETED after detection at $($a.DetectedAt)] $($a.Name) file was DELETED before match end: $pShown"
            } elseif ($procGone) {
                Add-Timeline 'CRITICAL' 'GhostAlert' "[CLOSED / HIDDEN after detection at $($a.DetectedAt)] $($a.Name) (PID $($a.ProcId)) was closed/hidden before match end: $pShown"
            }
        }
    }
}

function ConvertTo-HtmlSafe([string]$Text) {
    if ($null -eq $Text) { return '' }
    return ($Text.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;').Replace('"', '&quot;'))
}

function Get-ReportSeal($Integrity) {
    try {
        $preFlagged = @($script:PreMatchFlagged)
        $alerts = @($script:TimelineLog |
            Where-Object { $_.Level -ne 'INFO' -and $_.Category -ne 'Integrity' -and $_.Category -ne 'PreMatch' -and $_.Category -ne 'GhostAlert' } |
            Sort-Object Time)
        $sb = New-Object System.Text.StringBuilder
        $verTag = "UN$($script:Version -replace '\.','')"
        [void]$sb.Append("$verTag|$sessionCode|$($script:MatchStartTime.ToString('o'))|$($script:MatchEndTime.ToString('o'))|$score|$status|$($Integrity.Suspicious)|$($script:TotalWatchdogScans)|")
        foreach ($f in $preFlagged) {
            [void]$sb.Append("$($f.Level)|$($f.Category)|$($f.Detail)|$($f.Points)|$((@($f.Items) -join ';'));")
        }
        foreach ($e in $alerts) {
            [void]$sb.Append("$($e.Time.ToString('HH:mm:ss'))|$($e.Level)|$($e.Category)|$($e.Message);")
        }
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($sb.ToString())
        $sha = [System.Security.Cryptography.SHA256]::Create()
        $hex = ([BitConverter]::ToString($sha.ComputeHash($bytes))).Replace('-', '')
        $sha.Dispose()
        return ($hex.Substring(0, 4) + '-' + $hex.Substring(4, 4))
    } catch {
        return '0000-0000'
    }
}

function Export-HtmlReport($Integrity, [string]$Seal) {
    $preFlagged = @($script:PreMatchFlagged)
    $preCrit    = @($preFlagged | Where-Object { $_.Level -eq 'CRITICAL' }).Count
    $preWarn    = @($preFlagged | Where-Object { $_.Level -eq 'WARNING'  }).Count
    $alerts     = @($script:TimelineLog |
        Where-Object { $_.Level -ne 'INFO' -and $_.Category -ne 'Integrity' -and $_.Category -ne 'PreMatch' -and $_.Category -ne 'GhostAlert' } |
        Sort-Object Time)
    $nCrit      = @($alerts | Where-Object { $_.Level -eq 'CRITICAL' }).Count
    $nWarn      = @($alerts | Where-Object { $_.Level -eq 'WARNING'  }).Count
    $totalHigh  = $preCrit + $nCrit
    $totalCheck = $preWarn + $nWarn
    $anyFailed  = (@($script:CheckStatus.Values | Where-Object { $_ -eq 'Failed' }).Count -gt 0)
    $avgMs      = if ($script:TotalWatchdogScans -gt 0) { [int]($script:ScanTotalMs / $script:TotalWatchdogScans) } else { 0 }
    $durStr     = Format-Span ($script:MatchEndTime - $script:MatchStartTime)

    $scriptSha = 'In-Memory (irm | iex)'
    if ($PSCommandPath -and (Test-Path -LiteralPath $PSCommandPath)) {
        try { $scriptSha = (Get-FileHash -LiteralPath $PSCommandPath -Algorithm SHA256 -ErrorAction Stop).Hash } catch { }
    }
    $osInfo = 'Unknown'
    try {
        $osObj = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        $osInfo = "$($osObj.Caption) (Build $($osObj.BuildNumber))"
    } catch { }

    if ($totalHigh -gt 0) {
        $vClass = 'fail'; $vBadge = 'HIGH RISK'; $vPill = 'pill-crit'
        $vMsg = 'High-priority emulator/cheat flag - Moderator verification required.'
    } elseif ($totalCheck -gt 0 -or $Integrity.Suspicious -or $script:EmuInterruptions -gt 0 -or $anyFailed) {
        $vClass = 'warn'; $vBadge = 'CHECK NEEDED'; $vPill = 'pill-warn'
        $vMsg = 'Normal PC apps can trigger this - Moderator will verify (not a cheat verdict).'
    } else {
        $vClass = 'pass'; $vBadge = 'PASS - CLEAN'; $vPill = 'pill-pass'
        $vMsg = 'All 5 sections clean - no issues detected.'
    }

    $ranCnt  = @($script:CheckStatus.Values | Where-Object { $_ -eq 'Ran' }).Count
    $skipCnt = @($script:CheckStatus.Values | Where-Object { $_ -eq 'Skipped' }).Count
    $failCnt = @($script:CheckStatus.Values | Where-Object { $_ -eq 'Failed' }).Count

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">')
    [void]$sb.AppendLine("<title>UNKNOWN FAMILY Audit Report #$sessionCode</title>")
    [void]$sb.AppendLine('<style>')
    [void]$sb.AppendLine(':root{--bg:#090d16;--card:#111827;--card2:#162033;--line:#1f2937;--txt:#e5e7eb;--muted:#94a3b8;--red:#ef4444;--amber:#f59e0b;--green:#22c55e;--cyan:#38bdf8}')
    [void]$sb.AppendLine('*{box-sizing:border-box}body{margin:0;padding:24px 16px;background:var(--bg);color:var(--txt);font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,Helvetica,Arial,sans-serif;font-size:14px;line-height:1.55}')
    [void]$sb.AppendLine('.wrap{max-width:980px;margin:0 auto}.mono{font-family:Consolas,Menlo,Monaco,monospace;font-size:12px}')
    [void]$sb.AppendLine('.hdr{background:linear-gradient(135deg,#0f172a,#172036);border:1px solid #263248;border-radius:12px;padding:20px 24px;margin-bottom:16px}')
    [void]$sb.AppendLine('.hdr-top{display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:12px}')
    [void]$sb.AppendLine('.brand{font-size:20px;font-weight:800;letter-spacing:2.5px;color:#fff}.sub{color:var(--muted);font-size:12px;margin-top:2px}')
    [void]$sb.AppendLine('.seal-chip{background:#0b1324;border:1px solid #1e3a5f;color:var(--cyan);padding:6px 12px;border-radius:8px;font-weight:700}')
    [void]$sb.AppendLine('.notice{color:var(--muted);font-size:12px;margin-top:12px;padding-top:10px;border-top:1px solid #1e293b}')
    [void]$sb.AppendLine('.verdict{padding:14px 18px;border-radius:12px;margin-bottom:16px;display:flex;align-items:center;gap:14px;flex-wrap:wrap;border:1.5px solid}')
    [void]$sb.AppendLine('.verdict.fail{border-color:rgba(239,68,68,.55);background:rgba(239,68,68,.10)}.verdict.warn{border-color:rgba(245,158,11,.55);background:rgba(245,158,11,.10)}.verdict.pass{border-color:rgba(34,197,94,.55);background:rgba(34,197,94,.10)}')
    [void]$sb.AppendLine('.pill{padding:4px 10px;border-radius:999px;font-weight:700;font-size:11px;letter-spacing:.4px;display:inline-block;text-transform:uppercase}')
    [void]$sb.AppendLine('.pill-crit{background:var(--red);color:#fff}.pill-warn{background:var(--amber);color:#0f172a}.pill-pass{background:var(--green);color:#052e16}.pill-muted{background:#334155;color:#e2e8f0}')
    [void]$sb.AppendLine('.kpis{display:grid;grid-template-columns:repeat(4,1fr);gap:12px;margin-bottom:16px}@media(max-width:720px){.kpis{grid-template-columns:repeat(2,1fr)}}')
    [void]$sb.AppendLine('.kpi{background:var(--card);border:1px solid var(--line);border-radius:10px;padding:12px 14px}.kpi-l{color:var(--muted);font-size:11px;text-transform:uppercase;letter-spacing:.6px}.kpi-v{font-size:20px;font-weight:800;margin-top:4px;color:#fff}')
    [void]$sb.AppendLine('.overview{display:grid;grid-template-columns:repeat(5,1fr);gap:8px;margin-bottom:16px}@media(max-width:780px){.overview{grid-template-columns:repeat(2,1fr)}}')
    [void]$sb.AppendLine('.ov-card{background:var(--card);border:1px solid var(--line);border-radius:10px;padding:10px 12px;display:flex;flex-direction:column;gap:6px}.ov-t{font-size:12px;font-weight:600;color:#cbd5e1}')
    [void]$sb.AppendLine('.sec{background:var(--card);border:1px solid var(--line);border-radius:12px;padding:16px 20px;margin-bottom:14px}')
    [void]$sb.AppendLine('.sec-hdr{display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap;margin-bottom:10px}.sec-title{font-size:14px;font-weight:700;color:#fff}')
    [void]$sb.AppendLine('.clean-row{color:#86efac;font-size:13px;padding:6px 10px;background:rgba(34,197,94,.07);border-radius:8px;border:1px solid rgba(34,197,94,.2)}')
    [void]$sb.AppendLine('.item{background:var(--card2);border:1px solid #24324a;border-left:4px solid #64748b;border-radius:8px;padding:11px 14px;margin-bottom:10px}')
    [void]$sb.AppendLine('.item.CRITICAL{border-left-color:var(--red)}.item.WARNING{border-left-color:var(--amber)}')
    [void]$sb.AppendLine('.item-head{display:flex;align-items:center;gap:8px;flex-wrap:wrap;font-weight:600;font-size:13px}')
    [void]$sb.AppendLine('details{margin-top:8px}summary{cursor:pointer;color:var(--cyan);font-size:12px;font-weight:600;user-select:none}summary:hover{text-decoration:underline}')
    [void]$sb.AppendLine('.proof{margin:8px 0 0 0;padding:8px 10px 8px 24px;background:#0b1220;border:1px solid #1e293b;border-radius:6px;color:#cbd5e1;word-break:break-all}.proof li{margin:3px 0}')
    [void]$sb.AppendLine('.kv{display:grid;grid-template-columns:150px 1fr;gap:6px 14px;font-size:12.5px}.k{color:var(--muted)}.v{color:#f8fafc;word-break:break-all}')
    [void]$sb.AppendLine('table{width:100%;border-collapse:collapse;font-size:12.5px;margin-top:8px}th,td{text-align:left;padding:7px 10px;border-bottom:1px solid #1e293b}th{color:var(--muted);font-weight:600;font-size:11px;text-transform:uppercase}')
    [void]$sb.AppendLine('.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(205px,1fr));gap:6px 14px;margin-top:10px}')
    [void]$sb.AppendLine('.chk{display:flex;justify-content:space-between;padding:4px 8px;background:#0b1220;border-radius:6px;font-size:12px}.st-Ran{color:#4ade80}.st-Skipped{color:#64748b}.st-Failed{color:#f87171;font-weight:700}')
    [void]$sb.AppendLine('</style></head><body><div class="wrap">')

    # Header
    [void]$sb.AppendLine('<div class="hdr"><div class="hdr-top"><div>')
    [void]$sb.AppendLine("<div class=`"brand`">UNKNOWN FAMILY &middot; ANTI-CHEAT v$($script:Version)</div>")
    [void]$sb.AppendLine('<div class="sub">100% Offline &middot; Read-Only Post-Match Audit Dashboard</div></div>')
    [void]$sb.AppendLine("<div class=`"seal-chip mono`">Session #$sessionCode &middot; Seal #$Seal</div></div>")
    [void]$sb.AppendLine('<div class="notice">Trying to keep the Bangladesh Free Fire Community clean and fair. A flag alone does NOT prove cheating, and a clean scan does NOT guarantee fair play. Final decisions always rest with the Moderator.</div></div>')

    # Verdict Banner
    [void]$sb.AppendLine("<div class=`"verdict $vClass`"><span class=`"pill $vPill`">$vBadge</span><span style=`"font-weight:600`">$vMsg</span><span style=`"margin-left:auto;font-weight:700`">Score $score / 100 &middot; $status</span></div>")
    if ($script:SuppressedCount -gt 0) { [void]$sb.AppendLine("<div style=`"margin:-8px 0 16px;color:#94a3b8;font-size:12px`">+$($script:SuppressedCount) uncorroborated item(s) suppressed (no emulator/Free Fire connection) - hidden from verdict, not a clean bill of health.</div>") }

    # Top 4 KPI Cards
    $hCol = if ($totalHigh -gt 0) { '#f87171' } else { '#4ade80' }
    $cCol = if ($totalCheck -gt 0) { '#fbbf24' } else { '#4ade80' }
    [void]$sb.AppendLine('<div class="kpis">')
    [void]$sb.AppendLine("<div class=`"kpi`"><div class=`"kpi-l`">High Alerts</div><div class=`"kpi-v`" style=`"color:$hCol`">$totalHigh</div></div>")
    [void]$sb.AppendLine("<div class=`"kpi`"><div class=`"kpi-l`">Items to Check</div><div class=`"kpi-v`" style=`"color:$cCol`">$totalCheck</div></div>")
    [void]$sb.AppendLine("<div class=`"kpi`"><div class=`"kpi-l`">Match Duration</div><div class=`"kpi-v`">$durStr</div></div>")
    [void]$sb.AppendLine("<div class=`"kpi`"><div class=`"kpi-l`">Watchdog Scans</div><div class=`"kpi-v`">$($script:TotalWatchdogScans) <span style=`"font-size:12px;color:#94a3b8;font-weight:500`">($avgMs ms avg)</span></div></div>")
    [void]$sb.AppendLine('</div>')

    # System Security Status (BIOS / Kernel / Windows Security)
    if ($script:SecurityPosture -and $script:SecurityPosture.Count -gt 0) {
        [void]$sb.AppendLine('<div class="sec"><div class="sec-hdr"><div class="sec-title">System Security Status (BIOS / Kernel / Windows Security)</div></div><div class="overview" style="margin:0">')
        foreach ($r in $script:SecurityPosture) {
            $spCls = if ($r.State -eq 'OK') { 'pill-pass' } elseif ($r.State -eq 'CRIT') { 'pill-crit' } else { 'pill-warn' }
            [void]$sb.AppendLine("<div class=`"ov-card`"><div class=`"ov-t`">$(ConvertTo-HtmlSafe $r.Label)</div><div><span class=`"pill $spCls`">$(ConvertTo-HtmlSafe $r.Value)</span></div></div>")
        }
        [void]$sb.AppendLine('</div></div>')
    }

    # 5-Section Quick Overview Bar
    [void]$sb.AppendLine('<div class="overview">')
    foreach ($g in $script:ReportGroups) {
        $gHits = @($preFlagged | Where-Object { (Get-ReportGroupId $_.Category) -eq $g.Id })
        $gHigh = @($gHits | Where-Object { $_.Level -eq 'CRITICAL' }).Count
        $gChk  = @($gHits | Where-Object { $_.Level -ne 'CRITICAL' }).Count
        if ($gHigh -gt 0) { $bp = "<span class=`"pill pill-crit`">$gHigh HIGH</span>" }
        elseif ($gChk -gt 0) { $bp = "<span class=`"pill pill-warn`">$gChk CHECK</span>" }
        else { $bp = '<span class="pill pill-pass">CLEAN</span>' }
        [void]$sb.AppendLine("<div class=`"ov-card`"><div class=`"ov-t`">$(ConvertTo-HtmlSafe $g.Title)</div><div>$bp</div></div>")
    }
    [void]$sb.AppendLine('</div>')

    # 5 Organized Sections
    foreach ($g in $script:ReportGroups) {
        $gHits = @($preFlagged | Where-Object { (Get-ReportGroupId $_.Category) -eq $g.Id })
        $gHigh = @($gHits | Where-Object { $_.Level -eq 'CRITICAL' }).Count
        $gChk  = @($gHits | Where-Object { $_.Level -ne 'CRITICAL' }).Count
        $sPill = if ($gHigh -gt 0) { "<span class=`"pill pill-crit`">$gHigh HIGH</span>" } elseif ($gChk -gt 0) { "<span class=`"pill pill-warn`">$gChk CHECK</span>" } else { '<span class="pill pill-pass">CLEAN</span>' }
        [void]$sb.AppendLine("<div class=`"sec`"><div class=`"sec-hdr`"><div class=`"sec-title`">$(ConvertTo-HtmlSafe $g.Title)</div>$sPill</div>")
        if ($gHits.Count -eq 0) {
            [void]$sb.AppendLine('<div class="clean-row">No issues detected in this section.</div>')
        } else {
            # Deduplicate identical findings inside section
            $seenF = [ordered]@{}
            $cntF  = @{}
            foreach ($f in $gHits) {
                $fk = "$($f.Level)|$($f.Category)|$($f.Detail -replace '\(PID \d+\)', '(PID *)')"
                if (-not $seenF.Contains($fk)) { $seenF[$fk] = $f; $cntF[$fk] = 1 }
                else { $cntF[$fk] = $cntF[$fk] + 1 }
            }
            foreach ($fk in $seenF.Keys) {
                $f   = $seenF[$fk]
                $rep = if ($cntF[$fk] -gt 1) { " (x$($cntF[$fk]))" } else { '' }
                $lbl = if ($checks.Contains($f.Category)) { $checks[$f.Category] } else { $f.Category }
                $pCls = if ($f.Level -eq 'CRITICAL') { 'pill-crit' } else { 'pill-warn' }
                $pTag = if ($f.Level -eq 'CRITICAL') { 'HIGH' } else { 'CHECK' }
                $headTxt = ConvertTo-HtmlSafe ("{0}: {1}{2}" -f $lbl, $f.Detail, $rep)
                [void]$sb.AppendLine("<div class=`"item $($f.Level)`"><div class=`"item-head`"><span class=`"pill $pCls`">$pTag</span><span>$headTxt</span></div>")
                if ($f.Level -eq 'WARNING') {
                    $fairHint = switch ($f.Category) {
                        'KeymapScript'   { 'Usually fair if BlueStacks/MSI Controls Editor shows only normal sit-up/gloo/emote binds with no auto-aim or loop macro.' }
                        'PanelProcess'   { 'Usually fair if this is a normal portable utility, FPS booster, or developer tool unrelated to the emulator.' }
                        'RemoteControl'  { 'Usually fair if only a background service is running - confirm no active remote session during the match.' }
                        'ForensicTamper' { 'SysMain/Prefetch may be off on stripped Windows builds (AtlasOS/ReviOS), but Read-Only .pf files or USN deletion events require review.' }
                        'AdsScan'        { 'Verify whether this hidden NTFS stream belongs to a browser/sync tool or a concealed executable/DLL.' }
                        'ProxyDll'       { 'Check the DeepInspect verdict above: Graphics/Optimizer DLLs are still non-standard in emulator folders and need Moderator approval.' }
                        'Macro'          { 'Usually fair if gaming-mouse software only remaps standard keys without recoil/rapid-fire scripts.' }
                        default          { '' }
                    }
                    if ($fairHint) {
                        [void]$sb.AppendLine("<div style=`"margin-top:5px;color:#94a3b8;font-size:12px`">Moderator context: $(ConvertTo-HtmlSafe $fairHint)</div>")
                    }
                }
                $cItems = @(Compress-EvidenceItems $f.Items)
                if ($cItems.Count -gt 0) {
                    $openAttr = if ($f.Level -eq 'CRITICAL' -and $cItems.Count -le 6) { ' open' } else { '' }
                    [void]$sb.AppendLine("<details$openAttr><summary>View exact evidence ($($cItems.Count) item(s))</summary><ul class=`"proof mono`">")
                    $htmlItems = @($cItems | Select-Object -First 4)
                    foreach ($it in $htmlItems) { [void]$sb.AppendLine('<li>' + (ConvertTo-HtmlSafe ([string]$it)) + '</li>') }
                    if ($cItems.Count -gt 4) { [void]$sb.AppendLine("<li>... +$($cItems.Count - 4) more item(s) suppressed for brevity</li>") }
                    [void]$sb.AppendLine('</ul></details>')
                }
                [void]$sb.AppendLine('</div>')
            }
        }
        [void]$sb.AppendLine('</div>')
    }

    # Mid-Match Timeline & Scan Continuity (only shown if events exist)
    if ($Integrity.Suspicious -or $alerts.Count -gt 0) {
        [void]$sb.AppendLine('<div class="sec"><div class="sec-hdr"><div class="sec-title">Mid-Match Events &amp; Scan Continuity</div></div>')
        if ($Integrity.Suspicious) {
            [void]$sb.AppendLine('<div class="item WARNING"><div class="item-head"><span class="pill pill-warn">CHECK</span><span>SCAN INTERRUPTION - REVIEW (PC sleep, high load, or pause)</span></div><ul class="proof mono">')
            foreach ($r in @($Integrity.Reasons)) { [void]$sb.AppendLine('<li>' + (ConvertTo-HtmlSafe ([string]$r)) + '</li>') }
            [void]$sb.AppendLine('</ul></div>')
        }
        if ($alerts.Count -gt 0) {
            [void]$sb.AppendLine('<table><thead><tr><th>Time</th><th>Level</th><th>Category</th><th>Details</th></tr></thead><tbody>')
            foreach ($e in $alerts) {
                $tStr = $e.Time.ToString('hh:mm:ss tt')
                $pCls = if ($e.Level -eq 'CRITICAL') { 'pill-crit' } else { 'pill-warn' }
                $pTag = if ($e.Level -eq 'CRITICAL') { 'HIGH' } else { 'CHECK' }
                [void]$sb.AppendLine("<tr><td class=`"mono`" style=`"white-space:nowrap`">$tStr</td><td><span class=`"pill $pCls`">$pTag</span></td><td>$(ConvertTo-HtmlSafe $e.Category)</td><td class=`"mono`" style=`"word-break:break-all`">$(ConvertTo-HtmlSafe $e.Message)</td></tr>")
            }
            [void]$sb.AppendLine('</tbody></table>')
        }
        [void]$sb.AppendLine('</div>')
    }

    # Session Metadata & Collapsible Checks Summary
    [void]$sb.AppendLine('<div class="sec"><div class="sec-hdr"><div class="sec-title">Session Verification &amp; Audit Metadata</div></div><div class="kv">')
    [void]$sb.AppendLine("<div class=`"k`">Session Code</div><div class=`"v mono`">#$sessionCode</div>")
    [void]$sb.AppendLine("<div class=`"k`">Report Seal</div><div class=`"v mono`" style=`"color:#38bdf8;font-weight:700`">#$Seal (SHA-256)</div>")
    [void]$sb.AppendLine("<div class=`"k`">Script Version</div><div class=`"v mono`">v$($script:Version)</div>")
    [void]$sb.AppendLine("<div class=`"k`">Script SHA-256</div><div class=`"v mono`">$(ConvertTo-HtmlSafe $scriptSha)</div>")
    [void]$sb.AppendLine("<div class=`"k`">Windows Build</div><div class=`"v`">$(ConvertTo-HtmlSafe $osInfo)</div>")
    [void]$sb.AppendLine("<div class=`"k`">Match Window</div><div class=`"v mono`">$($script:MatchStartTime.ToString('yyyy-MM-dd hh:mm:ss tt')) -> $($script:MatchEndTime.ToString('yyyy-MM-dd hh:mm:ss tt')) ($durStr)</div>")
    [void]$sb.AppendLine("<div class=`"k`">Watchdog Perf</div><div class=`"v mono`">$($script:TotalWatchdogScans) scans | avg $avgMs ms | max $([int]$script:ScanMaxMs) ms | FSW overflows: $($script:FswOverflows) | Suppressed (uncorroborated): $($script:SuppressedCount)</div>")
    [void]$sb.AppendLine('</div>')
    [void]$sb.AppendLine("<details style=`"margin-top:12px`"><summary>Checks Ran Summary ($ranCnt Ran &middot; $skipCnt Skipped &middot; $failCnt Failed)</summary><div class=`"grid mono`">")
    foreach ($k in $script:CheckStatus.Keys) {
        $st = [string]$script:CheckStatus[$k]
        [void]$sb.AppendLine("<div class=`"chk`"><span>$(ConvertTo-HtmlSafe $k)</span><span class=`"st-$st`">$st</span></div>")
    }
    [void]$sb.AppendLine('</div></details></div>')

    if ($script:CheckErrors.Count -gt 0) {
        [void]$sb.AppendLine('<div class="sec"><div class="sec-hdr"><div class="sec-title">Check Execution Notes</div></div><ul class="proof mono">')
        foreach ($ce in $script:CheckErrors) { [void]$sb.AppendLine('<li>' + (ConvertTo-HtmlSafe "$($ce.Check): $($ce.Error)") + '</li>') }
        [void]$sb.AppendLine('</ul></div>')
    }

    [void]$sb.AppendLine('</div></body></html>')

    $outDir = ''
    try { $outDir = [Environment]::GetFolderPath('Desktop') } catch { }
    if (-not $outDir -or -not (Test-Path -LiteralPath $outDir)) { $outDir = $env:TEMP }
    $fileName = "UN_Report_{0}_{1}.html" -f $sessionCode, (Get-Date -Format 'yyyyMMdd_HHmmss')
    $outPath  = Join-Path $outDir $fileName
    try {
        [System.IO.File]::WriteAllText($outPath, $sb.ToString(), [System.Text.Encoding]::UTF8)
        return $outPath
    } catch {
        $fallback = Join-Path $env:TEMP $fileName
        [System.IO.File]::WriteAllText($fallback, $sb.ToString(), [System.Text.Encoding]::UTF8)
        return $fallback
    }
}

function Show-PostMatchReport($Integrity, [string]$Seal) {
    Show-Header 'POST-MATCH AUDIT REPORT'
    Write-Section '1. SESSION VERIFICATION'
    Write-Host ("  Session code : #$sessionCode   (must match the pre-match scan)") -ForegroundColor White
    Write-Host ("  Report seal  : #$Seal   (matches exported HTML report)") -ForegroundColor Cyan
    Write-Host ("  Match start  : " + $script:MatchStartTime.ToString('yyyy-MM-dd hh:mm:ss tt')) -ForegroundColor White
    Write-Host ("  Match end    : " + $script:MatchEndTime.ToString('yyyy-MM-dd hh:mm:ss tt')) -ForegroundColor White
    Write-Host ("  Duration     : " + (Format-Span ($script:MatchEndTime - $script:MatchStartTime)) + "  (hh:mm:ss)") -ForegroundColor Yellow
    $avgMs = if ($script:TotalWatchdogScans -gt 0) { [int]($script:ScanTotalMs / $script:TotalWatchdogScans) } else { 0 }
    Write-Host ("  Watchdog perf: {0} scans | avg {1} ms | max {2} ms | FSW overflows: {3}" -f $script:TotalWatchdogScans, $avgMs, [int]$script:ScanMaxMs, $script:FswOverflows) -ForegroundColor Gray

    $preFlagged = @($script:PreMatchFlagged)
    $preCrit    = @($preFlagged | Where-Object { $_.Level -eq 'CRITICAL' }).Count
    $preWarn    = @($preFlagged | Where-Object { $_.Level -eq 'WARNING'  }).Count

    Write-Section '2. ORGANIZED AUDIT SUMMARY (5 SECTIONS)'
    Write-GroupedFindingsConsole $preFlagged 5
    if ($script:SuppressedCount -gt 0) { Write-Host ("  (+" + $script:SuppressedCount + " uncorroborated item(s) suppressed - no emulator/Free Fire connection, not shown)" ) -ForegroundColor DarkGray }

    $alerts = @($script:TimelineLog |
        Where-Object { $_.Level -ne 'INFO' -and $_.Category -ne 'Integrity' -and $_.Category -ne 'PreMatch' -and $_.Category -ne 'GhostAlert' } |
        Sort-Object Time)
    $nCrit = @($alerts | Where-Object { $_.Level -eq 'CRITICAL' }).Count
    $nWarn = @($alerts | Where-Object { $_.Level -eq 'WARNING'  }).Count

    if ($Integrity.Suspicious) {
        Write-Section '3. SCAN CONTINUITY'
        Write-Badge 'WARNING' 'SCAN INTERRUPTION - REVIEW (PC sleep, high load, or pause)' $Integrity.Reasons
    }

    if ($alerts.Count -gt 0) {
        Write-Section '4. CHRONOLOGICAL ALERTS (DURING / AFTER THE MATCH)'
        $shownAlerts = @($alerts | Select-Object -First 25)
        foreach ($e in $shownAlerts) { Write-TimelineLine $e }
        if ($alerts.Count -gt 25) { Write-Host "      ... +$($alerts.Count - 25) more event(s) in exported HTML report" -ForegroundColor DarkGray }
    }

    if ($script:CheckErrors.Count -gt 0) {
        $ceList = @($script:CheckErrors | ForEach-Object { "$($_.Check): $($_.Error)" } | Select-Object -First 8)
        Write-Badge 'WARNING' "Check execution errors / access denied: $($script:CheckErrors.Count)" $ceList
    }
    Write-Section '5. CHECKS RAN SUMMARY'
    Write-ChecksRanTable
    Write-Host ''
    $anyFailed = (@($script:CheckStatus.Values | Where-Object { $_ -eq 'Failed' }).Count -gt 0)
    $dTL = [char]0x2554; $dTR = [char]0x2557; $dBL = [char]0x255A; $dBR = [char]0x255D
    $dHZ = [string]([char]0x2550); $dVT = [string]([char]0x2551); $bul = [char]0x25CF
    if ($nCrit -gt 0 -or $preCrit -gt 0) {
        $vCol = 'Red'; $vBadge = 'FAIL - RED'; $vBg = 'Red'; $vFg = 'White'
        $vMsg = 'High-priority emulator/cheat flag - Moderator verification required.'
    } elseif ($nWarn -gt 0 -or $preWarn -gt 0 -or $Integrity.Suspicious -or $script:EmuInterruptions -gt 0 -or $anyFailed) {
        $vCol = 'Yellow'; $vBadge = 'REVIEW - YELLOW'; $vBg = 'Yellow'; $vFg = 'Black'
        $vMsg = 'Normal PC apps can trigger this - Moderator will verify (not a cheat verdict).'
    } else {
        $vCol = 'Green'; $vBadge = 'PASS - GREEN'; $vBg = 'Green'; $vFg = 'Black'
        $vMsg = 'No issues found by the checks that ran.'
    }
    Write-Host ('  ' + $dTL + ($dHZ * 74) + $dTR) -ForegroundColor $vCol
    Write-Host ('  ' + $dVT + '  ') -NoNewline -ForegroundColor $vCol
    Write-Host " $bul $vBadge " -NoNewline -ForegroundColor $vFg -BackgroundColor $vBg
    Write-Host ('  ' + $vMsg).PadRight([Math]::Max(1, (74 - 6 - $vBadge.Length))) -NoNewline -ForegroundColor White
    Write-Host $dVT -ForegroundColor $vCol
    Write-Host ('  ' + $dBL + ($dHZ * 74) + $dBR) -ForegroundColor $vCol
    Write-Host ''
}

# ---------------------------------------------------------------
# 9. START THE MATCH WATCHDOG AUTOMATICALLY
# ---------------------------------------------------------------
$alerted = @{}
foreach ($s in ($preHandles + $preOverlays + $preDll + $preDrivers + $preCapHide)) { if ($s -and $s.Key) { $alerted[$s.Key] = $true } }
foreach ($p in $ahk) { try { $alerted["ahk:$($p.Id):$($p.StartTime.Ticks)"] = $true } catch { } }
foreach ($adbHit in $preAdb) { if ($adbHit) { $alerted["adb:$adbHit"] = $true } }
foreach ($s in ($preImGui + $preSelfInt + $prePanels)) { if ($s -and $s.Key) { $alerted[$s.Key] = $true } }
foreach ($mHit in $preMobileLink) { if ($mHit) { $alerted["mob:$mHit"] = $true } }

$initEmus           = @(Get-RunningEmulators)
$script:EmuPids     = @($initEmus | ForEach-Object { $_.Id })
$script:EmuEverSeen = ($script:EmuPids.Count -gt 0)
if ($script:EmuEverSeen) {
    $script:ActiveEmuName = ($initEmus | Select-Object -ExpandProperty ProcessName -Unique) -join '/'
    $script:EmuState      = "RUNNING ($($script:ActiveEmuName))"
} else {
    $script:EmuState      = 'NOT RUNNING'
}

$script:MatchStartTime = Get-Date
$script:LastTick       = Get-Date
$script:MonoClock      = [Diagnostics.Stopwatch]::StartNew()
$script:LastMonoMs     = 0
$script:LastWallUtc    = [DateTime]::UtcNow
Add-Timeline 'INFO' 'Session' "Match watchdog STARTED automatically (session #$sessionCode, scan every ${WatchdogSeconds}s)"

$preLevel         = if ($hasCritical) { 'CRITICAL' } elseif ($score -ge 25) { 'WARNING' } else { 'INFO' }
$realFindingCount = @($script:Findings | Where-Object { $_.Level -ne 'INFO' }).Count
Add-Timeline $preLevel 'PreMatch' "Pre-match scan result: $score / 100 ($status), $realFindingCount finding(s)"

if ($script:EmuEverSeen) {
    Add-Timeline 'INFO' 'Emulator' "Emulator ($($script:ActiveEmuName)) running at match start (PID(s): $($script:EmuPids -join ','))"
} else {
    Add-Timeline 'INFO' 'Emulator' 'No emulator running yet at match start (waiting for player to launch)'
}

$dTL = [char]0x2554; $dTR = [char]0x2557; $dBL = [char]0x255A; $dBR = [char]0x255D
$dML = [char]0x2560; $dMR = [char]0x2563; $dHZ = [string]([char]0x2550); $dVT = [string]([char]0x2551)
$sML = [char]0x255F; $sMR = [char]0x2562; $sHZ = [string]([char]0x2500); $dot = [char]0x00B7; $bul = [char]0x25CF
$cardCol = if ($status -eq 'FAIL') { 'Red' } else { 'Green' }

Write-Host ''
Write-Host ('  ' + $dTL + ($dHZ * 74) + $dTR) -ForegroundColor $cardCol
Write-Host ('  ' + $dVT + (' ' * 74) + $dVT) -ForegroundColor $cardCol
Write-Host ('  ' + $dVT) -NoNewline -ForegroundColor $cardCol
if ($status -eq 'FAIL') {
    $cta = "  $bul  DO NOT START - MODERATOR MUST REVIEW FLAGGED ITEMS!  "
    $pL = [int][Math]::Floor((74 - $cta.Length) / 2); $pR = 74 - $cta.Length - $pL
    Write-Host (' ' * $pL) -NoNewline
    Write-Host $cta -NoNewline -ForegroundColor White -BackgroundColor Red
    Write-Host (' ' * $pR) -NoNewline
} else {
    $cta = "  $bul  NOW YOU CAN START PLAYING THE GAME!  "
    $pL = [int][Math]::Floor((74 - $cta.Length) / 2); $pR = 74 - $cta.Length - $pL
    Write-Host (' ' * $pL) -NoNewline
    Write-Host $cta -NoNewline -ForegroundColor White -BackgroundColor DarkGreen
    Write-Host (' ' * $pR) -NoNewline
}
Write-Host $dVT -ForegroundColor $cardCol
Write-Host ('  ' + $dVT + (' ' * 74) + $dVT) -ForegroundColor $cardCol
Write-Host ('  ' + $dML + ($dHZ * 74) + $dMR) -ForegroundColor $cardCol

$metaLine = if ($script:AllowlistMode) {
    "   MODE: $($script:ModeLabel)  $dot  SESSION #$sessionCode  $dot  $(Get-Now)"
} else {
    "   SESSION #$sessionCode  $dot  STARTED: $(Get-Now)  $dot  100% OFFLINE"
}
Write-Host ('  ' + $dVT) -NoNewline -ForegroundColor $cardCol
Write-Host $metaLine.PadRight(74) -NoNewline -ForegroundColor White
Write-Host $dVT -ForegroundColor $cardCol
Write-Host ('  ' + $sML + ($sHZ * 74) + $sMR) -ForegroundColor DarkGray

$steps = @(
    @{ N='1.'; K='Moderator : '; T='Check the Pre-Match Result above (scroll up if needed).'; C='Gray'  },
    @{ N='2.'; K='Player    : '; T='MINIMIZE this window now and start playing.';            C='White' },
    @{ N='3.'; K='Keep open : '; T='Do NOT close this window during the match.';             C='Gray'  },
    @{ N='4.'; K='Match end : '; T="Restore this window and press 'Q' for the report.";      C='White' }
)
foreach ($st in $steps) {
    $rowTxt = "   $($st.N) $($st.K)$($st.T)"
    Write-Host ('  ' + $dVT) -NoNewline -ForegroundColor $cardCol
    Write-Host $rowTxt.PadRight(74) -NoNewline -ForegroundColor $st.C
    Write-Host $dVT -ForegroundColor $cardCol
}
Write-Host ('  ' + $dBL + ($dHZ * 74) + $dBR) -ForegroundColor $cardCol
Write-Host ''

# Real-time process start trace (catches short-lived injectors between 10s scans)
$script:ProcTraceActive = $false
try {
    Register-CimIndicationEvent -ClassName Win32_ProcessStartTrace -SourceIdentifier 'UN_ProcStart' -ErrorAction Stop | Out-Null
    $script:ProcTraceActive = $true
    Set-CheckStatus 'ProcessTrace' 'Ran'
} catch {
    Set-CheckStatus 'ProcessTrace' 'Skipped'
}

# FileSystemWatcher for new .exe/.dll/.sys/.bat/.ps1/.apk during match
$script:FileWatchers = @()
try {
    $watchPaths = @($env:TEMP, (Join-Path $env:USERPROFILE 'Downloads'), (Join-Path $env:USERPROFILE 'Desktop'), $env:APPDATA, $env:LOCALAPPDATA, $env:PUBLIC) | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -Unique
    foreach ($wp in $watchPaths) {
        $fsw = New-Object System.IO.FileSystemWatcher
        $fsw.Path = $wp
        $fsw.InternalBufferSize = 65536
        $fsw.NotifyFilter = [System.IO.NotifyFilters]::FileName
        $fsw.IncludeSubdirectories = $true
        $fsw.EnableRaisingEvents = $true
        $idx = $script:FileWatchers.Count
        Register-ObjectEvent -InputObject $fsw -EventName Created -SourceIdentifier ("UN_FSW_C_$idx") | Out-Null
        Register-ObjectEvent -InputObject $fsw -EventName Renamed -SourceIdentifier ("UN_FSW_R_$idx") | Out-Null
        Register-ObjectEvent -InputObject $fsw -EventName Error   -SourceIdentifier ("UN_FSW_E_$idx") | Out-Null
        $script:FileWatchers += $fsw
    }
    Set-CheckStatus 'NewFiles' 'Ran'
} catch {
    Set-CheckStatus 'NewFiles' 'Skipped'
}

$endedNormally = $false
$nextScan      = (Get-Date).AddSeconds($WatchdogSeconds)
try {
    Update-StatusLine $WatchdogSeconds
    while ($true) {
        Start-Sleep -Seconds 1
        $nowTick = Get-Date
        $gap     = ($nowTick - $script:LastTick).TotalSeconds
        if ($gap -gt $StallThresholdSec) {
            $script:StallEvents++
            $script:StallSeconds += $gap
            Add-Timeline 'WARNING' 'Integrity' "Scan interrupted for $([int]$gap) seconds (PC sleep, high load, or pause) - resumed $(Get-Now)"
            Clear-StatusLine
            Write-Badge 'WARNING' "SCAN INTERRUPTION - REVIEW: paused for $([int]$gap)s (sleep/load/pause) - resumed $(Get-Now)"
        }
        $monoMs = $script:MonoClock.ElapsedMilliseconds
        $wallUtc = [DateTime]::UtcNow
        $clockDrift = ($wallUtc - $script:LastWallUtc).TotalSeconds - (($monoMs - $script:LastMonoMs) / 1000.0)
        if ([Math]::Abs($clockDrift) -gt 30 -and $gap -le $StallThresholdSec) {
            Add-Timeline 'WARNING' 'Integrity' ("System clock changed mid-match by {0:N0} seconds (possible timestamp tampering)" -f $clockDrift)
            Clear-StatusLine
            Write-Badge 'WARNING' ("System clock changed mid-match by {0:N0}s at $(Get-Now)" -f $clockDrift)
        }
        $script:LastMonoMs  = $monoMs
        $script:LastWallUtc = $wallUtc
        $script:LastTick    = $nowTick

        while ([Console]::KeyAvailable) {
            if ([Console]::ReadKey($true).Key -eq 'Q') { $endedNormally = $true }
        }
        if ($endedNormally) { break }

        # Process real-time Win32_ProcessStartTrace events
        if ($script:ProcTraceActive) {
            foreach ($ev in @(Get-Event -SourceIdentifier 'UN_ProcStart' -ErrorAction SilentlyContinue)) {
                try {
                    $pn = [string]$ev.SourceEventArgs.NewEvent.ProcessName
                    $ppid = [int]$ev.SourceEventArgs.NewEvent.ProcessID
                    $base = [System.IO.Path]::GetFileNameWithoutExtension($pn)
                    if ((Test-TierAExact $pn) -or ($base -match $CheatPanelNameRegex -and (Get-RelevanceScope $pn $base) -eq 'Emulator') -and $ppid -ne $PID) {
                        $cmd = ''
                        try { $cmd = (Get-CimInstance Win32_Process -Filter "ProcessId=$ppid" -ErrorAction SilentlyContinue).CommandLine } catch { }
                        Add-Timeline 'CRITICAL' 'ProcessTrace' "Cheat/Panel process started mid-match (Inject & Close): $pn (PID $ppid) $cmd"
                    } elseif ($base -match $LolBinRegex -and $ppid -ne $PID) {
                        $cmd = ''
                        try { $cmd = (Get-CimInstance Win32_Process -Filter "ProcessId=$ppid" -ErrorAction SilentlyContinue).CommandLine } catch { }
                        Add-Timeline 'WARNING' 'ProcessTrace' "Risky LOLBin started mid-match: $pn (PID $ppid) $cmd"
                    } elseif ($base -match $RemoteControlRegex) {
                        Add-Timeline 'WARNING' 'RemoteControl' "Remote-control app started mid-match: $pn (PID $ppid)"
                    } elseif ($ppid -ne $PID -and $base -notmatch $ShortLivedNoisyProcRegex) {
                        if ($null -eq $script:ShortLivedSeen) { $script:ShortLivedSeen = @{} }
                        $gp = Get-Process -Id $ppid -ErrorAction SilentlyContinue
                        $gPath = $null; try { $gPath = $gp.Path } catch { }
                        if (-not $gp) {
                            $slKey = "sl:$($base.ToLowerInvariant())"
                            if (-not $script:ShortLivedSeen.ContainsKey($slKey)) {
                                $script:ShortLivedSeen[$slKey] = $true
                                Add-Timeline 'WARNING' 'ProcessTrace' "Short-lived process exited immediately (possible Inject & Close): $pn (PID $ppid)"
                            }
                        } elseif ($script:AllowlistMode -and (-not (Test-AppAllowed $base $gPath))) {
                            Add-Timeline 'WARNING' 'Allowlist' "Non-allowed process launched mid-match: $pn (PID $ppid) $(Hide-User $gPath)"
                            Write-Host ''
                            Write-Badge 'WARNING' "Non-allowed process launched mid-match: $pn (PID $ppid)"
                        } elseif ($gPath -and $gPath -match '(?i)\\(Downloads|Desktop|Temp|Public)\\') {
                            $slKey = "uf:$($gPath.ToLowerInvariant())"
                            if (-not $script:ShortLivedSeen.ContainsKey($slKey)) {
                                $pSig = Get-DllSignature $gPath
                                if ($pSig -and ($pSig.Status -in @('NotSigned', 'HashMismatch'))) {
                                    $script:ShortLivedSeen[$slKey] = $true
                                    Add-Timeline 'WARNING' 'ProcessTrace' "Unsigned user-folder process launched mid-match [$($pSig.Status)]: $pn (PID $ppid) $(Hide-User $gPath)"
                                }
                            }
                        }
                    }
                } catch { }
                Remove-Event -EventIdentifier $ev.EventIdentifier -ErrorAction SilentlyContinue
            }
        }

        # Process real-time FileSystemWatcher events (Created + Renamed)
        for ($wi = 0; $wi -lt $script:FileWatchers.Count; $wi++) {
            foreach ($sid in @("UN_FSW_C_$wi", "UN_FSW_R_$wi")) {
                $verb = if ($sid -like '*_R_*') { 'renamed' } else { 'created' }
                foreach ($fe in @(Get-Event -SourceIdentifier $sid -ErrorAction SilentlyContinue)) {
                    try {
                        $fp = [string]$fe.SourceEventArgs.FullPath
                        $ext = [System.IO.Path]::GetExtension($fp).ToLowerInvariant()
                        if ($WatchFileExts -contains $ext -and $fp -notmatch '(?i)\\(Cache|Code Cache|GPUCache|Crashpad|Logs|Service Worker|IndexedDB|Local Storage|Session Storage|WebStorage|ShaderCache|DXCache|NV_Cache|scoped_dir)\\' -and $fp -notmatch '(?i)\\__PSScriptPolicyTest_[^\\]+\.ps1$') {
                            $dedupKey = "$verb|$($fp.ToLowerInvariant())"
                            $nowFsw = Get-Date
                            if ($script:FswRecentSeen.Count -gt 1000) {
                                $staleKeys = @($script:FswRecentSeen.Keys | Where-Object { (($nowFsw - $script:FswRecentSeen[$_]).TotalSeconds -gt 60) })
                                foreach ($sk in $staleKeys) { $script:FswRecentSeen.Remove($sk) }
                            }
                            $lastSeen = $script:FswRecentSeen[$dedupKey]
                            if (-not $lastSeen -or (($nowFsw - $lastSeen).TotalSeconds -ge 5)) {
                                $script:FswRecentSeen[$dedupKey] = $nowFsw
                                $fSig = if (Test-Path -LiteralPath $fp) { Get-DllSignature $fp } else { $null }
                                if ($fSig -and $fSig.Valid -and ($fSig.Signer -match $TrustedSignerRegex)) {
                                    # Ignore legitimately signed updates/installers from approved vendors
                                } else {
                                    $sigLabel = if ($fSig -and $fSig.Valid) { "signed: $($fSig.Signer)" } elseif ($fSig) { "unsigned ($($fSig.Status))" } else { 'exited/deleted' }
                                    Add-Timeline 'WARNING' 'NewFiles' "File $verb mid-match [$sigLabel]: $(Hide-User $fp)"
                                }
                            }
                        }
                    } catch { }
                    Remove-Event -EventIdentifier $fe.EventIdentifier -ErrorAction SilentlyContinue
                }
            }
            foreach ($ee in @(Get-Event -SourceIdentifier ("UN_FSW_E_$wi") -ErrorAction SilentlyContinue)) {
                $script:FswOverflows++
                if ($script:FswOverflows -eq 1) {
                    Add-Timeline 'WARNING' 'NewFiles' 'FileSystemWatcher buffer overflow occurred (high disk activity) - some new-file events may have been missed'
                }
                Remove-Event -EventIdentifier $ee.EventIdentifier -ErrorAction SilentlyContinue
            }
        }

        if ((Get-Date) -ge $nextScan) {
            Clear-StatusLine
            Invoke-WatchdogScan
            $nextScan = $nextScan.AddSeconds($WatchdogSeconds)
            if ($nextScan -le (Get-Date)) { $nextScan = (Get-Date).AddSeconds($WatchdogSeconds) }
            $script:LastTick = Get-Date
        }
        $left = [Math]::Max(0, [int][Math]::Ceiling(($nextScan - (Get-Date)).TotalSeconds))
        Update-StatusLine $left
    }
} finally {
    try { Unregister-Event -SourceIdentifier 'UN_ProcStart' -ErrorAction SilentlyContinue } catch { }
    for ($wi = 0; $wi -lt $script:FileWatchers.Count; $wi++) {
        try { Unregister-Event -SourceIdentifier ("UN_FSW_C_$wi") -ErrorAction SilentlyContinue } catch { }
        try { Unregister-Event -SourceIdentifier ("UN_FSW_R_$wi") -ErrorAction SilentlyContinue } catch { }
        try { Unregister-Event -SourceIdentifier ("UN_FSW_E_$wi") -ErrorAction SilentlyContinue } catch { }
        try { $script:FileWatchers[$wi].Dispose() } catch { }
    }
    $script:MatchEndTime = Get-Date
    [void][AcNative]::RestoreConsoleMode()
    if ($endedNormally) { Add-Timeline 'INFO' 'Session' "Match ended - 'Q' pressed (normal)" }
    else                { Add-Timeline 'WARNING' 'Session' 'Monitoring INTERRUPTED (Ctrl+C or script error) - not a normal end' }

    Write-Host ''
    Invoke-PostMatchRecheck
    if (-not $script:EmuEverSeen) {
        Add-Timeline 'WARNING' 'Emulator' 'No supported emulator was seen running during the match'
    }
    $integrity = Get-ScanIntegrity
    if ($integrity.Suspicious) {
        Add-Timeline 'CRITICAL' 'Integrity' ('Process Suspension / Tampering Detected: ' + ($integrity.Reasons -join ' '))
    }
    $reportSeal = Get-ReportSeal $integrity
    Show-PostMatchReport $integrity $reportSeal
}

# Post-match action bar: [E] Export HTML | [R] Clear & Restart | [X/Enter] Exit
$hzBar = ([string]([char]0x2500)) * 76
$dotCh = [char]0x00B7
Write-Host ('  ' + $hzBar) -ForegroundColor DarkGray
Write-Host '  ' -NoNewline
Write-Host '[E]' -NoNewline -ForegroundColor White
Write-Host ' Export HTML Report to Desktop   ' -NoNewline -ForegroundColor Gray
Write-Host "$dotCh   " -NoNewline -ForegroundColor DarkGray
Write-Host '[R]' -NoNewline -ForegroundColor White
Write-Host ' Clear & Restart Scan   ' -NoNewline -ForegroundColor Gray
Write-Host "$dotCh   " -NoNewline -ForegroundColor DarkGray
Write-Host '[X / Enter]' -NoNewline -ForegroundColor White
Write-Host ' Exit' -ForegroundColor Gray
Write-Host ('  ' + $hzBar) -ForegroundColor DarkGray

$exportedOnce = $false
while ($true) {
    try {
        $k = [Console]::ReadKey($true)
        $ch = [char]::ToUpperInvariant($k.KeyChar)
        if ($ch -eq 'E') {
            try {
                $savedPath = Export-HtmlReport $integrity $reportSeal
                Write-Host ("  [+] HTML Report exported: $savedPath  (Seal: #$reportSeal)") -ForegroundColor Green
                if (-not $exportedOnce) {
                    Write-Host '      Press [R] to Clear & Restart Scan, or [X / Enter] to Exit.' -ForegroundColor Gray
                    $exportedOnce = $true
                }
            } catch {
                Write-Host ("  [!] Export failed: $($_.Exception.Message)") -ForegroundColor Red
            }
        } elseif ($ch -eq 'R') {
            $script:RestartRequested = $true
            break
        } elseif ($ch -eq 'X' -or $k.Key -eq [ConsoleKey]::Enter -or $k.Key -eq [ConsoleKey]::Escape) {
            $script:RestartRequested = $false
            break
        }
    } catch {
        $script:RestartRequested = $false
        break
    }
}
} while ($script:RestartRequested)
