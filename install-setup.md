# 🚀 Guía de Instalación Completa

## ✅ Pasos Completados Automáticamente

1. ✅ Archivo `google-services.json` movido a `android/app/`
2. ✅ Configuración de Gradle actualizada
3. ✅ Dependencias de Firebase nativas agregadas
4. ✅ Código actualizado para usar Firebase nativo
5. ✅ Archivos de configuración Android creados

## 📋 Próximos Pasos

### 1. Instalar Dependencias
```bash
npm install
```

### 2. Limpiar Cache (Recomendado)
```bash
npx expo install --fix
```

### 3. Ejecutar la App
```bash
# Para desarrollo
npm start

# Para Android específicamente
npm run android
```

### 4. Si hay Problemas con Metro
```bash
npx expo start --clear
```

## 🔧 Configuración de Firebase Console

### Habilitar Servicios en Firebase:

1. **Authentication**:
   - Ve a Authentication > Sign-in method
   - Habilita "Email/Password"

2. **Firestore Database**:
   - Ve a Firestore Database
   - Crear base de datos en modo de prueba
   - Aplicar las reglas de seguridad del README

3. **Configuración Android**:
   - Verifica que el package name sea: `com.empresa.controlturnos`
   - El archivo `google-services.json` debe coincidir con este package

## 📱 Generar APK

### Método 1: EAS Build (Recomendado)
```bash
npm install -g @expo/eas-cli
eas login
eas build:configure
eas build --platform android --profile preview
```

### Método 2: Expo Build Clásico
```bash
expo build:android
```

## 🐛 Solución de Problemas Comunes

### Error: "Default FirebaseApp is not initialized"
- Verifica que `google-services.json` esté en `android/app/`
- Ejecuta: `npx expo start --clear`

### Error de Gradle
- Verifica que tengas Java 11 o superior
- Ejecuta: `./gradlew clean` en la carpeta android

### Error de Metro Bundler
```bash
npx expo start --clear
npx react-native start --reset-cache
```

### Error de Dependencias
```bash
rm -rf node_modules
rm package-lock.json
npm install
```

## ✅ Verificar Instalación

La app debería:
1. ✅ Mostrar pantalla de login
2. ✅ Permitir registro de usuarios
3. ✅ Conectar con Firebase correctamente (verifica la consola para el mensaje "✅ Conexión a Firestore exitosa")
4. ✅ Mostrar dashboard después del login

## 🔥 Configuración de Firebase Console

### 1. Aplicar Reglas de Firestore
Copia el contenido del archivo `firestore.rules` y pégalo en:
- Firebase Console > Firestore Database > Rules

### 2. Crear Primer Usuario Administrador
1. Registra un usuario en la app
2. Ve a Firebase Console > Firestore Database
3. Busca la colección 'users'
4. Encuentra tu usuario y cambia el campo 'rol' de 'empleado' a 'admin'

### 3. Verificar Conexión
Al iniciar la app, revisa la consola de desarrollo para ver:
```
🔥 Probando conexión a Firebase...
✅ Conexión a Firestore exitosa
📊 Número de documentos en users: X
```

## 📞 Soporte

Si encuentras problemas:
1. Revisa los logs en la consola
2. Verifica la configuración de Firebase
3. Asegúrate de que todas las dependencias estén instaladas