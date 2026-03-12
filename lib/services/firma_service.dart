import 'dart:convert';
import 'package:http/http.dart' as http;

class FirmaService {
  static const String _endpoint = 'https://api.dominio.com/captura';

  /// Envía la firma codificada en Base64 al endpoint Laravel.
  /// Retorna [true] si la API responde con 2xx, [false] en caso contrario.
  static Future<bool> enviarFirma(String base64Firma) async {
    try {
      final Uri url = Uri.parse(_endpoint);

      final http.Response response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              // Si tu API requiere token Bearer, descomenta:
              // 'Authorization': 'Bearer TU_TOKEN_AQUI',
            },
            body: jsonEncode({'firma': base64Firma}),
          )
          .timeout(const Duration(seconds: 30));

      // Considera exitoso cualquier status 2xx
      return response.statusCode >= 200 && response.statusCode < 300;
    } on Exception catch (e) {
      // Loguear en producción con un servicio como Sentry
      print('Error al enviar firma: $e');
      return false;
    }
  }
}