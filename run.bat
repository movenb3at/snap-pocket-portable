@echo off
title SnapPocket Web Server
cd /d "%~dp0"

set PYTHON=..\python\python.exe
set REDIS=..\redis\redis-server.exe
set CLOUDFLARED=..\cloudflared\cloudflared.exe
set REQ_TXT=requirements.txt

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
