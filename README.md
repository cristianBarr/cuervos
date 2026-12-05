# 🐦‍⬛ Cuervos — App del hincha de San Lorenzo

App móvil para seguir a San Lorenzo: partidos, tabla, noticias, plantel y notificaciones.
Hecha con **Flutter** y conectada a la **FanApp API** (FastAPI + PostgreSQL).

> Proyecto personal de Cristian Barrios. **No es una app oficial del club.**
> El nombre "Cuervos" es un homenaje al apodo del hincha; no se usa escudo oficial.

## Estado

| Parte | Estado |
|---|---|
| Backend (FanApp API) | ✅ MVP completo |
| Documentación | ✅ este paquete |
| SDK de Flutter | ⏳ instalándose |
| App Flutter | 🚧 pantallas listas (falta Android/iOS build) |
| Play Store | ⏳ pendiente |
| App Store | ⏳ requiere Mac o CI |

## Por dónde empezar

1. Leé `docs/00-INDICE.md` (índice y cómo usar estas notas).
2. Si es la primera vez: `docs/08-RUNBOOK.md` (comandos).
3. Para entender el diseño: `docs/02-ARQUITECTURA.md` y `docs/05-IDENTIDAD.md`.
4. Para la demo o entrevista: `docs/07-COMO-EXPLICARLO.md`.

## Estructura del repo

```
cuervos/
├── README.md
├── docs/            # notas de desarrollo (este paquete)
├── assets/          # marca e imágenes
└── app/             # proyecto Flutter (se crea con flutter create)
```
