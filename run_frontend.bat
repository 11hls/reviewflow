@echo off
REM ==========================================================
REM  ReviewFlow - Frontend launcher (internal, called by reviewflow.bat)
REM ==========================================================
setlocal

set ROOT=%~dp0
if "%ROOT:~-1%"=="\" set ROOT=%ROOT:~0,-1%
set NODE_OPTIONS=
set NEXT_PUBLIC_API_BASE_URL=http://127.0.0.1:8000

cd /d "%ROOT%\frontend"

echo ==========================================================
echo  ReviewFlow Frontend
echo  http://127.0.0.1:3000
echo ==========================================================
echo.

call npm run dev -- -p 3000

echo.
echo Frontend stopped.
pause