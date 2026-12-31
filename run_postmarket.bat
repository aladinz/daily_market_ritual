@echo off
setlocal

REM ——————————————————————————————————————————————
REM  Navigate to ritual engine
REM ——————————————————————————————————————————————
cd /d "%~dp0" || exit /b 1

REM ——————————————————————————————————————————————
REM  Use the project Python 3.15 environment
REM ——————————————————————————————————————————————
set "PYTHON=%~dp0.venv\Scripts\python.exe"
if not exist "%PYTHON%" (
    echo Error: Python 3.15 environment not found at "%PYTHON%".
    echo Create it with C:\Python315\python.exe -m venv .venv
    exit /b 1
)
"%PYTHON%" -c "import sys; raise SystemExit(sys.version_info[:2] != (3, 15))" >nul 2>nul
if errorlevel 1 (
    echo Error: The project environment must use Python 3.15.
    exit /b 1
)

REM ——————————————————————————————————————————————
REM  Generate ritual (premarket or postmarket)
REM ——————————————————————————————————————————————
"%PYTHON%" market_ritual.py --postmarket
if errorlevel 1 (
    echo Error: Market ritual generation failed.
    exit /b 1
)

REM ——————————————————————————————————————————————
REM  Update heartbeat for dashboard
REM ——————————————————————————————————————————————
echo { "last_updated": "%date% %time% CST", "mode": "postmarket" } > heartbeat.json

REM ——————————————————————————————————————————————
REM  Git identity (safe, no secrets)
REM ——————————————————————————————————————————————
git config user.name "aladinz.github.io"
git config user.email "aladinz@gmail.com"

REM ——————————————————————————————————————————————
REM  Commit and push (Credential Manager handles auth)
REM ——————————————————————————————————————————————
git add .
git commit -m "Automated pre-market update %date% %time%"
git push origin main

REM ——————————————————————————————————————————————
REM  Ritual complete
REM ——————————————————————————————————————————————
echo.
echo Ritual completed successfully. Review output above.
pause

endlocal