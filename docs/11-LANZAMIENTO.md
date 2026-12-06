# 11 — Lanzamiento en Google Play

Checklist para publicar Cuervos. **Ojo: el calendario no depende solo de la
plata.** Hay una regla de Google que agrega dos semanas.

## La regla que manda: 12 testers × 14 días

Las cuentas **personales** de desarrollador creadas después del **13/11/2023**
tienen que correr una **prueba cerrada con al menos 12 testers inscriptos de
forma continua durante 14 días** antes de poder pedir acceso a producción.
Recién cumplido eso se puede mandar a revisión la versión pública.

Fuente: [App testing requirements for new personal developer
accounts](https://support.google.com/googleplay/android-developer/answer/14151465)
· [Registro y fee de USD 25](https://support.google.com/googleplay/android-developer/answer/6112435)

Consecuencia práctica: **pagar el 8 de enero no significa publicar el 8 de
enero.** El 8 arranca el reloj.

## Calendario realista

| Fecha | Qué pasa | Quién |
|---|---|---|
| **Antes del 8/1/2027** | API desplegada y AAB final compilado | nosotros |
| **8/1/2027** | Pagar USD 25 + verificación de identidad (DNI y tarjeta a tu nombre; no acepta prepagas) | vos |
| 8/1 – 10/1 | Crear la app, subir el AAB a **prueba cerrada**, invitar a los 12 testers | vos |
| 8/1 – 10/1 | Verificación de identidad aprobada (puede tardar 1–2 días) | Google |
| **10/1 – 24/1** | Los 12 testers tienen que estar **inscriptos y usando** la app 14 días corridos | tus testers |
| ~24/1 | Pedir acceso a producción (cuestionario en el Dashboard) | vos |
| 24/1 – 31/1 | Revisión de Google (1–7 días) | Google |
| **fines de enero 2027** | Publicación | — |

> El riesgo más subestimado no es técnico: son **los 12 testers**. Si no tenés
> 12 personas con cuenta de Google dispuestas a instalarla y usarla, el reloj
> no arranca. Empezá a juntarlas ahora, no el 8.

## Lo que ya está listo

| Pieza | Dónde |
|---|---|
| Íconos Android (legacy + adaptativo + monochrome), iOS y web | `tools/generate_icons.py` → 38 archivos |
| Gráfico destacado 1024×500 | `store/feature-graphic-1024x500.png` |
| Ícono de la ficha 512×512 (opaco) | `store/play-icon-512.png` |
| Ficha y descripciones | `docs/FICHA-PLAY-STORE.md` |
| Política de privacidad | `docs/privacidad.html` |
| Eliminación de cuenta (requisito de Play) | endpoint en la API + opción en la app |
| Build de release apuntando al dominio | `scripts/release.bat` |
| `flutter analyze` / `flutter test` | 15 avisos (todos de deprecación), **22 tests pasan** |
| Permiso de red en release | ✅ `INTERNET` en el manifest principal (ver "trampas") |
| SDK | `minSdk 24`, `targetSdk 36` (Play pide 35+) |

## Infraestructura decidida (5/12/2026)

| Cosa | Valor |
|---|---|
| API | `https://api.cuervos.app` (Render hoy; VPS DonWeb si conviene después) |
| Web / PWA | `cuervos.app` |
| Deploy | viernes **8/1/2027** |
| Cuenta de Play | USD 25, pago único |

La app apunta **al dominio**, no al host (`app/lib/core/config.dart`). Eso
significa que mudar la API de Render a un VPS de DonWeb es cambiar un registro
DNS: no hay que recompilar ni publicar otra versión. Si el AAB apuntara a
`cuervos-api.onrender.com`, cada mudanza costaría una release nueva.

## Lo que falta, en orden

1. **Pushear los dos repos** (bloqueado: falta token). Sin push no hay deploy ni
   Pages para la política de privacidad.
2. **Desplegar la API** — ver `projects/fanapp-api-main/DEPLOY.md`. Hay dos
   caminos listos: Render (`render.yaml`) o VPS con Docker (`deploy/`).
3. **Compilar el AAB final**:
   `scripts\release.bat` (ya apunta solo a `api.cuervos.app`).
4. **Cuenta de Play** (8/1/2027) + verificación de identidad.
5. **Ficha**: subir gráfico, ícono y capturas.
6. **Formularios de Play** (los tres que rechazan si están mal):
   - *Data safety*: qué datos junta (email, contenido que publica) y si se
     comparten.
   - *Clasificación de contenido* (cuestionario IARC): ojo con el contenido
     generado por usuarios y los reportes.
   - *Anuncios*: la app tiene **auspiciantes nativos** = publicidad directa.
     Hay que declarar "contiene anuncios".
7. **Acceso para revisores**: la app pide login para La Tribuna. Play necesita
   **usuario y contraseña de prueba** o instrucciones. Sin esto, el revisor ve
   una app a medias y la rechaza.
8. **Prueba cerrada** con los 12 testers.

## Trampas que ya vi y hay que evitar

| Trampa | Por qué duele | Qué hacer |
|---|---|---|
| **Permiso `INTERNET` solo en debug** | El template de Flutter lo pone en `src/debug` y `src/profile`, no en `src/main`. El AAB de release no tiene red: la app abre vacía y la rechazan | Ya está en `app/src/main/AndroidManifest.xml`. Si tocás el manifest, verificá que siga |
| API caída o `api.cuervos.app` sin DNS | La app abre y no carga nada; rechazo por "no funciona" | Probar `/health/db` **antes** de subir el AAB |
| API en plan free de Render dormida | El revisor entra, espera 50 s y la app parece caída | Plan pago (USD 7/mes) o VPS que no duerma |
| La cuenta demo de los revisores no existe en producción | Play no puede pasar del login y rechaza por "acceso restringido" | Después del deploy: crear `test@fanapp.com.ar` en la base y probar el login desde el celular |
| API sin HTTPS válido | `.app` exige HTTPS; el sistema no confía en un cert vencido | Caddy/Let's Encrypt, verificar el candado en el navegador |
| Mismo `versionCode` en dos subidas | Play rechaza el AAB | Subir `version` en `pubspec.yaml` (ej. `1.0.0+2`) |
| Política de privacidad no pública | Requisito obligatorio | Publicarla en GitHub Pages desde `docs/` |
| 12 testers sin usar la app | Google revisa que haya uso real, no solo inscripción | Pedirles que abran pantallas y reporten algo |
| Capturas con datos de prueba raros | Queda fea la ficha | Rehacerlas con la API real cargada |

## Antes de cada subida

```powershell
cd projects\cuervos\app
flutter analyze          # tiene que quedar sin errores
flutter test             # 22 tests: cliente HTTP, sesión y modelos
python ..\tools\generate_icons.py --check
cd ..\..
python projects\cuervos\tools\audit_aab.py   # permiso INTERNET, firma, íconos
```

El auditor mira **dentro** del AAB, no el código: verifica que el permiso de
red haya llegado al manifest final (es el que faltaba), que no haya cleartext,
que esté firmado y que lleve los íconos. Devuelve 1 si algo crítico falla.

Después, el build (ya apunta solo a `api.cuervos.app`):

```powershell
cd projects\cuervos
scripts\release.bat apk    # apk = además del AAB, para probar en el celular
```
