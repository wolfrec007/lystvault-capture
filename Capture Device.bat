@echo off
cd /d "%~dp0"
if not exist deviceinfo.exe (
  echo deviceinfo.exe was not found next to this file.
  pause
  exit /b 1
)
deviceinfo.exe deviceinfo.txt
echo.
echo Saved: %~dp0deviceinfo.txt
echo Send that file back to whoever builds the package.
pause
