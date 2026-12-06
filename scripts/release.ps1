# release.ps1 — Build de release de Cuervos
#
# ¿Por qué un script y no un comando suelto?
# Porque la app apunta a la API por --dart-define y si te olvidás de pasarlo el
# build puede salir contra localhost. Acá la URL se valida y tiene que ser https.
#
# Por defecto compila contra https://api.cuervos.app (el dominio propio). Eso es
# lo que permite cambiar de host (Render ↔ VPS DonWeb) sin recompilar: el AAB
# habla con el dominio, y el dominio se repunta por DNS.
#
# Uso:
#   .\scripts\release.ps1                                  # contra api.cuervos.app
#   .\scripts\release.ps1 -Apk                             # además del AAB, un APK
#   .\scripts\release.ps1 -ApiUrl https://otro.host -Apk    # apuntar a otro lado
#   .\scripts\release.ps1 -ApiUrl http://192.168.0.10:8000 -AllowHttp  # LAN

param(
    # Por defecto, el dominio de producción.
    [string]$ApiUrl = 'https://api.cuervos.app',

    # Genera también un APK, para instalar en el celular sin subir a Play.
    [switch]$Apk,

    # Permite http:// (solo para probar contra la PC en la misma red).
    [switch]$AllowHttp
)

$ErrorActionPreference = 'Stop'

# --- 1. Validar la URL ------------------------------------------------------
$ApiUrl = $ApiUrl.TrimEnd('/')
$uri = $null
if (-not [Uri]::TryCreate($ApiUrl, [UriKind]::Absolute, [ref]$uri)) {
    throw "La URL no es válida: '$ApiUrl'"
}

if ($uri.Scheme -ne 'https' -and -not $AllowHttp) {
    throw @"
La URL tiene que ser https:// para un release (recibiste: $($uri.Scheme)://).
Android bloquea HTTP sin cifrar en release, así que la app no cargaría nada.
Para probar en la red local usá:  -ApiUrl http://192.168.x.x:8000 -AllowHttp
"@
}

if ($uri.Host -in @('127.0.0.1', 'localhost', '10.0.2.2') -and -not $AllowHttp) {
    throw "Esa URL es de la máquina local; para un release hace falta la pública."
}

# --- 2. Ubicarse en la carpeta de la app ------------------------------------
$appDir = Join-Path (Split-Path -Parent $PSScriptRoot) 'app'
if (-not (Test-Path (Join-Path $appDir 'pubspec.yaml'))) {
    throw "No encuentro la app Flutter en $appDir"
}
Push-Location $appDir

try {
    # --- 3. Compilar --------------------------------------------------------
    # --no-pub: las dependencias ya están resueltas en pubspec.lock y no hace
    # falta red. Si alguna vez cambiás pubspec.yaml, corré 'flutter pub get'.
    Write-Host "Compilando AAB contra $ApiUrl ..." -ForegroundColor Cyan
    flutter build appbundle --release --no-pub "--dart-define=API_BASE_URL=$ApiUrl"
    if ($LASTEXITCODE -ne 0) { throw "Falló el build del AAB" }

    $aab = Join-Path $appDir 'build\app\outputs\bundle\release\app-release.aab'
    if (-not (Test-Path $aab)) { throw "El AAB no está en $aab" }

    if ($Apk) {
        Write-Host "Compilando APK ..." -ForegroundColor Cyan
        flutter build apk --release --no-pub "--dart-define=API_BASE_URL=$ApiUrl"
        if ($LASTEXITCODE -ne 0) { throw "Falló el build del APK" }
    }

    # --- 4. Resumen ---------------------------------------------------------
    $version = (Select-String -Path 'pubspec.yaml' -Pattern '^version:\s*(.+)$' |
        Select-Object -First 1).Matches.Groups[1].Value.Trim()

    Write-Host ""
    Write-Host "Listo." -ForegroundColor Green
    Write-Host "  version: $version   (versionName+versionCode en pubspec.yaml)"
    Write-Host "  API:     $ApiUrl"
    Write-Host "  AAB:     $aab"
    if ($Apk) {
        $apk = Join-Path $appDir 'build\app\outputs\flutter-apk\app-release.apk'
        Write-Host "  APK:     $apk"
    }
    Write-Host ""
    Write-Host "Antes de subirlo: verificá que la API responda /health/db." -ForegroundColor Yellow
}
finally {
    Pop-Location
}
