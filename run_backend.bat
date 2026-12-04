@echo off
REM ==========================================================
REM  ReviewFlow - Backend launcher (internal, called by reviewflow.bat)
REM ==========================================================
setlocal

set ROOT=%~dp0
if "%ROOT:~-1%"=="\" set ROOT=%ROOT:~0,-1%
set HF_HUB_OFFLINE=1
set TRANSFORMERS_OFFLINE=1
set PYTHONIOENCODING=utf-8
set PYTHONPATH=%ROOT%\backend

cd /d "%ROOT%\backend"

echo ==========================================================
echo  ReviewFlow Backend
echo  http://127.0.0.1:8000
echo  http://127.0.0.1:8000/docs
echo ==========================================================
echo.

"%ROOT%\backend\.venv\Scripts\python.exe" -m uvicorn app.main:app --host 127.0.0.1 --port 8000

echo.
echo Backend stopped.
pause