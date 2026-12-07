@echo off
setlocal
cd /d "%~dp0"

echo ==========================================
echo   Publish blog
echo ==========================================
echo.

if not exist ".git" (
    echo [x] .git not found. Run this file from D:\blog
    goto end
)

git add -A
if errorlevel 1 (
    echo [x] "git add" failed. Close other git programs and try again.
    goto end
)

git diff --cached --quiet
if not errorlevel 1 (
    echo [i] No changes found. Nothing to publish.
    goto end
)

echo [1/3] Committing...
git commit -m "update blog %date% %time%"
if errorlevel 1 (
    echo [x] Commit failed.
    goto end
)

echo.
echo [2/3] Pushing to GitHub...
git push
if %errorlevel%==0 goto ok

echo.
echo [i] Direct connection failed. Trying system proxy...
set "PROXY="
for /f "delims=" %%p in ('powershell -NoProfile -Command "(Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings').ProxyServer"') do set "PROXY=%%p"
if not defined PROXY goto fail
echo [i] Proxy detected: %PROXY%
git -c http.proxy=http://%PROXY% push
if errorlevel 1 goto fail

:ok
echo.
echo [3/3] Done. Cloudflare rebuilds in 1-2 minutes.
echo       https://wendyinfra.wendyliu202211.workers.dev
echo       Press Ctrl+F5 in the browser to see changes.
goto end

:fail
echo.
echo [x] Push FAILED. Check your VPN / proxy, then run this again.

:end
echo.
pause
