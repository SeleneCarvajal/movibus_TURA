# MoviBus TURA

## Arquitectura de la aplicación
La aplicación está construida en **Flutter** siguiendo una arquitectura modular:
- **Presentación (UI):** Pantallas en Flutter con navegación entre vistas (Login, Registro, Gestión de Tareas, Perfil de Usuario).
- **Gestión de estado:** Uso de `setState` y validaciones de formularios; integración con `Provider` para sincronización en tiempo real.
- **Datos locales:** Base de datos **SQLite** para almacenamiento offline y sincronización con datos remotos.
- **Datos remotos:** Integración con **Firebase Authentication** para login seguro y **Firebase Cloud Messaging** para notificaciones push.
- **Servicios externos:** Consumo de APIs REST mediante el paquete `http`.

## Dependencias utilizadas
Principales librerías y paquetes:
- `flutter` (SDK base)
- `firebase_core` (configuración de Firebase)
- `firebase_auth` (autenticación de usuarios)
- `firebase_messaging` (notificaciones push)
- `sqflite` (base de datos local SQLite)
- `path_provider` (gestión de rutas locales)
- `http` (consumo de APIs REST)
- `provider` (gestión de estado)
- `image_picker` (selección de imágenes desde cámara/galería)

## Pruebas realizadas
- **Pruebas unitarias:** Validación de funciones de login y sincronización de datos.
- **Pruebas de integración:** Navegación entre pantallas, flujo de autenticación y persistencia de datos.
- **Pruebas en dispositivo físico (Redmi Note 9):**
    - Instalación del APK generado.
    - Validación de permisos (cámara, notificaciones).
    - Confirmación de recepción de notificaciones push.
    - Pruebas de sincronización offline/online con SQLite y Firebase.
    - Validación de UI y feedback al usuario mediante SnackBars.

## Instrucciones de instalación y uso
1. **Clonar el repositorio:**
   ```bash
   git clone https://github.com/SeleneCarvajal/movibus_TURA.git
