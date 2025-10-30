import React, { useState, useEffect } from 'react';
import {
  View,
  Text,
  StyleSheet,
  FlatList,
  TouchableOpacity,
  RefreshControl,
  Alert
} from 'react-native';
import { useAuth } from '../context/AuthContext';
import { Ionicons } from '@expo/vector-icons';
import { collection, query, where, orderBy, getDocs, doc, updateDoc, serverTimestamp } from 'firebase/firestore';
import { db } from '../config/firebase';

const TurnosScreen = () => {
  const { currentUser, userProfile } = useAuth();
  const [turnos, setTurnos] = useState([]);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [filter, setFilter] = useState('todos'); // todos, pendientes, completados

  const loadTurnos = async () => {
    if (!currentUser) return;

    try {
      let turnosQuery;
      
      if (userProfile?.rol === 'admin' || userProfile?.rol === 'supervisor') {
        // Administradores y supervisores ven todos los turnos
        turnosQuery = query(
          collection(db, 'turnos'),
          orderBy('fecha', 'desc')
        );
      } else {
        // Empleados solo ven sus turnos
        turnosQuery = query(
          collection(db, 'turnos'),
          where('usuarioId', '==', currentUser.uid),
          orderBy('fecha', 'desc')
        );
      }

      const snapshot = await getDocs(turnosQuery);
      const turnosData = snapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data()
      }));

      setTurnos(turnosData);
    } catch (error) {
      console.error('Error loading turnos:', error);
      Alert.alert('Error', 'No se pudieron cargar los turnos');
    } finally {
      setLoading(false);
    }
  };

  const onRefresh = async () => {
    setRefreshing(true);
    await loadTurnos();
    setRefreshing(false);
  };

  const marcarAsistencia = async (turnoId, estado) => {
    try {
      const turnoRef = doc(db, 'turnos', turnoId);
      await updateDoc(turnoRef, {
        estado: estado,
        fechaAsistencia: serverTimestamp() // Usa un timestamp del servidor
      });
      
      Alert.alert('Éxito', `Asistencia marcada como ${estado}`);
      loadTurnos();
    } catch (error) {
      console.error('Error updating attendance:', error);
      Alert.alert('Error', 'No se pudo marcar la asistencia');
    }
  };

  useEffect(() => {
    loadTurnos();
  }, [currentUser]);

  const filteredTurnos = turnos.filter(turno => {
    if (filter === 'pendientes') return turno.estado === 'pendiente';
    if (filter === 'completados') return turno.estado === 'completado';
    return true;
  });

  const formatDate = (date) => {
    const d = date.toDate ? date.toDate() : new Date(date);
    return d.toLocaleDateString('es-ES', {
      weekday: 'short',
      day: 'numeric',
      month: 'short'
    });
  };

  const formatTime = (date) => {
    const d = date.toDate ? date.toDate() : new Date(date);
    return d.toLocaleTimeString('es-ES', {
      hour: '2-digit',
      minute: '2-digit'
    });
  };

  const getStatusColor = (estado) => {
    switch (estado) {
      case 'completado': return '#4CAF50';
      case 'falta': return '#F44336';
      case 'pendiente': return '#FF9800';
      default: return '#999';
    }
  };

  const getStatusIcon = (estado) => {
    switch (estado) {
      case 'completado': return 'checkmark-circle';
      case 'falta': return 'close-circle';
      case 'pendiente': return 'time';
      default: return 'help-circle';
    }
  };

  const renderTurno = ({ item }) => {
    const isToday = new Date().toDateString() === (item.fecha.toDate ? item.fecha.toDate() : new Date(item.fecha)).toDateString();
    const isPast = (item.fecha.toDate ? item.fecha.toDate() : new Date(item.fecha)) < new Date();
    
    return (
      <View style={[styles.turnoCard, isToday && styles.todayCard]}>
        <View style={styles.turnoHeader}>
          <View style={styles.dateContainer}>
            <Text style={styles.dateText}>{formatDate(item.fecha)}</Text>
            <Text style={styles.timeText}>
              {formatTime(item.horaInicio)} - {formatTime(item.horaFin)}
            </Text>
          </View>
          <View style={[styles.statusBadge, { backgroundColor: getStatusColor(item.estado) }]}>
            <Ionicons name={getStatusIcon(item.estado)} size={16} color="#fff" />
            <Text style={styles.statusText}>{item.estado}</Text>
          </View>
        </View>

        <Text style={styles.ubicacionText}>{item.ubicacion}</Text>
        {item.descripcion && (
          <Text style={styles.descripcionText}>{item.descripcion}</Text>
        )}

        {(userProfile?.rol === 'admin' || userProfile?.rol === 'supervisor') && item.nombreUsuario && (
          <Text style={styles.usuarioText}>Asignado a: {item.nombreUsuario}</Text>
        )}

        {item.estado === 'pendiente' && isPast && currentUser.uid === item.usuarioId && (
          <View style={styles.actionButtons}>
            <TouchableOpacity 
              style={[styles.actionButton, styles.presentButton]}
              onPress={() => marcarAsistencia(item.id, 'completado')}
            >
              <Ionicons name="checkmark" size={16} color="#fff" />
              <Text style={styles.actionButtonText}>Presente</Text>
            </TouchableOpacity>
            
            <TouchableOpacity 
              style={[styles.actionButton, styles.absentButton]}
              onPress={() => marcarAsistencia(item.id, 'falta')}
            >
              <Ionicons name="close" size={16} color="#fff" />
              <Text style={styles.actionButtonText}>Falta</Text>
            </TouchableOpacity>
          </View>
        )}
      </View>
    );
  };

  return (
    <View style={styles.container}>
      <View style={styles.header}>
        <Text style={styles.title}>Mis Turnos</Text>
        <View style={styles.filterContainer}>
          <TouchableOpacity 
            style={[styles.filterButton, filter === 'todos' && styles.activeFilter]}
            onPress={() => setFilter('todos')}
          >
            <Text style={[styles.filterText, filter === 'todos' && styles.activeFilterText]}>
              Todos
            </Text>
          </TouchableOpacity>
          <TouchableOpacity 
            style={[styles.filterButton, filter === 'pendientes' && styles.activeFilter]}
            onPress={() => setFilter('pendientes')}
          >
            <Text style={[styles.filterText, filter === 'pendientes' && styles.activeFilterText]}>
              Pendientes
            </Text>
          </TouchableOpacity>
          <TouchableOpacity 
            style={[styles.filterButton, filter === 'completados' && styles.activeFilter]}
            onPress={() => setFilter('completados')}
          >
            <Text style={[styles.filterText, filter === 'completados' && styles.activeFilterText]}>
              Completados
            </Text>
          </TouchableOpacity>
        </View>
      </View>

      <FlatList
        data={filteredTurnos}
        renderItem={renderTurno}
        keyExtractor={(item) => item.id}
        contentContainerStyle={styles.listContainer}
        refreshControl={
          <RefreshControl refreshing={refreshing} onRefresh={onRefresh} />
        }
        ListEmptyComponent={
          <View style={styles.emptyContainer}>
            <Ionicons name="calendar-outline" size={60} color="#ccc" />
            <Text style={styles.emptyText}>No hay turnos para mostrar</Text>
          </View>
        }
      />
    </View>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f5f5f5',
  },
  header: {
    backgroundColor: '#fff',
    paddingTop: 50,
    paddingBottom: 20,
    paddingHorizontal: 20,
    elevation: 3,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 3,
  },
  title: {
    fontSize: 24,
    fontWeight: 'bold',
    color: '#333',
    marginBottom: 15,
  },
  filterContainer: {
    flexDirection: 'row',
    gap: 10,
  },
  filterButton: {
    paddingHorizontal: 15,
    paddingVertical: 8,
    borderRadius: 20,
    backgroundColor: '#f0f0f0',
  },
  activeFilter: {
    backgroundColor: '#2196F3',
  },
  filterText: {
    fontSize: 14,
    color: '#666',
  },
  activeFilterText: {
    color: '#fff',
  },
  listContainer: {
    padding: 20,
  },
  turnoCard: {
    backgroundColor: '#fff',
    borderRadius: 15,
    padding: 15,
    marginBottom: 15,
    elevation: 3,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 3,
  },
  todayCard: {
    borderLeftWidth: 4,
    borderLeftColor: '#2196F3',
  },
  turnoHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginBottom: 10,
  },
  dateContainer: {
    flex: 1,
  },
  dateText: {
    fontSize: 16,
    fontWeight: 'bold',
    color: '#333',
    textTransform: 'capitalize',
  },
  timeText: {
    fontSize: 14,
    color: '#666',
    marginTop: 2,
  },
  statusBadge: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 10,
    paddingVertical: 5,
    borderRadius: 15,
    gap: 5,
  },
  statusText: {
    color: '#fff',
    fontSize: 12,
    fontWeight: 'bold',
    textTransform: 'capitalize',
  },
  ubicacionText: {
    fontSize: 16,
    color: '#333',
    marginBottom: 5,
  },
  descripcionText: {
    fontSize: 14,
    color: '#666',
    marginBottom: 5,
  },
  usuarioText: {
    fontSize: 14,
    color: '#2196F3',
    fontWeight: '500',
  },
  actionButtons: {
    flexDirection: 'row',
    marginTop: 15,
    gap: 10,
  },
  actionButton: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    paddingVertical: 10,
    borderRadius: 8,
    gap: 5,
  },
  presentButton: {
    backgroundColor: '#4CAF50',
  },
  absentButton: {
    backgroundColor: '#F44336',
  },
  actionButtonText: {
    color: '#fff',
    fontSize: 14,
    fontWeight: 'bold',
  },
  emptyContainer: {
    alignItems: 'center',
    justifyContent: 'center',
    paddingVertical: 50,
  },
  emptyText: {
    fontSize: 16,
    color: '#999',
    marginTop: 15,
  },
});

export default TurnosScreen;