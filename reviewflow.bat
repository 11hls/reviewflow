@echo off
REM ==========================================================
REM  ReviewFlow - Launcher
REM  [1] Start all  [2] Stop all  [3] Restart  [4] Status  [Q] Quit
REM ==========================================================
setlocal enabledelayedexpansion

set ROOT=%~dp0
if "%ROOT:~-1%"=="\" set ROOT=%ROOT:~0,-1%
set FE_URL=http://127.0.0.1:3000
set BE_URL=http://127.0.0.1:8000
set DOCS_URL=http://127.0.0.1:8000/docs
if not defined DOCKER_DESKTOP_EXE set DOCKER_DESKTOP_EXE=%ProgramFiles%\Docker\Docker\Docker Desktop.exe
set DD_EXE=%DOCKER_DESKTOP_EXE%

:MENU
cls
echo.
echo   ======================================================
echo    ReviewFlow
echo   ======================================================
echo.
echo    [1] Start all
echo    [2] Stop all   keep data
echo    [3] Restart all
echo    [4] Check status
echo.
echo    Frontend : %FE_URL%
echo    API docs : %DOCS_URL%
echo.
echo   ======================================================
echo.
choice /c 1234Q /n /m "  Select: "

if errorlevel 5 goto QUIT
if errorlevel 4 goto STATUS
if errorlevel 3 goto RESTART
if errorlevel 2 goto STOP
if errorlevel 1 goto START

REM ==========================================================
REM  START
REM ==========================================================
:START
echo.
echo  Starting ReviewFlow...
echo.

where docker >nul 2>nul
if errorlevel 1 goto NO_DOCKER_CLI

docker info >nul 2>nul
if errorlevel 1 goto NEED_DOCKER
goto DOCKER_OK

:NO_DOCKER_CLI
echo  [ERROR] docker command not found in PATH.
echo.
echo          Open Docker Desktop first, then run this file again.
echo.
pause
goto MENU

:NEED_DOCKER
echo  Docker engine is not running. Launching Docker Desktop...
echo.
if not exist "%DD_EXE%" goto NO_DD_EXE
start "" "%DD_EXE%"
echo  Waiting for the engine, up to 180 seconds...
set /a D=0

:WAIT_DOCKER
timeout /t 3 /nobreak >nul
docker info >nul 2>nul
if not errorlevel 1 goto DOCKER_OK
set /a D+=1
if %D% geq 60 goto DOCKER_TIMEOUT
goto WAIT_DOCKER

:NO_DD_EXE
echo  [ERROR] Docker Desktop not found:
echo          %DD_EXE%
echo.
echo          Please start it manually, then run this file again.
echo.
pause
goto MENU

:DOCKER_TIMEOUT
echo  [ERROR] Docker engine did not start within 3 minutes.
echo.
echo          Common causes:
echo            - WSL2 not ready. Run in admin CMD: wsl --update
echo            - Virtualization disabled in BIOS
echo            - Another app is holding the docker pipe
echo.
pause
goto MENU

:DOCKER_OK
echo  Docker engine is up.
echo.

REM --- containers ---
cd /d "%ROOT%"
docker compose up -d >nul 2>nul
if errorlevel 1 goto CONTAINER_FAIL
echo  Containers up: postgres / etcd / minio / milvus.
echo.

REM --- seed only if repositories table is empty ---
docker exec reviewflow-postgres psql -U reviewflow -d reviewflow -t -c "select count(*) from repositories;" 2>nul | findstr /c:"0" >nul
if errorlevel 1 goto SEED_SKIP
echo  Seeding demo data, this takes a moment...
cd /d "%ROOT%\backend"
set HF_HUB_OFFLINE=1
set PYTHONPATH=%ROOT%\backend
"%ROOT%\backend\.venv\Scripts\python.exe" "%ROOT%\scripts\seed_demo_data.py" >nul 2>&1
cd /d "%ROOT%"
echo  Demo data ready.
goto SEED_DONE

:SEED_SKIP
echo  Demo data already present, skip seeding.
:SEED_DONE
echo.

REM --- backend ---
echo  Starting backend on port 8000...
start "ReviewFlow Backend" "%ROOT%\run_backend.bat"

set /a T=0
:WAIT_BE
timeout /t 2 /nobreak >nul
curl -s -o nul --noproxy "*" %BE_URL%/health >nul 2>nul
if not errorlevel 1 goto BE_OK
set /a T+=1
if %T% geq 45 goto BE_SLOW
goto WAIT_BE

:BE_SLOW
echo        Backend did not become healthy in 90s.
echo        Running a foreground check to show the real error...
echo.
cd /d "%ROOT%\backend"
set HF_HUB_OFFLINE=1
set PYTHONIOENCODING=utf-8
set PYTHONPATH=%ROOT%\backend
"%ROOT%\backend\.venv\Scripts\python.exe" -m uvicorn app.main:app --host 127.0.0.1 --port 8000
goto START_FE

:BE_OK
echo  Backend is healthy.

REM --- frontend ---
:START_FE
echo  Starting frontend on port 3000...
start "ReviewFlow Frontend" "%ROOT%\run_frontend.bat"

set /a T=0
:WAIT_FE
timeout /t 2 /nobreak >nul
curl -s -o nul --noproxy "*" %FE_URL% >nul 2>nul
if not errorlevel 1 goto FE_OK
set /a T+=1
if %T% geq 60 goto FE_SLOW
goto WAIT_FE

:FE_SLOW
echo        Frontend is slow. Check the frontend window for errors.
goto DONE

:FE_OK
echo  Frontend is up.

:DONE
echo.
echo   ======================================================
echo    ReviewFlow is running.
echo.
echo    Frontend : %FE_URL%
echo    API docs : %DOCS_URL%
echo   ======================================================
echo.
echo  URL copied to clipboard, opening browser...
echo %FE_URL% | clip
start "" "%FE_URL%"
echo.
pause
goto MENU

:CONTAINER_FAIL
echo  [ERROR] Failed to start the database containers.
echo          Run "docker compose up -d" manually to see the error.
echo.
pause
goto MENU

REM ==========================================================
REM  STOP
REM ==========================================================
:STOP
echo.
echo  Stopping ReviewFlow...
call :KILL_ALL
echo  All stopped. Database data is preserved.
echo.
pause
goto MENU

:RESTART
call :KILL_ALL
goto START

:KILL_ALL
taskkill /f /fi "WINDOWTITLE eq ReviewFlow Backend*" >nul 2>nul
taskkill /f /fi "WINDOWTITLE eq ReviewFlow Frontend*" >nul 2>nul
for /f "tokens=5" %%p in ('netstat -ano ^| findstr ":8000" ^| findstr LISTENING') do taskkill /f /pid %%p >nul 2>nul
for /f "tokens=5" %%p in ('netstat -ano ^| findstr ":3000" ^| findstr LISTENING') do taskkill /f /pid %%p >nul 2>nul
cd /d "%ROOT%"
docker compose stop >nul 2>nul
goto :eof

REM ==========================================================
REM  STATUS
REM ==========================================================
:STATUS
echo.
echo  Checking status...
echo.
echo  Docker engine:
docker info >nul 2>nul
if errorlevel 1 echo    [DOWN] not running
if not errorlevel 1 echo    [UP] running
echo.
echo  Containers:
cd /d "%ROOT%"
docker compose ps --format "    {{.Name}}  {{.Status}}" 2>nul
echo.
echo  Backend health:
curl -s -o nul --noproxy "*" -w "    HTTP %%{http_code}\n" %BE_URL%/health 2>nul
echo.
echo  Frontend:
curl -s -o nul --noproxy "*" -w "    HTTP %%{http_code}\n" %FE_URL% 2>nul
echo.
pause
goto MENU

:QUIT
echo.
echo  Bye.
exit /b 0