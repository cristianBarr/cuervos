# 07 — Cómo explicarlo (demo y entrevista)

## Pitch de 30 segundos

> "Cuervos es una app para el hincha de San Lorenzo. Muestra el próximo partido,
> la tabla, las noticias y el plantel en menos de dos segundos. La hice con
> Flutter y un backend propio en FastAPI con PostgreSQL. Está publicada en
> Google Play y el código está en GitHub."

## Explicación de 2 minutos

1. **Problema**: la app oficial está pensada para trámites de socio; para lo
   deportivo es lenta. Las apps genéricas no tienen identidad del club.
2. **Solución**: app chica con 4 secciones y notificaciones de gol.
3. **Arquitectura**: Flutter (una base para Android e iOS) contra una API REST
   propia (FastAPI + PostgreSQL). La app nunca toca la base: solo la API.
4. **Decisiones**: Riverpod para estado, Dio con interceptor de JWT, go_router
   para deep links de notificaciones.
5. **Resultado**: build publicado, backend desplegado, tests del backend.

## Preguntas típicas (y respuesta)

**¿Por qué Flutter?**
Un solo código para las dos tiendas y rendimiento nativo. La contra es que iOS
igual necesita Mac para compilar.

**¿Cómo manejás el login?**
El backend emite un JWT firmado. La app lo guarda cifrado con
`flutter_secure_storage` y lo manda en `Authorization: Bearer`. Si da 401,
borra el token y vuelve al login.

**¿Qué pasa si no hay internet?**
La pantalla muestra el último dato cacheado y un aviso; el botón reintentar
vuelve a pedir. (Caché con `dio_cache_interceptor` si hace falta offline real.)

**¿Cómo evitás que la app se rompa si la API cambia?**
Modelos con parseo defensivo (`fromJson` tolerante), capa de repositorio única
y tests de contrato contra el backend.

**¿Cómo testeás?**
Backend: pytest (11 tests). App: tests de widgets de las pantallas críticas y
un test de integración del flujo login → partidos.

**¿Qué fue lo más difícil?**
Elegir qué NO hacer: la app oficial ya cubre socio y entradas; el valor está en
la velocidad y lo deportivo.

**¿Es oficial?**
No. Es un proyecto de hincha; está aclarado en la app y en la tienda.

## Demo (3 minutos)

1. Abrir en el celular: Inicio con el próximo partido.
2. Tocar Partidos → abrir un partido → compartir.
3. Noticias → abrir una → volver.
4. Mostrar la notificación push de gol.
5. Cerrar con la arquitectura en una diapositiva.
