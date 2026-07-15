import 'package:flutter/material.dart';
import '../servicios/api_servicio.dart';

class MantenimientoPreventivoPantalla extends StatefulWidget {
  final String userId;

  const MantenimientoPreventivoPantalla({super.key, required this.userId});

  @override
  State<MantenimientoPreventivoPantalla> createState() =>
      _MantenimientoPreventivoPantallaState();
}

class _MantenimientoPreventivoPantallaState
    extends State<MantenimientoPreventivoPantalla> {
  final _api = ApiServicio();

  List<dynamic> _talleres = [];
  List<dynamic> _mantenimientos = [];
  bool _cargandoTalleres = true;
  bool _cargandoMantenimientos = true;

  String? _tallerSeleccionadoId;
  final _placaController = TextEditingController();
  final _modeloController = TextEditingController();
  final _descripcionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  @override
  void dispose() {
    _placaController.dispose();
    _modeloController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _cargarDatos() async {
    setState(() {
      _cargandoTalleres = true;
      _cargandoMantenimientos = true;
    });

    try {
      final talleresList = await _api.obtenerTalleres();
      final mantenimientosList =
          await _api.obtenerMantenimientosCliente(widget.userId);

      setState(() {
        _talleres = talleresList;
        _mantenimientos = mantenimientosList;
        _cargandoTalleres = false;
        _cargandoMantenimientos = false;
      });
    } catch (e) {
      setState(() {
        _cargandoTalleres = false;
        _cargandoMantenimientos = false;
      });
      _mostrarMensaje("Error al cargar datos", Colors.red);
    }
  }

  Future<void> _enviarSolicitud() async {
    if (_tallerSeleccionadoId == null) {
      _mostrarMensaje("Por favor, selecciona un taller", Colors.orange);
      return;
    }
    if (_placaController.text.trim().isEmpty) {
      _mostrarMensaje("Por favor, introduce la placa", Colors.orange);
      return;
    }

    setState(() {
      _cargandoMantenimientos = true;
    });

    final datos = {
      "cliente_id": widget.userId,
      "taller_id": _tallerSeleccionadoId,
      "vehiculo_placa": _placaController.text.trim(),
      "vehiculo_modelo": _modeloController.text.trim(),
      "descripcion_cliente": _descripcionController.text.trim(),
    };

    final exito = await _api.solicitarMantenimiento(datos);

    if (exito) {
      _mostrarMensaje("Solicitud enviada correctamente", Colors.green);
      _placaController.clear();
      _modeloController.clear();
      _descripcionController.clear();
      setState(() {
        _tallerSeleccionadoId = null;
      });
      _cargarDatos();
    } else {
      setState(() {
        _cargandoMantenimientos = false;
      });
      _mostrarMensaje("Error al enviar la solicitud", Colors.red);
    }
  }

  void _mostrarMensaje(String texto, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: color,
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'solicitado':
        return Colors.blue;
      case 'programado':
        return Colors.orange;
      case 'completado':
        return Colors.green;
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'solicitado':
        return "Solicitado";
      case 'programado':
        return "Programado";
      case 'completado':
        return "Completado";
      case 'cancelado':
        return "Cancelado";
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Mantenimiento Preventivo"),
          backgroundColor: Colors.red,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.edit_calendar), text: "Solicitar"),
              Tab(icon: Icon(Icons.history_edu), text: "Mis Servicios"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Formulario
            _cargandoTalleres
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Programar mantenimiento preventivo",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          "Selecciona un taller y registra los datos de tu auto para agendar una cita de mantenimiento.",
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                        const SizedBox(height: 25),

                        // Selector de taller
                        const Text(
                          "Selecciona un taller:",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _tallerSeleccionadoId,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 5),
                          ),
                          hint: const Text("Seleccionar taller"),
                          items: _talleres.map((taller) {
                            return DropdownMenuItem<String>(
                              value: taller['id'],
                              child: Text(taller['nombre_taller'] ?? 'Taller'),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              _tallerSeleccionadoId = val;
                            });
                          },
                        ),
                        const SizedBox(height: 20),

                        // Placa
                        const Text(
                          "Placa del vehículo:",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _placaController,
                          decoration: InputDecoration(
                            hintText: "Ej. 4567-ABC",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Modelo
                        const Text(
                          "Marca y Modelo (Opcional):",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _modeloController,
                          decoration: InputDecoration(
                            hintText: "Ej. Toyota Corolla 2018",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Descripción
                        const Text(
                          "Detalles o requerimientos (Opcional):",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _descripcionController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText:
                                "Ej. Cambio de aceite, revisión de frenos...",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),

                        // Botón
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _enviarSolicitud,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              "Solicitar Cita de Mantenimiento",
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

            // Tab 2: Mis Mantenimientos
            _cargandoMantenimientos
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _cargarDatos,
                    child: _mantenimientos.isEmpty
                        ? const Center(
                            child: Text(
                              "No tienes solicitudes de mantenimiento",
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(15),
                            itemCount: _mantenimientos.length,
                            itemBuilder: (context, index) {
                              final mant = _mantenimientos[index];
                              final status = mant['status'] ?? 'solicitado';

                              return Card(
                                margin: const EdgeInsets.only(bottom: 15),
                                elevation: 3,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              mant['nombre_taller'] ?? 'Taller',
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: _getStatusColor(status)
                                                  .withOpacity(0.15),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              _getStatusText(status),
                                              style: TextStyle(
                                                color: _getStatusColor(status),
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Divider(height: 20),
                                      Row(
                                        children: [
                                          const Icon(Icons.directions_car,
                                              size: 18, color: Colors.grey),
                                          const SizedBox(width: 8),
                                          Text(
                                            "Vehículo: ${mant['vehiculo_placa'] ?? ''} ${mant['vehiculo_modelo'] != null && mant['vehiculo_modelo'].isNotEmpty ? '(${mant['vehiculo_modelo']})' : ''}",
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w500),
                                          ),
                                        ],
                                      ),
                                      if (mant['descripcion_cliente'] != null &&
                                          mant['descripcion_cliente']
                                              .toString()
                                              .isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        Text(
                                          "Descripción: ${mant['descripcion_cliente']}",
                                          style: const TextStyle(
                                              color: Colors.black87),
                                        ),
                                      ],
                                      const SizedBox(height: 8),

                                      if (mant['costo_total'] != null &&
                                          mant['costo_total'] > 0) ...[
                                        Row(
                                          children: [
                                            const Icon(Icons.attach_money,
                                                size: 18, color: Colors.green),
                                            const SizedBox(width: 8),
                                            Text(
                                              "Costo total acumulado: Bs. ${mant['costo_total']}",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.green,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                      ],

                                      if (mant['repuestos'] != null &&
                                          (mant['repuestos'] as List).isNotEmpty) ...[
                                        const Text(
                                          "Repuestos utilizados:",
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13),
                                        ),
                                        const SizedBox(height: 4),
                                        ...(mant['repuestos'] as List).map((rep) {
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                                left: 10, top: 2),
                                            child: Row(
                                              children: [
                                                const Icon(Icons.check_circle_outline,
                                                    size: 14, color: Colors.blue),
                                                const SizedBox(width: 6),
                                                Text(
                                                  "${rep['cantidad']}x ${rep['nombre']} - Bs. ${rep['precio']}",
                                                  style: const TextStyle(
                                                      fontSize: 13,
                                                      color: Colors.black87),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                        const SizedBox(height: 8),
                                      ],

                                      // Si está programado o completado, mostrar fecha/hora
                                      if (status.toLowerCase() ==
                                              'programado' ||
                                          status.toLowerCase() ==
                                              'completado') ...[
                                        Container(
                                          margin:
                                              const EdgeInsets.only(top: 8),
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: Colors.orange.shade50,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(Icons.calendar_month,
                                                  color: Colors.orange,
                                                  size: 20),
                                              const SizedBox(width: 8),
                                              Text(
                                                "Cita programada para: ${mant['fecha_programada']} a las ${mant['hora_programada']}",
                                                style: const TextStyle(
                                                  color: Colors.orange,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],

                                      // Si está completado, mostrar lo que le hicieron al auto (Bitácora)
                                      if (status.toLowerCase() ==
                                              'completado' &&
                                          mant['detalles_mantenimiento'] !=
                                              null) ...[
                                        const SizedBox(height: 12),
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: Colors.green.shade50,
                                            border: Border.all(
                                                color: Colors.green.shade200),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Row(
                                                children: [
                                                  Icon(Icons.check_circle,
                                                      color: Colors.green,
                                                      size: 18),
                                                  SizedBox(width: 8),
                                                  Text(
                                                    "Trabajo Realizado:",
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.green,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                mant['detalles_mantenimiento'],
                                                style: const TextStyle(
                                                    fontSize: 13),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
          ],
        ),
      ),
    );
  }
}

