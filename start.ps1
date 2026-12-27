Write-Host "=== THSD Multitech - Démarrage ===" -ForegroundColor Cyan

$root = $PSScriptRoot

foreach ($dir in @('', 'server', 'client')) {
  $target = if ($dir) { Join-Path $root $dir } else { $root }
  if (-not (Test-Path (Join-Path $target 'node_modules'))) {
    Write-Host "Installation des dépendances : $dir" -ForegroundColor Yellow
    Push-Location $target
    npm install
    Pop-Location
  }
}

if (-not (Test-Path (Join-Path $root '.env'))) {
  Write-Host "Attention : .env absent, copiez .env.example vers .env" -ForegroundColor Yellow
}

$mysqlCandidates = @(
  "C:\Program Files\MySQL\MySQL Server 8.4\bin\mysqld.exe",
  "C:\Program Files\MySQL\MySQL Server 8.3\bin\mysqld.exe",
  "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqld.exe"
)
$mysqld = $mysqlCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
$datadir = "C:\ProgramData\MySQL\MySQL Server 8.4\Data"
$mysql = $null
$mysqlRunning = Get-NetTCPConnection -LocalPort 3306 -State Listen -ErrorAction SilentlyContinue

if (-not $mysqlRunning) {
  if ($mysqld -and (Test-Path $datadir)) {
    Write-Host "[0/3] Démarrage de MySQL (port 3306)..." -ForegroundColor Yellow
    $mysql = Start-Process -FilePath $mysqld -ArgumentList "--datadir=$datadir", "--port=3306" -WindowStyle Hidden -PassThru
    Start-Sleep -Seconds 3
  } else {
    Write-Host "[0/3] MySQL introuvable : démarrez le service MySQL ou configurez DATABASE_URL" -ForegroundColor Red
  }
} else {
  Write-Host "[0/3] MySQL déjà actif sur le port 3306" -ForegroundColor Green
}

Write-Host "[1/3] Démarrage du backend (port 5000)..." -ForegroundColor Yellow
$backend = Start-Process -FilePath "node" -WorkingDirectory "$root\server" -ArgumentList "index.js" -WindowStyle Hidden -PassThru
Start-Sleep -Seconds 2

Write-Host "[2/3] Démarrage du frontend (port 5174)..." -ForegroundColor Yellow
$frontend = Start-Process -FilePath "$root\client\node_modules\.bin\vite.cmd" -WorkingDirectory "$root\client" -ArgumentList "--host", "--port", "5174" -WindowStyle Hidden -PassThru
Start-Sleep -Seconds 2

Write-Host ""
Write-Host "=== Services démarrés ===" -ForegroundColor Green
Write-Host "Frontend : http://localhost:5174" -ForegroundColor Cyan
Write-Host "Backend  : http://localhost:5000/api/health" -ForegroundColor Cyan
Write-Host "Admin    : http://localhost:5174/login" -ForegroundColor Cyan
Write-Host ""
Write-Host "Identifiants admin : voir ADMIN_EMAIL / ADMIN_PASSWORD dans .env" -ForegroundColor Yellow
Write-Host "(défauts en développement : admin@thsd-multitech.com / admin123)" -ForegroundColor DarkGray
Write-Host ""
Write-Host "Appuyez sur une touche pour arrêter les serveurs..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyUp")

Write-Host "Arrêt des serveurs..." -ForegroundColor Red
Stop-Process -Id $backend.Id -Force -ErrorAction SilentlyContinue
Stop-Process -Id $frontend.Id -Force -ErrorAction SilentlyContinue
if ($mysql) { Stop-Process -Id $mysql.Id -Force -ErrorAction SilentlyContinue }
Write-Host "Serveurs arrêtés." -ForegroundColor Green
