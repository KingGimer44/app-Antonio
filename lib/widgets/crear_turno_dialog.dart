import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/auth_provider.dart' as custom;
import '../models/turno_model.dart';

class CrearTurnoDialog extends StatefulWidget {
  const CrearTurnoDialog({super.key});

  @override
  State<CrearTurnoDialog> createState() => _CrearTurnoDialogState();
}

class _CrearTurnoDialogState extends State<CrearTurnoDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descripcionController = TextEditingController();
  final _ubicacionController = TextEditingController();
  
  DateTime _fechaSeleccionada = DateTime.now();
  TimeOfDay _horaInicio = TimeOfDay.now();
  TimeOfDay _horaFin = TimeOfDay(hour: TimeOfDay.now().hour + 1, minute: TimeOfDay.now().minute);
  String _tipoSeleccionado = 'guardia';
  String _usuarioSeleccionado = '';
  bool _isLoading = false;
  
  List<Map<String, dynamic>> _usuarios = [];

  @override
  void initState() {
    super.initState();
    _cargarUsuarios();
  }

  Future<void> _cargarUsuarios() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('activo', isEqualTo: true)
          .get();
      
      setState(() {
        _usuarios = snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'id': doc.id,
            'nombre': data['nombre'] ?? '',
            'email': data['email'] ?? '',
          };
        }).toList();
        
        if (_usuarios.isNotEmpty) {
          _usuarioSeleccionado = _usuarios.first['id'] as String;
        }
      });
    } catch (e) {
      debugPrint('Error cargando usuarios: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Crear Nuevo Turno',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Usuario asignado
                      DropdownButtonFormField<String>(
                        value: _usuarioSeleccionado.isEmpty ? null : _usuarioSeleccionado,
                        decoration: const InputDecoration(
                          labelText: 'Usuario Asignado',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person),
                        ),
                        items: _usuarios.map((usuario) {
                          return DropdownMenuItem(
                            value: usuario['id'] as String,
                            child: Text('${usuario['nombre']} (${usuario['email']})'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _usuarioSeleccionado = value ?? '';
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Selecciona un usuario';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Fecha
                      InkWell(
                        onTap: _seleccionarFecha,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Fecha',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.calendar_today),
                          ),
                          child: Text(
                            '${_fechaSeleccionada.day}/${_fechaSeleccionada.month}/${_fechaSeleccionada.year}',
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Hora inicio y fin
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => _seleccionarHora(true),
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Hora Inicio',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.access_time),
                                ),
                                child: Text(_horaInicio.format(context)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: InkWell(
                              onTap: () => _seleccionarHora(false),
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Hora Fin',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.access_time_filled),
                                ),
                                child: Text(_horaFin.format(context)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Tipo de turno
                      DropdownButtonFormField<String>(
                        value: _tipoSeleccionado,
                        decoration: const InputDecoration(
                          labelText: 'Tipo de Turno',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.work),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'guardia', child: Text('Guardia')),
                          DropdownMenuItem(value: 'turno_dia', child: Text('Turno Día')),
                          DropdownMenuItem(value: 'turno_noche', child: Text('Turno Noche')),
                          DropdownMenuItem(value: 'extra', child: Text('Turno Extra')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _tipoSeleccionado = value ?? 'guardia';
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Ubicación
                      TextFormField(
                        controller: _ubicacionController,
                        decoration: const InputDecoration(
                          labelText: 'Ubicación',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.location_on),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Ingresa la ubicación';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Descripción
                      TextFormField(
                        controller: _descripcionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Descripción',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.description),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Ingresa una descripción';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _crearTurno,
                    child: _isLoading
                        ? const CircularProgressIndicator()
                        : const Text('Crear Turno'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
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
      setState(() {
        _fechaSeleccionada = fecha;
      });
    }
  }

  Future<void> _seleccionarHora(bool esInicio) async {
    final hora = await showTimePicker(
      context: context,
      initialTime: esInicio ? _horaInicio : _horaFin,
    );
    
    if (hora != null) {
      setState(() {
        if (esInicio) {
          _horaInicio = hora;
        } else {
          _horaFin = hora;
        }
      });
    }
  }

  Future<void> _crearTurno() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<custom.AuthProvider>(context, listen: false);
      final usuarioSeleccionado = _usuarios.firstWhere(
        (u) => u['id'] == _usuarioSeleccionado,
      );

      final horaInicioDateTime = DateTime(
        _fechaSeleccionada.year,
        _fechaSeleccionada.month,
        _fechaSeleccionada.day,
        _horaInicio.hour,
        _horaInicio.minute,
      );

      final horaFinDateTime = DateTime(
        _fechaSeleccionada.year,
        _fechaSeleccionada.month,
        _fechaSeleccionada.day,
        _horaFin.hour,
        _horaFin.minute,
      );

      final turno = TurnoModel(
        id: '',
        usuarioId: _usuarioSeleccionado,
        nombreUsuario: usuarioSeleccionado['nombre'] as String,
        emailUsuario: usuarioSeleccionado['email'] as String,
        fecha: _fechaSeleccionada,
        horaInicio: horaInicioDateTime,
        horaFin: horaFinDateTime,
        ubicacion: _ubicacionController.text.trim(),
        descripcion: _descripcionController.text.trim(),
        tipo: _tipoSeleccionado,
        estado: 'pendiente',
        creadoPor: authProvider.user?.uid ?? '',
        fechaCreacion: DateTime.now(),
      );

      await FirebaseFirestore.instance
          .collection('turnos')
          .add(turno.toFirestore());

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Turno creado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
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

  @override
  void dispose() {
    _descripcionController.dispose();
    _ubicacionController.dispose();
    super.dispose();
  }
}