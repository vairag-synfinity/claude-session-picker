# Installs the Claude Code session picker + Desktop / Start Menu shortcut (Windows).
# Run by double-clicking install-windows.bat (no admin needed).
$ErrorActionPreference = 'Stop'

function Say($m)  { Write-Host "==> $m" -ForegroundColor Cyan }
function Warn($m) { Write-Host "!!  $m" -ForegroundColor Yellow }

$Src  = Join-Path $PSScriptRoot 'files'
$Dest = Join-Path $env:LOCALAPPDATA 'claude-picker'

# ---- find a working Python 3 (skip the Microsoft Store "python" stub)
$Py = $null
$candidates = @(
  @{ Exe = 'py';      Args = @('-3') },
  @{ Exe = 'python';  Args = @() },
  @{ Exe = 'python3'; Args = @() }
)
foreach ($c in $candidates) {
  $cmd = Get-Command $c.Exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
  if (-not $cmd) { continue }
  try {
    $out = & $cmd.Source @($c.Args + @('-c', 'import sys; print(sys.version_info[0])')) 2>$null
    if ($LASTEXITCODE -eq 0 -and "$out".Trim() -eq '3') { $Py = @{ Exe = $cmd.Source; Args = $c.Args }; break }
  } catch { }
}
if (-not $Py) {
  Warn 'Python 3 is required. Install it with:  winget install Python.Python.3.12'
  Warn 'then run this installer again.'
  exit 1
}

Write-Host ''; Write-Host '  ◆ Claude Session Picker  ' -ForegroundColor DarkYellow -NoNewline; Write-Host 'by vairag-dev' -ForegroundColor Gray; Write-Host ''
Say 'Installing files'
New-Item -ItemType Directory -Force -Path $Dest | Out-Null
Copy-Item (Join-Path $Src 'claude-pick')     (Join-Path $Dest 'claude-pick.py') -Force
Copy-Item (Join-Path $Src 'icon.ico') (Join-Path $Dest 'claude-session-picker.ico') -Force

Say 'Hooking into PowerShell startup'
$pyExe  = $Py.Exe -replace "'", "''"
$pyArgs = ($Py.Args | ForEach-Object { "'$_'" }) -join ' '
$block = @"
# >>> claude-picker >>>
function claude {
  if (`$args.Count -eq 0 -and -not [Console]::IsInputRedirected -and -not [Console]::IsOutputRedirected) {
    & '$pyExe' $pyArgs "`$env:LOCALAPPDATA\claude-picker\claude-pick.py"
  } else {
    `$real = Get-Command claude -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (`$real) { & `$real.Source @args } else { Write-Error 'Claude Code is not installed / not on PATH.' }
  }
}
# <<< claude-picker <<<
"@

$docs = [Environment]::GetFolderPath('MyDocuments')
$profiles = @(
  (Join-Path $docs 'WindowsPowerShell\Microsoft.PowerShell_profile.ps1'),  # Windows PowerShell 5
  (Join-Path $docs 'PowerShell\Microsoft.PowerShell_profile.ps1')          # PowerShell 7 (pwsh)
)
foreach ($p in $profiles) {
  New-Item -ItemType Directory -Force -Path (Split-Path $p) | Out-Null
  $existing = if (Test-Path $p) { Get-Content $p -Raw } else { '' }
  if ($existing -notmatch '# >>> claude-picker >>>') {
    Add-Content -Path $p -Value "`r`n$block" -Encoding UTF8
    Write-Host "    added to $p"
  } else {
    # replace old block (e.g. Python path changed)
    $new = [regex]::Replace($existing, '(?s)# >>> claude-picker >>>.*?# <<< claude-picker <<<', [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $block.Trim() })
    Set-Content -Path $p -Value $new -Encoding UTF8
    Write-Host "    updated $p"
  }
}

# PowerShell profiles do not load under the default "Restricted" policy.
$policy = Get-ExecutionPolicy
if ($policy -in @('Restricted', 'AllSigned', 'Undefined')) {
  try {
    Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force
    Write-Host '    set PowerShell execution policy (CurrentUser) to RemoteSigned so the profile can load'
  } catch {
    Warn "Could not change execution policy ($policy). The 'claude' picker needs it to load:"
    Warn '  Set-ExecutionPolicy -Scope CurrentUser RemoteSigned'
  }
}

Say 'Creating shortcuts'
$wsh  = New-Object -ComObject WScript.Shell
$ps   = (Get-Command powershell.exe).Source
$targets = @(
  (Join-Path ([Environment]::GetFolderPath('Desktop'))  'Claude Code.lnk'),
  (Join-Path ([Environment]::GetFolderPath('Programs')) 'Claude Code.lnk')   # Start Menu
)
foreach ($t in $targets) {
  $lnk = $wsh.CreateShortcut($t)
  $lnk.TargetPath       = $ps
  $lnk.Arguments        = '-NoExit -Command claude'
  $lnk.WorkingDirectory = $env:USERPROFILE
  $lnk.IconLocation     = (Join-Path $Dest 'claude-session-picker.ico') + ',0'
  $lnk.Description      = 'Claude Session Picker by vairag-dev'
  $lnk.Save()
  Write-Host "    $t"
}

if (-not (Get-Command claude -CommandType Application -ErrorAction SilentlyContinue)) {
  Warn 'Claude Code itself is not installed on this PC. Install it with (in PowerShell):'
  Warn '  irm https://claude.ai/install.ps1 | iex'
}

Say "Done. Open a new PowerShell window and type: claude   (or double-click 'Claude Code' on the Desktop)"
