# 09 — Roadmap

## Fase 0 — Base (hecho)

- [x] Backend FanApp API (auth, partidos, noticias, tabla, plantel)
- [x] Base de datos + migraciones + seed
- [x] Tests del backend
- [x] Documentación

## Fase 1 — Esqueleto de la app

- [x] Instalar Flutter (3.50.2)
- [ ] Instalar Android SDK (necesario para APK)
- [x] `flutter create` y estructura de carpetas
- [x] Tema azulgrana (`AppColors`, `AppTheme`)
- [x] Cliente API + modelos + repositorio
- [x] Navegación con 4 tabs (Inicio real, resto placeholders)
- [x] Pantalla Inicio con datos reales (partido, tabla, noticias)
- [x] `flutter analyze` sin errores y test de humo

## Fase 2 — Pantallas

- [x] Inicio (próximo partido + tabla resumida + noticias)
- [x] Partidos (próximos y resultados)
- [x] Noticias + detalle
- [x] Plantel (agrupado por posición)
- [x] Ajustes / acerca de
- [x] CORS en la API para Flutter web
- [x] Build web y captura de pantalla

## Fase 2.5 — Comunidad

- [x] La Tribuna: muro, likes y login
- [x] Juntadas Cuervas (plan, dirección, fecha, requisitos, edad, contribución)
- [x] Franja de auspiciantes nativa
- [ ] Reportar / bloquear + términos
- [ ] "Me sumo" a una juntada

## Fase 3 — Cuenta y push

- [ ] Login / registro
- [ ] Guardado seguro del token
- [ ] FCM + endpoint de device tokens en el backend
- [ ] Notificación de gol

## Fase 4 — Publicación

- [ ] Deploy del backend (Cloud Run / Render)
- [ ] Íconos y splash definitivos
- [ ] Ficha Play Store (capturas, política de privacidad)
- [ ] Build AAB firmado y subida
- [ ] iOS: CI con Mac + App Store Connect

## Ideas para después

- Predicciones entre hinchas.
- Encuesta "jugador del partido".
- Modo offline.
- Radio / podcast.
- Widget de Android con el próximo partido.
