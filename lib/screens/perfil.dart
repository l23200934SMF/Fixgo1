import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/tema_aplicacion.dart';
import 'inicio_sesion.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final supabase = Supabase.instance.client;

  Map<String, dynamic>? perfil;
  bool cargando = true;
  String? error;

  @override
  void initState() {
    super.initState();
    cargarPerfil();
  }

  // CONSULTAR LOS DATOS DEL USUARIO AUTENTICADO
  Future<void> cargarPerfil() async {
    try {
      final usuario = supabase.auth.currentUser;

      if (usuario == null) {
        setState(() {
          error = 'No hay una sesión iniciada.';
          cargando = false;
        });
        return;
      }

      final respuesta = await supabase
          .from('perfiles')
          .select()
          .eq('id', usuario.id)
          .maybeSingle();

      if (!mounted) return;

      setState(() {
        perfil = respuesta;
        cargando = false;
      });
    } catch (e) {
      debugPrint('ERROR AL CARGAR PERFIL: $e');

      if (!mounted) return;

      setState(() {
        error = e.toString();
        cargando = false;
      });
    }
  }

  String get nombreUsuario {
    final nombre = perfil?['nombre']?.toString().trim();

    if (nombre != null && nombre.isNotEmpty) {
      return nombre;
    }

    return 'Usuario FixGo';
  }

  String get correoUsuario {
    return perfil?['correo']?.toString() ??
        supabase.auth.currentUser?.email ??
        '';
  }

  String get telefonoUsuario {
    return perfil?['telefono']?.toString() ?? 'No registrado';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text(
          'Mi perfil',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(error!),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        cargando = true;
                        error = null;
                      });
                      cargarPerfil();
                    },
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: ListView(
                  padding: const EdgeInsets.all(22),
                  children: [
                    // INFORMACIÓN DEL USUARIO
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.primary, AppTheme.secondary],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        children: [
                          const CircleAvatar(
                            radius: 42,
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.person_rounded,
                              size: 48,
                              color: AppTheme.primary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            nombreUsuario,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            correoUsuario,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Usuario FixGo',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    const Text(
                      'Mi cuenta',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 13),

                    _ProfileOption(
                      icon: Icons.person_outline_rounded,
                      title: 'Información personal',
                      subtitle: 'Consulta tus datos personales',
                      onTap: mostrarInformacionPersonal,
                    ),

                    _ProfileOption(
                      icon: Icons.location_on_outlined,
                      title: 'Mis direcciones',
                      subtitle: 'Consulta tus direcciones guardadas',
                      onTap: () => _showMessage(context, 'Mis direcciones'),
                    ),

                    _ProfileOption(
                      icon: Icons.notifications_none_rounded,
                      title: 'Notificaciones',
                      subtitle: 'Preferencias de notificaciones',
                      onTap: () => _showMessage(context, 'Notificaciones'),
                    ),

                    const SizedBox(height: 22),

                    const Text(
                      'Ayuda y soporte',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 13),

                    _ProfileOption(
                      icon: Icons.help_outline_rounded,
                      title: 'Centro de ayuda',
                      subtitle: 'Resuelve tus dudas sobre FixGo',
                      onTap: () => _showMessage(context, 'Centro de ayuda'),
                    ),

                    _ProfileOption(
                      icon: Icons.info_outline_rounded,
                      title: 'Acerca de FixGo',
                      subtitle: 'Información de la aplicación',
                      onTap: () => _showMessage(
                        context,
                        'FixGo - Servicios de reparación',
                      ),
                    ),

                    const SizedBox(height: 25),

                    // CERRAR SESIÓN
                    OutlinedButton.icon(
                      onPressed: cerrarSesion,
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Cerrar sesión'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade700,
                        side: BorderSide(color: Colors.red.shade200),
                        minimumSize: const Size(double.infinity, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Center(
                      child: Text(
                        'FixGo © 2026',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  // MOSTRAR INFORMACIÓN PERSONAL
  void mostrarInformacionPersonal() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Información personal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Nombre', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(nombreUsuario),
            const SizedBox(height: 15),
            const Text(
              'Correo electrónico',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(correoUsuario),
            const SizedBox(height: 15),
            const Text(
              'Teléfono',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(telefonoUsuario),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  // CERRAR SESIÓN EN SUPABASE
  Future<void> cerrarSesion() async {
    await supabase.auth.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTheme.primary,
      ),
    );
  }
}

// WIDGET REUTILIZABLE PARA LAS OPCIONES
class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE6EAF0)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
        leading: Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2FC),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.primary),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: AppTheme.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }
}
