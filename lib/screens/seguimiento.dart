import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/tema_aplicacion.dart';
import 'inicio.dart';

class TrackingScreen extends StatefulWidget {
  final int? solicitudId;

  const TrackingScreen({super.key, this.solicitudId});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  final supabase = Supabase.instance.client;

  bool isLoading = true;
  String? errorMessage;

  Map<String, dynamic>? solicitud;
  String dispositivo = '';
  String categoria = '';
  String estadoActual = '';
  String? tecnicoNombre;
  String? tecnicoEspecialidad;
  List<Map<String, dynamic>> movimientos = [];

  final List<String> etapas = [
    'Pendiente',
    'Aceptada',
    'En diagnóstico',
    'En reparación',
    'Esperando piezas',
    'Reparado',
    'Listo para entrega',
    'Entregado',
  ];

  @override
  void initState() {
    super.initState();
    cargarSeguimiento();
  }

  Future<void> cargarSeguimiento() async {
    try {
      final usuario = supabase.auth.currentUser;

      if (usuario == null) {
        throw Exception('Debes iniciar sesión.');
      }

      // 1. OBTENER LA ÚLTIMA SOLICITUD DEL USUARIO

      final respuesta = widget.solicitudId != null
          ? await supabase
                .from('solicitudes')
                .select()
                .eq('id', widget.solicitudId!)
                .eq('usuario_id', usuario.id)
                .maybeSingle()
          : await supabase
                .from('solicitudes')
                .select()
                .eq('usuario_id', usuario.id)
                .order('fecha_creacion', ascending: false)
                .limit(1)
                .maybeSingle();

      if (respuesta == null) {
        throw Exception('Todavía no tienes solicitudes registradas.');
      }

      solicitud = respuesta;

      // 2. OBTENER EL DISPOSITIVO

      final dispositivoRespuesta = await supabase
          .from('dispositivos')
          .select('nombre')
          .eq('id', respuesta['dispositivo_id'])
          .single();

      dispositivo = dispositivoRespuesta['nombre'] ?? 'Dispositivo';

      // 3. OBTENER LA CATEGORÍA

      final categoriaRespuesta = await supabase
          .from('categorias_problemas')
          .select('nombre')
          .eq('id', respuesta['categoria_id'])
          .single();

      categoria = categoriaRespuesta['nombre'] ?? 'Sin categoría';

      // 4. OBTENER EL ESTADO ACTUAL

      final estadoRespuesta = await supabase
          .from('estados_servicio')
          .select('nombre')
          .eq('id', respuesta['estado_id'])
          .single();

      estadoActual = estadoRespuesta['nombre'] ?? 'Pendiente';

      // 5. OBTENER LOS MOVIMIENTOS REALES DEL SEGUIMIENTO

      final seguimientosRespuesta = await supabase
          .from('seguimientos')
          .select('id, estado_id, comentario, fecha')
          .eq('solicitud_id', respuesta['id'])
          .order('fecha', ascending: true);

      final movimientosCargados = <Map<String, dynamic>>[];

      for (final movimiento in seguimientosRespuesta) {
        final estadoMovimiento = await supabase
            .from('estados_servicio')
            .select('nombre')
            .eq('id', movimiento['estado_id'])
            .single();

        movimientosCargados.add({
          ...movimiento,
          'estado_nombre': estadoMovimiento['nombre'],
        });
      }

      movimientos = movimientosCargados;

      // 6. OBTENER EL TÉCNICO SI EXISTE

      if (respuesta['tecnico_id'] != null) {
        final tecnico = await supabase
            .from('tecnicos')
            .select('especialidad, perfil_id')
            .eq('id', respuesta['tecnico_id'])
            .maybeSingle();

        if (tecnico != null) {
          tecnicoEspecialidad =
              tecnico['especialidad'] ?? 'Especialista en dispositivos';

          if (tecnico['perfil_id'] != null) {
            final perfil = await supabase
                .from('perfiles')
                .select('nombre')
                .eq('id', tecnico['perfil_id'])
                .maybeSingle();

            tecnicoNombre = perfil?['nombre'];
          }
        }
      }

      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = e.toString();
          isLoading = false;
        });
      }
    }
  }

  int obtenerProgreso() {
    final indice = etapas.indexOf(estadoActual);

    if (indice == -1) {
      return 0;
    }

    return indice;
  }

  String obtenerFecha() {
    if (solicitud == null) return '';

    final fecha = DateTime.parse(solicitud!['fecha_programada'].toString());

    return '${fecha.day.toString().padLeft(2, '0')}/'
        '${fecha.month.toString().padLeft(2, '0')}/'
        '${fecha.year}';
  }

  String obtenerHorario() {
    if (solicitud == null) return '';

    final horario = solicitud!['horario_programado']?.toString() ?? '';

    if (horario.length >= 5) {
      return horario.substring(0, 5);
    }

    return horario;
  }

  String obtenerFolio() {
    final id = solicitud?['id'];

    if (id == null) return '';

    return 'FG-2026-${id.toString().padLeft(3, '0')}';
  }

  IconData obtenerIconoDispositivo() {
    final nombre = dispositivo.toLowerCase();

    if (nombre.contains('celular')) return Icons.smartphone_rounded;
    if (nombre.contains('laptop') || nombre.contains('computadora')) {
      return Icons.laptop_rounded;
    }
    if (nombre.contains('tablet')) return Icons.tablet_rounded;
    if (nombre.contains('consola')) return Icons.sports_esports_rounded;

    return Icons.devices_rounded;
  }

  Widget construirSeguimiento() {
    if (estadoActual == 'Cancelado' || estadoActual == 'Rechazado') {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEEEE),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_rounded, color: Colors.red),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Tu solicitud se encuentra $estadoActual.',
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (movimientos.isEmpty) {
      return const Text(
        'Todavía no hay movimientos registrados.',
        style: TextStyle(color: AppTheme.textSecondary),
      );
    }

    return Column(
      children: List.generate(movimientos.length, (index) {
        final movimiento = movimientos[index];

        final nombreEstado =
            movimiento['estado_nombre']?.toString() ?? 'Sin estado';

        final comentario = movimiento['comentario']?.toString() ?? '';

        final fecha = DateTime.tryParse(movimiento['fecha']?.toString() ?? '');

        final esUltimo = index == movimientos.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 43,
                child: Column(
                  children: [
                    Container(
                      width: 39,
                      height: 39,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE1F3EA),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF249B68)),
                      ),
                      child: const Icon(
                        Icons.check_circle_rounded,
                        size: 20,
                        color: Color(0xFF249B68),
                      ),
                    ),
                    if (!esUltimo)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: const Color(0xFF249B68),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 3, bottom: 25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nombreEstado,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        comentario,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      if (fecha != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          '${fecha.day.toString().padLeft(2, '0')}/'
                          '${fecha.month.toString().padLeft(2, '0')}/'
                          '${fecha.year} - '
                          '${fecha.hour.toString().padLeft(2, '0')}:'
                          '${fecha.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppTheme.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget construirTecnico() {
    final asignado = tecnicoNombre != null && tecnicoNombre!.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 25,
            backgroundColor: Color(0xFFEAF2FC),
            child: Icon(
              Icons.person_rounded,
              color: AppTheme.primary,
              size: 28,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Técnico asignado',
                  style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 4),
                Text(
                  asignado ? tecnicoNombre! : 'Aún sin asignar',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  asignado
                      ? tecnicoEspecialidad ?? 'Especialista en dispositivos'
                      : 'Te notificaremos cuando se asigne un técnico.',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget construirPantalla() {
    final estado = estadoActual;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text(
          'Seguimiento',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Estado de tu reparación',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Consulta el avance de tu servicio en cualquier momento.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 25),

                  // TARJETA DEL SERVICIO
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF123D69), Color(0xFF2878E8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'SOLICITUD #${obtenerFolio()}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                estado,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            Icon(
                              obtenerIconoDispositivo(),
                              color: Colors.white,
                              size: 35,
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dispositivo,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    categoria,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: estado == 'Entregado'
                                ? 1
                                : (obtenerProgreso() + 1) / etapas.length,
                            minHeight: 7,
                            backgroundColor: const Color(0x668FFFFF),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          'Estado: $estado',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    'Detalles de tu solicitud',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 15),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: const Color(0xFFE5EAF1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        detalle('Problema', solicitud!['descripcion'] ?? ''),
                        const Divider(height: 25),
                        detalle('Fecha programada', obtenerFecha()),
                        const Divider(height: 25),
                        detalle('Horario', obtenerHorario()),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    'Progreso del servicio',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 20),

                  construirSeguimiento(),

                  const SizedBox(height: 5),
                  construirTecnico(),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: cargarSeguimiento,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primary,
                        side: const BorderSide(color: AppTheme.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Actualizar seguimiento'),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HomeScreen(),
                          ),
                          (route) => false,
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primary,
                        side: const BorderSide(color: AppTheme.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Regresar al inicio'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget detalle(String titulo, String valor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 5),
        Text(
          valor,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Seguimiento')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.info_outline, size: 45, color: Colors.orange),
                const SizedBox(height: 15),
                Text(errorMessage!, textAlign: TextAlign.center),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      isLoading = true;
                      errorMessage = null;
                    });
                    cargarSeguimiento();
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (solicitud == null) {
      return const Scaffold(
        body: Center(child: Text('No hay solicitudes registradas.')),
      );
    }

    return construirPantalla();
  }
}
