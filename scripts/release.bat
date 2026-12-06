@echo off
chcp 65001 >nul
REM Lanzador del build de release de Cuervos.
REM
REM Este .bat existe porque la maquina tiene la ejecucion de scripts de
REM PowerShell deshabilitada por politica. Llamar a powershell con
REM -ExecutionPolicy Bypass habilita el script solo para esta corrida, sin
REM cambiar la configuracion del sistema.
REM
REM Sin argumentos compila contra https://api.cuervos.app (dominio propio).
REM
REM Uso:
REM   scripts\release.bat            -> AAB contra api.cuervos.app
REM   scripts\release.bat apk        -> AAB + APK contra api.cuervos.app
REM   scripts\release.bat https://otro.host        -> AAB contra otro host
REM   scripts\release.bat https://otro.host apk    -> AAB + APK contra otro host
REM   scripts\release.bat lan        -> AAB contra la PC en la red local

set "API_URL=%~1"
set "MODO=%~2"
set "EXTRA="

if /i "%API_URL%"=="apk" (
  set "API_URL=https://api.cuervos.app"
  set "EXTRA=-Apk"
)
if /i "%API_URL%"=="lan" (
  set "API_URL=http://192.168.0.10:8000"
  set "EXTRA=-AllowHttp"
)
if "%API_URL%"=="" set "API_URL=https://api.cuervos.app"

if /i "%MODO%"=="apk" set "EXTRA=-Apk"
if /i "%MODO%"=="lan" set "EXTRA=-AllowHttp"

echo Compilando contra %API_URL% %EXTRA%
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0release.ps1" -ApiUrl "%API_URL%" %EXTRA%
if errorlevel 1 (
  echo.
  echo El build fallo. Arriba esta el detalle.
  pause
  exit /b 1
)

echo.
echo Listo. Podes cerrar esta ventana.
pause
