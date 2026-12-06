@echo off
chcp 65001 >nul
REM Compila la web de Cuervos para probarla en la PC.
REM
REM Existe porque la web es un build aparte del AAB: si cambias una pantalla y
REM solo recompilas Android, el navegador sigue mostrando la version vieja.
REM
REM Uso:
REM   scripts\web-local.bat                 -> contra http://127.0.0.1:8000
REM   scripts\web-local.bat https://api.cuervos.app
REM
REM Despues de compilar, servila y recarga con Ctrl+Shift+R.

set "PATH=C:\Users\maria\flutter_sdk\flutter\bin;%PATH%"

set "API=http://127.0.0.1:8000"
if not "%~1"=="" set "API=%~1"

cd /d "%~dp0..\app"
if errorlevel 1 (
  echo No encuentro la carpeta de la app.
  pause
  exit /b 1
)

echo Compilando la web contra %API% ...
call flutter build web --release --no-pub --dart-define=API_BASE_URL=%API%
if errorlevel 1 (
  echo.
  echo Fallo el build. Arriba esta el detalle.
  pause
  exit /b 1
)

echo.
echo Listo: app\build\web
echo.
echo Para servirla:
echo   python -m http.server 8080 --directory app\build\web
echo.
echo Y en el navegador: Ctrl+Shift+R. Si sigue igual, abri DevTools,
echo Application - Service Workers - Unregister, y recarga.
echo.
pause
