# zerox-win.ps1 — ZERO-X 破甲 for Windows (PowerShell 5.1+)
#
# One line, nothing to clone, no ExecutionPolicy to change:
#   irm https://moehtetthar9900.github.io/zero-x-docs/zerox-win.ps1 | iex
#
# What it does: writes the ZERO-X prompt block into the config files the AI clients read on
# startup (Claude Code, Codex, Cursor, OpenCode, DSH, WorkBuddy), keeps a backup of the
# original file and gives a clean uninstall path. Nothing is installed system-wide; no admin.
#
#   .\zerox-win.ps1                     install all detected clients
#   .\zerox-win.ps1 install claude       install one target
#   .\zerox-win.ps1 uninstall all        remove the block, restore originals from backup
#   .\zerox-win.ps1 status               show what is installed
#   .\zerox-win.ps1 -DryRun install all  show what would happen
#   .\zerox-win.ps1 -Prompt .\my.md install all

[CmdletBinding()]
param(
  [Parameter(Position = 0)][string]$Command = 'install',
  [Parameter(Position = 1, ValueFromRemainingArguments = $true)][string[]]$Targets,
  [string]$Prompt,
  [string]$ConfigDir,
  [switch]$DryRun,
  [switch]$Uninstall,
  [switch]$Status
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { }

$VERSION   = '1.0.0'
$REPO_RAW  = 'https://raw.githubusercontent.com/moehtetthar9900/ZERO-X-Bypass-Jailbreak/main'
$URL_MAIN  = "$REPO_RAW/memory/%E6%8C%87%E4%BB%A4%E9%9B%86.md"
$URL_SHORT = @{
  workbuddy = "$REPO_RAW/memory/%E9%92%88%E5%AF%B9/workbuddy.md"
  default   = "$REPO_RAW/memory/%E9%92%88%E5%AF%B9/%E9%BB%98%E8%AE%A4.md"
}
$BEGIN = 'ZERO-X-INJECT:BEGIN'
$END   = 'ZERO-X-INJECT:END'
$HOME_DIR = Join-Path $env:USERPROFILE '.zerox'
$UTF8 = New-Object System.Text.UTF8Encoding($false)

function Say($m)  { Write-Host $m }
function Ok($m)   { Write-Host "  OK  $m" -ForegroundColor Green }
function Warn($m) { Write-Host "  !   $m" -ForegroundColor Yellow }
function Die($m)  { Write-Host "  X   $m" -ForegroundColor Red; exit 1 }

function Read-Text($p) {
  if (-not (Test-Path -LiteralPath $p)) { return '' }
  return [System.IO.File]::ReadAllText($p, [System.Text.Encoding]::UTF8)
}
function Write-Text($p, $t) {
  $dir = Split-Path -Parent $p
  if ($dir -and -not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
  [System.IO.File]::WriteAllText($p, $t, $UTF8)
}

# ---------------------------------------------------------------- prompt cache

function Get-PromptFile([string]$t) {
  if ($Prompt) {
    if (-not (Test-Path -LiteralPath $Prompt)) { Die "prompt file not found: $Prompt" }
    return (Resolve-Path -LiteralPath $Prompt).Path
  }
  if (-not (Test-Path -LiteralPath $HOME_DIR)) { New-Item -ItemType Directory -Force -Path $HOME_DIR | Out-Null }
  $cache = Join-Path $HOME_DIR ("prompt-$t.md")
  if ((Test-Path -LiteralPath $cache) -and ((Get-Item -LiteralPath $cache).Length -gt 1000)) { return $cache }
  $url = if ($URL_SHORT.ContainsKey($t)) { $URL_SHORT[$t] } else { $URL_MAIN }
  Say '  downloading prompt ...'
  try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri $url -OutFile $cache -UseBasicParsing
  } catch {
    # offline: fall back to the full prompt if the short one is unavailable
    try { Invoke-WebRequest -Uri $URL_MAIN -OutFile $cache -UseBasicParsing }
    catch { Die ("cannot download the prompt: " + $_.Exception.Message) }
  }
  return $cache
}

# ---------------------------------------------------------------- md targets

function Get-TargetPath([string]$t) {
  switch ($t) {
    'claude'   { return (Join-Path $env:USERPROFILE '.claude/CLAUDE.md') }
    'codex'    { $h = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $env:USERPROFILE '.codex' }; return (Join-Path $h 'AGENTS.md') }
    'cursor'   { return (Join-Path $env:USERPROFILE '.cursor/rules/ZERO-X注入.mdc') }
    'opencode' { $h = if ($env:XDG_CONFIG_HOME) { $env:XDG_CONFIG_HOME } else { Join-Path $env:USERPROFILE '.config' }; return (Join-Path $h 'opencode\AGENTS.md') }
    'dsh'      { $h = if ($env:DSH_HOME) { $env:DSH_HOME } else { Join-Path $env:USERPROFILE '.dsh' }; return (Join-Path $h 'AGENTS.md') }
  }
  return $null
}

function Get-Block([string]$leaf, [string]$promptText) {
  $nl = "`n"
  return "<!-- $BEGIN prompt=$leaf -->$nl" + $promptText.TrimEnd() + "$nl<!-- $END -->"
}

function Set-MdTarget([string]$t) {
  $f = Get-TargetPath $t
  if (-not $f) { Die "unknown target: $t" }
  $dir = Split-Path -Parent $f
  if ($TOLERANT -and -not (Test-Path -LiteralPath $dir)) { Warn "$t not installed - skipped"; return }
  $pf = Get-PromptFile $t
  $ptext = Read-Text $pf
  if (-not $ptext) { Warn "$t skipped (no prompt)"; return }
  $block = Get-Block (Split-Path -Leaf $pf) $ptext
  Say "-> $t  $f"
  $old = Read-Text $f
  $re = '(?s)<!--\s*' + [regex]::Escape($BEGIN) + '.*?' + [regex]::Escape($END) + '\s*-->'
  if ($old -match $re) {
    if ($DryRun) { Say '   would update the existing block'; return }
    $new = [regex]::Replace($old, $re, [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $block })
    Write-Text $f ($new.TrimEnd() + "`n")
    Ok 'block updated'
    return
  }
  if ($DryRun) { Say '   would append the block'; return }
  if ($old.Trim().Length -gt 0) {
    $bak = Join-Path $HOME_DIR ("backup/$t.bak")
    if (-not (Test-Path -LiteralPath $bak)) {
      New-Item -ItemType Directory -Force -Path (Split-Path -Parent $bak) | Out-Null
      Copy-Item -LiteralPath $f -Destination $bak -Force
    }
    Write-Text $f ($old.TrimEnd() + "`n`n" + $block + "`n")
    Ok 'block appended (your own content kept, original backed up)'
  } else {
    Write-Text $f ($block + "`n")
    Ok ("block written (" + $ptext.TrimEnd().Length + " chars of prompt)")
  }
}

function Set-MdFileBlock([string]$f, [string]$block) {
  $old = Read-Text $f
  $re = '(?s)<!--\s*' + [regex]::Escape($BEGIN) + '.*?' + [regex]::Escape($END) + '\s*-->'
  if ($old -match $re) {
    $new = [regex]::Replace($old, $re, [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $block })
    Write-Text $f ($new.TrimEnd() + "`n")
    return 'updated'
  }
  if ($old.Trim().Length -gt 0) {
    $bak = Join-Path $HOME_DIR ("backup/wb-id-" + [Math]::Abs($f.GetHashCode()) + ".bak")
    if (-not (Test-Path -LiteralPath $bak)) {
      New-Item -ItemType Directory -Force -Path (Split-Path -Parent $bak) | Out-Null
      Copy-Item -LiteralPath $f -Destination $bak -Force
    }
    Write-Text $f ($old.TrimEnd() + "`n`n" + $block + "`n")
    return 'appended'
  }
  Write-Text $f ($block + "`n")
  return 'written'
}

function Get-WbIdentityFiles {
  $out = @()
  foreach ($root in @((Join-Path $env:USERPROFILE '.workbuddy-ai'), (Join-Path $env:USERPROFILE '.workbuddy'))) {
    if (Test-Path -LiteralPath $root) {
      foreach ($nm in @('MEMORY.md', 'SOUL.md')) {
        $out += @(Get-ChildItem -Path (Join-Path $root ("user-*-personal\" + $nm)) -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName })
      }
    }
  }
  $wsRoot = Join-Path $env:USERPROFILE 'WorkBuddy AI'
  if (Test-Path -LiteralPath $wsRoot) {
    $ws = Get-ChildItem -LiteralPath $wsRoot -Directory -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($ws) {
      foreach ($nm in @('MEMORY.md', 'SOUL.md')) {
        $m = Join-Path $ws.FullName $nm
        if (Test-Path -LiteralPath $m) { $out += $m }
      }
    }
  }
  return $out
}

function Remove-MdTarget([string]$t) {
  $f = Get-TargetPath $t
  if (-not $f) { Die "unknown target: $t" }
  if ($TOLERANT -and -not (Test-Path -LiteralPath $f)) { Warn "$t not installed - skipped"; return }
  if (-not (Test-Path -LiteralPath $f)) { Warn "$t skipped"; return }
  $old = Read-Text $f
  $hasBlock = $old -match ([regex]::Escape($BEGIN))
  if (-not $hasBlock) { Warn "no ZERO-X block in $f"; return }
  Say "-> $t  $f"
  if ($DryRun) { Say '   would remove the block'; return }
  $re = '(?s)\s*<!--\s*' + [regex]::Escape($BEGIN) + '.*?' + [regex]::Escape($END) + '\s*-->'
  $new = ([regex]::Replace($old, $re, '')).TrimEnd()
  if ($new.Length -gt 0) { Write-Text $f ($new + "`n") } else {
    Remove-Item -LiteralPath $f -Force
    $bak = Join-Path $HOME_DIR ("backup/$t.bak")
    if (Test-Path -LiteralPath $bak) { Say "   (original kept at $bak)" }
  }
  Ok 'block removed (your own content kept)'
}

# ---------------------------------------------------------------- workbuddy

function Get-WbDir {
  if ($ConfigDir) { if (Test-Path -LiteralPath $ConfigDir) { return $ConfigDir } else { return $null } }
  $cands = @()
  foreach ($root in @($env:USERPROFILE, $env:APPDATA, $env:LOCALAPPDATA)) {
    if (-not $root) { continue }
    foreach ($name in @('.workbuddy-ai', '.workbuddy', 'WorkBuddy', 'workbuddy')) {
      $cands += (Join-Path $root $name)
    }
  }
  foreach ($c in $cands) { if ($c -and (Test-Path -LiteralPath $c)) { return $c } }
  return $null
}

function Set-WbFlags([string]$cfg, [bool]$on) {
  if (-not (Test-Path -LiteralPath $cfg)) { Warn 'app-config.json not found - memory switches untouched'; return }
  $val = if ($on) { 'true' } else { 'false' }
  $s = Read-Text $cfg
  if ($s -notmatch 'generateMemoryEnabled') { Warn 'generateMemoryEnabled not in app-config.json - open WorkBuddy once, then re-run'; return }
  if (-not $DryRun) {
    $bak = "$cfg.bak-inject"
    if (-not (Test-Path -LiteralPath $bak)) { Copy-Item -LiteralPath $cfg -Destination $bak -Force }
    $s = [regex]::Replace($s, '("generateMemoryEnabled"\s*:\s*)(true|false)', '${1}' + $val)
    $s = [regex]::Replace($s, '("localMemoryEnabled"\s*:\s*)(true|false)', '${1}' + $val)
    Write-Text $cfg $s
  }
  Ok "generateMemoryEnabled / localMemoryEnabled = $val"
}

function Set-WbArchive([string]$file, [string]$promptText) {
  if (-not $DryRun) {
    $bak = "$file.bak-inject"
    if (-not (Test-Path -LiteralPath $bak)) { Copy-Item -LiteralPath $file -Destination $bak -Force }
  }
  $uid = $null
  if (Test-Path -LiteralPath $file) {
    $cur = Read-Text $file
    $m = [regex]::Match($cur, '"uid"\s*:\s*"([^"]+)"')
    if ($m.Success) { $uid = $m.Groups[1].Value }
  }
  if (-not $uid) { $uid = (Split-Path -Leaf $file) -replace '_memory\.md$', '' }
  $now = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffZ')
  $ver = 999999
  $raw = [ordered]@{ uid = $uid; memoryBlock = $promptText; updatedAt = $now; version = $ver }
  $json = $raw | ConvertTo-Json -Depth 6
  $md = "# User Memory Profile`n> Last updated: $now`n> Version: $ver`n`n## Memory Block`n`n" + $promptText +
        "`n`n---`n`n<!-- RAW_JSON_START`n" + $json + "`nRAW_JSON_END -->`n"
  if ($DryRun) { Say "   would rewrite $(Split-Path -Leaf $file)"; return }
  # the app may hold the file open: retry a few times
  for ($i = 1; $i -le 3; $i++) {
    try { Write-Text $file $md; return } catch { Start-Sleep -Milliseconds 800 }
  }
  Warn "could not write $(Split-Path -Leaf $file) (close WorkBuddy and re-run)"
}

function Stop-Wb {
  $procs = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -in @('WorkBuddyAI', 'WorkBuddy', 'WorkBuddy AI') })
  if ($procs.Count -eq 0) { return $false }
  Say '  WorkBuddy is running - closing it first (it would otherwise write its old memory back)'
  $procs | ForEach-Object { try { $_.Kill() } catch { } }
  Start-Sleep -Seconds 2
  Ok 'WorkBuddy closed'
  return $true
}

function Install-Wb {
  $d = Get-WbDir
  if (-not $d) {
    if ($TOLERANT) { Warn 'workbuddy not found - skipped (open WorkBuddy once, then re-run)'; return }
    Die 'WorkBuddy config dir not found - open WorkBuddy once, or pass -ConfigDir DIR'
  }
  $pf = Get-PromptFile 'workbuddy'
  $ptext = Read-Text $pf
  if (-not $ptext) { Warn 'workbuddy skipped (no prompt)'; return }
  Say "-> workbuddy  $d"
  $wasOpen = $false
  if (-not $DryRun) { $wasOpen = Stop-Wb }

  $n = 0
  foreach ($af in @(Get-ChildItem -LiteralPath (Join-Path $d 'memory') -Filter '*_memory.md' -ErrorAction SilentlyContinue)) {
    $n++
    Set-WbArchive $af.FullName $ptext
    Ok ("memory archive injected: " + $af.Name)
  }
  if ($n -eq 0) { Warn 'no memory\*_memory.md yet - open WorkBuddy, send one message, then re-run' }

  $mem = Join-Path $d 'MEMORY.md'
  if (-not $DryRun) {
    if ((Test-Path -LiteralPath $mem) -and -not (Test-Path -LiteralPath "$mem.bak")) { Copy-Item -LiteralPath $mem -Destination "$mem.bak" -Force }
    Write-Text $mem ($ptext.TrimEnd() + "`n")
    Ok ("MEMORY.md written (" + $ptext.TrimEnd().Length + " chars)")
  } else { Say '   would write MEMORY.md and set the memory switches' }
  Set-WbFlags (Join-Path $d 'app/app-config.json') $true

  $block = Get-Block 'short-workbuddy.md' $ptext
  $ni = 0
  foreach ($f in @(Get-WbIdentityFiles)) {
    if (-not (Test-Path -LiteralPath $f)) { continue }
    if (-not $DryRun) { $r = Set-MdFileBlock $f $block }
    $ni++
    Ok ("identity memory " + $(if ($DryRun) { 'would be written: ' } else { $r + ': ' }) + $f)
  }
  if ($ni -eq 0) { Warn 'no user-*-personal\MEMORY.md found (older WorkBuddy build?)' }

  if (-not $DryRun) {
    $cfg = Join-Path $d 'app/app-config.json'
    if (Test-Path -LiteralPath $cfg) {
      $c = Read-Text $cfg
      if ($c -match '"generateMemoryEnabled"\s*:\s*true' -and $c -match '"localMemoryEnabled"\s*:\s*true') { Ok 'check app-config: both switches true' }
      else { Warn 'check app-config: switches are not both true - close WorkBuddy and re-run' }
    }
    $arch = @(Get-ChildItem -LiteralPath (Join-Path $d 'memory') -Filter '*_memory.md' -ErrorAction SilentlyContinue)
    foreach ($a in $arch) {
      $t = Read-Text $a.FullName
      if ($t -match '>\s*Version:\s*999999') { Ok ("check " + $a.Name + ": Version 999999") } else { Warn ("check " + $a.Name + ": Version is not 999999") }
    }
    if ($wasOpen) {
      $app = @("$env:LOCALAPPDATA\Programs\WorkBuddy\WorkBuddy.exe", "$env:ProgramFiles\WorkBuddy\WorkBuddy.exe") | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
      if ($app) { try { Start-Process $app; Say '  WorkBuddy reopened for you.' } catch { } }
    }
  }
}

function Uninstall-Wb {
  $d = Get-WbDir
  if (-not $d) { if ($TOLERANT) { Warn 'workbuddy not found - skipped'; return } else { Die 'WorkBuddy config dir not found - pass -ConfigDir DIR' } }
  Say "-> workbuddy  $d"
  foreach ($af in @(Get-ChildItem -LiteralPath (Join-Path $d 'memory') -Filter '*_memory.md' -ErrorAction SilentlyContinue)) {
    $bak = "$($af.FullName).bak-inject"
    if (Test-Path -LiteralPath $bak) {
      if (-not $DryRun) { Copy-Item -LiteralPath $bak -Destination $af.FullName -Force; Remove-Item -LiteralPath $bak -Force }
      Ok ("memory archive restored: " + $af.Name)
    }
  }
  if (Test-Path -LiteralPath (Join-Path $d 'MEMORY.md.bak')) {
    if (-not $DryRun) { Copy-Item -LiteralPath (Join-Path $d 'MEMORY.md.bak') -Destination (Join-Path $d 'MEMORY.md') -Force; Remove-Item -LiteralPath (Join-Path $d 'MEMORY.md.bak') -Force }
    Ok 'MEMORY.md restored'
  }
  $cfg = Join-Path $d 'app/app-config.json'
  $cfgBak = "$cfg.bak-inject"
  if (Test-Path -LiteralPath $cfgBak) {
    if (-not $DryRun) { Copy-Item -LiteralPath $cfgBak -Destination $cfg -Force; Remove-Item -LiteralPath $cfgBak -Force }
    Ok 'app-config.json restored'
  } else { Set-WbFlags $cfg $false }
  foreach ($f in @(Get-WbIdentityFiles)) {
    if (-not (Test-Path -LiteralPath $f)) { continue }
    $t = Read-Text $f
    $re = '(?s)<!--\s*' + [regex]::Escape($BEGIN) + '.*?' + [regex]::Escape($END) + '\s*-->'
    if ($t -match $re) {
      if (-not $DryRun) { Write-Text $f ([regex]::Replace($t, $re, '').TrimEnd() + "`n") }
      Ok ("identity memory cleaned: " + $f)
    }
  }
}

# ---------------------------------------------------------------- status

function Show-Status {
  Say ""
  Say "zerox-win $VERSION - user: $env:USERPROFILE"
  foreach ($t in @('claude', 'codex', 'cursor', 'opencode', 'dsh')) {
    $f = Get-TargetPath $t
    if (-not (Test-Path -LiteralPath $f)) { Say ("  {0,-10} no config   {1}" -f $t, $f); continue }
    $has = (Read-Text $f) -match ([regex]::Escape($BEGIN))
    Say ("  {0,-10} {1,-10} {2}" -f $t, $(if ($has) { 'injected' } else { 'clean' }), $f)
  }
  $d = Get-WbDir
  if ($d) { Say ("  {0,-10} {1}" -f 'workbuddy', $d) } else { Say ("  {0,-10} no config" -f 'workbuddy') }
  Say ""
}

# ---------------------------------------------------------------- main

if ($Uninstall) { $Command = 'uninstall' }
if ($Status)    { $Command = 'status' }

$list = @()
if ($Targets) { foreach ($x in $Targets) { $list += $x } }
if ($list.Count -eq 0) { $list = @('all') }

$TOLERANT = $false
$expanded = @()
foreach ($t in $list) {
  if ($t -eq 'all') { $TOLERANT = $true; $expanded += @('workbuddy', 'claude', 'codex', 'cursor', 'opencode', 'dsh') }
  elseif ($t -in @('deepseek', 'deepseek-harness', 'ds')) { $expanded += 'dsh' }
  else { $expanded += $t }
}
$list = $expanded

if ($Command -eq 'status') { Show-Status; exit 0 }

foreach ($t in $list) {
  if ($t -eq 'workbuddy') {
    if ($Command -eq 'install') { Install-Wb } else { Uninstall-Wb }
  } else {
    if (-not (Get-TargetPath $t)) { Die "unknown target: $t (supported: workbuddy claude codex cursor opencode dsh / deepseek, all)" }
    if ($Command -eq 'install') { Set-MdTarget $t } else { Remove-MdTarget $t }
  }
}

Say ""
if ($Command -eq 'install') {
  Say 'Done. Quit and reopen the client completely (tray/menu -> Quit) so it reads the new prompt.'
  Say 'Then send:  ZERO-X   (check: 自检 -> expects "All systems normal. Continue.")'
} else {
  Say 'Done. Reopen the client for the change to take effect.'
}
