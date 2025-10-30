import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../models/turno_model.dart';
import 'crear_turno_screen.dart';

class TurnosScreen extends StatefulWidget {
  const TurnosScreen({super.key});

  @override
  State<TurnosScreen> createState() => _TurnosScreenState();
}

class _TurnosScreenState extends State<TurnosScreen> {
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Turnos'),
        automaticallyImplyLeading: false,
        actions: [
          Consumer<AuthProvider>(
            builder: (context, authProvider, _) {
              final userRole = authProvider.userProfile?.rol;
              if (userRole == 'admin' || userRole == 'supervisor') {
                return IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CrearTurnoScreen(),
                      ),
                    );
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          TableCalendar<TurnoModel>(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            eventLoader: _getEventsForDay,
            startingDayOfWeek: StartingDayOfWeek.monday,
            calendarStyle: const CalendarStyle(
              outsideDaysVisible: false,
              markersMaxCount: 3,
            ),
            headerStyle: const HeaderStyle(
              formatButtonVisible: true,
              titleCentered: true,
            ),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format;
              });
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _buildTurnosList(),
          ),
        ],
      ),
    );
  }

  List<TurnoModel> _getEventsForDay(DateTime day) {
    // Esta función se usará para mostrar eventos en el calendario
    // Por ahora retorna una lista vacía, pero se puede implementar
    // para cargar turnos desde Firestore
    return [];
  }

  Widget _buildTurnosList() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final userId = authProvider.user?.uid;
        final userRole = authProvider.userProfile?.rol;
        
        Query query = FirebaseFirestore.instance.collection('turnos');
        
        // Si no es admin, solo mostrar sus propios turnos
        if (userRole != 'admin') {
          query = query.where('usuarioId', isEqualTo: userId);
        }
        
        // Filtrar por fecha seleccionada
        final startOfDay = DateTime(_selectedDay.year, _selectedDay.month, _selectedDay.day);
        final endOfDay = startOfDay.add(const Duration(days: 1));
        
        query = query
            .where('fecha', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
            .where('fecha', isLessThan: Timestamp.fromDate(endOfDay))
            .orderBy('fecha')
            .orderBy('horaInicio');

        return StreamBuilder<QuerySnapshot>(
          stream: query.snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text('Error: ${snapshot.error}'),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final turnos = snapshot.data!.docs
                .map((doc) => TurnoModel.fromFirestore(doc))
                .toList();

            if (turnos.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.event_busy,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No hay turnos para ${DateFormat('dd/MM/yyyy').format(_selectedDay)}',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: turnos.length,
              itemBuilder: (context, index) {
                final turno = turnos[index];
                return _buildTurnoCard(turno, userRole == 'admin');
              },
            );
          },
        );
      },
    );
  }

  Widget _buildTurnoCard(TurnoModel turno, bool canEdit) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    turno.nombreUsuario,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _buildEstadoChip(turno.estado),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.access_time, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '${DateFormat('HH:mm').format(turno.horaInicio)} - ${DateFormat('HH:mm').format(turno.horaFin)}',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    turno.ubicacion,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
            if (turno.descripcion.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                turno.descripcion,
                style: const TextStyle(fontSize: 14),
              ),
            ],
            if (canEdit) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () => _marcarAsistencia(turno, 'presente'),
                    icon: const Icon(Icons.check_circle, color: Colors.green),
                    label: const Text('Presente'),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () => _marcarAsistencia(turno, 'ausente'),
                    icon: const Icon(Icons.cancel, color: Colors.red),
                    label: const Text('Ausente'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEstadoChip(String estado) {
    Color color;
    switch (estado) {
      case 'presente':
        color = Colors.green;
        break;
      case 'ausente':
        color = Colors.red;
        break;
      case 'completado':
        color = Colors.blue;
        break;
      default:
        color = Colors.orange;
    }

    return Chip(
      label: Text(
        estado.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: color,
    );
  }

  Future<void> _marcarAsistencia(TurnoModel turno, String nuevoEstado) async {
    try {
      await FirebaseFirestore.instance
          .collection('turnos')
          .doc(turno.id)
          .update({'estado': nuevoEstado});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Asistencia marcada como $nuevoEstado'),
            backgroundColor: nuevoEstado == 'presente' ? Colors.green : Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al marcar asistencia: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}