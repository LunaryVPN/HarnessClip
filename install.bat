@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
echo ============================================
echo   HarnessClip: установка
echo ============================================

set "PY="
py -3.13 -c "import sys" >nul 2>nul && set "PY=py -3.13"
if not defined PY (
  echo [1/5] Ставлю Python 3.13 через winget...
  winget install -e --id Python.Python.3.13 --accept-package-agreements --accept-source-agreements
  py -3.13 -c "import sys" >nul 2>nul && set "PY=py -3.13"
)
if not defined PY (
  echo Не получилось установить Python 3.13. Установи его с python.org и запусти install.bat ещё раз.
  goto fail
)

echo [2/5] Создаю окружение .venv ...
if not exist .venv\Scripts\python.exe %PY% -m venv .venv || goto fail
set "VP=.venv\Scripts\python.exe"
"%VP%" -m pip install --upgrade pip || goto fail

echo [3/5] Скачиваю библиотеки из requirements.txt (несколько ГБ, 5-30 минут)...
where nvidia-smi >nul 2>nul
if errorlevel 1 (
  echo       Видеокарта NVIDIA не найдена: ставлю версию PyTorch для процессора.
  set "IDX=https://download.pytorch.org/whl/cpu"
  powershell -NoProfile -ExecutionPolicy Bypass -Command "(Get-Content requirements.txt) -replace '\+cu128','+cpu' | Set-Content .req_run.txt"
) else (
  echo       Найдена видеокарта NVIDIA: ставлю версию PyTorch с CUDA.
  set "IDX=https://download.pytorch.org/whl/cu128"
  copy /y requirements.txt .req_run.txt >nul
)
"%VP%" -m pip install -r .req_run.txt --extra-index-url %IDX% || goto fail
del /q .req_run.txt 2>nul

echo [4/5] Ставлю ffmpeg в папку bin ...
if not exist bin\ffmpeg.exe powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\get_ffmpeg.ps1" || goto fail

echo [5/5] Создаю ярлык HarnessClip на рабочем столе ...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\make_shortcut.ps1"

echo.
echo Готово! Запуск: ярлык HarnessClip на рабочем столе или start.bat
pause
exit /b 0

:fail
echo.
echo Установка не завершилась. Скопируй текст ошибки выше и отправь его.
pause
exit /b 1
