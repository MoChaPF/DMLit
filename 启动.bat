@echo off
cd /d "%~dp0"
set LOG=%~dp0bat.log
echo ==== %date% %time% ==== > "%LOG%"
rem Prefer the project-local venv (survives DSH runtime upgrades)
set PY=%~dp0.venv\Scripts\python.exe
if not exist "%PY%" set PY=C:\Users\wangz\.dsh\dsh-runtimes\dsh-primary-runtime\dependencies\python\python.exe
echo PY=%PY% >> "%LOG%"
if not exist "%PY%" (
  echo Python runtime not found: %PY% >> "%LOG%"
  pause
  exit /b 1
)
"%PY%" app.py >> "%LOG%" 2>&1
echo [exit code = %errorlevel%] >> "%LOG%"
pause
