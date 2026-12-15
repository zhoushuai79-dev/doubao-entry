# doubao-entry - new host bootstrap. Three steps only: access, clone, identify.
# No host names, paths or secrets in this file.
$ErrorActionPreference = 'Stop'
$Repo = if ($env:DOUBAO_HOSTS_REPO) { $env:DOUBAO_HOSTS_REPO } else { 'zhoushuai79-dev/doubao-hosts' }

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  Write-Host 'git missing: winget install --id Git.Git -e' -ForegroundColor Yellow; exit 4
}

$dest = Join-Path $env:TEMP ("doubao-hosts-" + (Get-Date -Format 'HHmmss'))
if ($env:DOUBAO_HOSTS_URL) {
  $url = $env:DOUBAO_HOSTS_URL; Write-Host '1/3 using DOUBAO_HOSTS_URL'
} else {
  Write-Host '1/3 access: press Enter if a key/alias is configured, else paste a read-only PAT'
  $pat = Read-Host '  PAT (optional)'
  if ($pat) { $url = "https://x-access-token:$pat@github.com/$Repo.git" } else { $url = "git@github.com:$Repo.git" }
}

Write-Host "2/3 cloning to $dest"
& git clone --depth 1 --quiet $url $dest 2>$null
if ($LASTEXITCODE -ne 0) { Write-Host "clone failed: PAT needs Contents:Read on $Repo" -ForegroundColor Red; exit 4 }

Write-Host '3/3 identify'
$hc = Join-Path $dest 'tools\hostctl.ps1'
if (-not (Test-Path -LiteralPath $hc)) { Write-Host 'tools\hostctl.ps1 missing'; exit 2 }
& $hc -Identify
$rc = $LASTEXITCODE

Write-Host "repo: $dest"
switch ($rc) {
  0 { Write-Host 'registered -> continue with apply / verify per BOOT.md 2.1' }
  4 { Write-Host 'not registered -> send the fingerprint above to the owner, then rerun' -ForegroundColor Yellow }
  default { Write-Host "identify failed rc=$rc -> report the output as is" -ForegroundColor Red }
}
exit $rc
