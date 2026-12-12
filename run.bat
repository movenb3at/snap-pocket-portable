@echo off
setlocal EnableExtensions EnableDelayedExpansion
title SnapPocket Web Server
cd /d "%~dp0"

set PYTHON=..\python\python.exe
set REDIS=..\redis\redis-server.exe
set CLOUDFLARED=..\cloudflared\cloudflared.exe
set REQ_TXT=requirements.txt

REM True: save captures within 1280x720 (portrait: 720x1280), preserving aspect ratio.
REM The saved original is also reduced. Restart the server and refresh the page after changing.
set "force_low_res=True"
echo [Camera] force_low_res=%force_low_res%

REM True: run without Stable Diffusion styles or the Canny filter.
REM Restart all SnapPocket services and refresh the camera page after changing.
set "skip_stable_diffusion=False"
echo [AI] skip_stable_diffusion=%skip_stable_diffusion%

echo Checking Cloudflare Tunnel executable...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start_tunnel.ps1" -Cloudflared "%~dp0%CLOUDFLARED%" -CheckOnly
if errorlevel 1 (
    echo Cloudflare setup is incomplete. No services were started.
    pause
    exit /b 1
)

if not defined SNAP_POCKET_ADMIN_PASSWORD (
    for /f "delims=" %%P in ('%PYTHON% -c "import secrets; print(secrets.token_urlsafe(12))"') do set "SNAP_POCKET_ADMIN_PASSWORD=%%P"
    if not defined SNAP_POCKET_ADMIN_PASSWORD (
        echo Failed to generate a temporary admin password.
        pause
        exit /b 1
    )
    echo Temporary admin password: !SNAP_POCKET_ADMIN_PASSWORD!
) else (
    echo Using the admin password from SNAP_POCKET_ADMIN_PASSWORD.
)

if not defined SNAP_POCKET_SECRET_KEY (
    for /f "delims=" %%S in ('%PYTHON% -c "import secrets; print(secrets.token_hex(32))"') do set "SNAP_POCKET_SECRET_KEY=%%S"
)

echo [Init] Checking for required packages...

if exist "%REQ_TXT%" (
    REM Get the list of currently installed packages
    "%PYTHON%" -m pip freeze > installed_packages.txt
    
    REM Check if requirements are installed, then install if missing
    for /f "usebackq tokens=1,2 delims==" %%a in ("%REQ_TXT%") do (
        findstr /i "%%a" installed_packages.txt >nul
        if errorlevel 1 (
            echo Package %%a is missing. Installing requirements...
            "%PYTHON%" -m pip install -r "%REQ_TXT%"
            goto RUN_APP
        )
    )
    echo All packages are already installed.
    goto RUN_APP
) else (
    echo Error: %REQ_TXT% not found.
    pause
    exit /b
)

:RUN_APP
REM Delete temporary package list file if it exists
if exist installed_packages.txt del installed_packages.txt

timeout /t 3 >nul

echo Starting Portable Redis Server...
start "Redis Server" cmd /k "%REDIS%"

timeout /t 3 >nul

echo Starting Celery Worker...
start "Celery Worker" cmd /k "%PYTHON% -m celery -A app.celery worker --pool=solo -l info"

timeout /t 3 >nul

echo Starting Flask server...
start "Flask Server" cmd /k "%PYTHON% app.py"

timeout /t 3 >nul

echo Starting Cloudflare Tunnel...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start_tunnel.ps1" -Cloudflared "%~dp0%CLOUDFLARED%"
if errorlevel 1 (
    echo Failed to start the Cloudflare Tunnel.
    pause
    exit /b 1
)
