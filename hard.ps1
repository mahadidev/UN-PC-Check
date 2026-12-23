<#
=====================================================================
 hard.ps1  (UNKNOWN FAMILY Anti-Cheat - HARD MODE Launcher)
 Automatically runs UN_AntiCheat.ps1 in HARD MODE with no menu prompt.
 Includes: Multi-Monitor Check + Strict Allowlist + Pre-Match ADB Scan
=====================================================================
#>
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
$global:UN_ForceMode = 'HARD'
$cb = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
irm "https://raw.githubusercontent.com/mahadidev/UN-PC-Check/main/UN_AntiCheat.ps1?v=$cb" | iex
