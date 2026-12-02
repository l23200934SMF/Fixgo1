import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/tema_aplicacion.dart';
import 'programar_servicio.dart';

class NewRequestScreen extends StatefulWidget {
  const NewRequestScreen({super.key});

  @override
  State<NewRequestScreen> createState() => _NewRequestScreenState();
}

class _NewRequestScreenState extends State<NewRequestScreen> {
  final supabase = Supabase.instance.client;

  final descriptionController = TextEditingController();
  final modelController = TextEditingController();

  List<Map<String, dynamic>> devices = [];
  List<Map<String, dynamic>> categories = [];

  int? selectedDeviceId;
  int? selectedCategoryId;

  bool isLoading = true;

  final Map<String, IconData> deviceIcons = {
    'Celular': Icons.smartphone_rounded,
    'Computadora': Icons.computer_rounded,
    'Laptop': Icons.laptop_mac_rounded,
    'Tablet': Icons.tablet_rounded,
    'Consola': Icons.sports_esports_rounded,
    'Smartwatch': Icons.watch_rounded,
    'Impresora': Icons.print_rounded,
    'Monitor': Icons.monitor_rounded,
    'Teclado': Icons.keyboard_rounded,
    'Mouse': Icons.mouse_rounded,
  };

  @override
  void initState() {
    super.initState();
    cargarCatalogos();
  }

  // CONSULTAR DISPOSITIVOS Y CATEGORÍAS
  Future<void> cargarCatalogos() async {
    try {
      final dispositivosRespuesta = await supabase
          .from('dispositivos')
          .select('id, nombre, descripcion')
          .eq('activo', true)
          .order('id');

      final categoriasRespuesta = await supabase
          .from('categorias_problemas')
          .select('id, nombre, descripcion')
          .eq('activo', true)
          .order('id');

      if (!mounted) return;

      setState(() {
        devices = List<Map<String, dynamic>>.from(
          dispositivosRespuesta,
        );

        categories = List<Map<String, dynamic>>.from(
          categoriasRespuesta,
        );

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage('Error al cargar los datos: $e');
    }
  }

  // MENSAJES
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTheme.primary,
      ),
    );
  }

  // CONTINUAR CON LA SOLICITUD
  void continuar() {
    if (selectedDeviceId == null) {
      showMessage('Selecciona un dispositivo.');
      return;
    }

    if (modelController.text.trim().isEmpty) {
      showMessage('Escribe el modelo de tu dispositivo.');
      return;
    }

    if (selectedCategoryId == null) {
      showMessage('Selecciona el tipo de problema.');
      return;
    }

    if (descriptionController.text.trim().isEmpty) {
      showMessage('Describe el problema de tu dispositivo.');
      return;
    }

    final dispositivoSeleccionado = devices.firstWhere(
      (device) => device['id'] == selectedDeviceId,
    );

    final categoriaSeleccionada = categories.firstWhere(
      (category) => category['id'] == selectedCategoryId,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        settings: RouteSettings(
          arguments: {
            'dispositivo_id': selectedDeviceId,
            'dispositivo_nombre': dispositivoSeleccionado['nombre'],
            'modelo_dispositivo': modelController.text.trim(),
            'categoria_id': selectedCategoryId,
            'categoria_nombre': categoriaSeleccionada['nombre'],
            'descripcion': descriptionController.text.trim(),
          },
        ),
        builder: (context) => const ScheduleScreen(),
      ),
    );
  }

  @override
  void dispose() {
    descriptionController.dispose();
    modelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Nueva solicitud',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : devices.isEmpty || categories.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(25),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.cloud_off_rounded,
                            size: 45,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(height: 15),
                          const Text(
                            'No se pudieron cargar los catálogos.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 15),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                isLoading = true;
                              });
                              cargarCatalogos();
                            },
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '¿Qué dispositivo necesitas reparar?',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Selecciona el tipo de equipo para comenzar.',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 14,
                          ),
                        ),

                        const SizedBox(height: 25),

                        // DISPOSITIVOS DE SUPABASE
                        GridView.builder(
                          shrinkWrap: true,
                          physics:
                              const NeverScrollableScrollPhysics(),
                          itemCount: devices.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            childAspectRatio: 1.35,
                          ),
                          itemBuilder: (context, index) {
                            final device = devices[index];

                            final deviceId = device['id'] as int;
                            final deviceName =
                                device['nombre'] as String;

                            final isSelected =
                                selectedDeviceId == deviceId;

                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedDeviceId = deviceId;
                                });
                              },
                              child: AnimatedContainer(
                                duration:
                                    const Duration(milliseconds: 200),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppTheme.primary
                                      : Colors.white,
                                  borderRadius:
                                      BorderRadius.circular(18),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppTheme.primary
                                        : const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      deviceIcons[deviceName] ??
                                          Icons.devices_rounded,
                                      size: 32,
                                      color: isSelected
                                          ? Colors.white
                                          : AppTheme.primary,
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      deviceName,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: isSelected
                                            ? Colors.white
                                            : AppTheme.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 30),

                        // MODELO DEL DISPOSITIVO
                        const Text(
                          '¿Cuál es el modelo de tu dispositivo?',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Escribe la marca y el modelo de tu equipo.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),

                        const SizedBox(height: 12),

                        TextField(
                          controller: modelController,
                          decoration: InputDecoration(
                            hintText: 'Ej. iPhone 13, Dell Inspiron 15...',
                            prefixIcon: const Icon(
                              Icons.devices_other_rounded,
                              color: AppTheme.primary,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(14),
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),

                        // CATEGORÍAS
                        const Text(
                          '¿Qué problema presenta?',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),

                        const SizedBox(height: 12),

                        DropdownButtonFormField<int>(
                          initialValue: selectedCategoryId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            hintText: 'Selecciona una categoría',
                            prefixIcon: const Icon(
                              Icons.build_circle_outlined,
                              color: AppTheme.primary,
                            ),
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(14),
                            ),
                          ),
                          items: categories.map((category) {
                            return DropdownMenuItem<int>(
                              value: category['id'] as int,
                              child: Text(category['nombre']),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedCategoryId = value;
                            });
                          },
                        ),

                        const SizedBox(height: 25),

                        // DESCRIPCIÓN
                        const Text(
                          'Describe el problema',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),

                        const SizedBox(height: 12),

                        TextField(
                          controller: descriptionController,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText:
                                'Ej. Mi celular no enciende...',
                            alignLabelWithHint: true,
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(14),
                            ),
                          ),
                        ),

                        const SizedBox(height: 25),

                        // FOTOGRAFÍA (PENDIENTE)
                        const Text(
                          'Agrega una fotografía',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 25,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFD5DFEA),
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.cloud_upload_outlined,
                                size: 38,
                                color: AppTheme.secondary,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Subir fotografía',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Agrega imágenes de tu dispositivo',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        // CONTINUAR
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: continuar,
                            child: const Text('Continuar'),
                          ),
                        ),

                        const SizedBox(height: 15),
                      ],
                    ),
                  ),
      ),
    );
  }
}