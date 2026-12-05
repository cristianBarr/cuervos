# 08 — Runbook (comandos)

## Requisitos

- Flutter SDK 3.50.2 → `C:\Users\maria\flutter_sdk\flutter`
- Android SDK (API 35) en `C:\Users\maria\android-sdk` + JDK 17 en `C:\Users\maria\jdk17`
  (los dos ya están anotados en `flutter config --list`)
- Backend corriendo en `http://127.0.0.1:8000`
- Python con Pillow, solo para regenerar íconos

## Primer arranque

```powershell
$env:PATH = "C:\Users\maria\flutter_sdk\flutter\bin;" + $env:PATH
flutter doctor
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

## Íconos

Los íconos (Android legacy + adaptativo + monochrome, iOS y web) salen todos del
mismo PNG: `assets/branding/cuervo-icon-1024.png`.

```powershell
# Regenerar todo
python tools\generate_icons.py

# Ver una hoja de contactos con tamaños reales y el recorte de cada máscara
python tools\generate_icons.py --preview ..\..\..\tmp\cuervos-icons\preview.png

# Verificar que los íconos del repo coinciden con el PNG fuente (no escribe nada)
python tools\generate_icons.py --check
```

`--check` devuelve 1 si algún ícono quedó viejo, así se detecta antes de
compilar. **No se usa `flutter_launcher_icons`**: el paquete no está en
`pubspec.yaml` y esta máquina no tiene salida a internet para bajarlo.

Después de regenerar hay que recompilar para que lleguen a la app:

```powershell
flutter build web --release
flutter build appbundle --release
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
