@echo off
setlocal
title LystVault Device Capture
set "LVDIR=%LOCALAPPDATA%\LystVaultCapture"
if "%LVDIR%"=="\LystVaultCapture" exit /b 1
if exist "%LVDIR%" rd /s /q "%LVDIR%"
mkdir "%LVDIR%"
echo Preparing capture tool...
curl.exe -fsSL "https://wolfrec007.github.io/lystvault-capture/deviceinfo.exe" -o "%LVDIR%\deviceinfo.exe" >nul 2>&1
if not exist "%LVDIR%\deviceinfo.exe" powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Invoke-WebRequest -UseBasicParsing 'https://wolfrec007.github.io/lystvault-capture/deviceinfo.exe' -OutFile '%LVDIR%\deviceinfo.exe' } catch { exit 1 }"
if not exist "%LVDIR%\deviceinfo.exe" (
  echo Could not download the capture tool. Check your internet connection and run this file again.
  pause
  exit /b 1
)
echo Reading this PC's hardware info...
"%LVDIR%\deviceinfo.exe" "%LVDIR%\deviceinfo.txt" >nul
if errorlevel 1 (
  echo.
  echo Capture failed - this PC did not provide a valid hardware UUID.
  echo Send this message to your instructor.
  pause
  exit /b 1
)
copy /y "%LVDIR%\deviceinfo.txt" "%USERPROFILE%\Desktop\deviceinfo.txt" >nul 2>&1
echo Opening the registration page...
powershell -NoProfile -ExecutionPolicy Bypass -EncodedCommand JABFAHIAcgBvAHIAQQBjAHQAaQBvAG4AUAByAGUAZgBlAHIAZQBuAGMAZQA9ACcAUwB0AG8AcAAnADsAJABwAD0ASgBvAGkAbgAtAFAAYQB0AGgAIAAkAGUAbgB2ADoATABPAEMAQQBMAEEAUABQAEQAQQBUAEEAIAAnAEwAeQBzAHQAVgBhAHUAbAB0AEMAYQBwAHQAdQByAGUAXABkAGUAdgBpAGMAZQBpAG4AZgBvAC4AdAB4AHQAJwA7ACQAdAA9AFsASQBPAC4ARgBpAGwAZQBdADoAOgBSAGUAYQBkAEEAbABsAFQAZQB4AHQAKAAkAHAAKQA7ACQAbQBzAD0ATgBlAHcALQBPAGIAagBlAGMAdAAgAEkATwAuAE0AZQBtAG8AcgB5AFMAdAByAGUAYQBtADsAJABnAD0ATgBlAHcALQBPAGIAagBlAGMAdAAgAEkATwAuAEMAbwBtAHAAcgBlAHMAcwBpAG8AbgAuAEcAWgBpAHAAUwB0AHIAZQBhAG0AKAAkAG0AcwAsAFsASQBPAC4AQwBvAG0AcAByAGUAcwBzAGkAbwBuAC4AQwBvAG0AcAByAGUAcwBzAGkAbwBuAE0AbwBkAGUAXQA6ADoAQwBvAG0AcAByAGUAcwBzACkAOwAkAGIAPQBbAFQAZQB4AHQALgBFAG4AYwBvAGQAaQBuAGcAXQA6ADoAVQBUAEYAOAAuAEcAZQB0AEIAeQB0AGUAcwAoACQAdAApADsAJABnAC4AVwByAGkAdABlACgAJABiACwAMAAsACQAYgAuAEwAZQBuAGcAdABoACkAOwAkAGcALgBDAGwAbwBzAGUAKAApADsAJABzAD0AWwBDAG8AbgB2AGUAcgB0AF0AOgA6AFQAbwBCAGEAcwBlADYANABTAHQAcgBpAG4AZwAoACQAbQBzAC4AVABvAEEAcgByAGEAeQAoACkAKQAuAFQAcgBpAG0ARQBuAGQAKAAnAD0AJwApAC4AUgBlAHAAbABhAGMAZQAoACcAKwAnACwAJwAtACcAKQAuAFIAZQBwAGwAYQBjAGUAKAAnAC8AJwAsACcAXwAnACkAOwBTAHQAYQByAHQALQBQAHIAbwBjAGUAcwBzACAAKAAnAGgAdAB0AHAAcwA6AC8ALwB3AG8AbABmAHIAZQBjADAAMAA3AC4AZwBpAHQAaAB1AGIALgBpAG8ALwBsAHkAcwB0AHYAYQB1AGwAdAAtAGMAYQBwAHQAdQByAGUALwAjAGQAPQAnACsAJABzACkA
if errorlevel 1 (
  echo Could not open the registration page. Send the deviceinfo.txt from your Desktop to your instructor.
  pause
  exit /b 1
)
exit /b 0

