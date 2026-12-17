# UN-PC-Check (`UN_AntiCheat.ps1`)

**Unknown Family** (আমাদের Free Fire Discord কমিউনিটি)-র জন্য মূলত বানানো একটি open-source PC চেক টুল। Unknown Family এটি maintain করে, তবে চাইলে যে কেউ ব্যবহার করতে পারেন। ম্যাচ চলার সময় মডারেটর Discord screen share-এ ফলাফল দেখে যাচাই করতে পারেন।

**সাপোর্টেড ইমুলেটর:** BlueStacks 4/5, MSI App Player, LDPlayer, MEmu, SmartGaGa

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

## কী কী চেক করে

- ইমুলেটরের Root ও ADB সেটিং (BlueStacks ও LDPlayer)
- BlueStacks macro script এবং AutoHotkey
- অন্য কোনো প্রোগ্রাম ইমুলেটরের memory read/write করার অনুমতি নিয়ে আছে কি না
- ইমুলেটরের ভেতরে সন্দেহজনক বা unsigned DLL
- স্ক্রিনের উপর unsigned click-through overlay
- ম্যাচ চলাকালে ইমুলেটর বন্ধ বা restart হওয়া
- স্ক্যানার freeze বা suspend করা হয়েছে কি না

## কীভাবে রান করবেন

1. টুর্নামেন্টের Discord voice channel-এ **Entire Screen** share করুন।
2. **Windows PowerShell (64-bit)** **Run as administrator** দিয়ে খুলুন (Command Prompt নয়)।
3. নিচের কমান্ডটি পেস্ট করে Enter দিন:

```powershell
irm "https://raw.githubusercontent.com/mahadidev/UN-PC-Check/main/UN_AntiCheat.ps1" | iex
```

4. মডারেটর pre-match result দেখবেন।
5. উইন্ডো minimize করে ম্যাচ খেলুন। উইন্ডো বন্ধ করবেন না।
6. ম্যাচ শেষে উইন্ডো খুলে `Q` চাপুন, রিপোর্ট দেখাবে।

## Privacy ও নিরাপত্তা

- স্ক্রিপ্টে আপনার ডেটা upload করার কোনো কোড নেই। ফাইলের signature যাচাই করতে Windows নিজে থেকে অনলাইনে যেতে পারে।
- আপনার ফাইল বা registry পরিবর্তন করে না, game memory-তে কিছু লেখে না। তবে ইমুলেটরের লোড করা DLL-এর তালিকা পড়ে।
- C# কোড compile করার সময় PowerShell সাময়িক (temporary) ফাইল বানাতে পারে।
- Screen share-এ প্রোগ্রামের নাম ও file path দেখা যেতে পারে।

## সীমাবদ্ধতা

কোনো flag মানেই চিটিং প্রমাণিত নয়, আবার "CLEAN" মানেই নিশ্চিত fair play নয়। মডারেটর অন্য প্রমাণও বিবেচনা করবেন।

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
