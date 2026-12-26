@echo off
setlocal
set "URL=https://moehtetthar9900.github.io/zero-x-docs/zerox-win.ps1"
set "TMPPS=%TEMP%\zerox-win.ps1"

echo ZERO-X for Windows - downloading the installer...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri '%URL%' -OutFile '%TMPPS%' -UseBasicParsing"
if not exist "%TMPPS%" (
  echo Download failed. Check your internet connection and try again.
  pause
  exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%TMPPS%" %*
echo.
pause
