import { collection, getDocs, addDoc, limit, serverTimestamp } from 'firebase/firestore';
import { db, addUser, getTurnos } from '../config/firebase';

// Función para probar la conexión a Firebase
export const testFirebaseConnection = async () => {
  try {
    console.log('🔥 Probando conexión a Firebase...');
    
    // Probar lectura de una colección
    const testSnapshot = await getDocs(collection(db, 'users'));
    console.log('✅ Conexión a Firestore exitosa');
    console.log('📊 Número de documentos en users:', testSnapshot.size);
    
    return true;
  } catch (error) {
    console.error('❌ Error de conexión a Firebase:', error);
    return false;
  }
};

// Función para crear un usuario de prueba
export const createTestUser = async () => {
  try {
    await addUser(
      'test@ejemplo.com',
      'Usuario de Prueba',
      'empleado',
      '+52 55 1234 5678',
      true
    );
    console.log('✅ Usuario de prueba creado exitosamente');
  } catch (error) {
    console.error('❌ Error al crear usuario de prueba:', error);
  }
};

// Función para crear un turno de prueba
export const createTestTurno = async (usuarioId) => {
  try {
    const tomorrow = new Date();
    tomorrow.setDate(tomorrow.getDate() + 1);
    
    await addDoc(collection(db, 'turnos'), {
      usuarioId: usuarioId,
      nombreUsuario: 'Usuario de Prueba',
      emailUsuario: 'test@ejemplo.com',
      fecha: tomorrow,
      horaInicio: new Date(tomorrow.getFullYear(), tomorrow.getMonth(), tomorrow.getDate(), 8, 0),
      horaFin: new Date(tomorrow.getFullYear(), tomorrow.getMonth(), tomorrow.getDate(), 16, 0),
      ubicacion: 'Entrada Principal',
      descripcion: 'Turno de prueba para verificar funcionamiento',
      tipo: 'guardia',
      estado: 'pendiente',
      creadoPor: usuarioId,
      fechaCreacion: serverTimestamp()
    });
    
    console.log('✅ Turno de prueba creado exitosamente');
  } catch (error) {
    console.error('❌ Error al crear turno de prueba:', error);
  }
};

// Función para listar todos los usuarios
export const listUsers = async () => {
  try {
    const snapshot = await getDocs(collection(db, 'users'));
    console.log('👥 Usuarios en la base de datos:');
    snapshot.forEach(doc => {
      const userData = doc.data();
      console.log(`- ${userData.nombre} (${userData.email}) - Rol: ${userData.rol}`);
    });
  } catch (error) {
    console.error('❌ Error al listar usuarios:', error);
  }
};

// Función para listar todos los turnos
export const listTurnos = async () => {
  try {
    await getTurnos(); // Usa la función del archivo firebase.js
  } catch (error) {
    console.error('❌ Error al listar turnos:', error);
  }
};