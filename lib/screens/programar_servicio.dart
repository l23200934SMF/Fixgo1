import 'package:flutter/material.dart';
import '../theme/tema_aplicacion.dart';
import 'confirmacion.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  DateTime selectedDate = DateTime.now();
  String selectedTime = '10:00 AM - 12:00 PM';

  // CONTROLADORES DE DIRECCIÓN
  final TextEditingController calleController = TextEditingController();
  final TextEditingController numeroController = TextEditingController();
  final TextEditingController coloniaController = TextEditingController();
  final TextEditingController ciudadController = TextEditingController();
  final TextEditingController cpController = TextEditingController();
  final TextEditingController referenceController = TextEditingController();

  final List<String> timeSlots = [
    '09:00 AM - 11:00 AM',
    '10:00 AM - 12:00 PM',
    '12:00 PM - 02:00 PM',
    '02:00 PM - 04:00 PM',
    '04:00 PM - 06:00 PM',
  ];

  @override
  void dispose() {
    calleController.dispose();
    numeroController.dispose();
    coloniaController.dispose();
    ciudadController.dispose();
    cpController.dispose();
    referenceController.dispose();
    super.dispose();
  }

  String get formattedDate {
    const months = [
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre'
    ];

    return '${selectedDate.day} de ${months[selectedDate.month - 1]} de ${selectedDate.year}';
  }

  Future<void> chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  // VALIDAR Y CONTINUAR
  void continuar() {
    if (calleController.text.trim().isEmpty ||
        numeroController.text.trim().isEmpty ||
        coloniaController.text.trim().isEmpty ||
        ciudadController.text.trim().isEmpty ||
        cpController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Completa todos los campos de dirección.'),
        ),
      );
      return;
    }

    if (!RegExp(r'^[0-9]{5}$').hasMatch(cpController.text.trim())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El código postal debe tener 5 dígitos.'),
        ),
      );
      return;
    }

    final datosAnteriores =
        ModalRoute.of(context)?.settings.arguments
            as Map<String, dynamic>?;

    if (datosAnteriores == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se encontraron los datos de la solicitud.'),
        ),
      );
      return;
    }

    final datosSolicitud = {
      ...datosAnteriores,
      'calle': calleController.text.trim(),
      'numero': numeroController.text.trim(),
      'colonia': coloniaController.text.trim(),
      'ciudad': ciudadController.text.trim(),
      'codigo_postal': cpController.text.trim(),
      'referencias': referenceController.text.trim(),
      'fecha': selectedDate.toIso8601String(),
      'fecha_formateada': formattedDate,
      'horario': selectedTime,
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        settings: RouteSettings(
          arguments: datosSolicitud,
        ),
        builder: (context) => const ConfirmationScreen(),
      ),
    );
  }

  // CAMPO REUTILIZABLE
  Widget campoDireccion({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLength: maxLength,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(
          icon,
          color: AppTheme.primary,
        ),
        counterText: '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text(
          'Ubicación y horario',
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
                    '¿Dónde y cuándo?',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Indícanos dónde podemos atenderte y elige el horario que más te convenga.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    'Dirección del servicio',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 12),

                  campoDireccion(
                    controller: calleController,
                    hint: 'Nombre de la calle',
                    icon: Icons.signpost_outlined,
                  ),

                  const SizedBox(height: 13),

                  campoDireccion(
                    controller: numeroController,
                    hint: 'Número exterior o interior',
                    icon: Icons.numbers_rounded,
                  ),

                  const SizedBox(height: 13),

                  campoDireccion(
                    controller: coloniaController,
                    hint: 'Colonia',
                    icon: Icons.location_city_outlined,
                  ),

                  const SizedBox(height: 13),

                  campoDireccion(
                    controller: ciudadController,
                    hint: 'Ciudad',
                    icon: Icons.location_on_outlined,
                  ),

                  const SizedBox(height: 13),

                  campoDireccion(
                    controller: cpController,
                    hint: 'Código postal (5 dígitos)',
                    icon: Icons.markunread_mailbox_outlined,
                    keyboardType: TextInputType.number,
                    maxLength: 5,
                  ),

                  const SizedBox(height: 13),

                  TextField(
                    controller: referenceController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Referencias adicionales (opcional)',
                      prefixIcon: Icon(
                        Icons.edit_location_alt_outlined,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF2FC),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.map_outlined,
                          color: AppTheme.primary,
                          size: 28,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Tu ubicación nos ayudará a organizar la visita del técnico.',
                            style: TextStyle(
                              color: AppTheme.primary,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  const Text(
                    'Selecciona una fecha',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 12),

                  GestureDetector(
                    onTap: chooseDate,
                    child: Container(
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_month_rounded,
                            color: AppTheme.secondary,
                            size: 27,
                          ),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Fecha seleccionada',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  formattedDate,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.edit_calendar_rounded,
                            color: AppTheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    'Elige un horario',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Selecciona el horario que prefieras.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: timeSlots.map((time) {
                      final isSelected = selectedTime == time;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedTime = time;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.primary
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.primary
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Text(
                            time,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : AppTheme.textPrimary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    height: 53,
                    child: ElevatedButton(
                      onPressed: continuar,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Continuar'),
                          SizedBox(width: 9),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 19,
                          ),
                        ],
                      ),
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