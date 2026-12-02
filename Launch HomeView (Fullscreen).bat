@echo off
setlocal
cd /d "%~dp0"
set "PATH=C:\Program Files\nodejs;%PATH%"

if exist "%~dp0node_modules\electron\dist\electron.exe" (
    start "" "%~dp0node_modules\electron\dist\electron.exe" "%~dp0." --screensaver
    exit /b 0
)

if not exist "%~dp0dist\index.html" (
    call npm.cmd run build
)

powershell -NoProfile -Command "try { (New-Object Net.Sockets.TcpClient('127.0.0.1', 4175)).Close(); exit 0 } catch { exit 1 }" >nul 2>&1
if errorlevel 1 (
    start /min "Apple HomeView Media Bridge" cmd /c "node scripts\media-server.cjs"
)

powershell -NoProfile -Command "try { (New-Object Net.Sockets.TcpClient('127.0.0.1', 4173)).Close(); exit 0 } catch { exit 1 }" >nul 2>&1
if errorlevel 1 (
    start /min "Apple HomeView Server" cmd /c "node node_modules\vite\bin\vite.js preview --host 127.0.0.1 --port 4173 --strictPort"
    :waitloop
    timeout /t 1 /nobreak >nul
    powershell -NoProfile -Command "try { (New-Object Net.Sockets.TcpClient('127.0.0.1', 4173)).Close(); exit 0 } catch { exit 1 }" >nul 2>&1
    if errorlevel 1 goto waitloop
)

if exist "C:\Program Files\Google\Chrome\Application\chrome.exe" (
    start "" "C:\Program Files\Google\Chrome\Application\chrome.exe" --app=http://127.0.0.1:4173 --start-fullscreen
    exit /b 0
)

if exist "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" (
    start "" "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" --app=http://127.0.0.1:4173 --start-fullscreen
    exit /b 0
)

start "" "http://127.0.0.1:4173"
exit /b 0
