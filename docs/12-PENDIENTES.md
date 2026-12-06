# 12 — Pendientes para la publicación

Estado al 6/12/2026. Lo que falta, ordenado y con lo que hay que decidir.

> Contexto: la app está **técnicamente publicable** (AAB firmado y auditado,
> 37 tests, ícono y ficha listos). Lo que falta no es "terminar la app": es el
> **circuito de contenido** y los trámites.

## Hecho el 6/12 (B1 a B4)

- **B1** `scripts/seed_content.py` + `scripts/content.json`: carga equipos,
  partidos, tabla, noticias, plantel y auspiciantes. Idempotente y con
  `--dry-run`. **Probado de punta a punta**: primera corrida creó todo, segunda
  dio "Nada para cambiar".
- **B2** `POST/PATCH/DELETE /api/v1/sponsors` (superusuario). Antes un
  auspiciante nuevo obligaba a entrar por SQL.
- **B3** `/docs`, `/redoc` y `/openapi.json` apagados cuando
  `ENVIRONMENT=production`.
- **B4** `make_superuser.py --email` y `--revoke`.
- Arreglado de paso: `scripts/check_db.py` no podía importar `app`.

---

## A. Bloqueantes externos (no se resuelven con código)

| # | Qué | Quién | Nota |
|---|---|---|---|
| 1 | ~~Push de los dos repos~~ | ✅ hecho 6/12 | `fanapp-api` en `37214b1`, `cuervos` en `c8b685c` |
| 2 | Registrar `cuervos.app` y DNS `api` | vos | CNAME a Render o IP del VPS |
| 3 | Hosting de la API | vos | Render (USD 7) o VPS DonWeb |
| 4 | Cuenta demo para revisores | después del deploy | `test@fanapp.com.ar` / `secreto123`, **sin** permisos de admin |
| 5 | Play Console | vos | USD 25 + verificación de identidad (1–2 días) |
| 6 | **12 testers × 14 días** | vos | Es el reloj real. Empezar a juntarlos ya |
| 7 | Capturas para la ficha | vos | Mínimo 2; hay 2 viejas en `screenshots/` |

---

## B. Código pendiente, en orden de valor

### B1. Carga de contenido (`seed_content.py`) — lo más importante

Hoy el contenido se carga a mano por Swagger o SQL. No hay seed de partidos,
noticias, tabla ni auspiciantes.

**Qué hacer:** un `content.json` versionado en el repo + un script que lo
cargue de forma idempotente (update si existe, insert si no).

- Archivo: `scripts/seed_content.py` + `scripts/content.json`
- Debe poder correr en local y en la Shell de Render
- Ideal: un flag `--dry-run` que muestre qué cambiaría sin tocar la base

**Contenido inicial mínimo para el día 1:** próximo partido, últimos resultados,
tabla completa, 3–5 noticias, 1 auspiciante.

**Esfuerzo:** medio. Es el ítem que convierte la app en algo mantenible.

### B2. Endpoint para cargar auspiciantes

`POST/PATCH /api/v1/sponsors` (superusuario). Hoy solo existe `GET /active`, así
que un auspiciante nuevo obliga a entrar por SQL.

**Esfuerzo:** bajo. Modelo y schema ya existen.

### B3. `/docs` en producción

Hoy queda público y muestra todos los endpoints. Tres opciones:

1. Apagarlo en producción (`docs_url=None` si `ENVIRONMENT=production`).
2. Dejarlo pero con Basic Auth.
3. Dejarlo público (más cómodo para cargar contenido, pero es cartel).

**Decisión pendiente.** Si el contenido se va a cargar con `seed_content.py`,
conviene apagarlo.

**Esfuerzo:** mínimo.

### B4. `make_superuser.py` con email parametrizable

Hoy tiene `admin@fanapp.com` escrito a mano. Debería aceptar
`--email` para no editar código cada vez.

**Esfuerzo:** mínimo.

### B5. Tests de pantallas

Hay 37 tests, pero son unitarios (cliente HTTP, sesión, modelos, parseo). No hay
tests de widget de las pantallas principales. Agregar al menos:
La Tribuna con lista vacía, con error y con juntada completa; Partidos con
próximo partido y sin datos.

**Esfuerzo:** medio.

### B6. Migración a `material_ui` (post 1.0)

15 avisos de `flutter analyze`, todos por `package:flutter/material.dart`
deprecado. Son 15 archivos con un cambio mecánico de import, pero **no antes de
publicar la 1.0**: el riesgo no compensa.

**Esfuerzo:** bajo pero riesgoso. Después del lanzamiento.

### B7. Notificaciones push (FCM)

Tarea del pack original, sin empezar. Necesita proyecto de Firebase +
`google-services.json` + tabla de device tokens + envío desde el backend.

**Esfuerzo:** alto. No es para enero.

---

## C. Integración: cómo se mantiene actualizado

El problema de fondo: el torneo se mueve y **no hay ninguna fuente automática**.
Si nadie actualiza, la app muestra un partido viejo y la desinstalan.

| Opción | Costo | Riesgo | Cuándo conviene |
|---|---|---|---|
| **A. Manual** con `seed_content.py` | 0 | Se olvida si no hay disciplina | Ahora, para el día 1 |
| **B. API de datos de fútbol** (API-Football y similares) | USD 20–30/mes, con free tier limitado | Depende de un tercero pago; mapear nombres de equipos | Cuando haya auspiciantes que lo paguen |
| **C. Scraping** de un sitio de resultados | 0 | Frágil (cambia el HTML), términos de uso dudosos, se rompe sin avisar | No recomendado |
| **D. Panel de administración propio** | Alto (login, formularios, permisos, tests) | Mucho código para poco uso al principio | Si el proyecto crece y hay más de una persona cargando |

**Recomendación:** A para el lanzamiento, B cuando la app justifique el gasto.
Con la API propia ya hecha, integrar B es un job programado que llame a
`seed_content` con los datos del proveedor: no hay que tocar la app, solo el
backend.

---

## D. Lo que necesito de vos para arrancar mañana

1. **Decidir `/docs`** en producción (B3): apagado, con auth, o público.
2. **Confirmar el contenido del día 1**: qué partido, qué noticias, quién es el
   primer auspiciante (nombre, frase, a dónde linkea).
3. **Elegir hosting** para saber dónde va a correr `seed_content`.
4. **La lista de los 12 testers** (emails de cuentas Google).

Con eso, el orden de mañana sería: B1 → B2 → B3 → B4, y B5 si hay tiempo.
