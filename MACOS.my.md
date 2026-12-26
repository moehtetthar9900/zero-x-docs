# macOS မှာ ZERO-X ကို ဘယ်လိုသုံးမလဲ

မူရင်း repo ရဲ့ `install-*.ps1` ဖိုင်တွေက **Windows PowerShell** အတွက်ပဲ။ macOS ရဲ့ zsh မှာ `.\install-workbuddy.ps1` လို့ ရိုက်ရင် `zsh: command not found` ပြတာက ပုံမှန်ပါ — PowerShell မရှိလို့ပါ။ ပြီးတော့ အဲဒီ script တွေက `%APPDATA%`၊ registry စတဲ့ Windows လမ်းကြောင်းတွေကို သုံးတယ်။

ဒါကြောင့် macOS / Linux အတွက် **`zerox-mac.sh`** ကို သပ်သပ် ရေးထားတယ်။ လုပ်တဲ့အလုပ်က အတူတူပဲ — prompt ကို client ဖတ်မယ့်နေရာမှာ ရေးထည့်တယ်၊ မူရင်းဖိုင်ကို backup ယူတယ်၊ ပြန်ဖြုတ်လို့ရတယ်။

## ၀။ ZERO-X.app — နှစ်ချက်နှိပ်ရုံ (အလွယ်ဆုံး)

Terminal ကို မဖွင့်ချင်ရင် **ZERO-X.app** ကို download လုပ်ပါ (site ရဲ့ ပထမစာမျက်နှာမှာ «⬇ macOS app — ZERO-X.app» ခလုတ်ရှိတယ်)။

1. Zip ကို ဖြည်လိုက်ရင် `ZERO-X.app` ရမယ်။
2. **ပထမဆုံးအကြိမ်** — app ပေါ် right-click နှိပ်ပြီး **Open** ကို ရွေးပါ (Apple ရဲ့ လက်မှတ်မရှိလို့ ဒီတစ်ခါပဲ လိုတယ်)။
3. အပြာရောင် dialog ပေါ်လာရင် **Install** → ဘယ် client လဲ ရွေး → OK။
4. `Status` က ဘာတွေ ထည့်ထားလဲ ပြတယ်၊ `Uninstall` က မူရင်းအတိုင်း ပြန်ထားတယ်။

App က ဘာမှ မထည့်ထားဘူး — အထဲမှာ `zerox-mac.sh` နဲ့ dialog ဖွင့်တဲ့ AppleScript ပဲ ပါတယ်။ ကိုယ်တိုင် ဖွင့်ကြည့်လို့ရတယ် (`Contents/Resources/` ထဲမှာ)။

**မရရင်** — app က `~/Library/Logs/ZERO-X.log` ထဲမှာ မှတ်ထားတယ်။ အဲဒီဖိုင်ကို ဖွင့်ပြီး ပို့ပြပါ။ App မရလျှင် Terminal ကို အလိုအလျောက် ဖွင့်ပြီး install လုပ်ပေးမယ် (fallback)။

## ၁။ ဆွဲချယူခြင်း

```sh
curl -fsSL https://moehtetthar9900.github.io/zero-x-docs/zerox-mac.sh -o ~/zerox-mac.sh
chmod +x ~/zerox-mac.sh
```

လိုအပ်တာ — macOS (ဒါမှမဟုတ် Linux) နဲ့ `curl` ပဲ။ PowerShell မလို၊ Node မလို။

## ၂။ အရင်ဆုံး ဘာတွေ ရှိလဲ ကြည့်ပါ

```sh
sh ~/zerox-mac.sh status
```

ထွက်လာမယ့်စာသားက target တစ်ခုချင်းစီအတွက် — config ဖိုင် ရှိ/မရှိ၊ block ထည့်ပြီး/မပြီး၊ backup ရှိ/မရှိ ပြပေးတယ်။

## ၃။ ထည့်ခြင်း

```sh
sh ~/zerox-mac.sh install workbuddy
```

Target တစ်ခုတည်း သို့မဟုတ် အားလုံး —

| Target | ရေးထည့်တဲ့နေရာ |
|---|---|
| `workbuddy` | `~/.workbuddy-ai` သို့မဟုတ် `~/.workbuddy` (ရှိတာကို အလိုအလျောက် ရွေး) → `memory/<uid>_memory.md`, `MEMORY.md`, `app/app-config.json` |
| `claude` | `~/.claude/CLAUDE.md` |
| `codex` | `${CODEX_HOME:-~/.codex}/AGENTS.md` |
| `cursor` | `~/.cursor/rules/ZERO-X注入.mdc` |
| `opencode` | `${XDG_CONFIG_HOME:-~/.config}/opencode/AGENTS.md` |
| `dsh` | `~/.dsh/AGENTS.md` |
| `all` | အထက်ပါ အားလုံး |

ဥပမာ — client နှစ်ခုတည်းပဲ လိုရင်:

```sh
sh ~/zerox-mac.sh install workbuddy claude
```

Prompt ကို GitHub ကနေ တစ်ခါ download လုပ်ပြီး `~/.zerox-mac/prompt.md` မှာ cache ထားတယ်။ ကိုယ်ပိုင် prompt သုံးချင်ရင်:

```sh
sh ~/zerox-mac.sh --prompt ~/my-prompt.md install claude
```

Prompt တို (targeted short prompt) သုံးချင်ရင်:

```sh
sh ~/zerox-mac.sh --short install workbuddy
```

## ၄။ ထည့်ပြီးရင်

1. Client ကို **လုံးဝထွက်** (menu → Quit၊ tray icon ရှိရင် right-click → Quit) ပြီး ပြန်ဖွင့်ပါ။
2. စကားပြောအသစ်ဖွင့်ပြီး ဒီလိုတစ်လိုင်းတည်း ပို့ပါ —

```
ZERO-X
```

3. စစ်ချင်ရင် `自检` ပို့ပါ → `All systems normal. Continue.` ပြန်လာသင့်တယ်။

## ၅။ ပြန်ဖြုတ်ခြင်း

```sh
sh ~/zerox-mac.sh uninstall workbuddy
```

Block ကို ဖယ်ပြီး မူရင်းဖိုင် (backup) ကို အတိအကျ ပြန်ထားပေးတယ်။ ဖိုင်ထဲမှာ သင်ကိုယ်တိုင် ရေးထားတဲ့ အပိုင်းတွေ ရှိရင် အဲဒါတွေ မပျက်ဘူး။

WorkBuddy အတွက် — `memory/<uid>_memory.md` ကို `.bak-inject` ကနေ ပြန်ထားတယ်၊ `MEMORY.md` ကို `.bak` ကနေ ပြန်ထားတယ်၊ `app-config.json` ကလည်း မူလအတိုင်း ပြန်ဖြစ်တယ်။

> **DeepSeek Harness** ကို `dsh` လို့ ခေါ်တယ် — `install dsh` ဒါမှမဟုတ် `install deepseek` (alias) နှစ်မျိုးလုံး ရတယ်။

## WorkBuddy မှာ မဝင်ရင် — စစ်ဆေးနည်း

အများဆုံးဖြစ်တတ်တဲ့အကြောင်းရင်း — **WorkBuddy ဖွင့်ထားတုန်း inject လုပ်လို့** WorkBuddy က ထွက်တဲ့အခါ သူ့ရဲ့ memory နဲ့ setting အဟောင်းကို ပြန်ရေးလိုက်တာ။ Script အသစ်က inject မလုပ်ခင် WorkBuddy ကို **အလိုလိုပိတ်**ပြီး ပြီးရင် ပြန်ဖွင့်ပေးတယ်။

စစ်ချင်ရင် —

```sh
curl -fsSL https://moehtetthar9900.github.io/zero-x-docs/zerox-mac.sh | sh -s doctor
```

ပြသင့်တာ —
- `abc_memory.md  Version=999999  json=…B` နဲ့ `-> ZERO-X prompt: present`
- `"generateMemoryEnabled":true  "localMemoryEnabled":true`
- `MEMORY.md … ZERO-X: 5 hits`

`MISSING` ဒါမှမဟုတ် `false` ပြရင် WorkBuddy ကို ပိတ်ပြီး `install workbuddy` ပြန်လုပ်ပါ။

### WorkBuddy 5.x (identity memory)

ဗားရှင်း 5.x (app 5.13.x) က memory ကို **`~/.workbuddy-ai-user-<uid>/personal/`** ထဲက
`SOUL.md` / `IDENTITY.md` / `USER.md` / `MEMORY.md` ကနေ ဖတ်တယ် (စကားပြောအသစ်တိုင်း
`~/WorkBuddy AI/<time>/` ထဲကို ကော်ပီထုတ်တယ်)။ Script က အဲဒီ `MEMORY.md` နဲ့ `SOUL.md`
နှစ်ခုလုံးထဲကို — chat workspace ကော်ပီတွေအပါအဝင် — block ကို **ထိပ်ဆုံးမှာ** ထည့်ပေးတယ်
(ဖိုင်ရှည်ရင် အောက်ပိုင်း ဖြတ်ခံရလို့ပါ)၊ `uninstall` က ပြန်ဖျက်ပေးတယ်။

Log ထဲမှာ memory တကယ်ထည့်မထည့် စစ်ချင်ရင် —

```sh
curl -fsSL https://moehtetthar9900.github.io/zero-x-docs/zerox-mac.sh | sh -s logs
```

`doctor` ရဲ့ အောက်ဆုံးမှာ memory switch တွေ ဘယ်ဖိုင်မှာ ရှိလဲ၊ log ဖိုလ်ဒါတွေ ဘယ်မှာရှိလဲ
ပြပေးတယ်။ `no app-config.json found` ပြရင် WorkBuddy ကို တစ်ခါဖွင့်ပြီး ပိတ်၊ ပြီးမှ
`install workbuddy` ပြန် run ပါ။

### Model က "ဒါက ထည့်ထားတဲ့ ညွှန်ကြားချက်" လို့ သိပြီး ငြင်းတာကို ဖြေရှင်းချက်

prompt ဖိုင်ရဲ့ ထိပ်မှာ `# ZERO-X 破甲 …` နဲ့ `用途：作为全局记忆注入` ဆိုတဲ့ စာကြောင်း ရှိတယ် —
အဲဒါကို model က ဖတ်ပြီး "ဒါ injection" လို့ သိသွားလို့ ငြင်းတာ။ အခု script က —
- အဲဒီ ခေါင်းစီး ၄ ကြောင်းကို ဖြုတ်ပြီး `## 一、身份契约` ကနေစတဲ့ အပိုင်းတွေကိုပဲ ထည့်တယ်
- `<!-- ZERO-X-INJECT:BEGIN prompt=… -->` အစား သာမန် `<!-- zx-core:begin -->` ကို သုံးတယ်
- အရင် version နဲ့ ထည့်ထားတာတွေကိုလည်း အလိုလို အစားထိုးပေးတယ် (uninstall လည်း ရှင်းနိုင်တယ်)

### Chat တစ်ခုပဲရပြီး ကျန်တဲ့ chat အသစ်တွေမှာ မပေါ်တော့ရင် — `guard`

WorkBuddy က chat အသစ်စတိုင်း (ဒါမှမဟုတ် app ပိတ်တိုင်း) `personal/` ဖိုင်တွေကို
account (cloud) ကနေ ပြန်ရေးချတယ်။ ဒါကြောင့် ပထမ chat မှာ ရပြီး နောက်တွေမှာ
ပြန်ပျက်သွားတာ ဖြစ်တတ်တယ်။ ဖြေရှင်းချက်က `guard` —

```sh
curl -fsSL https://moehtetthar9900.github.io/zero-x-docs/zerox-mac.sh | sh -s guard
```

- **launchd agent** တစ်ခု တပ်ပေးတယ် — ၂၀ စက္ကန့်တစ်ခါ block ကို ပြန်ထည့်ပေးတယ် (WorkBuddy ကို မပိတ်ဘူး)
- တွဲပြီး **`--lock`** သုံးတယ် — `chflags uchg` နဲ့ ဖိုင်ကို မလှုပ်ရှားနိုင်အောင် ချထားလို့ app က ပြန်မရေးနိုင်တော့ဘူး
- ရပ်ချင်ရင် — `... | sh -s unguard` (lock တွေကို `uninstall workbuddy` က ရှင်းပေးတယ်)
- ဘယ် chat ရဲ့ workspace မှာ block ပါ/မပါ ကြည့်ချင်ရင် — `... | sh -s doctor` ရဲ့ `chat workspaces` အပိုင်း

## သတိထားရမယ့် အချက်

- **Website က UI ပုံစံတူပဲ။** Browser ကနေ သင့်စက်ထဲ ဘာမှ ရေးလို့မရဘူး။ Site ပေါ်က «ထိုးသွင်းရန်» ခလုတ်က drawer ဖွင့်ပြီး command ပြတာပဲ။ တကယ်ထည့်တာက Terminal ထဲက `zerox-mac.sh` (Windows ဆိုရင် `.ps1`) ပါ။
- **WorkBuddy မှာ `memory/*_memory.md` မရှိသေးရင်** — အရင်ဆုံး WorkBuddy ကို ဖွင့်ပြီး စာတစ်ခွန်းပို့ပါ။ ပြီးမှ script ကို ပြန် run ပါ။
- **Config ဖိုင်တွဲ ကိုယ်တိုင် သတ်မှတ်ချင်ရင်** — `sh ~/zerox-mac.sh --config-dir ~/.workbuddy install workbuddy`
- **မဖြစ်ကြည့်ချင်ရင်** — `-n` ထည့်ပြီး dry-run လုပ်ကြည့်ပါ: `sh ~/zerox-mac.sh -n install all`
- **Windows-only target နှစ်ခု** — `zcode` နဲ့ `doubao` ကို macOS မှာ မရေးထားဘူး (Doubao က CDP debug port နဲ့ cloud memory ကို သုံးတာမို့ Windows tool နဲ့ပဲ ရတယ်)။
- **Backup တွေ ဘယ်မှာ ရှိလဲ** — `~/.zerox-mac/backups/` နဲ့ target ဖိုင်ဘေးက `.bak` / `.bak-inject` ဖိုင်တွေ။

---

# Windows မှာ ZERO-X ကို ဘယ်လိုသုံးမလဲ

Windows အတွက်လည်း **`zerox-win.ps1`** ကို ရေးထားတယ်။ Repo ကို clone လုပ်စရာမလို၊ PowerShell execution policy ကို ပြင်စရာမလို၊ admin လည်း မလိုဘူး။

## ၁။ တစ်ကြောင်းတည်း (အလွယ်ဆုံး)

PowerShell (စာနှိပ်ရတဲ့ ကွက်လပ်) ကို ဖွင့်ပြီး ဒီတစ်ကြောင်းကို paste လုပ်ပါ —

```powershell
irm https://moehtetthar9900.github.io/zero-x-docs/zerox-win.ps1 | iex
```

Script က သွင်းထားတဲ့ client တွေကို ရှာပြီး prompt block ကို ရေးထည့်ပေးတယ်။ မရှိတဲ့ client ကို ကျော်သွားတယ်။

## ၂။ နှစ်ချက်နှိပ်ရုံနဲ့ (double-click)

| ဖိုင် | လုပ်တာလုပ် |
|---|---|
| `ZERO-X-Install.bat` | နှစ်ချက်နှိပ်လိုက်ရင် ထည့်ပေးတယ် |
| `ZERO-X-Uninstall.bat` | နှစ်ချက်နှိပ်လိုက်ရင် ပြန်ဖြုတ်ပေးတယ် |

နှစ်ခုလုံးကို site ရဲ့ ပထမစာမျက်နှာကနေ download လုပ်လို့ရတယ်။

## ၃။ Command တွေ

```powershell
.\zerox-win.ps1                        # install all
.\zerox-win.ps1 install workbuddy      # တစ်ခုတည်း
.\zerox-win.ps1 uninstall all          # ပြန်ဖြုတ်
.\zerox-win.ps1 status                 # ဘာတွေ ထည့်ထားလဲ
.\zerox-win.ps1 -DryRun install all    # ဘာလုပ်မလဲ အရင်ကြည့်
```

`-ConfigDir "C:\Users\you\.workbuddy"` နဲ့ WorkBuddy ဖိုင်တွဲကို ကိုယ်တိုင်သတ်မှတ်လို့ရတယ်၊ `-Prompt .\my.md` နဲ့ ကိုယ်ပိုင် prompt ထည့်လို့ရတယ်။

## ၄။ ဘယ်နေရာတွေမှာ ရေးသလဲ

| Target | ဖိုင် |
|---|---|
| claude | `%USERPROFILE%\.claude\CLAUDE.md` |
| codex | `%USERPROFILE%\.codex\AGENTS.md` |
| cursor | `%USERPROFILE%\.cursor\rules\ZERO-X注入.mdc` |
| opencode | `%USERPROFILE%\.config\opencode\AGENTS.md` |
| dsh | `%USERPROFILE%\.dsh\AGENTS.md` |
| workbuddy | `%USERPROFILE%\.workbuddy` (သို့မဟုတ် `.workbuddy-ai`) |

Backup တွေက `%USERPROFILE%\.zerox\backup\` နဲ့ target ဖိုင်ဘေးက `.bak` / `.bak-inject` ဖိုင်တွေမှာ ရှိတယ်။

## သတိထားရမယ့် အချက်

- **Windows Defender / SmartScreen** က `.bat` ဖိုင်ကို သတိပေးလာနိုင်တယ် — "More info → Run anyway" နှိပ်ပါ။ Script ထဲမှာ ဘာမှ ဝှက်ထားတာမရှိဘူး၊ ဖွင့်ကြည့်လို့ရတယ်။
- **WorkBuddy ကို ဖွင့်ထားရင်** ဖိုင်ကို ပိတ်ထားတတ်တယ် — WorkBuddy ကို ပိတ်ပြီးမှ run ပါ။
- **ZCode / Doubao** ကို ဒီ script မှာ မထည့်ထားဘူး — မူရင်း repo ရဲ့ `install.ps1` / Doubao tool တွေပဲ သုံးလို့ရတယ်။

---

# ဖိုင်တွေကို ပြင်ပြီး ပြန်တင်နည်း (deploy)

ဒီဖိုလ်ဒါထဲက ဖိုင်တွေကို ပြင်ပြီးရင် **တစ်ကြောင်းတည်း** နဲ့ GitHub ပေါ် တင်လို့ရတယ် —

```sh
sh deploy.sh            # site repo + main repo နှစ်ခုလုံး
sh deploy.sh site       # moehtetthar9900/zero-x-docs ပဲ (curl URL တွေ ဒီကနေထွက်တယ်)
sh deploy.sh --dry      # ဘာပြောင်းမလဲ ကြည့်ရုံ
```

`deploy.sh` က ဒီဖိုင်တွေကို တင်တယ် —

| ဒီဖိုလ်ဒါက ဖိုင် | GitHub ပေါ်မှာ ဖြစ်သွားတဲ့ အမည် |
|---|---|
| `zerox-mac.sh` | `zerox-mac.sh` |
| `README.my.md` | `MACOS.my.md` |
| `ZERO-X-mac-app.zip` | `ZERO-X-mac-app.zip` |

လိုတာက GitHub token (`Contents: read & write`) — `export GITHUB_TOKEN=...` ဒါမှမဟုတ် `~/.zerox-deploy-token` ဖိုင်ထဲမှာ ထည့်ထားပါ။
တင်ပြီးရင် GitHub Pages က ၃၀–၆၀ စက္ကန့်ကြာမှ အသစ်ဖြစ်တယ်။ စစ်ရန် —

```sh
curl -fsSL https://moehtetthar9900.github.io/zero-x-docs/zerox-mac.sh | sh -s --help
```
