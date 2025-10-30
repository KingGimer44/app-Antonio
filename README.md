# 📱 App de Control de Turnos y Guardias

Una aplicación móvil completa desarrollada con React Native y Firebase para la gestión de turnos y guardias de personal de seguridad, mantenimiento y otros servicios por horarios.

## 🚀 Características

### ✅ Funcionalidades Implementadas
- **Autenticación completa**: Login y registro de usuarios
- **Gestión de roles**: Admin, Supervisor y Empleado
- **Creación de turnos**: Asignación por fecha, hora y persona
- **Calendario integrado**: Visualización clara de turnos
- **Control de asistencia**: Marcar presente/falta
- **Reportes detallados**: Estadísticas de asistencia y rendimiento
- **Perfil de usuario**: Edición de información personal
- **Base de datos en la nube**: Firebase Firestore
- **Interfaz moderna**: Diseño intuitivo y profesional

### 👥 Roles de Usuario
- **Empleado**: Ver sus turnos, marcar asistencia
- **Supervisor**: Crear turnos, ver reportes básicos
- **Administrador**: Acceso completo, gestión de usuarios y reportes avanzados

## 🛠️ Instalación y Configuración

### 1. Instalar Dependencias
```bash
npm install
```

### 2. Configurar Firebase

1. Ve a [Firebase Console](https://console.firebase.google.com/)
2. Crea un nuevo proyecto
3. Habilita Authentication (Email/Password)
4. Crea una base de datos Firestore
5. En la configuración del proyecto, agrega una app Android
6. Descarga el archivo `google-services.json`
7. El archivo `google-services.json` ya está ubicado en `android/app/` (correcto)

### 3. Configuración Automática

Las credenciales de Firebase se toman automáticamente del archivo `google-services.json`. No necesitas configurar manualmente las credenciales en el código.

### 4. Configurar Reglas de Firestore

En Firebase Console > Firestore Database > Rules, usa estas reglas:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Usuarios pueden leer/escribir su propio perfil
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      allow read: if request.auth != null && 
        (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.rol in ['admin', 'supervisor']);
    }
    
    // Turnos - empleados ven los suyos, admin/supervisor ven todos
    match /turnos/{turnoId} {
      allow read: if request.auth != null && 
        (resource.data.usuarioId == request.auth.uid || 
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.rol in ['admin', 'supervisor']);
      
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.rol in ['admin', 'supervisor'];
        
      allow update: if request.auth != null && 
        (resource.data.usuarioId == request.auth.uid || 
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.rol in ['admin', 'supervisor']);
    }
  }
}
```

### 5. Ejecutar la Aplicación

```bash
# Para desarrollo
npm start

# Para Android
npm run android

# Para iOS
npm run ios
```

## 📱 Generar APK para Producción

### Usando Expo Build (EAS)

1. Instala EAS CLI:
```bash
npm install -g @expo/eas-cli
```

2. Configura EAS:
```bash
eas login
eas build:configure
```

3. Genera el APK:
```bash
eas build --platform android --profile preview
```

### Usando Expo Build Clásico

```bash
expo build:android
```

## 🏗️ Estructura del Proyecto

```
src/
├── config/
│   └── firebase.js          # Configuración de Firebase
├── context/
│   └── AuthContext.js       # Context de autenticación
├── navigation/
│   └── AppNavigator.js      # Navegación principal
└── screens/
    ├── LoginScreen.js       # Pantalla de login
    ├── RegisterScreen.js    # Pantalla de registro
    ├── HomeScreen.js        # Dashboard principal
    ├── TurnosScreen.js      # Lista de turnos
    ├── CrearTurnoScreen.js  # Crear nuevos turnos
    ├── ReportesScreen.js    # Reportes y estadísticas
    └── PerfilScreen.js      # Perfil de usuario
```

## 🎨 Diseño y UX

- **Colores principales**: Azul (#2196F3) para elementos principales
- **Iconografía**: Ionicons para consistencia visual
- **Navegación**: Bottom tabs para acceso rápido
- **Feedback visual**: Estados de carga y confirmaciones
- **Responsive**: Adaptado para diferentes tamaños de pantalla

## 📊 Funcionalidades de Reportes

### Para Administradores y Supervisores:
- Estadísticas generales de turnos
- Porcentaje de asistencia global
- Reportes por empleado
- Filtros por período (semana/mes/año)
- Turnos pendientes y completados

### Para Empleados:
- Sus propios turnos y estadísticas
- Historial de asistencia
- Próximos turnos programados

## 🔐 Seguridad

- Autenticación Firebase
- Roles y permisos por usuario
- Reglas de seguridad en Firestore
- Validación de datos en cliente y servidor

## 🚀 Próximas Mejoras

- [ ] Notificaciones push para recordatorios
- [ ] Geolocalización para check-in
- [ ] Exportar reportes a PDF/Excel
- [ ] Chat interno entre supervisores y empleados
- [ ] Modo offline básico
- [ ] Integración con sistemas de nómina

## 📞 Soporte

Para soporte técnico o consultas sobre la implementación, contacta al equipo de desarrollo.

## 📄 Licencia

Este proyecto está bajo la licencia 0BSD - ver el archivo package.json para más detalles.