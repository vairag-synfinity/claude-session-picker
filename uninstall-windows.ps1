# Removes the Claude Code session picker and shortcuts (Windows). Sessions are not touched.
$ErrorActionPreference = 'Continue'

Remove-Item -Recurse -Force (Join-Path $env:LOCALAPPDATA 'claude-picker') -ErrorAction SilentlyContinue
Remove-Item -Force (Join-Path ([Environment]::GetFolderPath('Desktop'))  'Claude Code.lnk') -ErrorAction SilentlyContinue
Remove-Item -Force (Join-Path ([Environment]::GetFolderPath('Programs')) 'Claude Code.lnk') -ErrorAction SilentlyContinue

$docs = [Environment]::GetFolderPath('MyDocuments')
foreach ($p in @((Join-Path $docs 'WindowsPowerShell\Microsoft.PowerShell_profile.ps1'),
                 (Join-Path $docs 'PowerShell\Microsoft.PowerShell_profile.ps1'))) {
  if (Test-Path $p) {
    $s = Get-Content $p -Raw
    $s = [regex]::Replace($s, '(?s)\r?\n?# >>> claude-picker >>>.*?# <<< claude-picker <<<\r?\n?', '')
    Set-Content -Path $p -Value $s -Encoding UTF8
  }
}
Write-Host 'Claude picker removed. Open a new PowerShell window for it to take effect.'
