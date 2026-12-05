@echo off
setlocal
cd /d "%~dp0"

set "APPDATA=%CD%\.flutter-user\roaming"
set "LOCALAPPDATA=%CD%\.flutter-user\local"
set "PUB_CACHE=%CD%\.flutter-user\pub-cache"
set "GIT_CONFIG_COUNT=1"
set "GIT_CONFIG_KEY_0=safe.directory"
set "GIT_CONFIG_VALUE_0=%CD%\..\flutter-sdk"

if not exist "%CD%\..\flutter-sdk\bin\flutter.bat" (
  echo SDK Flutter local nao encontrado em ..\flutter-sdk
  pause
  exit /b 1
)

echo Iniciando Meu Ritmo no navegador...
call "%CD%\..\flutter-sdk\bin\flutter.bat" run -d chrome

if errorlevel 1 (
  echo.
  echo Nao foi possivel iniciar no Chrome.
  echo Confirme se o Google Chrome esta instalado.
  pause
)

endlocal
