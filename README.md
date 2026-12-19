# UN-PC-Check (`UN_AntiCheat.ps1`)

**Unknown Family** (আমাদের Free Fire Discord কমিউনিটি)-র জন্য মূলত বানানো একটি open-source PC চেক টুল (v4.2)। Unknown Family এটি maintain করে, তবে চাইলে যে কেউ ব্যবহার করতে পারেন। ম্যাচ চলার সময় মডারেটর Discord screen share-এ ফলাফল দেখে যাচাই করতে পারেন।

**সাপোর্টেড ইমুলেটর:** BlueStacks 4/5, MSI App Player, LDPlayer (`dnplayer`, `LdVBoxHeadless`, `Ld9BoxHeadless`), MEmu, SmartGaGa

---


https://github.com/user-attachments/assets/9ddb5aa8-3361-46e6-8597-69e2c4ba823d

## রান করার আগে AI দিয়ে যাচাই করুন

স্ক্রিপ্টটি যেকোনো সময় আপডেট হতে পারে। তাই **রান করার আগে** AI-কে জিজ্ঞেস করে নিশ্চিত হয়ে নিন, এটা আপনার প্রাইভেসি নষ্ট করে কি না, কোনো ডেটা বাইরে পাঠায় কি না, বা আপনার PC-র ক্ষতি করে এমন কিছু আছে কি না।

* **[Ask Claude](https://claude.ai/new?q=Please%20read%20and%20audit%20this%20PowerShell%20script%3A%20https%3A%2F%2Fraw.githubusercontent.com%2Fmahadidev%2FUN-PC-Check%2Fmain%2FUN_AntiCheat.ps1%20-%20Explain%20in%20simple%20words%20what%20it%20checks%2C%20whether%20it%20is%20safe%2C%20whether%20it%20harms%20my%20privacy%20or%20sends%20any%20data%2C%20if%20it%20modifies%20any%20files%20or%20game%20memory%2C%20which%20checks%20are%20disabled%2C%20and%20answer%20any%20questions%20I%20have%20about%20it.%20Reply%20in%20Bangla.)**
* **[Ask ChatGPT](https://chatgpt.com/?q=Please%20read%20and%20audit%20this%20PowerShell%20script%3A%20https%3A%2F%2Fraw.githubusercontent.com%2Fmahadidev%2FUN-PC-Check%2Fmain%2FUN_AntiCheat.ps1%20-%20Explain%20in%20simple%20words%20what%20it%20checks%2C%20whether%20it%20is%20safe%2C%20whether%20it%20harms%20my%20privacy%20or%20sends%20any%20data%2C%20if%20it%20modifies%20any%20files%20or%20game%20memory%2C%20which%20checks%20are%20disabled%2C%20and%20answer%20any%20questions%20I%20have%20about%20it.%20Reply%20in%20Bangla.)**
* **[Ask Gemini](https://gemini.google.com/app)** (নিচের লেখাটি কপি করে পেস্ট করুন)

```text
Please read and audit this PowerShell script: https://raw.githubusercontent.com/mahadidev/UN-PC-Check/main/UN_AntiCheat.ps1 - Explain in simple words what it checks, whether it is safe, whether it harms my privacy or sends any data, if it modifies any files or game memory, and which checks are disabled. Reply in Bangla.
```

AI লিংকটি খুলতে না পারলে [`UN_AntiCheat.ps1`](https://github.com/mahadidev/UN-PC-Check/blob/main/UN_AntiCheat.ps1) ফাইলের পুরো কোড কপি করে পেস্ট করুন। মনে রাখবেন, AI-ও ভুল করতে পারে। সন্দেহ হলে রান না করে মডারেটরকে জানান।

---

## দুটি মোড: SOFT এবং HARD

স্ক্রিপ্ট চালু হলে প্রথমে মোড সিলেক্ট করতে বলবে:
- **`SOFT` (`1`)** — সাধারণ মোড (Allowlist বন্ধ থাকে, দ্রুত শুরু হয়)।
- **`HARD` (`2`)** — কঠোর **Allowlist Mode** (শুধু `$AllowedApps`-এ থাকা অনুমোদিত ও ডিজিটালি সাইনড অ্যাপ চলতে পারবে)।

## কী কী চেক করে

- **Single / Mirrored Monitor চেক:** ২য় মনিটর Extended থাকলে আগে Duplicate/এক মনিটর করতে হবে; ম্যাচ চলাকালে Extended করলে `FAIL` অ্যালার্ট দেবে।
- **Memory & Thread Handles:** অন্য কোনো প্রোগ্রাম ইমুলেটরে `VM_READ`, `VM_WRITE`, `CREATE_THREAD`, বা `DUP_HANDLE` খুলেছে কি না (Valid Digital Signature অনুযায়ী যাচাই)।
- **Injected / Proxy DLLs:** ইমুলেটরের ভেতরে সন্দেহজনক বা unsigned DLL।
- **Overlays ও Capture-Hidden Windows:** unsigned click-through overlay এবং স্ক্রিন-শেয়ারে লুকানো (`WDA_EXCLUDEFROMCAPTURE`) উইন্ডো (`REVIEW`)।
- **Emulator Root / ADB ও Config Integrity:** BlueStacks/LDPlayer Root ও ADB সেটিং, চালু থাকা `adb.exe`/`HD-Adb.exe` (পোর্ট `5037`/`5555`), এবং ম্যাচের শুরু ও শেষে `bluestacks.conf`-এর SHA-256 হ্যাশ পরিবর্তন।
- **Macros ও Remote-Control টুলস:** AutoHotkey, BlueStacks macro script, এবং AnyDesk/TeamViewer/Chrome Remote Desktop।
- **Chrome রিস্কি ফ্ল্যাগ:** `--load-extension` বা `--remote-debugging-port` (`FAIL`)।
- **রিয়েল-টাইম মনিটরিং:** `Win32_ProcessStartTrace` (নতুন প্রসেস/LOLBin ট্র্যাকিং) এবং `FileSystemWatcher` (ম্যাচ চলাকালে নতুন `.exe/.dll/.sys/.bat/.ps1/.apk` ফাইল)।
- **System Checks:** গত ২ ঘণ্টার মধ্যে Event Log wipe (`REVIEW`), unsigned/cheat kernel driver (`FAIL`), সাইনড dual-use driver যেমন `RTCore64`/`MsIo64` (`INFO`), এবং `Secure Boot` / `Test-Signing` / `Defender` স্ট্যাটাস (`INFO`)।
- **Checks Ran টেবিল:** প্রতিটা চেক `Ran`, `Failed`, বা `Skipped` হিসেবে রিপোর্টে দেখাবে।

## কীভাবে রান করবেন

1. টুর্নামেন্টের Discord voice channel-এ **Entire Screen** share করুন।
2. **Windows PowerShell (64-bit)** **Run as administrator** দিয়ে খুলুন (Command Prompt নয়)।
3. নিচের কমান্ডটি পেস্ট করে Enter দিন:

```powershell
irm "https://raw.githubusercontent.com/mahadidev/UN-PC-Check/main/UN_AntiCheat.ps1" | iex
```

4. **`SOFT` (1)** বা **`HARD` (2)** লিখে Enter দিন।
5. স্ক্রিন **একটি মনিটর / Duplicate** মোডে আছে কি না নিশ্চিত করে Enter দিন।
6. বড় সবুজ **`NOW YOU CAN START PLAYING THE GAME!`** ব্যানার দেখালে উইন্ডো minimize করে ম্যাচ খেলুন (উইন্ডো বন্ধ করবেন না)।
7. ম্যাচ শেষে উইন্ডো খুলে `Q` চাপুন — **`PASS` / `REVIEW` / `FAIL`** রিপোর্ট দেখাবে।

## Privacy ও নিরাপত্তা

- স্ক্রিপ্টে আপনার ডেটা upload করার কোনো কোড নেই। ফাইলের signature যাচাই করতে Windows নিজে থেকে অনলাইনে যেতে পারে।
- আপনার ফাইল বা registry পরিবর্তন করে না, game memory-তে কিছু লেখে না। তবে ইমুলেটরের লোড করা DLL-এর তালিকা পড়ে।
- C# কোড compile করার সময় PowerShell সাময়িক (temporary) ফাইল বানাতে পারে।
- Screen share-এ প্রোগ্রামের নাম ও file path দেখা যেতে পারে।

## সীমাবদ্ধতা

কোনো flag মানেই চিটিং প্রমাণিত নয়, আবার **`PASS`** মানেই নিশ্চিত fair play নয় (যেমন: দ্বিতীয় PC, capture card, DMA/hardware device বা Android-এর ভেতরের কিছু চিট PowerShell দেখতে পারে না)। মডারেটর অন্য প্রমাণও বিবেচনা করবেন।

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
