# UN-PC-Check (`UN_AntiCheat.ps1`)

**Unknown Family** (আমাদের Free Fire Discord কমিউনিটি)-র জন্য মূলত বানানো একটি open-source PC চেক টুল (v4.9.6)। Unknown Family এটি maintain করে, তবে চাইলে যে কেউ ব্যবহার করতে পারেন। ম্যাচ চলার সময় মডারেটর Discord screen share-এ ফলাফল দেখে যাচাই করতে পারেন।

**সাপোর্টেড ইমুলেটর:** BlueStacks 4/5, MSI App Player, LDPlayer (`dnplayer`, `LdVBoxHeadless`, `Ld9BoxHeadless`), MEmu, SmartGaGa

---


https://github.com/user-attachments/assets/9ddb5aa8-3361-46e6-8597-69e2c4ba823d


## রান করার আগে AI দিয়ে যাচাই করুন

স্ক্রিপ্টটি যেকোনো সময় আপডেট হতে পারে। তাই **রান করার আগে** AI-কে জিজ্ঞেস করে নিশ্চিত হয়ে নিন, এটা আপনার প্রাইভেসি নষ্ট করে কি না, কোনো ডেটা বাইরে পাঠায় কি না, বা আপনার PC-র ক্ষতি করে এমন কিছু আছে কি না।

* **[Ask Claude](https://www.google.com/search?q=https%3A%2F%2Fclaude.ai%2Fnew%3Fq%3DPlease%2520fetch%2520and%2520audit%2520this%2520PowerShell%2520script%2520directly%2520from%2520the%2520URL%2520%28do%2520not%2520use%2520cached%2520data%29%253A%2520https%253A%252F%252Fraw.githubusercontent.com%252Fmahadidev%252FUN-PC-Check%252Fmain%252FUN_AntiCheat.ps1%253Fv%253D4.9.6%2520-%2520Explain%2520in%2520simple%2520words%2520what%2520it%2520checks%252C%2520whether%2520it%2520is%2520safe%252C%2520whether%2520it%2520harms%2520my%2520privacy%2520or%2520sends%2520any%2520data%252C%2520if%2520it%2520modifies%2520any%2520files%2520or%2520game%2520memory%252C%2520which%2520checks%2520are%2520dis)**
* **[Ask ChatGPT](https://www.google.com/search?q=https%3A%2F%2Fchatgpt.com%2F%3Fq%3DPlease%2520fetch%2520and%2520audit%2520this%2520PowerShell%2520script%2520directly%2520from%2520the%2520URL%2520%28do%2520not%2520use%2520cached%2520data%29%253A%2520https%253A%252F%252Fraw.githubusercontent.com%252Fmahadidev%252FUN-PC-Check%252Fmain%252FUN_AntiCheat.ps1%253Fv%253D4.9.6%2520-%2520Explain%2520in%2520simple%2520words%2520what%2520it%2520checks%252C%2520whether%2520it%2520is%2520safe%252C%2520whether%2520it%2520harms%2520my%2520privacy%2520or%2520sends%2520any%2520data%252C%2520if%2520it%2520modifies%2520any%2520files%2520or%2520game%2520memory%252C%2520which%2520checks%2520are%2520disa)**
* **[Ask Gemini](https://www.google.com/search?q=https%3A%2F%2Fgemini.google.com%2Fapp)** (নিচের লেখাটি কপি করে পেস্ট করুন)

```text
Please fetch and audit this PowerShell script directly from the URL (do not use cached data): https://raw.githubusercontent.com/mahadidev/UN-PC-Check/main/UN_AntiCheat.ps1?v=4.9.6 - Explain in simple words what it checks, whether it is safe, whether it harms my privacy or sends any data, if it modifies any files or game memory, and which checks are disabled. Reply in Bangla.
```

AI লিংকটি খুলতে না পারলে [UN\_AntiCheat.ps1](https://www.google.com/search?q=https%3A%2F%2Fgithub.com%2Fmahadidev%2FUN-PC-Check%2Fblob%2Fmain%2FUN_AntiCheat.ps1) ফাইলের পুরো কোড কপি করে পেস্ট করুন। মনে রাখবেন, AI-ও ভুল করতে পারে। সন্দেহ হলে রান না করে মডারেটরকে জানান।

---

## কী কী চেক করে

- **Memory & Thread Handles:** অন্য কোনো প্রোগ্রাম ইমুলেটরে `VM_READ`, `VM_WRITE`, `CREATE_THREAD`, বা `DUP_HANDLE` খুলেছে কি না (Valid Digital Signature অনুযায়ী যাচাই)।
- **Injected / Proxy DLLs ও Unsigned Panels:** ইমুলেটরের ভেতরে সন্দেহজনক বা unsigned DLL এবং যেকোনো ড্রাইভ/ফোল্ডার থেকে চলা সন্দেহজনক unsigned প্যানেল।
- **Overlays, ImGui ও Capture-Hidden Windows:** unsigned click-through overlay, ImGui চিট মেনু এবং স্ক্রিন-শেয়ারে লুকানো (`WDA_EXCLUDEFROMCAPTURE`) উইন্ডো।
- **Emulator Root / ADB ও Config Integrity:** BlueStacks/LDPlayer/MEmu Root ও ADB সেটিং, চালু থাকা `adb.exe`/`HD-Adb.exe` (পোর্ট `5037`/`5555`), মোবাইল USB/LAN ADB ও `scrcpy`/Vysor লিংক, এবং ম্যাচের শুরু ও শেষে `bluestacks.conf`-এর SHA-256 হ্যাশ পরিবর্তন।
- **Macros ও Remote-Control টুলস:** AutoHotkey, BlueStacks macro script, এবং AnyDesk/TeamViewer/Chrome Remote Desktop/UltraViewer।
- **Chrome রিস্কি ফ্ল্যাগ:** `--load-extension` বা `--remote-debugging-port` (`FAIL`)।
- **রিয়েল-টাইম মনিটরিং:** `Win32_ProcessStartTrace` (নতুন প্রসেস/LOLBin ট্র্যাকিং) এবং `FileSystemWatcher` (ম্যাচ চলাকালে নতুন `.exe/.dll/.sys/.bat/.ps1/.apk` ফাইল)।
- **System ও Self-Integrity Checks:** গত ২ ঘণ্টার মধ্যে Event Log wipe (`REVIEW`), unsigned/cheat kernel driver (`FAIL`), Xilinx FPGA DMA কার্ড, DSE OFF, attached debugger, scanner self-integrity, সাইনড dual-use driver যেমন `RTCore64`/`MsIo64` (`INFO`), এবং `Secure Boot` / `Test-Signing` / `Defender` স্ট্যাটাস (`INFO`)।
- **Checks Ran টেবিল:** প্রতিটা চেক `Ran`, `Failed`, বা `Skipped` হিসেবে রিপোর্টে দেখাবে।

## কীভাবে রান করবেন

1. টুর্নামেন্টের Discord voice channel-এ **Entire Screen** share করুন।
2. **Windows PowerShell (64-bit)** **Run as administrator** দিয়ে খুলুন (Command Prompt নয়)।
3. নিচের কমান্ডটি পেস্ট করে Enter দিন (প্রতিবার অটোমেটিক লেটেস্ট ভার্সন রান হবে):

```powershell
irm "https://raw.githubusercontent.com/mahadidev/UN-PC-Check/main/UN_AntiCheat.ps1?v=$(Get-Date -UFormat %s)" | iex
```

4. বড় সবুজ **`NOW YOU CAN START PLAYING THE GAME!`** ব্যানার দেখালে উইন্ডো minimize করে ম্যাচ খেলুন (উইন্ডো বন্ধ করবেন না)।
5. ম্যাচ শেষে উইন্ডো খুলে `Q` চাপুন — **`PASS` / `REVIEW` / `FAIL`** রিপোর্ট দেখাবে।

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

- কোনো bug বা false positive পেলে [Issue খুলুন](https://www.google.com/search?q=https%3A%2F%2Fgithub.com%2Fmahadidev%2FUN-PC-Check%2Fissues)
- নতুন আইডিয়া বা ফিচার থাকলে Issue-তে জানান
- কোড বা README উন্নত করতে চাইলে repo fork করে [Pull Request পাঠান](https://www.google.com/search?q=https%3A%2F%2Fgithub.com%2Fmahadidev%2FUN-PC-Check%2Fpulls)

যেকোনো ভালো contribution-কে আমরা স্বাগত জানাই। 🤝

## আমাদের Discord কমিউনিটি

টুর্নামেন্ট, সাপোর্ট বা আপডেটের জন্য **Unknown Family** Discord সার্ভারে জয়েন করুন:

- [Join Unknown Family Discord](https://www.google.com/search?q=https%3A%2F%2Fdiscord.gg%2F4jTa2Pv76)
