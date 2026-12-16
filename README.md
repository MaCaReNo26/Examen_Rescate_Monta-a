# Rescate en Montaña
### Sistema de Telemetría y Gestión de Emergencias en Tiempo Real

Aplicación móvil desarrollada con **Flutter** e integrada con **Supabase (PostgreSQL y Realtime)** para el monitoreo de andinistas y la gestión de emergencias en actividades de montaña.

El sistema permite detectar posibles caídas mediante los sensores del dispositivo, registrar la ubicación GPS, consultar condiciones meteorológicas y establecer comunicación en tiempo real entre andinistas y equipos de rescate.

## Características principales

### Perfil Andinista

- **Detección automática de caídas:** Monitoreo de aceleración mediante el sensor del dispositivo, identificando patrones de caída libre inferiores a `3.5 m/s²` seguidos de impactos superiores a `22 m/s²`.
- **Simulación de emergencias:** Opción para simular una caída y comprobar el funcionamiento del sistema.
- **Confirmación de seguridad:** Cuenta regresiva de 20 segundos antes de emitir una alerta automática, con posibilidad de cancelarla mediante la opción "ESTOY BIEN".
- **Seguimiento GPS:** Envío periódico de coordenadas de latitud, longitud y altitud.
- **Comunicación en tiempo real:** Chat operativo para mantener contacto con el equipo de rescate.
- **Salida segura:** Temporizador obligatorio de 30 segundos antes de completar el cierre de sesión.

### Perfil Rescatista

- **Recepción de emergencias:** Visualización de alertas activas generadas por los andinistas.
- **Ubicación en tiempo real:** Visualización de la posición del usuario mediante un mapa interactivo implementado con `flutter_map`.
- **Información meteorológica:** Consulta de las condiciones climáticas correspondientes a la ubicación del andinista.
- **Comunicación bidireccional:** Chat en tiempo real mediante Supabase Realtime.
- **Gestión de rescates:** Seguimiento y actualización del estado de las emergencias.

## Tecnologías utilizadas

| Tecnología | Aplicación |
|---|---|
| Flutter | Desarrollo de la aplicación móvil |
| Dart | Lenguaje de programación |
| Supabase | Backend y servicios de base de datos |
| PostgreSQL | Almacenamiento de información |
| Supabase Realtime | Sincronización y comunicación en tiempo real |
| GPS | Geolocalización de los andinistas |
| Acelerómetro | Detección de posibles caídas |
| flutter_map | Visualización de mapas |
 
## Arquitectura del sistema

La aplicación contempla dos perfiles operativos que trabajan sobre una infraestructura compartida:

1. **Andinista:** Registra información de sensores y ubicación, genera alertas de emergencia y mantiene comunicación con los rescatistas.
2. **Rescatista:** Recibe las notificaciones de emergencia, consulta la ubicación del andinista y administra el seguimiento del rescate.

La comunicación entre ambos perfiles se realiza mediante los servicios de Supabase, permitiendo mantener sincronizada la información durante las operaciones.

## Estructura del proyecto

```text
rescate_montana/
├── apk/
│   └── rescate-montana.apk
├── evidencias/
│   └── Capturas de pruebas funcionales
├── lib/
│   ├── config/
│   │   └── supabase_config.example.dart
│   ├── logic/
│   │   └── fall_detector_engine.dart
│   ├── models/
│   ├── providers/
│   │   └── rescue_controller.dart
│   └── screens/
├── test/
│   └── widget_test.dart
├── VERIFICACION.md
└── README.md
```

## Instalación y configuración

### Requisitos previos

- Flutter SDK.
- Dart SDK.
- Android Studio o Visual Studio Code.
- Cuenta y proyecto configurado en Supabase.
- Dispositivo Android o emulador compatible.

### 1. Clonar el repositorio

```bash
git clone https://github.com/MaCaReNo26/Examen_Rescate_Monta-a.git

cd Examen_Rescate_Monta-a
```

### 2. Configurar Supabase

Crear una copia del archivo de configuración de ejemplo:

```text
lib/config/supabase_config.example.dart
```

Renombrar la copia como:

```text
lib/config/supabase_config.dart
```

Configurar las credenciales correspondientes al proyecto:

- `supabaseUrl`
- `supabaseAnonKey`

**Importante:** El archivo que contiene las credenciales reales está excluido del control de versiones mediante `.gitignore`. No se deben publicar claves privadas ni credenciales sensibles.

### 3. Instalar dependencias

```bash
flutter pub get
```

### 4. Verificar el proyecto

Ejecutar el análisis estático y las pruebas:

```bash
flutter analyze
flutter test
```

### 5. Ejecutar la aplicación

```bash
flutter run
```

## Instalador Android

El proyecto incluye una versión compilada para dispositivos Android.

**Ubicación:** `apk/rescate-montana.apk`

## Evidencias y documentación

El repositorio incluye documentación complementaria para revisar el funcionamiento y las pruebas realizadas:

- **Evidencias:** Directorio `evidencias/`, con capturas de pantalla de las pruebas funcionales.
- **Informe de verificación:** Archivo [`VERIFICACION.md`](VERIFICACION.md), que contiene el detalle de las pruebas y sus respectivas evidencias.

## Enlace al APK

https://drive.google.com/file/d/1hzG9qTgntQ0-QDnorerH2pqSLZohD34Q/view?usp=sharing

## Autor

**Alex Suárez**

Desarrollo de Aplicaciones Móviles  
Escuela de Formación de Tecnólogos (ESFOT)  
Escuela Politécnica Nacional (EPN)

---

Proyecto académico orientado al desarrollo de soluciones móviles para monitoreo, telemetría y gestión de emergencias en entornos de montaña.
