@echo off
REM ==========================================================
REM  DevFlow AI - Frontend launcher (internal, called by devflow.bat)
REM ==========================================================
setlocal

set ROOT=D:\DevFlow-AI
set NODE_OPTIONS=
set NEXT_PUBLIC_API_BASE_URL=http://127.0.0.1:8000
set PATH=%PATH%;C:\Program Files\nodejs

cd /d "%ROOT%\frontend"

echo ==========================================================
echo  DevFlow AI Frontend
echo  http://127.0.0.1:3000
echo ==========================================================
echo.

call npm run dev -- -p 3000

echo.
echo Frontend stopped.
pause