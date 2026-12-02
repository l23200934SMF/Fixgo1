# FixGo 🔧

**Aplicación móvil de servicios de reparación a domicilio.**

## 1. Descripción

FixGo es una aplicación desarrollada para facilitar la solicitud de servicios de reparación de dispositivos electrónicos, como celulares, computadoras y tablets.

Permite a los usuarios registrar solicitudes, seleccionar el tipo de dispositivo, describir el problema, programar un servicio y consultar el seguimiento de sus reparaciones.

## 2. Funcionalidades

- Registro e inicio de sesión.
- Consulta de dispositivos y categorías de problemas.
- Registro de solicitudes de reparación.
- Registro de direcciones.
- Programación de servicios.
- Consulta y seguimiento de solicitudes.
- Edición de solicitudes.
- Eliminación de solicitudes.

## 3. Tecnologías utilizadas

- Flutter.
- Dart.
- Supabase.
- PostgreSQL.
- Visual Studio Code.

## 4. Estructura del proyecto

```text
lib/
├── screens/
│   ├── confirmacion.dart
│   ├── inicio_sesion.dart
│   ├── inicio.dart
│   ├── nueva_solicitud.dart
│   ├── pantalla_inicio.dart
│   ├── perfil.dart
│   ├── programar_servicio.dart
│   ├── registro.dart
│   ├── seguimiento.dart
│   └── solicitudes.dart
│
├── services/
│   └── supabase_service.dart
│
├── theme/
│   └── tema_aplicacion.dart
│
└── main.dart
```

## 5. Base de datos

La aplicación utiliza Supabase para almacenar la información. La base de datos cuenta con nueve tablas:

- perfiles
- direcciones
- dispositivos
- categorias_problemas
- estados_servicio
- tecnicos
- solicitudes
- seguimientos
- fotografias_solicitud

## 6. Instalación y ejecución

Para ejecutar el proyecto:

1. Clonar el repositorio:
git clone https://github.com/l23200934SMF/Fixgo1.git


2. Entrar a la carpeta:
cd Fixgo1


3. Instalar las dependencias:
flutter pub get


4. Configurar las variables de conexión de Supabase en el archivo `.env`.

5. Ejecutar la aplicación:
flutter run

## 7. Autor
**Santiago Moya Ferrsca.**

Proyecto académico de la carrera de Ingeniería en Tecnologías de la Información y Comunicaciones (ITICS).
