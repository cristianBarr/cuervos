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

La app apunta por defecto a **`https://api.cuervos.app`** (`app/lib/core/config.dart`).
Por eso el build de release no necesita flags:

```powershell
cd projects\cuervos
scripts\release.bat                    # AAB firmado contra api.cuervos.app
scripts\release.bat https://x apk      # además, un APK para probar en el celular
```

> El `.bat` llama al `.ps1` con `-ExecutionPolicy Bypass` porque en esta máquina
> la ejecución de scripts de PowerShell está deshabilitada por política.
>
> El script rechaza `http://`, `localhost` y `127.0.0.1` en un release. Eso es a
> propósito: un AAB apuntando a localhost se sube a Play, la app no carga nada
> y el problema aparece recién después de la revisión.

Comandos sueltos, si alguna vez hace falta a mano:

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://api.cuervos.app
flutter build appbundle --release --dart-define=API_BASE_URL=https://api.cuervos.app
```

## Escudo e íconos

Son dos pasos, en este orden:

1. **`generate_crow.py` dibuja el escudo** (anillo + cuervo) y escribe el SVG
   editable y los PNG de `assets/branding/`.
2. **`generate_icons.py`** toma ese PNG de 1024 y deriva todos los íconos
   (Android legacy + adaptativo + monochrome, iOS y web).

```powershell
# 1. Escudo: si querés cambiar al cuervo, se edita la lista CUERPO del script
python tools\generate_crow.py

# 2. Íconos de todas las plataformas
python tools\generate_icons.py

# Ver una hoja de contactos con tamaños reales y el recorte de cada máscara
python tools\generate_icons.py --preview ..\..\..\tmp\cuervos-icons\preview.png

# Verificar que los íconos del repo coinciden con el PNG fuente (no escribe nada)
python tools\generate_icons.py --check
```

El cuervo es **un solo contorno de 20 puntos** suavizado con Catmull-Rom, más
el pico como triángulo aparte (para que la punta quede filosa), así que
ajustarlo es cambiar números: la punta del pico, el largo de la cola o la altura
de la cabeza y el ojo. El SVG que sale tiene las mismas curvas en Bézier, se
puede editar en Inkscape y sigue siendo válido.

Colores (arriba del script):

| Constante | Valor | Dónde |
|---|---|---|
| `AZUL` | `#00325A` | anillo exterior |
| `CUERVO` | `#00243F` | cuervo: azul oscuro, un punto más profundo que el anillo. Si es el mismo azul, a 48 px el pájaro se pierde |
| `ROJO` | `#D40B1E` | ojo (rojo grana) |

> **Ojo con la capa monocroma** (Android 13): se recorta **por geometría**
> (todo lo que está dentro del círculo blanco del escudo), no por color. Antes
> se descartaba "lo azul" para sacar el anillo, y eso ahora borraría el cuervo
> entero, porque los dos son azules.

### Marca de la barra superior

La app muestra el cuervo en blanco a la derecha de la barra azul
(`lib/widgets/cuervos_app_bar.dart`). El PNG que usa está **dos veces**:

- `assets/branding/cuervo-blanco-256.png` → fuente de diseño
- `app/assets/branding/cuervo-blanco-256.png` → la que se empaqueta

Son dos porque Flutter no puede bundlear archivos de afuera de `app/`. Las dos
las escribe `generate_crow.py` desde el mismo contorno, así que no se
desincronizan. Si tocás una a mano, la próxima regeneración la pisa.

`--check` devuelve 1 si algún ícono quedó viejo, así se detecta antes de
compilar. **No se usa `flutter_launcher_icons`**: el paquete no está en
`pubspec.yaml` y esta máquina no tiene salida a internet para bajarlo.

Después de regenerar hay que recompilar para que lleguen a la app:

```powershell
flutter build web --release
flutter build appbundle --release
```

## Assets de la ficha de Play

```powershell
python tools\generate_store_assets.py
```

Escribe `store/feature-graphic-1024x500.png` y `store/play-icon-512.png`. La
tipografía es **Roboto Condensed Bold** (nombre) y **Roboto** (resto), con las
fuentes y su licencia Apache 2.0 en `assets/fonts/`. Es la misma familia que la
app usa por defecto en Android, así la ficha y la app no se contradicen.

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
