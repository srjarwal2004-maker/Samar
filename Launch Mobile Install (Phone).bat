@echo off
setlocal
cd /d "%~dp0"
set "PATH=C:\Program Files\nodejs;%PATH%"

if not exist "%~dp0dist\index.html" (
    call npm.cmd run build
)

echo ============================================================
echo  Apple HomeView - Android Phone App Server (PWA + Icon)
echo ============================================================
echo.
powershell -NoProfile -Command "$ips = Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' } | Select-Object -ExpandProperty IPAddress; foreach ($ip in $ips) { Write-Host ('  Open on Android Chrome:  http://' + $ip + ':4173') -ForegroundColor Cyan }"
echo.
echo  On Android Chrome: tap Menu (3 dots) -> "Add to Home screen" / "Install app"
echo  Your minimal HomeView app icon will install onto your home screen.
echo ============================================================
echo.

powershell -NoProfile -Command "try { (New-Object Net.Sockets.TcpClient('127.0.0.1', 4175)).Close(); exit 0 } catch { exit 1 }" >nul 2>&1
if errorlevel 1 (
    start /min "Apple HomeView Media Bridge" cmd /c "node scripts\media-server.cjs"
)

node node_modules\vite\bin\vite.js preview --host 0.0.0.0 --port 4173
pause
