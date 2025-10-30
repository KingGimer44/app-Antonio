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
import { collection, query, where, getDocs, orderBy } from 'firebase/firestore';
import { db } from '../config/firebase';

const ReportesScreen = () => {
  const { userProfile } = useAuth();
  const [reportData, setReportData] = useState({
    totalTurnos: 0,
    turnosCompletados: 0,
    turnosFaltas: 0,
    turnosPendientes: 0,
    asistenciaPorcentaje: 0,
    empleadosActivos: 0,
    turnosHoy: 0,
    turnosEstaSemana: 0
  });
  const [empleadosStats, setEmpleadosStats] = useState([]);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [selectedPeriod, setSelectedPeriod] = useState('mes'); // semana, mes, año

  const loadReportData = async () => {
    try {
      const now = new Date();
      let startDate, endDate;

      // Definir período
      switch (selectedPeriod) {
        case 'semana':
          startDate = new Date(now.getFullYear(), now.getMonth(), now.getDate() - now.getDay());
          endDate = new Date(now.getFullYear(), now.getMonth(), now.getDate() - now.getDay() + 7);
          break;
        case 'año':
          startDate = new Date(now.getFullYear(), 0, 1);
          endDate = new Date(now.getFullYear() + 1, 0, 1);
          break;
        default: // mes
          startDate = new Date(now.getFullYear(), now.getMonth(), 1);
          endDate = new Date(now.getFullYear(), now.getMonth() + 1, 1);
      }

      // Obtener turnos del período
      const turnosQuery = query(
        collection(db, 'turnos'),
        where('fecha', '>=', startDate),
        where('fecha', '<', endDate),
        orderBy('fecha', 'desc')
      );
      const turnosSnapshot = await getDocs(turnosQuery);
      const turnos = turnosSnapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));

      // Calcular estadísticas generales
      const totalTurnos = turnos.length;
      const turnosCompletados = turnos.filter(t => t.estado === 'completado').length;
      const turnosFaltas = turnos.filter(t => t.estado === 'falta').length;
      const turnosPendientes = turnos.filter(t => t.estado === 'pendiente').length;
      const asistenciaPorcentaje = totalTurnos > 0 ? Math.round((turnosCompletados / (turnosCompletados + turnosFaltas)) * 100) : 0;

      // Turnos de hoy
      const today = new Date();
      const startOfDay = new Date(today.getFullYear(), today.getMonth(), today.getDate());
      const endOfDay = new Date(today.getFullYear(), today.getMonth(), today.getDate() + 1);
      const turnosHoy = turnos.filter(t => {
        const fechaTurno = t.fecha.toDate ? t.fecha.toDate() : new Date(t.fecha);
        return fechaTurno >= startOfDay && fechaTurno < endOfDay;
      }).length;

      // Turnos esta semana
      const startOfWeek = new Date(today.getFullYear(), today.getMonth(), today.getDate() - today.getDay());
      const turnosEstaSemana = turnos.filter(t => {
        const fechaTurno = t.fecha.toDate ? t.fecha.toDate() : new Date(t.fecha);
        return fechaTurno >= startOfWeek;
      }).length;

      // Obtener empleados activos
      const usuariosQuery = query(
        collection(db, 'users'),
        where('activo', '==', true)
      );
      const usuariosSnapshot = await getDocs(usuariosQuery);
      const empleadosActivos = usuariosSnapshot.size;

      // Estadísticas por empleado
      const empleadosMap = new Map();
      usuariosSnapshot.docs.forEach(doc => {
        empleadosMap.set(doc.id, { id: doc.id, ...doc.data() });
      });

      const empleadosStatsData = [];
      empleadosMap.forEach((empleado, empleadoId) => {
        const turnosEmpleado = turnos.filter(t => t.usuarioId === empleadoId);
        const completados = turnosEmpleado.filter(t => t.estado === 'completado').length;
        const faltas = turnosEmpleado.filter(t => t.estado === 'falta').length;
        const pendientes = turnosEmpleado.filter(t => t.estado === 'pendiente').length;
        const total = turnosEmpleado.length;
        const asistencia = total > 0 ? Math.round((completados / (completados + faltas)) * 100) : 0;

        if (total > 0) {
          empleadosStatsData.push({
            ...empleado,
            totalTurnos: total,
            completados,
            faltas,
            pendientes,
            asistencia: isNaN(asistencia) ? 0 : asistencia
          });
        }
      });

      empleadosStatsData.sort((a, b) => b.totalTurnos - a.totalTurnos);

      setReportData({
        totalTurnos,
        turnosCompletados,
        turnosFaltas,
        turnosPendientes,
        asistenciaPorcentaje: isNaN(asistenciaPorcentaje) ? 0 : asistenciaPorcentaje,
        empleadosActivos,
        turnosHoy,
        turnosEstaSemana
      });

      setEmpleadosStats(empleadosStatsData);
    } catch (error) {
      console.error('Error loading report data:', error);
      Alert.alert('Error', 'No se pudieron cargar los reportes');
    } finally {
      setLoading(false);
    }
  };

  const onRefresh = async () => {
    setRefreshing(true);
    await loadReportData();
    setRefreshing(false);
  };

  useEffect(() => {
    if (userProfile?.rol === 'admin' || userProfile?.rol === 'supervisor') {
      loadReportData();
    }
  }, [userProfile, selectedPeriod]);

  if (userProfile?.rol !== 'admin' && userProfile?.rol !== 'supervisor') {
    return (
      <View style={styles.unauthorizedContainer}>
        <Ionicons name="bar-chart-outline" size={60} color="#ccc" />
        <Text style={styles.unauthorizedText}>
          No tienes permisos para ver reportes
        </Text>
      </View>
    );
  }

  return (
    <ScrollView 
      style={styles.container}
      refreshControl={
        <RefreshControl refreshing={refreshing} onRefresh={onRefresh} />
      }
    >
      <View style={styles.header}>
        <Text style={styles.title}>Reportes y Estadísticas</Text>
        
        <View style={styles.periodSelector}>
          <TouchableOpacity 
            style={[styles.periodButton, selectedPeriod === 'semana' && styles.activePeriod]}
            onPress={() => setSelectedPeriod('semana')}
          >
            <Text style={[styles.periodText, selectedPeriod === 'semana' && styles.activePeriodText]}>
              Semana
            </Text>
          </TouchableOpacity>
          <TouchableOpacity 
            style={[styles.periodButton, selectedPeriod === 'mes' && styles.activePeriod]}
            onPress={() => setSelectedPeriod('mes')}
          >
            <Text style={[styles.periodText, selectedPeriod === 'mes' && styles.activePeriodText]}>
              Mes
            </Text>
          </TouchableOpacity>
          <TouchableOpacity 
            style={[styles.periodButton, selectedPeriod === 'año' && styles.activePeriod]}
            onPress={() => setSelectedPeriod('año')}
          >
            <Text style={[styles.periodText, selectedPeriod === 'año' && styles.activePeriodText]}>
              Año
            </Text>
          </TouchableOpacity>
        </View>
      </View>

      <View style={styles.content}>
        {/* Estadísticas Generales */}
        <View style={styles.statsGrid}>
          <View style={styles.statCard}>
            <Ionicons name="calendar" size={30} color="#2196F3" />
            <Text style={styles.statNumber}>{reportData.totalTurnos}</Text>
            <Text style={styles.statLabel}>Total Turnos</Text>
          </View>
          
          <View style={styles.statCard}>
            <Ionicons name="checkmark-circle" size={30} color="#4CAF50" />
            <Text style={styles.statNumber}>{reportData.turnosCompletados}</Text>
            <Text style={styles.statLabel}>Completados</Text>
          </View>
          
          <View style={styles.statCard}>
            <Ionicons name="close-circle" size={30} color="#F44336" />
            <Text style={styles.statNumber}>{reportData.turnosFaltas}</Text>
            <Text style={styles.statLabel}>Faltas</Text>
          </View>
          
          <View style={styles.statCard}>
            <Ionicons name="time" size={30} color="#FF9800" />
            <Text style={styles.statNumber}>{reportData.turnosPendientes}</Text>
            <Text style={styles.statLabel}>Pendientes</Text>
          </View>
        </View>

        {/* Porcentaje de Asistencia */}
        <View style={styles.attendanceCard}>
          <Text style={styles.attendanceTitle}>Porcentaje de Asistencia</Text>
          <View style={styles.attendanceCircle}>
            <Text style={styles.attendancePercentage}>{reportData.asistenciaPorcentaje}%</Text>
          </View>
        </View>

        {/* Resumen Rápido */}
        <View style={styles.summaryCard}>
          <Text style={styles.summaryTitle}>Resumen Rápido</Text>
          <View style={styles.summaryRow}>
            <Ionicons name="today" size={20} color="#666" />
            <Text style={styles.summaryText}>Turnos hoy: {reportData.turnosHoy}</Text>
          </View>
          <View style={styles.summaryRow}>
            <Ionicons name="calendar-outline" size={20} color="#666" />
            <Text style={styles.summaryText}>Esta semana: {reportData.turnosEstaSemana}</Text>
          </View>
          <View style={styles.summaryRow}>
            <Ionicons name="people" size={20} color="#666" />
            <Text style={styles.summaryText}>Empleados activos: {reportData.empleadosActivos}</Text>
          </View>
        </View>

        {/* Estadísticas por Empleado */}
        <View style={styles.employeeStatsCard}>
          <Text style={styles.employeeStatsTitle}>Estadísticas por Empleado</Text>
          {empleadosStats.map((empleado, index) => (
            <View key={empleado.id} style={styles.employeeRow}>
              <View style={styles.employeeInfo}>
                <Text style={styles.employeeName}>{empleado.nombre}</Text>
                <Text style={styles.employeeRole}>{empleado.rol}</Text>
              </View>
              <View style={styles.employeeStats}>
                <Text style={styles.employeeStatText}>
                  {empleado.totalTurnos} turnos
                </Text>
                <Text style={[
                  styles.employeeAttendance,
                  { color: empleado.asistencia >= 80 ? '#4CAF50' : empleado.asistencia >= 60 ? '#FF9800' : '#F44336' }
                ]}>
                  {empleado.asistencia}% asistencia
                </Text>
              </View>
            </View>
          ))}
          
          {empleadosStats.length === 0 && (
            <View style={styles.emptyEmployees}>
              <Text style={styles.emptyText}>No hay datos de empleados para mostrar</Text>
            </View>
          )}
        </View>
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
  periodSelector: {
    flexDirection: 'row',
    gap: 10,
  },
  periodButton: {
    paddingHorizontal: 15,
    paddingVertical: 8,
    borderRadius: 20,
    backgroundColor: '#f0f0f0',
  },
  activePeriod: {
    backgroundColor: '#2196F3',
  },
  periodText: {
    fontSize: 14,
    color: '#666',
  },
  activePeriodText: {
    color: '#fff',
  },
  content: {
    padding: 20,
  },
  statsGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: 15,
    marginBottom: 20,
  },
  statCard: {
    backgroundColor: '#fff',
    padding: 15,
    borderRadius: 15,
    alignItems: 'center',
    width: '47%',
    elevation: 3,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 3,
  },
  statNumber: {
    fontSize: 24,
    fontWeight: 'bold',
    color: '#333',
    marginTop: 10,
  },
  statLabel: {
    fontSize: 12,
    color: '#666',
    marginTop: 5,
    textAlign: 'center',
  },
  attendanceCard: {
    backgroundColor: '#fff',
    padding: 20,
    borderRadius: 15,
    alignItems: 'center',
    marginBottom: 20,
    elevation: 3,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 3,
  },
  attendanceTitle: {
    fontSize: 18,
    fontWeight: 'bold',
    color: '#333',
    marginBottom: 15,
  },
  attendanceCircle: {
    width: 100,
    height: 100,
    borderRadius: 50,
    backgroundColor: '#E3F2FD',
    justifyContent: 'center',
    alignItems: 'center',
    borderWidth: 4,
    borderColor: '#2196F3',
  },
  attendancePercentage: {
    fontSize: 24,
    fontWeight: 'bold',
    color: '#2196F3',
  },
  summaryCard: {
    backgroundColor: '#fff',
    padding: 20,
    borderRadius: 15,
    marginBottom: 20,
    elevation: 3,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 3,
  },
  summaryTitle: {
    fontSize: 18,
    fontWeight: 'bold',
    color: '#333',
    marginBottom: 15,
  },
  summaryRow: {
    flexDirection: 'row',
    alignItems: 'center',
    marginBottom: 10,
  },
  summaryText: {
    fontSize: 16,
    color: '#666',
    marginLeft: 10,
  },
  employeeStatsCard: {
    backgroundColor: '#fff',
    padding: 20,
    borderRadius: 15,
    elevation: 3,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 3,
  },
  employeeStatsTitle: {
    fontSize: 18,
    fontWeight: 'bold',
    color: '#333',
    marginBottom: 15,
  },
  employeeRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingVertical: 10,
    borderBottomWidth: 1,
    borderBottomColor: '#f0f0f0',
  },
  employeeInfo: {
    flex: 1,
  },
  employeeName: {
    fontSize: 16,
    fontWeight: '500',
    color: '#333',
  },
  employeeRole: {
    fontSize: 14,
    color: '#666',
    textTransform: 'capitalize',
  },
  employeeStats: {
    alignItems: 'flex-end',
  },
  employeeStatText: {
    fontSize: 14,
    color: '#666',
  },
  employeeAttendance: {
    fontSize: 14,
    fontWeight: 'bold',
  },
  emptyEmployees: {
    alignItems: 'center',
    paddingVertical: 20,
  },
  emptyText: {
    fontSize: 16,
    color: '#999',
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

export default ReportesScreen;