# 08 — Runbook (comandos)

## Requisitos

- Flutter SDK 3.50.2 → `tools\flutter`
- Android SDK (API 35) + JDK 17
- Backend corriendo en `http://127.0.0.1:8000`

## Primer arranque

```powershell
$env:PATH = "C:\Users\maria\Documents\deepseek-harness\default-workspace\tools\flutter\bin;" + $env:PATH
flutter doctor
flutter create --org ar.cuervos --project-name cuervos app
cd app
flutter pub add dio flutter_riverpod go_router flutter_secure_storage shared_preferences intl cached_network_image google_fonts
flutter pub add --dev flutter_launcher_icons flutter_native_splash
```

## Correr en emulador Android

```powershell
flutter emulators
flutter emulators --launch <id>
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

> `10.0.2.2` es el "localhost de la PC" visto desde el emulador.
> En un celular físico usá la IP de la PC (`ipconfig`), ej. `http://192.168.0.10:8000`.

## Correr en Windows (para ver rápido)

```powershell
flutter run -d windows --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

## Tests y análisis

```powershell
flutter analyze
flutter test
```

## Build Android

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://api.cuervos.app
flutter build appbundle --release --dart-define=API_BASE_URL=https://api.cuervos.app
```

## Íconos y splash

```powershell
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Backend

```powershell
cd ..\..\fanapp-api-main
docker compose up -d
alembic upgrade head
uvicorn app.main:app --reload --port 8000
```

## Problemas comunes

| Síntoma | Causa | Solución |
|---|---|---|
| `Connection refused` en emulador | Usaste `localhost` | Cambiar a `10.0.2.2` |
| `Cleartext HTTP not permitted` | Android bloquea HTTP sin TLS | Solo en dev: `android:usesCleartextTraffic="true"` en el manifest de debug |
| `flutter doctor` marca Android | Falta SDK/JDK | Instalar Android Studio o command-line tools |
| Token vencido | 30 min de vida | Relogin automático al 401 |
| Build iOS falla | No hay Mac | Usar CI (Codemagic / GitHub Actions macOS) |
