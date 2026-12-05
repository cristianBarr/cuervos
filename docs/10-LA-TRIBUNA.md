# 10 — La Tribuna (comunidad) y Juntadas Cuervas

## Qué es

El muro social de Cuervos: los hinchas publican, comentan con "¡Vamos!" y
organizan **Juntadas Cuervas** (fiesta, cine, fútbol, videojuegos).

## Por qué una comunidad

- La app oficial resuelve trámites; no tiene vida social.
- Una app de hincha sin comunidad es solo un lector de noticias.
- El contenido generado por usuarios hace que la app se abra todos los días.

## Modelo de datos

`community_posts`:

| Campo | Tipo | Cuándo |
|---|---|---|
| `body` | texto (2–500) | Siempre |
| `kind` | `general` \| `juntada` | Siempre |
| `plan` | fiesta, cine, futbol, videojuegos, otro | Juntada |
| `place` | dirección | Juntada (obligatorio) |
| `scheduled_at` | fecha y hora | Juntada (obligatorio) |
| `requirements` | texto | Juntada (opcional) |
| `contribution` | texto ("$5.000", "Gratis") | Juntada (opcional) |
| `likes_count` | entero | Siempre |

`community_likes`: única por (post, usuario) para que nadie likee dos veces.

## Reglas de negocio

- Para publicar hay que estar logueado; leer es público.
- Una juntada **exige** dirección y fecha/hora.
- Solo el autor (o un superusuario) puede borrar.
- No se pide edad: no aporta y complica la publicación.

## Publicidad

`sponsors` guarda los auspiciantes. La app pide `/sponsors/active` y muestra
**una franja nativa** dentro del feed (no un popup). Rotación por `weight`.

### Por qué auspiciante directo y no AdMob

| | Auspiciante directo | AdMob |
|---|---|---|
| Ingreso | Fijo por mes | Por impresión (centavos) |
| Control | Elegís marcas | Algoritmo |
| Experiencia | Nativa, no molesta | Riesgo de banners feos |
| Requisito | Vender | Volumen de usuarios |

Plan: arrancar con 2–4 auspiciantes locales (City Store, comercios de Boedo,
indumentaria). Cuando la app tenga miles de usuarios, sumar AdMob como relleno.

## Moderación (obligatorio para publicar)

Google Play y Apple exigen, para apps con contenido de usuarios:

1. **Política de privacidad** y términos de uso.
2. **Reportar** publicación y **bloquear** usuario.
3. Moderación (borrar + ocultar con `is_hidden`).
4. Contacto de denuncias.

Estado actual: borrar (autor/admin) y `is_hidden` en el modelo.
Falta: endpoint de reportes, pantalla de reporte y términos.

## Roadmap de la comunidad

- [x] Muro con posts y likes
- [x] Juntadas con plan, dirección, fecha, requisitos, edad y contribución
- [x] Franja de auspiciantes
- [ ] Reportar / bloquear
- [ ] Comentarios
- [ ] Filtro "solo juntadas"
- [ ] "Me sumo" a una juntada (confirmación de asistencia)
- [ ] Notificación cuando alguien se suma a tu juntada
