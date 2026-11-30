@echo off
cd /d "%~dp0"
if not exist .venv\Scripts\python.exe (
  echo Программа ещё не установлена. Запускаю install.bat ...
  call install.bat
  exit /b
)
.venv\Scripts\python.exe run.py
if errorlevel 1 pause
