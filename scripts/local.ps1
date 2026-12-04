# 내 PC 에서 서버(api · 8000)와 웹(web · 3000)을 한 번에 켜고 끕니다.
# api\.env 가 로컬 DB(localhost)를 가리키면 Docker 의 DB(dev\docker-compose.yml)도 함께 켜고 끕니다.
#   켜기:  .\start.cmd   (또는 powershell -ExecutionPolicy Bypass -File scripts\local.ps1 start)
#   끄기:  .\stop.cmd
#   상태:  powershell -ExecutionPolicy Bypass -File scripts\local.ps1 status
# 처음 켤 때 설치가 안 돼 있으면(.venv, node_modules) 먼저 설치합니다.
# 켠 프로그램 번호와 기록은 .run 폴더에 남깁니다(git 에 올라가지 않음).
param([ValidateSet("start", "stop", "status")][string]$Action = "start")

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$Run = Join-Path $Root ".run"
$Api = Join-Path $Root "api"
$Web = Join-Path $Root "web"
$Py = Join-Path $Api ".venv\Scripts\python.exe"

function Test-Port([int]$Port) {
  # 그 번호로 누가 듣고 있으면 true (켜졌는지 확인용)
  return [bool](Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue)
}

function Install-IfNeeded {
  if (-not (Test-Path $Py)) {
    Write-Host "[설치] 서버용 파이썬 가상환경(api\.venv)을 만듭니다..."
    & py -m venv (Join-Path $Api ".venv")
    & $Py -m pip install -q -r (Join-Path $Api "requirements.txt") -r (Join-Path $Api "requirements-dev.txt")
  }
  if (-not (Test-Path (Join-Path $Web "node_modules"))) {
    Write-Host "[설치] 웹 패키지(web\node_modules)를 설치합니다..."
    Push-Location $Web; try { & npm install } finally { Pop-Location }
  }
  # 설정 파일이 없으면 예시를 복사만 해 둡니다. 값은 직접 채워야 합니다(비밀 키라 대신 넣지 않음).
  foreach ($pair in @(@("$Api\.env", "$Api\.env.example"), @("$Web\.env.local", "$Web\.env.local.example"))) {
    if (-not (Test-Path $pair[0])) {
      Copy-Item $pair[1] $pair[0]
      Write-Host "[알림] $($pair[0]) 를 예시로 만들었어요. 값을 채운 뒤 다시 켜 주세요." -ForegroundColor Yellow
    }
  }
}

$Compose = Join-Path $Root "dev\docker-compose.yml"

function Test-LocalDb {
  # api\.env 의 SUPABASE_URL 이 localhost 면 내 PC 의 Docker DB(dev\docker-compose.yml)를 씁니다.
  $envFile = Join-Path $Api ".env"
  return (Test-Path $envFile) -and [bool](Select-String -Path $envFile -Pattern '^SUPABASE_URL=http://(localhost|127\.0\.0\.1)' -Quiet)
}

function Start-LocalDb {
  cmd /c "docker info >nul 2>&1"
  if ($LASTEXITCODE -ne 0) {
    $desktop = "C:\Program Files\Docker\Docker\Docker Desktop.exe"
    if (-not (Test-Path $desktop)) { throw "Docker Desktop 이 없어요. 설치하거나 api\.env 의 SUPABASE_URL 을 진짜 Supabase 주소로 바꿔 주세요." }
    Write-Host "[db] Docker Desktop 을 켜는 중... (1~2분 걸릴 수 있어요)"
    Start-Process $desktop
    for ($i = 0; $i -lt 120; $i++) {
      Start-Sleep -Seconds 2
      cmd /c "docker info >nul 2>&1"
      if ($LASTEXITCODE -eq 0) { break }
    }
    if ($LASTEXITCODE -ne 0) { throw "Docker 가 켜지지 않았어요. Docker Desktop 창을 직접 열어 확인해 주세요." }
  }
  & docker compose -f $Compose up -d --wait
  if ($LASTEXITCODE -ne 0) { throw "로컬 DB 를 켜지 못했어요. 위의 docker 메시지를 보세요." }
  Write-Host "[db] 준비됨 → http://localhost:54321" -ForegroundColor Green
}

function Start-One([string]$Name, [int]$Port, [string]$Dir, [string]$Exe, [string]$ArgLine) {
  if (Test-Port $Port) { Write-Host "[$Name] 이미 켜져 있어요 (포트 $Port)"; return }
  $p = Start-Process -FilePath $Exe -ArgumentList $ArgLine -WorkingDirectory $Dir -WindowStyle Hidden -PassThru `
    -RedirectStandardOutput "$Run\$Name.log" -RedirectStandardError "$Run\$Name.err.log"
  Set-Content "$Run\$Name.pid" $p.Id
  Write-Host "[$Name] 켜는 중... (기록: .run\$Name.log)"
}

function Wait-Port([string]$Name, [int]$Port, [int]$Seconds) {
  for ($i = 0; $i -lt $Seconds; $i++) {
    if (Test-Port $Port) { Write-Host "[$Name] 준비됨 → http://localhost:$Port" -ForegroundColor Green; return $true }
    Start-Sleep -Seconds 1
  }
  Write-Host "[$Name] $Seconds 초 안에 켜지지 않았어요. .run\$Name.err.log 를 보세요." -ForegroundColor Red
  return $false
}

function Stop-One([string]$Name, [int]$Port) {
  $pidFile = "$Run\$Name.pid"
  if (Test-Path $pidFile) {
    # /T: 자식 프로그램까지(uvicorn 의 --reload, npm 이 띄운 next) 함께 끕니다.
    cmd /c "taskkill /PID $(Get-Content $pidFile) /T /F >nul 2>&1"
    Remove-Item $pidFile
  }
  # 다른 창에서 켠 것이 남아 있어도 끄도록, 그 포트를 쓰는 프로그램도 정리합니다.
  Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue |
    ForEach-Object { cmd /c "taskkill /PID $($_.OwningProcess) /T /F >nul 2>&1" }
  Write-Host "[$Name] 껐어요"
}

New-Item -ItemType Directory -Force $Run | Out-Null
$env:PYTHONUTF8 = "1"

switch ($Action) {
  "start" {
    Install-IfNeeded
    if (Test-LocalDb) { Start-LocalDb }
    Start-One "api" 8000 $Api $Py "-m uvicorn main:app --reload --port 8000"
    Start-One "web" 3000 $Web "cmd.exe" "/c npm run dev"
    $apiOk = Wait-Port "api" 8000 60
    $webOk = Wait-Port "web" 3000 120
    if ($apiOk -and $webOk) {
      Write-Host "`n다 켜졌어요. 끌 때는 .\stop.cmd" -ForegroundColor Green
      Start-Process "http://localhost:3000"
    }
  }
  "stop" {
    Stop-One "web" 3000; Stop-One "api" 8000
    # 로컬 DB 는 끄기만 하고 데이터는 남깁니다(down -v 를 쓰지 않음). Docker Desktop 자체는 그대로 둡니다.
    if (Test-LocalDb) {
      cmd /c "docker info >nul 2>&1"
      if ($LASTEXITCODE -eq 0) { & docker compose -f $Compose down; Write-Host "[db] 껐어요 (데이터는 남아 있어요)" }
    }
  }
  "status" {
    foreach ($s in @(@("api", 8000), @("web", 3000))) {
      $state = if (Test-Port $s[1]) { "켜짐" } else { "꺼짐" }
      Write-Host "[$($s[0])] $state (http://localhost:$($s[1]))"
    }
  }
}
