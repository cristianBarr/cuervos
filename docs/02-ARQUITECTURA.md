# 02 — Arquitectura

## Vista general

```
┌──────────────────────┐        HTTPS / JSON        ┌────────────────────────┐
│   App Cuervos        │  ───────────────────────▶  │   FanApp API (FastAPI) │
│   (Flutter, Android  │  ◀───────────────────────  │   Puerto 8000          │
│    e iOS)            │        JWT en header        └───────────┬────────────┘
└──────────────────────┘                                        │
                                                     ┌──────────▼───────────┐
                                                     │  PostgreSQL          │
                                                     │  (datos)             │
                                                     └──────────────────────┘
```

La app **no** habla con la base de datos: solo con la API. Eso permite cambiar
la base, agregar caché o meter un CDN sin tocar la app.

## Capas de la app (Flutter)

| Capa | Carpeta | Responsabilidad |
|---|---|---|
| Presentación | `lib/features/<pantalla>/` | Widgets y pantallas. Solo muestran datos. |
| Estado | `lib/features/<pantalla>/*_controller.dart` | Loading / error / datos. |
| Repositorio | `lib/data/` | Decide si pide a la API o usa caché. |
| Cliente HTTP | `lib/core/api_client.dart` | Arma requests, agrega JWT, parsea errores. |
| Modelos | `lib/models/` | Clases Dart que reflejan el JSON. |
| Tema | `lib/core/theme/` | Colores, tipografía, estilos. |
| Config | `lib/core/config.dart` | URL base de la API por entorno. |

**Regla**: un widget nunca llama a `http` directamente. Siempre pasa por el
repositorio. Así se testea y se cambia la fuente de datos en un solo lugar.

## Flujo de un dato (ejemplo: partidos)

1. `MatchesScreen` se construye y pide datos al `MatchesController`.
2. El controller llama a `MatchRepository.getMatches()`.
3. El repositorio usa `ApiClient.get('/api/v1/matches')`.
4. `ApiClient` agrega headers, mide tiempo, y devuelve `List<Match>`.
5. El controller pasa de `loading` a `data` y la pantalla se redibuja.

## Por qué no usar la API directo en los widgets

Porque el día que cambie la URL, el formato o haya que cachear, habría que tocar
20 pantallas. Con la capa de repositorio se toca **un archivo**.

## Entornos

| Entorno | URL de la API | Uso |
|---|---|---|
| Desarrollo | `http://10.0.2.2:8000` | Emulador Android (10.0.2.2 = localhost de la PC) |
| Desarrollo físico | `http://192.168.x.x:8000` | Celular en la misma red Wi-Fi |
| Producción | `https://api.cuervos.app` | Cloud Run / Render |

Se elige con `--dart-define=API_BASE_URL=...` al compilar.
