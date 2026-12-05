# 06 — Pantallas y navegación

## Navegación principal

Barra inferior con 4 secciones:

```
[ Inicio ] [ Partidos ] [ Noticias ] [ Más ]
```

- **Inicio**: próximo partido, último resultado, tabla resumida, últimas 3 noticias.
- **Partidos**: lista por fecha (próximos / resultados).
- **Noticias**: feed con imagen, categoría y fecha.
- **Más**: plantel, ajustes, acerca de, "no oficial".

Detalle de partido y detalle de noticia se abren como pantalla completa (push).

## Pantalla por pantalla

### Inicio
- Hero con el próximo partido: escudos, fecha, estadio, cuenta regresiva.
- Card "Último resultado".
- Tabla: top 5 + fila de San Lorenzo resaltada.
- 3 noticias.

### Partidos
- Tabs: **Próximos** / **Resultados**.
- Item: fecha, equipos, marcador (si jugado), competición.
- Pull-to-refresh.
- Vacío: "No hay partidos cargados".

### Detalle de partido
- Escudos, marcador grande, estado (Programado / En vivo / Final).
- Estadio, competición, fecha en hora local.
- Botón "Compartir".

### Noticias
- Lista con imagen, categoría (chip), título, fecha.
- Paginación infinita (offset +20).

### Detalle de noticia
- Imagen de portada, título, fecha, cuerpo.
- Botón compartir.

### Plantel
- Agrupado por posición: Arqueros, Defensores, Mediocampistas, Delanteros.
- Item: número, nombre, nacionalidad.

### Más / Ajustes
- Equipo favorito (por ahora San Lorenzo).
- Notificaciones on/off.
- Acerca de: versión, "app no oficial", link al repo.

## Estados de cada pantalla

Toda pantalla que pide datos tiene **cuatro estados**:

1. **Loading**: skeleton o spinner.
2. **Data**: contenido.
3. **Empty**: mensaje claro + acción (reintentar/actualizar).
4. **Error**: mensaje + botón "Reintentar" (nunca un error crudo).

## Componentes reutilizables

- `TeamBadge` (escudo o iniciales).
- `MatchCard`.
- `NewsCard`.
- `StandingsRow`.
- `ErrorView`.
- `EmptyView`.
- `LoadingView`.
