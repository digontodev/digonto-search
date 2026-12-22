# =============================================================================
#  Digonto Search - your own private search engine (SearXNG) on Windows 10/11 (Intel/AMD or ARM)
#  Easiest: download install.cmd from the Releases page and double-click it. Or in PowerShell:
#     irm https://github.com/digontodev/digonto-search/releases/latest/download/install.ps1 | iex
#  Runs in Docker Desktop (SearXNG needs Linux; Docker Desktop gives it a small Linux inside Windows).
#  Then search on http://127.0.0.1:8888 - browser search engine: http://127.0.0.1:8888/search?q=%s
# =============================================================================
param([string]$Action = "install")
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$D = Join-Path $env:LOCALAPPDATA "Digonto Search"
function Say($t) { Write-Host "==> $t" -ForegroundColor Magenta }
function HasDocker { return [bool](Get-Command docker -ErrorAction SilentlyContinue) }
$env:Path += ";$env:ProgramFiles\Docker\Docker\resources\bin"

if ($Action -eq "remove") {
  if (HasDocker) { docker rm -f searxng 2>$null | Out-Null }
  Say "Digonto Search removed (settings kept in $D)."
  return
}

if (-not (HasDocker)) {
  if (Get-Command winget -ErrorAction SilentlyContinue) {
    Say "Installing Docker Desktop (winget) - Windows may ask for permission and a restart"
    winget install -e --id Docker.DockerDesktop --accept-package-agreements --accept-source-agreements
    $env:Path += ";$env:ProgramFiles\Docker\Docker\resources\bin"
  }
  if (-not (HasDocker)) {
    Start-Process "https://www.docker.com/products/docker-desktop/"
    throw "Digonto Search needs Docker Desktop. Install it (the page just opened), restart if it asks, start it once, then run this again."
  }
}
docker info 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) {
  Say "Starting Docker Desktop ..."
  $dd = Join-Path $env:ProgramFiles "Docker\Docker\Docker Desktop.exe"
  if (Test-Path $dd) { Start-Process $dd }
  for ($i = 0; $i -lt 90; $i++) { docker info 2>$null | Out-Null; if ($LASTEXITCODE -eq 0) { break }; Start-Sleep 2 }
  docker info 2>$null | Out-Null
  if ($LASTEXITCODE -ne 0) { throw "Docker Desktop did not start. Open it once (accept its terms; it may ask to restart Windows), then run this again." }
}

New-Item -ItemType Directory -Force $D | Out-Null
$cfg = Join-Path $D "settings.yml"
if (-not (Test-Path $cfg)) {
  Say "The Digonto settings"
  $t = (Invoke-WebRequest "https://github.com/digontodev/digonto-search/releases/latest/download/settings.yml" -UseBasicParsing).Content
  if ($t -is [byte[]]) { $t = [Text.Encoding]::UTF8.GetString($t) }
  $b = New-Object byte[] 32; [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b)
  $secret = -join ($b | ForEach-Object { $_.ToString("x2") })
  [IO.File]::WriteAllText($cfg, $t.Replace("__SECRET__", $secret).Replace("`r`n", "`n"), (New-Object Text.UTF8Encoding $false))
} else {
  Say "Keeping your settings ($cfg)"
}
Say "Getting SearXNG"
docker pull -q searxng/searxng:latest | Out-Null
docker rm -f searxng 2>$null | Out-Null
docker run -d --name searxng --restart unless-stopped -p 127.0.0.1:8888:8080 -v "${D}:/etc/searxng:rw" `
  --cap-drop ALL --cap-add CHOWN --cap-add SETGID --cap-add SETUID searxng/searxng:latest | Out-Null
$ok = $false
for ($i = 0; $i -lt 40; $i++) {
  try { Invoke-WebRequest "http://127.0.0.1:8888/" -UseBasicParsing -TimeoutSec 3 | Out-Null; $ok = $true; break } catch { Start-Sleep 2 }
}
if ($ok) {
  Say "Digonto Search runs on http://127.0.0.1:8888"
  Write-Host "   Browser search engine: http://127.0.0.1:8888/search?q=%s"
  Write-Host "   It starts again with Docker Desktop (Docker Desktop > Settings > General > Start when you sign in)."
} else {
  throw "not answering yet - check: docker logs searxng"
}
