import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/tema_aplicacion.dart';
import 'seguimiento.dart';
import 'inicio.dart';

class ConfirmationScreen extends StatefulWidget {
  const ConfirmationScreen({super.key});

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen> {
  final supabase = Supabase.instance.client;

  bool isSaving = false;

  Map<String, dynamic> datos = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final argumentos = ModalRoute.of(context)?.settings.arguments;

    if (argumentos is Map<String, dynamic>) {
      datos = argumentos;
    }
  }

  String convertirHorario(String horario) {
    final inicio = horario.split(' - ')[0].trim();

    final formato = inicio.split(' ');
    final horaMinuto = formato[0].split(':');

    int hora = int.parse(horaMinuto[0]);
    final minuto = horaMinuto[1];
    final periodo = formato[1];

    if (periodo == 'PM' && hora != 12) {
      hora += 12;
    } else if (periodo == 'AM' && hora == 12) {
      hora = 0;
    }

    return '${hora.toString().padLeft(2, '0')}:$minuto:00';
  }

  String obtenerDato(String clave, [String defecto = 'No disponible']) {
    final valor = datos[clave];

    if (valor == null || valor.toString().trim().isEmpty) {
      return defecto;
    }

    return valor.toString().trim();
  }

  // CONSTRUIR LA DIRECCIÓN COMPLETA PARA EL RESUMEN
  String obtenerDireccionCompleta() {
    return '${obtenerDato('calle')}, '
        'No. ${obtenerDato('numero')}, '
        '${obtenerDato('colonia')}, '
        '${obtenerDato('ciudad')}, '
        'C.P. ${obtenerDato('codigo_postal')}';
  }

  void showMessage(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.redAccent : AppTheme.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> confirmarSolicitud() async {
    if (isSaving) return;

    final usuario = supabase.auth.currentUser;

    if (usuario == null) {
      showMessage(
        'Debes iniciar sesión para registrar una solicitud.',
        error: true,
      );
      return;
    }

    if (datos.isEmpty) {
      showMessage(
        'No se encontraron los datos de la solicitud.',
        error: true,
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      // 1. OBTENER EL ESTADO PENDIENTE
      final estado = await supabase
          .from('estados_servicio')
          .select('id')
          .eq('nombre', 'Pendiente')
          .single();

      final int estadoId = estado['id'] as int;

      // 2. GUARDAR LA DIRECCIÓN CON SUS CAMPOS SEPARADOS
      final direccionRespuesta = await supabase
          .from('direcciones')
          .insert({
            'usuario_id': usuario.id,
            'alias': 'Domicilio de servicio',
            'calle': obtenerDato('calle'),
            'numero': obtenerDato('numero'),
            'colonia': obtenerDato('colonia'),
            'ciudad': obtenerDato('ciudad'),
            'codigo_postal': obtenerDato('codigo_postal'),
            'referencias': obtenerDato('referencias', ''),
          })
          .select('id')
          .single();

      final int direccionId = direccionRespuesta['id'] as int;

      // 3. GUARDAR LA SOLICITUD Y RECUPERAR SU ID
      final solicitudRespuesta = await supabase
          .from('solicitudes')
          .insert({
            'usuario_id': usuario.id,
            'dispositivo_id': datos['dispositivo_id'],
            'modelo_dispositivo': datos['modelo_dispositivo'],
            'categoria_id': datos['categoria_id'],
            'estado_id': estadoId,
            'direccion_id': direccionId,
            'descripcion': datos['descripcion'],
            'fecha_programada': datos['fecha'],
            'horario_programado':
                convertirHorario(datos['horario'].toString()),
          })
          .select('id')
          .single();

      final int solicitudId = solicitudRespuesta['id'] as int;

      // 4. REGISTRAR EL PRIMER MOVIMIENTO DEL SEGUIMIENTO
      await supabase.from('seguimientos').insert({
        'solicitud_id': solicitudId,
        'estado_id': estadoId,
        'usuario_responsable': usuario.id,
        'comentario': 'Solicitud registrada correctamente.',
      });

      // 5. ABRIR EL SEGUIMIENTO DE ESTA SOLICITUD
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => TrackingScreen(
            solicitudId: solicitudId,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'No se pudo registrar la solicitud: $e',
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text(
          'Confirmar solicitud',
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
                  Center(
                    child: Container(
                      width: 75,
                      height: 75,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2F3EA),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: const Icon(
                        Icons.assignment_turned_in_rounded,
                        color: Color(0xFF249B68),
                        size: 38,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Center(
                    child: Text(
                      '¡Todo está listo!',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Center(
                    child: Text(
                      'Revisa los detalles de tu solicitud antes de continuar.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // RESUMEN DEL SERVICIO
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFE5EAF1),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'RESUMEN DEL SERVICIO',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF2FC),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'PENDIENTE',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 22),

                        _SummaryItem(
                          icon: Icons.devices_rounded,
                          title: 'Dispositivo',
                          value: obtenerDato('dispositivo_nombre'),
                        ),

                        const Divider(height: 28),

                        _SummaryItem(
                          icon: Icons.build_circle_outlined,
                          title: 'Tipo de problema',
                          value: obtenerDato('categoria_nombre'),
                        ),

                        const Divider(height: 28),

                        _SummaryItem(
                          icon: Icons.description_outlined,
                          title: 'Descripción',
                          value: obtenerDato('descripcion'),
                        ),

                        const Divider(height: 28),

                        _SummaryItem(
                          icon: Icons.location_on_outlined,
                          title: 'Dirección',
                          value: obtenerDireccionCompleta(),
                        ),

                        const Divider(height: 28),

                        _SummaryItem(
                          icon: Icons.edit_location_alt_outlined,
                          title: 'Referencias',
                          value: obtenerDato(
                            'referencias',
                            'Sin referencias',
                          ),
                        ),

                        const Divider(height: 28),

                        _SummaryItem(
                          icon: Icons.calendar_month_rounded,
                          title: 'Fecha',
                          value: obtenerDato('fecha_formateada'),
                        ),

                        const Divider(height: 28),

                        _SummaryItem(
                          icon: Icons.access_time_rounded,
                          title: 'Horario',
                          value: obtenerDato('horario'),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // INFORMACIÓN ADICIONAL
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF2FC),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: AppTheme.primary,
                        ),
                        SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            'Un técnico podrá revisar tu solicitud y ponerse en contacto contigo para continuar con el servicio.',
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.5,
                              color: AppTheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // CONFIRMAR SOLICITUD
                  SizedBox(
                    width: double.infinity,
                    height: 53,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : confirmarSolicitud,
                      child: isSaving
                          ? const SizedBox(
                              width: 23,
                              height: 23,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Confirmar solicitud'),
                                SizedBox(width: 9),
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                ),
                              ],
                            ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // REGRESAR AL INICIO
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      onPressed: isSaving
                          ? null
                          : () {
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
                        side: const BorderSide(
                          color: AppTheme.primary,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Regresar'),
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
}

// COMPONENTE DE RESUMEN
class _SummaryItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _SummaryItem({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2FC),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: AppTheme.primary,
            size: 21,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
