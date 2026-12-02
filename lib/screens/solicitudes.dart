import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/tema_aplicacion.dart';
import 'seguimiento.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  final supabase = Supabase.instance.client;

  bool isLoading = true;
  String? errorMessage;

  List<Map<String, dynamic>> requests = [];

  @override
  void initState() {
    super.initState();
    cargarSolicitudes();
  }

  // CONSULTAR SOLICITUDES
  Future<void> cargarSolicitudes() async {
    try {
      final usuario = supabase.auth.currentUser;

      if (usuario == null) {
        throw Exception(
          'Debes iniciar sesión para consultar tus solicitudes.',
        );
      }

      final respuesta = await supabase
          .from('solicitudes')
          .select()
          .eq('usuario_id', usuario.id)
          .order('fecha_creacion', ascending: false);

      List<Map<String, dynamic>> solicitudesCargadas = [];

      for (final solicitud in respuesta) {
        final dispositivo = await supabase
            .from('dispositivos')
            .select('nombre')
            .eq('id', solicitud['dispositivo_id'])
            .maybeSingle();

        final categoria = await supabase
            .from('categorias_problemas')
            .select('nombre')
            .eq('id', solicitud['categoria_id'])
            .maybeSingle();

        final estado = await supabase
            .from('estados_servicio')
            .select('nombre')
            .eq('id', solicitud['estado_id'])
            .maybeSingle();

        solicitudesCargadas.add({
          ...solicitud,
          'dispositivo_nombre': dispositivo?['nombre'] ?? 'Dispositivo',
          'categoria_nombre': categoria?['nombre'] ?? 'Sin categoría',
          'estado_nombre': estado?['nombre'] ?? 'Pendiente',
        });
      }

      if (!mounted) return;

      setState(() {
        requests = solicitudesCargadas;
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  // EDITAR SOLICITUD
  Future<void> editarSolicitud(Map<String, dynamic> request) async {
    final modeloController = TextEditingController(
      text: request['modelo_dispositivo']?.toString() ?? '',
    );

    final descripcionController = TextEditingController(
      text: request['descripcion']?.toString() ?? '',
    );

    final formularioKey = GlobalKey<FormState>();

    final guardar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Editar solicitud',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Form(
            key: formularioKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: modeloController,
                    decoration: const InputDecoration(
                      labelText: 'Modelo del dispositivo',
                      hintText: 'Ej. Samsung Galaxy S24',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Ingresa el modelo del dispositivo';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: descripcionController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Descripción del problema',
                      hintText: 'Describe el problema de tu dispositivo',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Ingresa una descripción';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formularioKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Guardar cambios'),
            ),
          ],
        );
      },
    );

    if (guardar != true) {
      modeloController.dispose();
      descripcionController.dispose();
      return;
    }

    try {
      final usuario = supabase.auth.currentUser;

      if (usuario == null) {
        throw Exception('Tu sesión ha expirado. Inicia sesión nuevamente.');
      }

      final resultado = await supabase
          .from('solicitudes')
          .update({
            'modelo_dispositivo': modeloController.text.trim(),
            'descripcion': descripcionController.text.trim(),
            'fecha_actualizacion': DateTime.now().toIso8601String(),
          })
          .eq('id', request['id'])
          .eq('usuario_id', usuario.id)
          .eq('estado_id', request['estado_id'])
          .select('id');

      modeloController.dispose();
      descripcionController.dispose();

      if (!mounted) return;

      if (resultado.isEmpty) {
        throw Exception(
          'No se pudo actualizar. Verifica que la solicitud siga pendiente.',
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Solicitud actualizada correctamente.'),
          backgroundColor: Colors.green,
        ),
      );

      await cargarSolicitudes();
    } catch (e) {
      modeloController.dispose();
      descripcionController.dispose();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo actualizar la solicitud: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ELIMINAR SOLICITUD
  Future<void> eliminarSolicitud(Map<String, dynamic> request) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Eliminar solicitud',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            '¿Estás seguro de que deseas eliminar esta solicitud? '
            'También se eliminará su historial de seguimiento. '
            'Esta acción no se puede deshacer.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;

    try {
      final usuario = supabase.auth.currentUser;

      if (usuario == null) {
        throw Exception('Debes iniciar sesión.');
      }

      // Verificar que la solicitud pertenezca al usuario
      // y obtener su dirección.
      final solicitud = await supabase
          .from('solicitudes')
          .select('direccion_id')
          .eq('id', request['id'])
          .eq('usuario_id', usuario.id)
          .eq('estado_id', request['estado_id'])
          .single();

      final direccionId = solicitud['direccion_id'];

      // Eliminar fotografías relacionadas.
      await supabase
          .from('fotografias_solicitud')
          .delete()
          .eq('solicitud_id', request['id']);

      // Eliminar seguimientos relacionados.
      await supabase
          .from('seguimientos')
          .delete()
          .eq('solicitud_id', request['id']);

      // Eliminar la solicitud.
      final eliminada = await supabase
          .from('solicitudes')
          .delete()
          .eq('id', request['id'])
          .eq('usuario_id', usuario.id)
          .eq('estado_id', request['estado_id'])
          .select('id');

      if (eliminada.isEmpty) {
        throw Exception(
          'No se pudo eliminar. Verifica que la solicitud siga pendiente.',
        );
      }

      // Comprobar si la dirección todavía se utiliza.
      if (direccionId != null) {
        final otrasSolicitudes = await supabase
            .from('solicitudes')
            .select('id')
            .eq('direccion_id', direccionId);

        // Eliminar la dirección solamente si ya no está relacionada.
        if (otrasSolicitudes.isEmpty) {
          await supabase
              .from('direcciones')
              .delete()
              .eq('id', direccionId)
              .eq('usuario_id', usuario.id);
        }
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Solicitud eliminada correctamente.'),
          backgroundColor: Colors.green,
        ),
      );

      await cargarSolicitudes();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo eliminar la solicitud: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ICONOS SEGÚN EL DISPOSITIVO
  IconData obtenerIcono(String dispositivo) {
    final nombre = dispositivo.toLowerCase();

    if (nombre.contains('celular')) {
      return Icons.smartphone_rounded;
    }

    if (nombre.contains('computadora') || nombre.contains('laptop')) {
      return Icons.laptop_mac_rounded;
    }

    if (nombre.contains('tablet')) {
      return Icons.tablet_mac_rounded;
    }

    if (nombre.contains('consola')) {
      return Icons.sports_esports_rounded;
    }

    if (nombre.contains('impresora')) {
      return Icons.print_rounded;
    }

    if (nombre.contains('monitor')) {
      return Icons.monitor_rounded;
    }

    return Icons.devices_rounded;
  }

  // COLOR DE FONDO SEGÚN EL ESTADO
  Color obtenerColorFondo(String estado) {
    switch (estado.toLowerCase()) {
      case 'reparado':
      case 'listo para entrega':
      case 'entregado':
        return const Color(0xFFE9F7EF);

      case 'en reparación':
      case 'en diagnóstico':
      case 'aceptada':
        return const Color(0xFFEAF2FC);

      case 'cancelado':
      case 'rechazado':
        return const Color(0xFFFFEAEA);

      default:
        return const Color(0xFFFFF4E5);
    }
  }

  // COLOR DEL TEXTO SEGÚN EL ESTADO
  Color obtenerColorTexto(String estado) {
    switch (estado.toLowerCase()) {
      case 'reparado':
      case 'listo para entrega':
      case 'entregado':
        return Colors.green.shade700;

      case 'en reparación':
      case 'en diagnóstico':
      case 'aceptada':
        return AppTheme.secondary;

      case 'cancelado':
      case 'rechazado':
        return Colors.red.shade700;

      default:
        return Colors.orange.shade800;
    }
  }

  // FORMATO DE FECHA
  String formatearFecha(dynamic fecha) {
    if (fecha == null) return 'Sin fecha';

    final date = DateTime.parse(fecha.toString());

    const meses = [
      'Ene',
      'Feb',
      'Mar',
      'Abr',
      'May',
      'Jun',
      'Jul',
      'Ago',
      'Sep',
      'Oct',
      'Nov',
      'Dic',
    ];

    return '${date.day} ${meses[date.month - 1]} ${date.year}';
  }

  // TARJETA DE CADA SOLICITUD
  Widget construirTarjeta(Map<String, dynamic> request) {
    final dispositivo = request['dispositivo_nombre'].toString();
    final problema = request['descripcion']?.toString() ?? '';
    final estado = request['estado_nombre'].toString();
    final fecha = formatearFecha(request['fecha_programada']);

    final puedeEditar = estado.toLowerCase().trim() == 'pendiente';
    final puedeEliminar = estado.toLowerCase().trim() == 'pendiente';

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6EAF0)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: obtenerColorFondo(estado),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  obtenerIcono(dispositivo),
                  color: AppTheme.primary,
                  size: 27,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dispositivo,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      problema,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(color: Color(0xFFE9EDF3)),
          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                fecha,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: obtenerColorFondo(estado),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  estado,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: obtenerColorTexto(estado),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          Row(
            children: [
              if (puedeEditar) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => editarSolicitud(request),
                    icon: const Icon(Icons.edit_outlined, size: 17),
                    label: const Text('Editar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      side: const BorderSide(
                        color: Color(0xFFD8E2EF),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],

              if (puedeEliminar) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => eliminarSolicitud(request),
                    icon: const Icon(Icons.delete_outline, size: 17),
                    label: const Text('Eliminar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(
                        color: Color(0xFFFFD5D5),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],

              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TrackingScreen(
                          solicitudId: request['id'] as int,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: const Text('Seguimiento'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primary,
                    side: const BorderSide(
                      color: Color(0xFFD8E2EF),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // INTERFAZ PRINCIPAL
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text(
          'Mis solicitudes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppTheme.background,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Builder(
            builder: (context) {
              if (isLoading) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (errorMessage != null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(25),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 45,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 15),
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              isLoading = true;
                              errorMessage = null;
                            });
                            cargarSolicitudes();
                          },
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: cargarSolicitudes,
                child: ListView(
                  padding: const EdgeInsets.all(22),
                  children: [
                    const Text(
                      'Tu historial de servicios',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Consulta el estado de tus solicitudes de reparación.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    if (requests.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 60),
                        child: Column(
                          children: [
                            Icon(
                              Icons.inbox_rounded,
                              size: 60,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 15),
                            Text(
                              'Todavía no tienes solicitudes.',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...requests.map(construirTarjeta),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}