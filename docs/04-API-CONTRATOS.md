# 04 — API: contratos que consume la app

Base: `https://<host>/api/v1`

## Autenticación

1. `POST /auth/register` con `{email, password, full_name}` → usuario.
2. `POST /auth/login` con **form-urlencoded** `username=<email>&password=...`
   → `{"access_token": "...", "token_type": "bearer"}`.
3. En cada request protegido: header `Authorization: Bearer <token>`.

El token dura 30 minutos (`ACCESS_TOKEN_EXPIRE_MINUTES`). Cuando vence, la app
borra la sesión y manda al login.

## Endpoints públicos

| Método | Ruta | Query | Devuelve |
|---|---|---|---|
| GET | `/matches` | `team_id`, `limit`, `offset` | lista de partidos |
| GET | `/matches/{id}` | — | un partido |
| GET | `/posts` | `category`, `limit`, `offset` | `{total, limit, offset, items}` |
| GET | `/posts/{id}` · `/posts/slug/{slug}` | — | una noticia |
| GET | `/standings` | — | tabla ordenada |
| GET | `/players` | `team_id`, `only_active` | plantel |

## Endpoints protegidos (superusuario)

`POST/PATCH/DELETE` en `/matches`, `/posts`, `/players`; `PUT /standings/{team_id}`.

## Ejemplos de JSON

### Partido

```json
{
  "id": 1,
  "match_date": "2026-12-10T22:00:00Z",
  "stadium": "Nuevo Gasómetro",
  "home_score": 0,
  "away_score": 0,
  "status": "scheduled",
  "competition": "Liga Profesional",
  "home_team": {"id": 1, "name": "San Lorenzo", "short_name": "CASLA"},
  "away_team": {"id": 2, "name": "Boca Juniors", "short_name": "CABJ"}
}
```

### Noticia

```json
{
  "id": 1,
  "title": "San Lorenzo presentó la camiseta 2026",
  "slug": "san-lorenzo-presento-la-camiseta-2026",
  "summary": "El Ciclón mostró la nueva indumentaria.",
  "body": "...",
  "image_url": null,
  "category": "club",
  "is_published": true,
  "published_at": "2026-12-05T19:55:16Z"
}
```

### Tabla

```json
{
  "position": 2, "played": 12, "won": 7, "drawn": 3, "lost": 2,
  "goals_for": 22, "goals_against": 12, "points": 24,
  "goal_difference": 10,
  "team": {"id": 1, "name": "San Lorenzo", "short_name": "CASLA"}
}
```

## Errores

Formato FastAPI:

```json
{"detail": "Partido 99 no encontrado."}
```

| Código | Significado | Qué hace la app |
|---|---|---|
| 401 | Token vencido/ausente | Cierra sesión y va al login |
| 403 | Sin permisos | Muestra "no tenés permiso" |
| 404 | No existe | Muestra estado vacío |
| 422 | Datos inválidos | Muestra el primer error del campo |
| 5xx | Error del servidor | Muestra "reintentar" |
