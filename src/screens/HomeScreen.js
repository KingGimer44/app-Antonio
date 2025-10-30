import React, { useState, useEffect } from 'react';
import {
  View,
  Text,
  StyleSheet,
  ScrollView,
  TouchableOpacity,
  RefreshControl,
  Alert
} from 'react-native';
import { useAuth } from '../context/AuthContext';
import { Ionicons } from '@expo/vector-icons';
import { collection, query, where, orderBy, limit, getDocs } from 'firebase/firestore';
import { db } from '../config/firebase';

const HomeScreen = ({ navigation }) => {
  const { currentUser, userProfile, logout } = useAuth();
  const [stats, setStats] = useState({
    turnosHoy: 0,
    proximoTurno: null,
    turnosEsteMes: 0
  });
  const [refreshing, setRefreshing] = useState(false);

  const loadStats = async () => {
    if (!currentUser) return;

    try {
      const today = new Date();
      const startOfDay = new Date(today.getFullYear(), today.getMonth(), today.getDate());
      const endOfDay = new Date(today.getFullYear(), today.getMonth(), today.getDate() + 1);
      
      // Turnos de hoy
      const turnosHoyQuery = query(
        collection(db, 'turnos'),
        where('usuarioId', '==', currentUser.uid),
        where('fecha', '>=', startOfDay),
        where('fecha', '<', endOfDay)
      );
      const turnosHoySnapshot = await getDocs(turnosHoyQuery);
      
      // Próximo turno
      const proximoTurnoQuery = query(
        collection(db, 'turnos'),
        where('usuarioId', '==', currentUser.uid),
        where('fecha', '>', new Date()),
        orderBy('fecha', 'asc'),
        limit(1)
      );
      const proximoTurnoSnapshot = await getDocs(proximoTurnoQuery);
      
      // Turnos este mes
      const startOfMonth = new Date(today.getFullYear(), today.getMonth(), 1);
      const endOfMonth = new Date(today.getFullYear(), today.getMonth() + 1, 0);
      
      const turnosMesQuery = query(
        collection(db, 'turnos'),
        where('usuarioId', '==', currentUser.uid),
        where('fecha', '>=', startOfMonth),
        where('fecha', '<=', endOfMonth)
      );
      const turnosMesSnapshot = await getDocs(turnosMesQuery);

      setStats({
        turnosHoy: turnosHoySnapshot.size,
        proximoTurno: proximoTurnoSnapshot.empty ? null : proximoTurnoSnapshot.docs[0].data(),
        turnosEsteMes: turnosMesSnapshot.size
      });
    } catch (error) {
      console.error('Error loading stats:', error);
    }
  };

  const onRefresh = async () => {
    setRefreshing(true);
    await loadStats();
    setRefreshing(false);
  };

  const handleLogout = () => {
    Alert.alert(
      'Cerrar Sesión',
      '¿Estás seguro que deseas cerrar sesión?',
      [
        { text: 'Cancelar', style: 'cancel' },
        { text: 'Cerrar Sesión', onPress: logout }
      ]
    );
  };

  useEffect(() => {
    loadStats();
  }, [currentUser]);

  const formatDate = (date) => {
    if (!date) return '';
    const d = date.toDate ? date.toDate() : new Date(date);
    return d.toLocaleDateString('es-ES', {
      weekday: 'long',
      year: 'numeric',
      month: 'long',
      day: 'numeric'
    });
  };

  const formatTime = (date) => {
    if (!date) return '';
    const d = date.toDate ? date.toDate() : new Date(date);
    return d.toLocaleTimeString('es-ES', {
      hour: '2-digit',
      minute: '2-digit'
    });
  };

  return (
    <ScrollView 
      style={styles.container}
      refreshControl={
        <RefreshControl refreshing={refreshing} onRefresh={onRefresh} />
      }
    >
      <View style={styles.header}>
        <View style={styles.headerContent}>
          <View>
            <Text style={styles.greeting}>¡Hola!</Text>
            <Text style={styles.userName}>{userProfile?.nombre || 'Usuario'}</Text>
            <Text style={styles.userRole}>{userProfile?.rol || 'empleado'}</Text>
          </View>
          <TouchableOpacity style={styles.logoutButton} onPress={handleLogout}>
            <Ionicons name="log-out-outline" size={24} color="#fff" />
          </TouchableOpacity>
        </View>
      </View>

      <View style={styles.statsContainer}>
        <View style={styles.statCard}>
          <Ionicons name="today-outline" size={30} color="#2196F3" />
          <Text style={styles.statNumber}>{stats.turnosHoy}</Text>
          <Text style={styles.statLabel}>Turnos Hoy</Text>
        </View>
        
        <View style={styles.statCard}>
          <Ionicons name="calendar-outline" size={30} color="#4CAF50" />
          <Text style={styles.statNumber}>{stats.turnosEsteMes}</Text>
          <Text style={styles.statLabel}>Este Mes</Text>
        </View>
      </View>

      {stats.proximoTurno && (
        <View style={styles.nextShiftCard}>
          <Text style={styles.nextShiftTitle}>Próximo Turno</Text>
          <View style={styles.nextShiftInfo}>
            <Ionicons name="time-outline" size={20} color="#666" />
            <Text style={styles.nextShiftText}>
              {formatDate(stats.proximoTurno.fecha)} - {formatTime(stats.proximoTurno.horaInicio)}
            </Text>
          </View>
          <Text style={styles.nextShiftLocation}>{stats.proximoTurno.ubicacion}</Text>
        </View>
      )}

      <View style={styles.quickActions}>
        <Text style={styles.sectionTitle}>Acciones Rápidas</Text>
        
        <TouchableOpacity 
          style={styles.actionButton}
          onPress={() => navigation.navigate('Turnos')}
        >
          <Ionicons name="calendar" size={24} color="#2196F3" />
          <Text style={styles.actionText}>Ver Mis Turnos</Text>
          <Ionicons name="chevron-forward" size={20} color="#ccc" />
        </TouchableOpacity>

        {(userProfile?.rol === 'admin' || userProfile?.rol === 'supervisor') && (
          <>
            <TouchableOpacity 
              style={styles.actionButton}
              onPress={() => navigation.navigate('CrearTurno')}
            >
              <Ionicons name="add-circle" size={24} color="#4CAF50" />
              <Text style={styles.actionText}>Crear Turno</Text>
              <Ionicons name="chevron-forward" size={20} color="#ccc" />
            </TouchableOpacity>

            <TouchableOpacity 
              style={styles.actionButton}
              onPress={() => navigation.navigate('Reportes')}
            >
              <Ionicons name="bar-chart" size={24} color="#FF9800" />
              <Text style={styles.actionText}>Ver Reportes</Text>
              <Ionicons name="chevron-forward" size={20} color="#ccc" />
            </TouchableOpacity>
          </>
        )}

        <TouchableOpacity 
          style={styles.actionButton}
          onPress={() => navigation.navigate('Perfil')}
        >
          <Ionicons name="person" size={24} color="#9C27B0" />
          <Text style={styles.actionText}>Mi Perfil</Text>
          <Ionicons name="chevron-forward" size={20} color="#ccc" />
        </TouchableOpacity>
      </View>
    </ScrollView>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f5f5f5',
  },
  header: {
    backgroundColor: '#2196F3',
    paddingTop: 50,
    paddingBottom: 30,
    paddingHorizontal: 20,
  },
  headerContent: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  greeting: {
    color: '#fff',
    fontSize: 16,
    opacity: 0.9,
  },
  userName: {
    color: '#fff',
    fontSize: 24,
    fontWeight: 'bold',
    marginTop: 5,
  },
  userRole: {
    color: '#fff',
    fontSize: 14,
    opacity: 0.8,
    textTransform: 'capitalize',
  },
  logoutButton: {
    padding: 10,
  },
  statsContainer: {
    flexDirection: 'row',
    paddingHorizontal: 20,
    paddingTop: 20,
    gap: 15,
  },
  statCard: {
    flex: 1,
    backgroundColor: '#fff',
    padding: 20,
    borderRadius: 15,
    alignItems: 'center',
    elevation: 3,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 3,
  },
  statNumber: {
    fontSize: 28,
    fontWeight: 'bold',
    color: '#333',
    marginTop: 10,
  },
  statLabel: {
    fontSize: 14,
    color: '#666',
    marginTop: 5,
  },
  nextShiftCard: {
    backgroundColor: '#fff',
    margin: 20,
    padding: 20,
    borderRadius: 15,
    elevation: 3,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 3,
  },
  nextShiftTitle: {
    fontSize: 18,
    fontWeight: 'bold',
    color: '#333',
    marginBottom: 10,
  },
  nextShiftInfo: {
    flexDirection: 'row',
    alignItems: 'center',
    marginBottom: 5,
  },
  nextShiftText: {
    fontSize: 16,
    color: '#666',
    marginLeft: 10,
  },
  nextShiftLocation: {
    fontSize: 14,
    color: '#999',
    marginTop: 5,
  },
  quickActions: {
    paddingHorizontal: 20,
    paddingBottom: 30,
  },
  sectionTitle: {
    fontSize: 20,
    fontWeight: 'bold',
    color: '#333',
    marginBottom: 15,
  },
  actionButton: {
    backgroundColor: '#fff',
    flexDirection: 'row',
    alignItems: 'center',
    padding: 15,
    borderRadius: 10,
    marginBottom: 10,
    elevation: 2,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 1 },
    shadowOpacity: 0.1,
    shadowRadius: 2,
  },
  actionText: {
    flex: 1,
    fontSize: 16,
    color: '#333',
    marginLeft: 15,
  },
});

export default HomeScreen;