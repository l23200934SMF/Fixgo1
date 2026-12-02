import 'perfil.dart';

import 'package:flutter/material.dart';

import '../theme/tema_aplicacion.dart';
import 'nueva_solicitud.dart';
import 'solicitudes.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  String nombreUsuario = 'Usuario';

  @override
  void initState() {
    super.initState();
    cargarNombreUsuario();
  }

  Future<void> cargarNombreUsuario() async {
    try {
      final supabase = Supabase.instance.client;
      final usuario = supabase.auth.currentUser;

      if (usuario == null) return;

      final respuesta = await supabase
          .from('perfiles')
          .select('nombre')
          .eq('id', usuario.id)
          .maybeSingle();

      if (!mounted) return;

      final nombreCompleto = respuesta?['nombre']?.toString().trim() ?? '';

      setState(() {
        nombreUsuario = nombreCompleto.isNotEmpty
            ? nombreCompleto.split(' ').first
            : 'Usuario';
      });
    } catch (e) {
      debugPrint('Error al cargar nombre: $e');
    }
  }

  final List<Map<String, dynamic>> devices = [
    {'name': 'Celulares', 'icon': Icons.smartphone_rounded},
    {'name': 'Computadoras', 'icon': Icons.laptop_mac_rounded},
    {'name': 'Tablets', 'icon': Icons.tablet_mac_rounded},
    {'name': 'Consolas', 'icon': Icons.sports_esports_rounded},
  ];

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTheme.primary,
      ),
    );
  }

  void openNewRequest() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NewRequestScreen()),
    );
  }

  void openRequests() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RequestsScreen()),
    );
  }

  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfileScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // ENCABEZADO
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 10),
                    child: Row(
                      children: [
                        Container(
                          width: 45,
                          height: 45,
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.home_repair_service_rounded,
                            color: Colors.white,
                            size: 25,
                          ),
                        ),
                        const SizedBox(width: 11),
                        const Text(
                          'FixGo',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primary,
                            letterSpacing: -0.8,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFE6EAF0)),
                          ),
                          child: IconButton(
                            onPressed: () =>
                                showMessage('No tienes notificaciones nuevas'),
                            icon: const Icon(
                              Icons.notifications_none_rounded,
                              color: AppTheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 9),
                        const CircleAvatar(
                          radius: 21,
                          backgroundColor: Color(0xFFDCE9F8),
                          child: Icon(
                            Icons.person_rounded,
                            color: AppTheme.primary,
                            size: 25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // BIENVENIDA
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 25, 22, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '¡Hola, $nombreUsuario! 👋',
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                            letterSpacing: -0.7,
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          '¿Qué dispositivo necesitas reparar hoy?',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 22),

                        // BUSCADOR
                        TextField(
                          onSubmitted: (value) {
                            showMessage('Buscando: $value');
                          },
                          decoration: InputDecoration(
                            hintText: 'Buscar un servicio...',
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: AppTheme.textSecondary,
                            ),
                            suffixIcon: const Icon(
                              Icons.tune_rounded,
                              color: AppTheme.primary,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // TARJETA PRINCIPAL
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF123D69), Color(0xFF2878E8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primary.withValues(alpha: 0.18),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'SERVICIO TÉCNICO',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          const SizedBox(height: 17),
                          const Text(
                            'Tu dispositivo,\nen buenas manos.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              height: 1.2,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            'Solicita una reparación de forma fácil y segura.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: openNewRequest,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppTheme.primary,
                              minimumSize: const Size(175, 46),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Solicitar servicio',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward_rounded, size: 18),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // CATEGORÍAS
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 29, 22, 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '¿Qué necesitas reparar?',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: openNewRequest,
                          child: const Text('Ver todos'),
                        ),
                      ],
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 112,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      scrollDirection: Axis.horizontal,
                      itemCount: devices.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedIndex = index;
                            });
                            showMessage(
                              '${devices[index]['name']} seleccionado',
                            );
                          },
                          child: _DeviceCard(
                            name: devices[index]['name'],
                            icon: devices[index]['icon'],
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // SERVICIOS DESTACADOS
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 30, 22, 14),
                    child: const Text(
                      '¿Por qué elegir FixGo?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Row(
                      children: const [
                        Expanded(
                          child: _FeatureCard(
                            icon: Icons.verified_user_rounded,
                            title: 'Confiable',
                            subtitle: 'Técnicos especializados',
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _FeatureCard(
                            icon: Icons.access_time_rounded,
                            title: 'Rápido',
                            subtitle: 'Agenda fácilmente',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ÚLTIMO SERVICIO
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 30, 22, 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tu actividad',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        TextButton(
                          onPressed: openRequests,
                          child: const Text('Ver historial'),
                        ),
                      ],
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 30),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: openRequests,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE9EDF3)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 49,
                              height: 49,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF2FC),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: const Icon(
                                Icons.laptop_mac_rounded,
                                color: AppTheme.primary,
                                size: 27,
                              ),
                            ),
                            const SizedBox(width: 13),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Reparación de computadora',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    'Consulta el estado de tu servicio',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: AppTheme.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      // NAVEGACIÓN INFERIOR
      bottomNavigationBar: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE9EDF3))),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NavItem(
                      icon: Icons.home_rounded,
                      label: 'Inicio',
                      active: true,
                      onTap: () {},
                    ),
                    _NavItem(
                      icon: Icons.build_rounded,
                      label: 'Servicios',
                      onTap: openNewRequest,
                    ),
                    _NavItem(
                      icon: Icons.receipt_long_rounded,
                      label: 'Solicitudes',
                      onTap: openRequests,
                    ),
                    _NavItem(
                      icon: Icons.person_outline_rounded,
                      label: 'Perfil',
                      onTap: openProfile,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// TARJETA DE DISPOSITIVO
class _DeviceCard extends StatelessWidget {
  final String name;
  final IconData icon;

  const _DeviceCard({required this.name, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 102,
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE6EAF0)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppTheme.primary, size: 30),
          const SizedBox(height: 9),
          Text(
            name,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// TARJETAS DE BENEFICIOS
class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE6EAF0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.secondary, size: 27),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

// NAVEGACIÓN INFERIOR
class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    this.active = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppTheme.secondary : AppTheme.textSecondary;

    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 75,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 23),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: active ? FontWeight.bold : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
