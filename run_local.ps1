# تشغيل تطبيق Housing App محلياً (Windows PowerShell)

Write-Host "=== Housing App - Local Web Server ===" -ForegroundColor Cyan
Write-Host ""

$webDir = "Z:\housing-app\build\web"

if (-not (Test-Path $webDir)) {
    Write-Host "ERROR: build/web not found. Run 'flutter build web' first." -ForegroundColor Red
    exit 1
}

Write-Host "Starting local server at http://localhost:8080" -ForegroundColor Green
Write-Host "Press Ctrl+C to stop" -ForegroundColor Yellow
Write-Host ""

# Try python http server, fallback to dart
if (Get-Command python -ErrorAction SilentlyContinue) {
    Set-Location $webDir
    python -m http.server 8080
} elseif (Get-Command py -ErrorAction SilentlyContinue) {
    Set-Location $webDir
    py -m http.server 8080
} else {
    Write-Host "Python not found. Trying dart..." -ForegroundColor Yellow
    dart pub global activate dhttpd 2>$null
    dhttpd --path $webDir --port 8080
}
