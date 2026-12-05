# Glosario

Términos que aparecen en el proyecto, explicados simple.

- **API**: la puerta por donde la app pide datos al servidor.
- **Endpoint**: cada "dirección" de la API (ej. `/api/v1/matches`).
- **JSON**: formato de texto con el que viajan los datos.
- **REST**: estilo de API basado en recursos y verbos HTTP (GET, POST, PATCH, DELETE).
- **JWT**: token firmado que dice quién sos. La app lo manda en cada request.
- **Bearer**: forma de mandar el token: `Authorization: Bearer <token>`.
- **FastAPI**: framework de Python para APIs.
- **SQLAlchemy**: ORM de Python; convierte clases en tablas.
- **Alembic**: migraciones de base de datos (versiona los cambios de tablas).
- **PostgreSQL**: base de datos relacional.
- **Docker**: corre servicios (base de datos, etc.) en contenedores aislados.
- **Compose**: archivo que levanta varios contenedores juntos.
- **Flutter**: framework de Google para apps móviles.
- **Dart**: lenguaje de Flutter.
- **Widget**: cada pieza visual de Flutter (un botón, una tarjeta, una pantalla).
- **State**: los datos que cambian y hacen que la UI se redibuje.
- **Riverpod**: librería para manejar estado.
- **Dio**: cliente HTTP de Dart.
- **go_router**: navegación entre pantallas.
- **JWT secure storage**: guardar el token cifrado en el teléfono.
- **FCM**: Firebase Cloud Messaging, el servicio de notificaciones push.
- **AAB**: formato de paquete que pide Google Play.
- **APK**: instalador directo de Android (para probar, no para publicar).
- **Firma (keystore)**: clave con la que se firma la app para publicarla.
- **Target API level**: versión de Android que exige la tienda.
- **CI**: servidor que compila y testea automáticamente (ej. GitHub Actions).
- **Codemagic**: CI especializado en Flutter, con runners macOS para iOS.
