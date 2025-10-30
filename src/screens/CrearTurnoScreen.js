import React, { useState, useEffect } from 'react';
import {
  View,
  Text,
  TextInput,
  TouchableOpacity,
  StyleSheet,
  ScrollView,
  Alert,
  KeyboardAvoidingView,
  Platform
} from 'react-native';
import { useAuth } from '../context/AuthContext';
import { Ionicons } from '@expo/vector-icons';
import { Calendar } from 'react-native-calendars';
import { collection, addDoc, getDocs, query, where, serverTimestamp } from 'firebase/firestore';
import { db } from '../config/firebase';
import { Picker } from '@react-native-picker/picker';

const CrearTurnoScreen = ({ navigation }) => {
  const { currentUser, userProfile } = useAuth();
  const [usuarios, setUsuarios] = useState([]);
  const [formData, setFormData] = useState({
    usuarioId: '',
    fecha: new Date().toISOString().split('T')[0],
    horaInicio: '08:00',
    horaFin: '16:00',
    ubicacion: '',
    descripcion: '',
    tipo: 'guardia'
  });
  const [loading, setLoading] = useState(false);
  const [showCalendar, setShowCalendar] = useState(false);

  const loadUsuarios = async () => {
    try {
      const usuariosQuery = query(
        collection(db, 'users'),
        where('activo', '==', true)
      );
      const snapshot = await getDocs(usuariosQuery);
      const usuariosData = snapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data()
      }));
      setUsuarios(usuariosData);
    } catch (error) {
      console.error('Error loading users:', error);
    }
  };

  useEffect(() => {
    if (userProfile?.rol === 'admin' || userProfile?.rol === 'supervisor') {
      loadUsuarios();
    }
  }, [userProfile]);

  const updateFormData = (field, value) => {
    setFormData(prev => ({ ...prev, [field]: value }));
  };

  const handleDateSelect = (day) => {
    updateFormData('fecha', day.dateString);
    setShowCalendar(false);
  };

  const validateForm = () => {
    const { usuarioId, fecha, horaInicio, horaFin, ubicacion } = formData;
    
    if (!usuarioId || !fecha || !horaInicio || !horaFin || !ubicacion) {
      Alert.alert('Error', 'Por favor completa todos los campos obligatorios');
      return false;
    }

    if (horaInicio >= horaFin) {
      Alert.alert('Error', 'La hora de inicio debe ser anterior a la hora de fin');
      return false;
    }

    return true;
  };

  const handleSubmit = async () => {
    if (!validateForm()) return;

    setLoading(true);
    try {
      const selectedUser = usuarios.find(u => u.id === formData.usuarioId);
      
      const turnoData = {
        ...formData,
        fecha: new Date(formData.fecha + 'T00:00:00'),
        horaInicio: new Date(formData.fecha + 'T' + formData.horaInicio + ':00'),
        horaFin: new Date(formData.fecha + 'T' + formData.horaFin + ':00'),
        nombreUsuario: selectedUser?.nombre || '',
        emailUsuario: selectedUser?.email || '',
        estado: 'pendiente',
        creadoPor: currentUser.uid,
        fechaCreacion: serverTimestamp() // Usa un timestamp del servidor
      };

      await addDoc(collection(db, 'turnos'), turnoData);
      
      Alert.alert(
        'Éxito', 
        'Turno creado exitosamente',
        [{ text: 'OK', onPress: () => navigation.goBack() }]
      );
    } catch (error) {
      console.error('Error creating turno:', error);
      Alert.alert('Error', 'No se pudo crear el turno');
    }
    setLoading(false);
  };

  const formatDate = (dateString) => {
    const date = new Date(dateString);
    return date.toLocaleDateString('es-ES', {
      weekday: 'long',
      year: 'numeric',
      month: 'long',
      day: 'numeric'
    });
  };

  if (userProfile?.rol !== 'admin' && userProfile?.rol !== 'supervisor') {
    return (
      <View style={styles.unauthorizedContainer}>
        <Ionicons name="lock-closed" size={60} color="#ccc" />
        <Text style={styles.unauthorizedText}>
          No tienes permisos para crear turnos
        </Text>
      </View>
    );
  }

  return (
    <KeyboardAvoidingView 
      style={styles.container}
      behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
    >
      <ScrollView contentContainerStyle={styles.scrollContainer}>
        <View style={styles.header}>
          <TouchableOpacity 
            style={styles.backButton}
            onPress={() => navigation.goBack()}
          >
            <Ionicons name="arrow-back" size={24} color="#2196F3" />
          </TouchableOpacity>
          <Text style={styles.title}>Crear Nuevo Turno</Text>
        </View>

        <View style={styles.form}>
          <Text style={styles.sectionTitle}>Asignación</Text>
          
          <View style={styles.pickerContainer}>
            <Ionicons name="person-outline" size={20} color="#666" style={styles.inputIcon} />
            <Picker
              selectedValue={formData.usuarioId}
              style={styles.picker}
              onValueChange={(value) => updateFormData('usuarioId', value)}
            >
              <Picker.Item label="Seleccionar empleado..." value="" />
              {usuarios.map(usuario => (
                <Picker.Item 
                  key={usuario.id} 
                  label={`${usuario.nombre} (${usuario.rol})`} 
                  value={usuario.id} 
                />
              ))}
            </Picker>
          </View>

          <Text style={styles.sectionTitle}>Fecha y Horario</Text>
          
          <TouchableOpacity 
            style={styles.dateButton}
            onPress={() => setShowCalendar(!showCalendar)}
          >
            <Ionicons name="calendar-outline" size={20} color="#666" />
            <Text style={styles.dateButtonText}>
              {formatDate(formData.fecha)}
            </Text>
            <Ionicons name="chevron-down" size={20} color="#666" />
          </TouchableOpacity>

          {showCalendar && (
            <Calendar
              style={styles.calendar}
              onDayPress={handleDateSelect}
              markedDates={{
                [formData.fecha]: { selected: true, selectedColor: '#2196F3' }
              }}
              minDate={new Date().toISOString().split('T')[0]}
              theme={{
                selectedDayBackgroundColor: '#2196F3',
                todayTextColor: '#2196F3',
                arrowColor: '#2196F3',
              }}
            />
          )}

          <View style={styles.timeContainer}>
            <View style={styles.timeInputContainer}>
              <Text style={styles.timeLabel}>Hora Inicio</Text>
              <TextInput
                style={styles.timeInput}
                value={formData.horaInicio}
                onChangeText={(value) => updateFormData('horaInicio', value)}
                placeholder="08:00"
              />
            </View>
            
            <View style={styles.timeInputContainer}>
              <Text style={styles.timeLabel}>Hora Fin</Text>
              <TextInput
                style={styles.timeInput}
                value={formData.horaFin}
                onChangeText={(value) => updateFormData('horaFin', value)}
                placeholder="16:00"
              />
            </View>
          </View>

          <Text style={styles.sectionTitle}>Detalles del Turno</Text>
          
          <View style={styles.pickerContainer}>
            <Ionicons name="briefcase-outline" size={20} color="#666" style={styles.inputIcon} />
            <Picker
              selectedValue={formData.tipo}
              style={styles.picker}
              onValueChange={(value) => updateFormData('tipo', value)}
            >
              <Picker.Item label="Guardia de Seguridad" value="guardia" />
              <Picker.Item label="Mantenimiento" value="mantenimiento" />
              <Picker.Item label="Limpieza" value="limpieza" />
              <Picker.Item label="Supervisión" value="supervision" />
              <Picker.Item label="Otro" value="otro" />
            </Picker>
          </View>

          <View style={styles.inputContainer}>
            <Ionicons name="location-outline" size={20} color="#666" style={styles.inputIcon} />
            <TextInput
              style={styles.input}
              placeholder="Ubicación *"
              value={formData.ubicacion}
              onChangeText={(value) => updateFormData('ubicacion', value)}
            />
          </View>

          <View style={styles.inputContainer}>
            <Ionicons name="document-text-outline" size={20} color="#666" style={styles.inputIcon} />
            <TextInput
              style={[styles.input, styles.textArea]}
              placeholder="Descripción o instrucciones especiales"
              value={formData.descripcion}
              onChangeText={(value) => updateFormData('descripcion', value)}
              multiline
              numberOfLines={3}
            />
          </View>

          <TouchableOpacity 
            style={[styles.submitButton, loading && styles.submitButtonDisabled]}
            onPress={handleSubmit}
            disabled={loading}
          >
            <Text style={styles.submitButtonText}>
              {loading ? 'Creando turno...' : 'Crear Turno'}
            </Text>
          </TouchableOpacity>
        </View>
      </ScrollView>
    </KeyboardAvoidingView>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f5f5f5',
  },
  scrollContainer: {
    flexGrow: 1,
  },
  header: {
    paddingTop: 50,
    paddingHorizontal: 20,
    paddingBottom: 20,
    backgroundColor: '#fff',
  },
  backButton: {
    marginBottom: 15,
  },
  title: {
    fontSize: 24,
    fontWeight: 'bold',
    color: '#333',
  },
  form: {
    padding: 20,
  },
  sectionTitle: {
    fontSize: 18,
    fontWeight: 'bold',
    color: '#333',
    marginTop: 20,
    marginBottom: 15,
  },
  inputContainer: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: 'white',
    borderRadius: 10,
    marginBottom: 15,
    paddingHorizontal: 15,
    elevation: 2,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 2,
  },
  pickerContainer: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: 'white',
    borderRadius: 10,
    marginBottom: 15,
    paddingLeft: 15,
    elevation: 2,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 2,
  },
  inputIcon: {
    marginRight: 10,
  },
  input: {
    flex: 1,
    height: 50,
    fontSize: 16,
  },
  textArea: {
    height: 80,
    textAlignVertical: 'top',
    paddingTop: 15,
  },
  picker: {
    flex: 1,
    height: 50,
  },
  dateButton: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: 'white',
    borderRadius: 10,
    marginBottom: 15,
    paddingHorizontal: 15,
    height: 50,
    elevation: 2,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 2,
  },
  dateButtonText: {
    flex: 1,
    fontSize: 16,
    color: '#333',
    marginLeft: 10,
    textTransform: 'capitalize',
  },
  calendar: {
    marginBottom: 15,
    borderRadius: 10,
    elevation: 2,
  },
  timeContainer: {
    flexDirection: 'row',
    gap: 15,
    marginBottom: 15,
  },
  timeInputContainer: {
    flex: 1,
  },
  timeLabel: {
    fontSize: 14,
    color: '#666',
    marginBottom: 5,
  },
  timeInput: {
    backgroundColor: 'white',
    borderRadius: 10,
    paddingHorizontal: 15,
    height: 50,
    fontSize: 16,
    textAlign: 'center',
    elevation: 2,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 2,
  },
  submitButton: {
    backgroundColor: '#4CAF50',
    borderRadius: 10,
    height: 50,
    justifyContent: 'center',
    alignItems: 'center',
    marginTop: 30,
    elevation: 3,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.2,
    shadowRadius: 3,
  },
  submitButtonDisabled: {
    backgroundColor: '#ccc',
  },
  submitButtonText: {
    color: 'white',
    fontSize: 18,
    fontWeight: 'bold',
  },
  unauthorizedContainer: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    backgroundColor: '#f5f5f5',
  },
  unauthorizedText: {
    fontSize: 16,
    color: '#999',
    marginTop: 15,
    textAlign: 'center',
  },
});

export default CrearTurnoScreen;