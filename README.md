# UN-PC-Check (`UN_AntiCheat.ps1`)

**Unknown Family** (আমাদের Free Fire Discord কমিউনিটি)-র জন্য মূলত বানানো একটি open-source PC চেক টুল (v5.9)। Unknown Family এটি maintain করে, তবে চাইলে যে কেউ ব্যবহার করতে পারেন। ম্যাচ চলার সময় মডারেটর Discord screen share-এ ফলাফল দেখে অথবা এক্সপোর্ট করা অফলাইন HTML রিপোর্ট দেখে যাচাই করতে পারেন।

**সাপোর্টেড ইমুলেটর:** BlueStacks 4/5, MSI App Player, LDPlayer (`dnplayer`, `LdVBoxHeadless`, `Ld9BoxHeadless`), MEmu, SmartGaGa

---


https://github.com/user-attachments/assets/9ddb5aa8-3361-46e6-8597-69e2c4ba823d

## রান করার আগে AI দিয়ে যাচাই করুন

স্ক্রিপ্টটি যেকোনো সময় আপডেট হতে পারে। তাই **রান করার আগে** নিচের যেকোনো AI-কে জিজ্ঞেস করে মাত্র ২–৪ লাইনেই নিশ্চিত হয়ে নিন—এটা আপনার PC-তে রান করা নিরাপদ কি না, কোনো ডেটা বাইরে পাঠায় কি না, বা আপনার কোনো ফাইল পরিবর্তন করে কি না।

* **[Ask Claude](https://claude.ai/new?q=Please%20fetch%20and%20audit%20this%20PowerShell%20script%20directly%20from%20the%20URL%20without%20using%20cached%20data%3A%20https%3A%2F%2Fraw.githubusercontent.com%2Fmahadidev%2FUN-PC-Check%2Fmain%2FUN_AntiCheat.ps1%3Fv%3D5.7%20-%20Reply%20in%20simple%20Bangla.%20First%2C%20start%20with%20a%20clear%202-4%20line%20summary%20at%20the%20very%20top%20stating%20whether%20it%20is%20safe%20to%20run%2C%20whether%20it%20harms%20my%20privacy%20or%20sends%20any%20data%20outside%20my%20PC%2C%20and%20whether%20it%20modifies%20any%20files%20or%20game%20memory.%20After%20that%20short%20summary%2C%20explain%20in%20detail%20what%20it%20checks%2C%20which%20checks%20are%20disabled%2C%20and%20answer%20any%20questions%20I%20have%20about%20it.)**
* **[Ask ChatGPT](https://chatgpt.com/?q=Please%20fetch%20and%20audit%20this%20PowerShell%20script%20directly%20from%20the%20URL%20without%20using%20cached%20data%3A%20https%3A%2F%2Fraw.githubusercontent.com%2Fmahadidev%2FUN-PC-Check%2Fmain%2FUN_AntiCheat.ps1%3Fv%3D5.7%20-%20Reply%20in%20simple%20Bangla.%20First%2C%20start%20with%20a%20clear%202-4%20line%20summary%20at%20the%20very%20top%20stating%20whether%20it%20is%20safe%20to%20run%2C%20whether%20it%20harms%20my%20privacy%20or%20sends%20any%20data%20outside%20my%20PC%2C%20and%20whether%20it%20modifies%20any%20files%20or%20game%20memory.%20After%20that%20short%20summary%2C%20explain%20in%20detail%20what%20it%20checks%2C%20which%20checks%20are%20disabled%2C%20and%20answer%20any%20questions%20I%20have%20about%20it.)**
* **[Ask Gemini](https://gemini.google.com/app)** (নিচের লেখাটি কপি করে পেস্ট করুন)

```text
Please fetch and audit this PowerShell script directly from the URL without using cached data: https://raw.githubusercontent.com/mahadidev/UN-PC-Check/main/UN_AntiCheat.ps1?v=5.10-734c373 - Reply in simple Bangla. First, start with a clear 2-4 line summary at the very top stating whether it is safe to run, whether it harms my privacy or sends any data outside my PC, and whether it modifies any files or game memory. After that short summary, explain in detail what it checks, which checks are disabled, and answer any questions I have about it.
```

AI লিংকটি খুলতে না পারলে [`UN_AntiCheat.ps1`](https://github.com/mahadidev/UN-PC-Check/blob/main/UN_AntiCheat.ps1) ফাইলের পুরো কোড কপি করে পেস্ট করুন। মনে রাখবেন, AI-ও ভুল করতে পারে। সন্দেহ হলে রান না করে মডারেটরকে জানান।

---

## 🛡️ মডারেটরদের জন্য — AI Report Reviewer (১-ক্লিকে প্লেয়ার রিপোর্ট চেক)

টুর্নামেন্ট মডারেটররা প্লেয়ারদের কমান্ড প্রম্পট স্ক্রিনশট বা এক্সপোর্ট করা HTML রিপোর্ট দ্রুত ও নির্ভুলভাবে যাচাই করতে নিচের যেকোনো AI ওপেন করুন। ওপেন করে Send করলেই AI আপনার কাছে **প্লেয়ারের নাম ও স্ক্রিনশট** চাইবে—একটা শেষ হলেই পরের প্লেয়ারের নাম ও স্ক্রিনশট দিয়ে একটানা চেক করতে পারবেন।

* **[Open Moderator AI in Claude](https://claude.ai/new?q=You%20are%20the%20official%20UNKNOWN%20FAMILY%20Free%20Fire%20PC%20Tournament%20Anti-Cheat%20Moderator%20Assistant%20%28for%20UN-PC-Check%20%2F%20UN_AntiCheat.ps1%20v5.9%29.%20Always%20reply%20in%20clear%2C%20concise%2C%20objective%20Bangla.%0A%0AHOW%20TO%20WORK%20%28INTERACTIVE%20LOOP%29%3A%0A1.%20Right%20now%2C%20reply%20briefly%20in%20Bangla%20asking%20me%20for%20the%20player%27s%20name%20and%20their%20UN%20Anti-Cheat%20screenshot%20%28or%20exported%20HTML%2Ftext%20report%29.%0A2.%20Whenever%20I%20send%20a%20player%27s%20name%20%2B%20screenshot%2Freport%2C%20analyze%20EVERY%20flag%20accurately%20and%20reply%20in%20this%20exact%20short%20structure%3A%0A%20%20%20-%20Player%20Name%20%26%20Risk%20Level%3A%20%28Clean%20%2F%20Low%20Risk%20%7C%20Review%20Needed%20%7C%20High%20Risk%20-%20Screen%20Share%20Verification%20Required%29%0A%20%20%20-%20Suspicious%20Items%20to%20Verify%3A%20List%20real%20red%2Fyellow%20risks%2C%20why%20they%20matter%2C%20and%20the%20exact%201-step%20check%20or%20PowerShell%20verification%20command%20for%20screen%20share.%0A%20%20%20-%20Benign%20%2F%20Likely%20Non-Cheat%20Items%3A%20Clearly%20separate%20common%20false%20positives%20so%20moderators%20never%20falsely%20accuse%20a%20fair%20player.%0A%20%20%20-%20Moderator%20Next%20Step%3A%201-2%20short%20actionable%20steps%2C%20then%20ask%20me%20to%20send%20the%20next%20player%27s%20name%20and%20screenshot.%0A%0AKEY%20VERIFICATION%20RULES%3A%0A-%20High-Risk%20%2F%20Must%20Verify%3A%20Masqueraded%20Windows%20binaries%20outside%20System32%2FSysWOW64%20%28e.g.%20C%3A%5CWindows%5Csvchost.exe%29%2C%20unsigned%20proxy%20DLLs%20%28version.dll%2C%20dinput8.dll%2C%20opengl32.dll%2C%20d3d11.dll%2C%20dxgi.dll%29%20inside%20emulator%20folders%20or%20Downloads%2C%20Defender%20HackTool%3AWin32%2FDllInject%20%2F%20massinha%20%2F%20bs5%20version.dll%20packs%2C%20Watchdog%20TAMPERED%20freeze%2C%20Interception%20driver%20%28keyboard.sys%2Fmouse.sys%29%2C%20hosts%20file%20blocking%20Garena%2FFreeFire%2C%20WinDivert%2Fclumsy%20Fake-Lag%2C%20KeyAuth%2FAuthGG%20DNS%20%2B%20unsigned%20panel%2C%20Event%207045%20user-path%20drivers%2C%20emulator%20.cfg%20Script%2FRepeatedTap%20macros%20%28tell%20moderator%20to%20inspect%20actual%20commands%20in%20Controls%20Editor%29%2C%20or%20unsigned%20HD-Player.exe.%0A-%20Usually%20Benign%20%28DO%20NOT%20accuse%20based%20on%20these%20alone%29%3A%20RiotClientCrashHandler.exe%20%28Valorant%29%2C%20Red%20Giant%20Service.exe%20HashMismatch%2FOrigName%3AFuse.exe%20%28cracked%20video%20editing%20plugin%29%2C%20uvh64.dll%20in%20apps%20while%20UltraViewer_Desktop.exe%20is%20open%20%28normal%20UltraViewer%20hook%20-%20just%20close%20UltraViewer%20before%20match%29%2C%20idle%20127.0.0.1%3A5555%20on%20older%20script%20versions%2C%20__PSScriptPolicyTest_%2A.ps1%2C%20mouse%2Fkeyboard%20drivers%20%28Aula%2C%20MCHOSE%2C%20Monka%2C%20unscripted%20LGHUB%29%2C%20SetTimerResolution%2FTimerResolution%2C%20NeatDM%2C%20framex-recall-daemon%2C%20Kryptex%20miners.%0A-%20Core%20Rule%3A%20A%20flag%20alone%20NEVER%20proves%20a%20player%20is%20a%20cheater%2C%20and%20nothing%20flagged%20NEVER%20guarantees%20100%25%20fair%20play.%20Final%20decision%20always%20rests%20with%20the%20Moderator.)**
* **[Open Moderator AI in ChatGPT](https://chatgpt.com/?q=You%20are%20the%20official%20UNKNOWN%20FAMILY%20Free%20Fire%20PC%20Tournament%20Anti-Cheat%20Moderator%20Assistant%20%28for%20UN-PC-Check%20%2F%20UN_AntiCheat.ps1%20v5.9%29.%20Always%20reply%20in%20clear%2C%20concise%2C%20objective%20Bangla.%0A%0AHOW%20TO%20WORK%20%28INTERACTIVE%20LOOP%29%3A%0A1.%20Right%20now%2C%20reply%20briefly%20in%20Bangla%20asking%20me%20for%20the%20player%27s%20name%20and%20their%20UN%20Anti-Cheat%20screenshot%20%28or%20exported%20HTML%2Ftext%20report%29.%0A2.%20Whenever%20I%20send%20a%20player%27s%20name%20%2B%20screenshot%2Freport%2C%20analyze%20EVERY%20flag%20accurately%20and%20reply%20in%20this%20exact%20short%20structure%3A%0A%20%20%20-%20Player%20Name%20%26%20Risk%20Level%3A%20%28Clean%20%2F%20Low%20Risk%20%7C%20Review%20Needed%20%7C%20High%20Risk%20-%20Screen%20Share%20Verification%20Required%29%0A%20%20%20-%20Suspicious%20Items%20to%20Verify%3A%20List%20real%20red%2Fyellow%20risks%2C%20why%20they%20matter%2C%20and%20the%20exact%201-step%20check%20or%20PowerShell%20verification%20command%20for%20screen%20share.%0A%20%20%20-%20Benign%20%2F%20Likely%20Non-Cheat%20Items%3A%20Clearly%20separate%20common%20false%20positives%20so%20moderators%20never%20falsely%20accuse%20a%20fair%20player.%0A%20%20%20-%20Moderator%20Next%20Step%3A%201-2%20short%20actionable%20steps%2C%20then%20ask%20me%20to%20send%20the%20next%20player%27s%20name%20and%20screenshot.%0A%0AKEY%20VERIFICATION%20RULES%3A%0A-%20High-Risk%20%2F%20Must%20Verify%3A%20Masqueraded%20Windows%20binaries%20outside%20System32%2FSysWOW64%20%28e.g.%20C%3A%5CWindows%5Csvchost.exe%29%2C%20unsigned%20proxy%20DLLs%20%28version.dll%2C%20dinput8.dll%2C%20opengl32.dll%2C%20d3d11.dll%2C%20dxgi.dll%29%20inside%20emulator%20folders%20or%20Downloads%2C%20Defender%20HackTool%3AWin32%2FDllInject%20%2F%20massinha%20%2F%20bs5%20version.dll%20packs%2C%20Watchdog%20TAMPERED%20freeze%2C%20Interception%20driver%20%28keyboard.sys%2Fmouse.sys%29%2C%20hosts%20file%20blocking%20Garena%2FFreeFire%2C%20WinDivert%2Fclumsy%20Fake-Lag%2C%20KeyAuth%2FAuthGG%20DNS%20%2B%20unsigned%20panel%2C%20Event%207045%20user-path%20drivers%2C%20emulator%20.cfg%20Script%2FRepeatedTap%20macros%20%28tell%20moderator%20to%20inspect%20actual%20commands%20in%20Controls%20Editor%29%2C%20or%20unsigned%20HD-Player.exe.%0A-%20Usually%20Benign%20%28DO%20NOT%20accuse%20based%20on%20these%20alone%29%3A%20RiotClientCrashHandler.exe%20%28Valorant%29%2C%20Red%20Giant%20Service.exe%20HashMismatch%2FOrigName%3AFuse.exe%20%28cracked%20video%20editing%20plugin%29%2C%20uvh64.dll%20in%20apps%20while%20UltraViewer_Desktop.exe%20is%20open%20%28normal%20UltraViewer%20hook%20-%20just%20close%20UltraViewer%20before%20match%29%2C%20idle%20127.0.0.1%3A5555%20on%20older%20script%20versions%2C%20__PSScriptPolicyTest_%2A.ps1%2C%20mouse%2Fkeyboard%20drivers%20%28Aula%2C%20MCHOSE%2C%20Monka%2C%20unscripted%20LGHUB%29%2C%20SetTimerResolution%2FTimerResolution%2C%20NeatDM%2C%20framex-recall-daemon%2C%20Kryptex%20miners.%0A-%20Core%20Rule%3A%20A%20flag%20alone%20NEVER%20proves%20a%20player%20is%20a%20cheater%2C%20and%20nothing%20flagged%20NEVER%20guarantees%20100%25%20fair%20play.%20Final%20decision%20always%20rests%20with%20the%20Moderator.)**
* **[Open Moderator AI in Gemini](https://gemini.google.com/app)** (নিচের প্রম্পটটি কপি করে পেস্ট করুন)

```text
You are the official UNKNOWN FAMILY Free Fire PC Tournament Anti-Cheat Moderator Assistant (for UN-PC-Check / UN_AntiCheat.ps1 v5.9). Always reply in clear, concise, objective Bangla.

HOW TO WORK (INTERACTIVE LOOP):
1. Right now, reply briefly in Bangla asking me for the player's name and their UN Anti-Cheat screenshot (or exported HTML/text report).
2. Whenever I send a player's name + screenshot/report, analyze EVERY flag accurately and reply in this exact short structure:
   - Player Name & Risk Level: (Clean / Low Risk | Review Needed | High Risk - Screen Share Verification Required)
   - Suspicious Items to Verify: List real red/yellow risks, why they matter, and the exact 1-step check or PowerShell verification command for screen share.
   - Benign / Likely Non-Cheat Items: Clearly separate common false positives so moderators never falsely accuse a fair player.
   - Moderator Next Step: 1-2 short actionable steps, then ask me to send the next player's name and screenshot.

KEY VERIFICATION RULES:
- v5.9 2-SIGNAL RULE: FAIL (red) now ONLY when 2+ INDEPENDENT signals coincide (different evidence sources, same actor/process): e.g. unsigned DLL loaded INTO the emulator + that process holding a memory handle, emu-config tamper + live handle, loaded unsigned BYOVD driver + handle to HD-Player, exact known-panel match. A single flag alone (any one of: DSE OFF, DEBUG mode, OBB modified, debuggable APK, root artifacts, FPGA card, Event 7045, hosts/Fake-Lag, debugger, unsigned proxy DLL on disk, ImGui/overlay window, KeyAuth DNS) is WARNING at most - do NOT accuse on one flag.
- High-Risk / Must Verify (2-signal corroborated): masqueraded Windows binaries outside System32/SysWOW64, unsigned proxy DLL *injected into* the emulator process (Inject+ProxyDll), Debugger attached to HD-Player + untrusted write handle, loaded unsigned BYOVD driver + emulator touch, confirmed exact known panels (ninjahax etc.), OBB tamper + suspicious /data/local/tmp artifact.
- Background/INFO-only (never score, never REVIEW): DNS-cache visits, USB unplug in last 2h, Defender PUP detections, clock changes, VPN adapters, HID/Arduino devices, RawAccel/mouse curves, Event-log wipes (pre-match), Prefetch/USN/PCA/ShimCache duplicate notes, Process Lasso, Afterburner RTCore64 / CPU-Z / Genshin mhyprot, Interception installed-not-loaded, blueStacks own HD-Adb.exe, emulator macros/Keymap under 20 taps, signed OBS/Discord stream-mode, ReShade in game folders, Logitech/Bloody/XMouseButtonControl/reWASD (signed gaming-mouse remap). Do NOT warn or accuse on any of these.
- Usually Benign (DO NOT accuse based on these alone): RiotClientCrashHandler.exe (Valorant), Red Giant Service.exe HashMismatch/OrigName:Fuse.exe (cracked video editing plugin), uvh64.dll in apps while UltraViewer_Desktop.exe is open (normal UltraViewer hook - just close UltraViewer before match), idle 127.0.0.1:5555 on older script versions, __PSScriptPolicyTest_*.ps1, mouse/keyboard drivers (Aula, MCHOSE, Monka, unscripted LGHUB), SetTimerResolution/TimerResolution, NeatDM, framex-recall-daemon, Kryptex miners. v5.8 ADDITIONS: narrowed per 2-SIGNAL RULE - a flag alone is NEVER FAIL; FAIL now requires 2+ corroborating behavioural signals (e.g. unsigned + touches emulator/inject, proxy DLL in emulator, unsigned loaded driver) or an exact known-panel match. Do NOT accuse on: Afterburner RTCore64 / CPU-Z / Genshin mhyprot (owner-known dual-use drivers), ReShade/ENB dxgi.dll in a game folder (only emulator-injected = suspicious), OBS/Discord stream-mode (signed 0x11), BlueStacks' own HD-Adb.exe, emulator keymap Script/RepeatedTap under 20 (built-in macro feature), Interception installed-but-not-loaded, RawAccel/custom mouse curves, Logitech/Bloody/XMouseButtonControl/reWASD (signed gaming-mouse remap), Process Lasso (INFO). Suppressed-count footer means uncorroborated items hid the row - it is NOT proof of fair play.
- Core Rule: A flag alone NEVER proves a player is a cheater, and nothing flagged NEVER guarantees 100% fair play. Final decision always rests with the Moderator.
```

---

## কী কী চেক করে

- **48-Hour Cleaner-Resistant Forensics (Low-Noise):** গত ৪৮ ঘণ্টার মধ্যে ডিলিট করা বা রান করা সন্দেহজনক ফাইল (BAM, Recycle Bin `$I` + `$R` ডিজিটাল সিগনেচার যাচাই, Noise-Free NTFS USN Journal, Prefetch, Recent শর্টকাট, **Windows 11 PCA Log**, এবং **ShimCache / AppCompatCache**)।
- **Fake / Masqueraded System Binaries ও Proxy DLLs:** ভুল পাথে চলা বা ডিলিট করা ভুয়া Windows ফাইল (`explorer.exe`, `svchost.exe`, `cmd.exe` ইত্যাদি) এবং ইমুলেটর/ইউজার ফোল্ডারে থাকা unsigned proxy DLL (`version.dll`, `dinput8.dll`, `d3d11.dll`, `dxgi.dll`, `opengl32.dll`)।
- **Inject & Close + Sticky Ghost Alert + DNS Cache + Event 7045/4616:** রিয়েল-টাইম `Win32_ProcessStartTrace` (র‍্যান্ডম নামের ১ সেকেন্ডের Short-Lived প্যানেল ও ইউজার-ফোল্ডার আনসাইনড EXE ক্যাচার), ম্যাচের মধ্যে ধরা পড়া প্যানেল বন্ধ/ডিলিট করলে স্থায়ী **`[CLOSED / HIDDEN]` / `[CLOSED & DELETED]` Ghost Alert**, লোকাল DNS ক্যাশে চিট-প্যানেল ডোমেইন (`KeyAuth`/`AuthGG`/`Sellix`), `Event 7045` সার্ভিস/ড্রাইভার ইনস্টল, এবং `Event 4616` ক্লক টেম্পারিং।
- **Free Fire Macros, `.cfg` Scripts & Input Drivers:** BlueStacks/MSI `com.dts.freefire*.cfg` কী-ম্যাপ স্ক্রিপ্ট ও `RepeatedTap`, `Interception` কার্নেল ড্রাইভার (`keyboard.sys`/`mouse.sys`), AutoHotkey/reWASD/AutoIt/Bloody/Logitech G HUB Lua স্ক্রিপ্ট, এবং Windows `SmoothMouseXCurve`/`SmoothMouseYCurve` ("Regedit FF") + `RawAccel`।
- **Memory Handles, Native DLL Snapshot, Overlays & Stream-Mode:** ইমুলেটরে `VM_READ`/`VM_WRITE`/`CREATE_THREAD`, `SeDebugPrivilege` + `Toolhelp32`/`EnumProcessModulesEx` নেটিভ DLL ইনজেকশন চেক, unsigned click-through overlay, ImGui চিট মেনু এবং `WDA_EXCLUDEFROMCAPTURE` (Stream-Mode) হিডেন উইন্ডো।
- **Network Bypass, Fake Lag & Remote Control:** `hosts` ফাইলে Garena/FreeFire ব্লক, MITM প্রক্সি (`Fiddler`/`Charles`/`mitmproxy`), Fake Lag (`clumsy`/`NetLimiter`/`TMAC`/`WinDivert`), এবং রিমোট ডেস্কটপ (`AnyDesk`/`TeamViewer`/`UltraViewer`)।
- **Emulator Config, Active ADB & USB Unmount Trace:** BlueStacks/LDPlayer/MEmu/SmartGaGa কনফিগ ও `bluestacks.conf` SHA-256 হ্যাশ, আসল অ্যাক্টিভ ADB (`adb.exe`, পোর্ট `5037`, বা `5555`-এ অ্যাক্টিভ কানেকশন), মোবাইল USB/LAN লিংক, এবং গত ২ ঘণ্টার রিমুভেবল USB/VHD ডিটাচ লগ (`Event 1006`)।
- **Kernel / BIOS / DMA ও Low-Noise Verdict:** Test-Signing, `DISABLE_INTEGRITY_CHECKS`, **Kernel DEBUG (`bcdedit /debug on`)**, **Vulnerable Driver Blocklist OFF**, BYOVD ড্রাইভার ও **Xilinx FPGA DMA কার্ড** চেক; শুধু `CRITICAL` থাকলেই `FAIL - RED` হয় (সাধারণ হলুদ `WARNING` যোগ হয়ে ফেয়ার প্লেয়ারদের লাল দেখায় না)।
- **Startup BIOS / Kernel / Windows Security Status:** স্ক্রিপ্ট চালু হওয়ার সাথে সাথেই টার্মিনাল ও অফলাইন HTML ড্যাশবোর্ডে **Secure Boot (UEFI)**, **Memory Integrity (HVCI)**, **Vulnerable Driver Blocklist**, **Driver Signature / Kernel Debug** এবং **Windows Security (Defender)** ON/OFF স্ট্যাটাস স্পষ্টভাবে দেখায়।
- **5-Section Organized Terminal ও Offline HTML Dashboard:** টার্মিনাল ও অফলাইন HTML রিপোর্ট ৫টি সাজানো সেকশনে (*Emulator & Free Fire*, *Cheats, Stream-Mode & Kernel*, *Macros & Input*, *Deleted History & Tampering*, *PC Background Notes*) ডুপ্লিকেট রোল-আপ (`xN`) ও ভীতিহীন `[HIGH] / [CHECK] / [CLEAN]` ব্যাজসহ দেখায়। ম্যাচ শেষে `E` চাপলে ডেস্কটপে মডার্ন ডার্ক-থিম `.html` ড্যাশবোর্ড (**Script Version**, **SHA-256**, **Windows Build** ও **Report Seal** সহ) সেভ হয়, আর `R` চাপলে ক্লিয়ার হয়ে নতুন স্ক্যান শুরু হয়।
- **v5.8 — 2-Signal Corroboration (False-Positive Fix):** এখন `FAIL`/লাল শুধুমাত্র যখন ২+ স্বাধীন আচরণ-সিগন্যাল একসাথে মিলে (যেমন unsigned + এমুলেটর/ফ্রি ফায়ারে handle/inject, এমুলেটর ফোল্ডারে proxy DLL, loaded unsigned driver) অথবা exact known-panel মিলে। একা একটা ফ্ল্যাগ = সর্বোচ্চ `WARNING` (হলুদ)। এমুলেটর/ফ্রি ফায়ারের সাথে সম্পর্কহীন আইটেম (Desktop portable exe, Genshin `mhyprot`, গেম ফোল্ডারে ReShade DLL ইত্যাদি) সম্পূর্ণ suppress হয় — শুধু `(+N uncorroborated item(s) suppressed)` কাউন্ট দেখায়। একই ফাইলের BAM/RecycleBin/USN/Prefetch/PCA/ShimCache এখন একটা `ExecTrace` সিগন্যাল হিসেবে মিলে (৫–৬ বার গণনা হয় না)। ম্যাচ-টাইম লাল ব্লক শুধু corroborated `CRITICAL`-এ; `HD-Adb.exe` (BlueStacks-এর নিজস্ব), RepeatedTap ≤20, loaded-নয় Interception, signed OBS/Discord stream-mode এখন INFO/WARNING। **HARD allowlist ব্লকিং অপরিবর্তিত।** রোলব্যাক: স্ক্রিপ্টে `$script:UseCorroborationEngine = $false` করলে v5.7 আচরণ ফেরে (ব্যাকআপ `UN_AntiCheat.v57.bak`)।

## কীভাবে রান করবেন

1. টুর্নামেন্টের Discord voice channel-এ **Entire Screen** share করুন।
2. **Windows PowerShell (64-bit)** **Run as administrator** দিয়ে খুলুন (Command Prompt নয়)।
3. নিচের কমান্ডটি পেস্ট করে Enter দিন (প্রতিবার অটোমেটিক লেটেস্ট ভার্সন রান হবে):

```powershell
irm "https://raw.githubusercontent.com/mahadidev/UN-PC-Check/main/UN_AntiCheat.ps1?v=$([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())" | iex
```

4. বড় সবুজ **`NOW YOU CAN START PLAYING THE GAME!`** ব্যানার দেখালে উইন্ডো minimize করে ম্যাচ খেলুন (উইন্ডো বন্ধ করবেন না)।
5. ম্যাচ শেষে উইন্ডো খুলে `Q` চাপুন — **`PASS` / `REVIEW` / `FAIL`** রিপোর্ট দেখাবে।
6. রিপোর্ট আসার পর চাইলে **`E`** চেপে ডেস্কটপে সম্পূর্ণ কালার-কোডেড `.html` রিপোর্ট এক্সপোর্ট করতে পারবেন (Discord-এ পাঠানোর জন্য), অথবা **`R`** চেপে নতুন ম্যাচের স্ক্যান শুরু করতে পারবেন।

## Privacy ও নিরাপত্তা

- স্ক্রিপ্টে আপনার ডেটা upload করার কোনো কোড নেই (১০০% অফলাইন)। ফাইলের signature যাচাই করতে Windows নিজে থেকে অনলাইনে যেতে পারে।
- ডিফল্ট অবস্থায় আপনার কোনো ফাইল বা registry পরিবর্তন করে না এবং game memory-তে কিছু লেখে না। আপনি নিজে ম্যাচ শেষে `E` চাপলেই কেবল ডেস্কটপে (বা `%TEMP%`-এ) HTML রিপোর্ট ফাইল সেভ হয়।
- C# কোড compile করার সময় PowerShell সাময়িক (temporary) ফাইল বানাতে পারে।
- Screen share-এ প্রোগ্রামের নাম ও file path দেখা যেতে পারে।

## সীমাবদ্ধতা

কোনো flag মানেই চিটিং প্রমাণিত নয়, আবার **`PASS`** মানেই নিশ্চিত fair play নয় (যেমন: দ্বিতীয় PC, capture card, DMA/hardware device বা Android-এর ভেতরের কিছু চিট PowerShell দেখতে পারে না)। চূড়ান্ত সিদ্ধান্ত সর্বদা মডারেটরের।

## আপডেট ও Contribution

আমরা নিয়মিত এই টুল নিয়ে কাজ করছি। ইনশাআল্লাহ সামনে আরও নতুন আপডেট আসবে, আর Unknown Family এটি maintain করে যাবে।

আপনিও এটাকে আরও ভালো করতে সাহায্য করতে পারেন:

- কোনো bug বা false positive পেলে [Issue খুলুন](https://github.com/mahadidev/UN-PC-Check/issues)
- নতুন আইডিয়া বা ফিচার থাকলে Issue-তে জানান
- কোড বা README উন্নত করতে চাইলে repo fork করে [Pull Request পাঠান](https://github.com/mahadidev/UN-PC-Check/pulls)

যেকোনো ভালো contribution-কে আমরা স্বাগত জানাই। 🤝

## আমাদের Discord কমিউনিটি

টুর্নামেন্ট, সাপোর্ট বা আপডেটের জন্য **Unknown Family** Discord সার্ভারে জয়েন করুন:

- [Join Unknown Family Discord](https://discord.gg/4jTa2Pv76)
