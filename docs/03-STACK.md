# 03 — Stack y por qué

## Base

| Tecnología | Versión | Por qué |
|---|---|---|
| Flutter | 3.50.2 (stable) | Un solo código para Android e iOS. |
| Dart | 3.14 | Lenguaje de Flutter, tipado y rápido. |
| Android SDK | API 35+ | Requisito de Play Store para 2026. |
| Xcode | 16+ | **Solo en Mac** para compilar iOS. |

### ¿Por qué Flutter y no React Native?

- Un solo proyecto para las dos tiendas, con rendimiento nativo.
- No necesitás Node ni un puente JavaScript.
- Ya lo tenías en el roadmap del proyecto.
- Contra: el build de iOS necesita Mac igual (es limitación de Apple, no de Flutter).

## Paquetes (pocos y justificados)

| Paquete | Para qué |
|---|---|
| `dio` | Cliente HTTP con interceptores: agrega el JWT y reintenta en un solo lugar. |
| `flutter_riverpod` | Estado: loading/error/datos sin `setState` desparramado. |
| `go_router` | Navegación declarativa y deep links (ej. abrir una noticia desde un push). |
| `flutter_secure_storage` | Guardar el token JWT cifrado (Keychain / Keystore). |
| `shared_preferences` | Preferencias simples (equipo favorito, tema). |
| `intl` | Fechas en español (`DateFormat('EEEE d MMM', 'es_AR')`). |
| `cached_network_image` | Imágenes con caché y placeholder. |
| `google_fonts` | Tipografía Montserrat sin empaquetar archivos. |
| `flutter_launcher_icons` (dev) | Genera todos los íconos desde un PNG 1024. |
| `flutter_native_splash` (dev) | Pantalla de arranque azulgrana. |

## Por qué NO usar (todavía)

- **Firebase completo**: solo vamos a usar FCM para push. Meter Analytics,
  Crashlytics y Auth de golpe suma peso y cuentas que hay que mantener.
- **Bloc**: más ceremonia de la necesaria para 5 pantallas.
- **Hive/Isar**: primero resolvemos con caché HTTP; si hace falta offline, se agrega.

## Estado actual (fase 1)

La fase 1 usa **solo `http`** (más el SDK). El resto de los paquetes se suman
cuando hacen falta, para no cargar la app de dependencias antes de tiempo:

| Cuándo | Se agrega |
|---|---|
| Login | `flutter_secure_storage` |
| Estado compartido entre pantallas | `flutter_riverpod` |
| Deep links de push | `go_router` |
| Imágenes de noticias | `cached_network_image` |

## Convenciones de código

- Carpetas en `snake_case`, clases en `PascalCase`.
- Una pantalla por carpeta en `lib/features/`.
- Nada de lógica de red en widgets.
- `dart format` y `flutter analyze` antes de cada commit.
