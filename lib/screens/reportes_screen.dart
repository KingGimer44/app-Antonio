import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  DateTime _fechaInicio = DateTime.now().subtract(const Duration(days: 30));
  DateTime _fechaFin = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes'),
        automaticallyImplyLeading: false,
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          final userRole = authProvider.userProfile?.rol;
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFiltroFechas(),
                const SizedBox(height: 24),
                if (userRole == 'admin' || userRole == 'supervisor') ...[
                  _buildEstadisticasGenerales(),
                  const SizedBox(height: 24),
                  _buildReporteAsistencia(),
                  const SizedBox(height: 24),
                ],
                _buildMisTurnos(authProvider.user?.uid),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFiltroFechas() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filtrar por Fechas',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _seleccionarFecha(true),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Fecha Inicio',
                        border: OutlineInputBorder(),
                      ),
                      child: Text(DateFormat('dd/MM/yyyy').format(_fechaInicio)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: InkWell(
                    onTap: () => _seleccionarFecha(false),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Fecha Fin',
                        border: OutlineInputBorder(),
                      ),
                      child: Text(DateFormat('dd/MM/yyyy').format(_fechaFin)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEstadisticasGenerales() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('turnos')
          .where('fecha', isGreaterThanOrEqualTo: Timestamp.fromDate(_fechaInicio))
          .where('fecha', isLessThanOrEqualTo: Timestamp.fromDate(_fechaFin))
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const CircularProgressIndicator();
        }

        final turnos = snapshot.data!.docs;
        final totalTurnos = turnos.length;
        final turnosPresentes = turnos.where((doc) => doc['estado'] == 'presente').length;
        final turnosAusentes = turnos.where((doc) => doc['estado'] == 'ausente').length;
        final turnosPendientes = turnos.where((doc) => doc['estado'] == 'pendiente').length;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Estadísticas Generales',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildEstadisticaCard(
                        'Total Turnos',
                        totalTurnos.toString(),
                        Colors.blue,
                        Icons.schedule,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildEstadisticaCard(
                        'Presentes',
                        turnosPresentes.toString(),
                        Colors.green,
                        Icons.check_circle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildEstadisticaCard(
                        'Ausentes',
                        turnosAusentes.toString(),
                        Colors.red,
                        Icons.cancel,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildEstadisticaCard(
                        'Pendientes',
                        turnosPendientes.toString(),
                        Colors.orange,
                        Icons.pending,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEstadisticaCard(String titulo, String valor, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            valor,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            titulo,
            style: TextStyle(
              fontSize: 12,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildReporteAsistencia() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('turnos')
          .where('fecha', isGreaterThanOrEqualTo: Timestamp.fromDate(_fechaInicio))
          .where('fecha', isLessThanOrEqualTo: Timestamp.fromDate(_fechaFin))
          .orderBy('fecha', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const CircularProgressIndicator();
        }

        final turnos = snapshot.data!.docs;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reporte de Asistencia',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                if (turnos.isEmpty)
                  const Text('No hay turnos en el período seleccionado')
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: turnos.length > 10 ? 10 : turnos.length,
                    itemBuilder: (context, index) {
                      final turno = turnos[index].data() as Map<String, dynamic>;
                      final fecha = (turno['fecha'] as Timestamp).toDate();
                      
                      return ListTile(
                        leading: _buildEstadoIcon(turno['estado']),
                        title: Text(turno['nombreUsuario'] ?? 'N/A'),
                        subtitle: Text(
                          '${DateFormat('dd/MM/yyyy').format(fecha)} - ${turno['ubicacion']}',
                        ),
                        trailing: Chip(
                          label: Text(
                            turno['estado'].toString().toUpperCase(),
                            style: const TextStyle(fontSize: 10),
                          ),
                          backgroundColor: _getEstadoColor(turno['estado']),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMisTurnos(String? userId) {
    if (userId == null) return const SizedBox.shrink();

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('turnos')
          .where('usuarioId', isEqualTo: userId)
          .where('fecha', isGreaterThanOrEqualTo: Timestamp.fromDate(_fechaInicio))
          .where('fecha', isLessThanOrEqualTo: Timestamp.fromDate(_fechaFin))
          .orderBy('fecha', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const CircularProgressIndicator();
        }

        final misTurnos = snapshot.data!.docs;
        final totalMisTurnos = misTurnos.length;
        final misPresentes = misTurnos.where((doc) => doc['estado'] == 'presente').length;
        final misAusentes = misTurnos.where((doc) => doc['estado'] == 'ausente').length;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mis Turnos',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildEstadisticaCard(
                        'Total',
                        totalMisTurnos.toString(),
                        Colors.blue,
                        Icons.schedule,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildEstadisticaCard(
                        'Presentes',
                        misPresentes.toString(),
                        Colors.green,
                        Icons.check_circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildEstadisticaCard(
                        'Ausentes',
                        misAusentes.toString(),
                        Colors.red,
                        Icons.cancel,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEstadoIcon(String estado) {
    switch (estado) {
      case 'presente':
        return const Icon(Icons.check_circle, color: Colors.green);
      case 'ausente':
        return const Icon(Icons.cancel, color: Colors.red);
      default:
        return const Icon(Icons.pending, color: Colors.orange);
    }
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'presente':
        return Colors.green.withOpacity(0.2);
      case 'ausente':
        return Colors.red.withOpacity(0.2);
      default:
        return Colors.orange.withOpacity(0.2);
    }
  }

  Future<void> _seleccionarFecha(bool esFechaInicio) async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: esFechaInicio ? _fechaInicio : _fechaFin,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (fecha != null) {
      setState(() {
        if (esFechaInicio) {
          _fechaInicio = fecha;
        } else {
          _fechaFin = fecha;
        }
      });
    }
  }
}