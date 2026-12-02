import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  // Obtener el cliente de Supabase
  final SupabaseClient _supabase = Supabase.instance.client;

  // Consultar los dispositivos registrados
  Future<List<Map<String, dynamic>>> obtenerDispositivos() async {
    try {
      final respuesta = await _supabase
          .from('dispositivos')
          .select();

      return respuesta;
    } catch (e) {
      print('Error al consultar dispositivos: $e');
      rethrow;
    }
  }
}