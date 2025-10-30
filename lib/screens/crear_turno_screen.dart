import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';

class CrearTurnoScreen extends StatefulWidget {
  const CrearTurnoScreen({super.key});

  @override
  State<CrearTurnoScreen> createState() => _CrearTurnoScreenState();
}

class _CrearTurnoScreenState extends State<CrearTurnoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descripcionController = TextEditingController();
  final _ubicacionController = TextEditingController();
  
  DateTime _fechaSeleccionada = DateTime.now();
  TimeOfDay _horaInicio = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _horaFin = const TimeOfDay(hour: 16, minute: 0);
  String _tipoTurno = 'guardia';
  UserModel? _usuarioSeleccionado;
  bool _isLoading = false;

  final List<String> _tiposTurno = ['guardia', 'mantenimiento', 'limpieza', 'seguridad'];

  @override
  void dispose() {
    _descripcionController.dispose();
    _ubicacionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Turno'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildUsuarioSelector(),
              const SizedBox(height: 16),
              _buildFechaSelector(),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildHoraInicioSelector()),
                  const SizedBox(width: 16),
                  Expanded(child: _buildHoraFinSelector()),
                ],
              ),
              const SizedBox(height: 16),
              _buildTipoTurnoSelector(),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ubicacionController,
                decoration: const InputDecoration(
                  labelText: 'Ubicación',
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa la ubicación';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descripcionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _crearTurno,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Crear Turno'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUsuarioSelector() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('activo', isEqualTo: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const CircularProgressIndicator();
        }

        final usuarios = snapshot.data!.docs
            .map((doc) => UserModel.fromFirestore(doc))
            .toList();

        return DropdownButtonFormField<UserModel>(
          value: _usuarioSeleccionado,
          decoration: const InputDecoration(
            labelText: 'Asignar a Usuario',
            prefixIcon: Icon(Icons.person),
            border: OutlineInputBorder(),
          ),
          items: usuarios.map((usuario) {
            return DropdownMenuItem(
              value: usuario,
              child: Text('${usuario.nombre} (${usuario.rol})'),
            );
          }).toList(),
          onChanged: (usuario) {
            setState(() => _usuarioSeleccionado = usuario);
          },
          validator: (value) {
            if (value == null) {
              return 'Por favor selecciona un usuario';
            }
            return null;
          },
        );
      },
    );
  }

  Widget _buildFechaSelector() {
    return InkWell(
      onTap: _seleccionarFecha,
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Fecha',
          prefixIcon: Icon(Icons.calendar_today),
          border: OutlineInputBorder(),
        ),
        child: Text(
          DateFormat('dd/MM/yyyy').format(_fechaSeleccionada),
        ),
      ),
    );
  }

  Widget _buildHoraInicioSelector() {
    return InkWell(
      onTap: () => _seleccionarHora(true),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Hora Inicio',
          prefixIcon: Icon(Icons.access_time),
          border: OutlineInputBorder(),
        ),
        child: Text(_horaInicio.format(context)),
      ),
    );
  }

  Widget _buildHoraFinSelector() {
    return InkWell(
      onTap: () => _seleccionarHora(false),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Hora Fin',
          prefixIcon: Icon(Icons.access_time_filled),
          border: OutlineInputBorder(),
        ),
        child: Text(_horaFin.format(context)),
      ),
    );
  }

  Widget _buildTipoTurnoSelector() {
    return DropdownButtonFormField<String>(
      value: _tipoTurno,
      decoration: const InputDecoration(
        labelText: 'Tipo de Turno',
        prefixIcon: Icon(Icons.work),
        border: OutlineInputBorder(),
      ),
      items: _tiposTurno.map((tipo) {
        return DropdownMenuItem(
          value: tipo,
          child: Text(tipo.toUpperCase()),
        );
      }).toList(),
      onChanged: (tipo) {
        setState(() => _tipoTurno = tipo!);
      },
    );
  }

  Future<void> _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (fecha != null) {
      setState(() => _fechaSeleccionada = fecha);
    }
  }

  Future<void> _seleccionarHora(bool esHoraInicio) async {
    final hora = await showTimePicker(
      context: context,
      initialTime: esHoraInicio ? _horaInicio : _horaFin,
    );

    if (hora != null) {
      setState(() {
        if (esHoraInicio) {
          _horaInicio = hora;
        } else {
          _horaFin = hora;
        }
      });
    }
  }

  Future<void> _crearTurno() async {
    if (!_formKey.currentState!.validate()) return;

    // Validar que la hora de fin sea después de la hora de inicio
    final inicioMinutos = _horaInicio.hour * 60 + _horaInicio.minute;
    final finMinutos = _horaFin.hour * 60 + _horaFin.minute;
    
    if (finMinutos <= inicioMinutos) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La hora de fin debe ser posterior a la hora de inicio'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final usuario = _usuarioSeleccionado!;
      
      final horaInicio = DateTime(
        _fechaSeleccionada.year,
        _fechaSeleccionada.month,
        _fechaSeleccionada.day,
        _horaInicio.hour,
        _horaInicio.minute,
      );
      
      final horaFin = DateTime(
        _fechaSeleccionada.year,
        _fechaSeleccionada.month,
        _fechaSeleccionada.day,
        _horaFin.hour,
        _horaFin.minute,
      );

      await FirebaseFirestore.instance.collection('turnos').add({
        'usuarioId': usuario.id,
        'nombreUsuario': usuario.nombre,
        'emailUsuario': usuario.email,
        'fecha': Timestamp.fromDate(_fechaSeleccionada),
        'horaInicio': Timestamp.fromDate(horaInicio),
        'horaFin': Timestamp.fromDate(horaFin),
        'ubicacion': _ubicacionController.text.trim(),
        'descripcion': _descripcionController.text.trim(),
        'tipo': _tipoTurno,
        'estado': 'pendiente',
        'creadoPor': authProvider.user!.uid,
        'fechaCreacion': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Turno creado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al crear turno: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }
}