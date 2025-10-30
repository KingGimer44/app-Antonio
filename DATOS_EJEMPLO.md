# 📋 Datos de Ejemplo para Pruebas

## 👤 Usuarios de Prueba

### Administrador
- **Email**: admin@empresa.com
- **Contraseña**: admin123
- **Nombre**: Juan Pérez
- **Rol**: admin

### Supervisor
- **Email**: supervisor@empresa.com
- **Contraseña**: super123
- **Nombre**: María García
- **Rol**: supervisor

### Empleado
- **Email**: empleado@empresa.com
- **Contraseña**: emp123
- **Nombre**: Carlos López
- **Rol**: empleado

## 🏢 Ubicaciones de Ejemplo

- Entrada Principal
- Estacionamiento Norte
- Área de Carga
- Oficinas Administrativas
- Almacén General
- Recepción Visitantes

## 📅 Tipos de Turno

- **Guardia de Seguridad**: Turnos de 8 horas
- **Mantenimiento**: Turnos de 6 horas
- **Limpieza**: Turnos de 4 horas
- **Supervisión**: Turnos de 12 horas

## ⏰ Horarios Comunes

### Turnos de Seguridad
- **Matutino**: 06:00 - 14:00
- **Vespertino**: 14:00 - 22:00
- **Nocturno**: 22:00 - 06:00

### Turnos de Mantenimiento
- **Mañana**: 08:00 - 14:00
- **Tarde**: 14:00 - 20:00

### Turnos de Limpieza
- **Oficinas**: 18:00 - 22:00
- **Áreas Comunes**: 05:00 - 09:00

## 🔧 Configuración Inicial

### 1. Crear Usuarios Administradores
Después de instalar la app, registra el primer usuario administrador y luego actualiza su rol en Firebase Console:

1. Ve a Firestore Database
2. Busca la colección 'users'
3. Encuentra el documento del usuario
4. Cambia el campo 'rol' de 'empleado' a 'admin'

### 2. Estructura de Datos en Firestore

#### Colección: users
```json
{
  "email": "admin@empresa.com",
  "nombre": "Juan Pérez",
  "rol": "admin",
  "telefono": "+52 55 1234 5678",
  "fechaCreacion": "2024-01-15T10:00:00Z",
  "activo": true
}
```

#### Colección: turnos
```json
{
  "usuarioId": "user-id-firebase",
  "nombreUsuario": "Carlos López",
  "emailUsuario": "empleado@empresa.com",
  "fecha": "2024-01-20T00:00:00Z",
  "horaInicio": "2024-01-20T06:00:00Z",
  "horaFin": "2024-01-20T14:00:00Z",
  "ubicacion": "Entrada Principal",
  "descripcion": "Turno de seguridad matutino",
  "tipo": "guardia",
  "estado": "pendiente",
  "creadoPor": "admin-user-id",
  "fechaCreacion": "2024-01-15T10:00:00Z"
}
```

## 📱 Flujo de Prueba Recomendado

### Como Administrador:
1. Registrarse y cambiar rol a admin
2. Crear usuarios empleados
3. Crear turnos para diferentes empleados
4. Ver reportes y estadísticas

### Como Empleado:
1. Registrarse como empleado
2. Ver turnos asignados
3. Marcar asistencia en turnos pasados
4. Actualizar perfil personal

### Como Supervisor:
1. Registrarse y cambiar rol a supervisor
2. Crear turnos para empleados
3. Ver reportes básicos
4. Supervisar asistencia

## 🎯 Casos de Uso para Probar

1. **Creación masiva de turnos**: Crear turnos para una semana completa
2. **Marcado de asistencia**: Marcar presente/falta en turnos pasados
3. **Reportes por período**: Ver estadísticas semanales, mensuales y anuales
4. **Gestión de perfiles**: Editar información personal
5. **Navegación entre roles**: Probar funcionalidades según el rol del usuario

## 🚨 Notas Importantes

- Los empleados solo pueden ver y marcar asistencia en sus propios turnos
- Los supervisores pueden crear turnos y ver reportes básicos
- Los administradores tienen acceso completo a todas las funcionalidades
- Los turnos solo se pueden marcar como presente/falta después de la fecha programada
- Las estadísticas se actualizan en tiempo real