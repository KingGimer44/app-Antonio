# Sistema de Turnos - Flutter

Sistema de gestión de turnos y guardias desarrollado en Flutter con Firebase como backend.

## Características

- ✅ Autenticación con Firebase Auth
- ✅ Base de datos en tiempo real con Firestore
- ✅ Gestión de usuarios con roles (admin, supervisor, empleado)
- ✅ Creación y asignación de turnos
- ✅ Calendario interactivo para visualizar turnos
- ✅ Control de asistencia (presente/ausente)
- ✅ Reportes y estadísticas
- ✅ Perfil de usuario editable
- ✅ Navegación intuitiva con bottom tabs

## Requisitos Previos

1. **Flutter SDK** (versión 3.0 o superior)
2. **Android Studio** o **VS Code** con extensiones de Flutter
3. **Firebase CLI** (opcional, para configuración avanzada)

## Instalación

### 1. Instalar Flutter

Si no tienes Flutter instalado:

```bash
# Windows (usando Git)
git clone https://github.com/flutter/flutter.git -b stable
# Agregar flutter/bin al PATH

# Verificar instalación
flutter doctor
```

### 2. Configurar el proyecto

```bash
# Obtener dependencias
flutter pub get

# Verificar que todo esté configurado
flutter doctor
```

### 3. Configurar Firebase

El proyecto ya está configurado para usar tu proyecto Firebase existente:
- Project ID: `turnos-fd8a8`
- Las credenciales están en `lib/firebase_options.dart`
- El archivo `google-services.json` debe estar en `android/app/`

### 4. Ejecutar la aplicación

```bash
# Para Android
flutter run

# Para modo debug con hot reload
flutter run --debug

# Para release
flutter run --release
```

## Estructura del Proyecto

```
lib/
├── main.dart                 # Punto de entrada de la aplicación
├── firebase_options.dart     # Configuración de Firebase
├── models/                   # Modelos de datos
│   ├── user_model.dart
│   └── turno_model.dart
├── providers/                # Gestión de estado
│   └── auth_provider.dart
├── screens/                  # Pantallas de la aplicación
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── home_screen.dart
│   ├── turnos_screen.dart
│   ├── crear_turno_screen.dart
│   ├── reportes_screen.dart
│   └── perfil_screen.dart
└── widgets/                  # Widgets reutilizables
    └── loading_screen.dart
```

## Funcionalidades por Rol

### Empleado
- Ver sus propios turnos
- Marcar asistencia
- Ver reportes personales
- Editar perfil

### Supervisor
- Todo lo del empleado +
- Ver turnos de todos los usuarios
- Crear nuevos turnos
- Marcar asistencia de otros usuarios
- Ver reportes generales

### Admin
- Todo lo del supervisor +
- Gestión completa de usuarios
- Acceso a todas las estadísticas
- Control total del sistema

## Comandos Útiles

```bash
# Limpiar proyecto
flutter clean
flutter pub get

# Generar APK
flutter build apk

# Generar AAB (para Play Store)
flutter build appbundle

# Ejecutar tests
flutter test

# Analizar código
flutter analyze
```

## Solución de Problemas

### Error de Firebase
Si tienes problemas con Firebase:
1. Verifica que `google-services.json` esté en `android/app/`
2. Ejecuta `flutter clean && flutter pub get`
3. Reinicia el emulador/dispositivo

### Error de dependencias
```bash
flutter clean
flutter pub cache repair
flutter pub get
```

### Error de Gradle
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
```

## Ventajas de Flutter sobre React Native

1. **Mejor integración con Firebase** - Sin problemas de compatibilidad
2. **Rendimiento superior** - Compilación nativa
3. **UI consistente** - Mismo aspecto en todas las plataformas
4. **Hot reload más rápido** - Desarrollo más eficiente
5. **Menos dependencias** - Menos problemas de versiones
6. **Mejor documentación** - Más fácil de mantener

## Migración Completada

✅ Autenticación (login/registro)
✅ Gestión de usuarios y roles
✅ Sistema de turnos con calendario
✅ Control de asistencia
✅ Reportes y estadísticas
✅ Perfil de usuario
✅ Navegación completa
✅ Integración con Firebase
✅ UI moderna y responsive

El proyecto está listo para usar. Solo ejecuta `flutter run` y disfruta de una experiencia sin errores de Firebase.