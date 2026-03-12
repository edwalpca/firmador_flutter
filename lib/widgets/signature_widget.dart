import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:signature/signature.dart';
import 'package:image/image.dart' as img;
import '../services/firma_service.dart';

class SignatureWidget extends StatefulWidget {
  const SignatureWidget({super.key});

  @override
  State<SignatureWidget> createState() => _SignatureWidgetState();
}

class _SignatureWidgetState extends State<SignatureWidget> {
  // Controller del paquete signature
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  bool _isLoading = false;
  String? _statusMessage;
  bool _isSuccess = false;

  @override
  void dispose() {
    _signatureController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────
  // Convierte Uint8List PNG a JPEG comprimido
  // y reduce calidad para minimizar el tamaño Base64
  // ─────────────────────────────────────────────
  Uint8List _comprimirImagen(Uint8List pngBytes, {int calidad = 70}) {
    final imagen = img.decodeImage(pngBytes);
    if (imagen == null) return pngBytes;
    final jpegBytes = img.encodeJpg(imagen, quality: calidad);
    return Uint8List.fromList(jpegBytes);
  }

  // Convierte bytes de imagen a cadena Base64
  String _convertirABase64(Uint8List imageBytes) {
    return base64Encode(imageBytes);
  }

  // ─────────────────────────────────────────────
  // Acción: Limpiar firma
  // ─────────────────────────────────────────────
  void _limpiarFirma() {
    _signatureController.clear();
    setState(() {
      _statusMessage = null;
    });
  }

  // ─────────────────────────────────────────────
  // Acción: Guardar y enviar firma
  // ─────────────────────────────────────────────
  Future<void> _guardarFirma() async {
    //Validar que el usuario haya firmado
    if (_signatureController.isEmpty) {
      setState(() {
        _statusMessage = '⚠️ Por favor, dibuja tu firma antes de guardar.';
        _isSuccess = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    try {
      // 1. Exportar firma como PNG (Uint8List)
      final Uint8List? pngBytes = await _signatureController.toPngBytes();
      if (pngBytes == null) throw Exception('No se pudo exportar la firma.');

      // 2. BONUS: Comprimir imagen antes de enviar
      final Uint8List imagenComprimida = _comprimirImagen(pngBytes);

      // 3. Convertir a Base64
      final String base64Firma = _convertirABase64(imagenComprimida);

      // 4. Enviar al endpoint Laravel
      final bool exito = await FirmaService.enviarFirma(base64Firma);

      setState(() {
        _isSuccess = exito;
        _statusMessage = exito
            ? '✅ Firma guardada exitosamente.'
            : '❌ Error al guardar la firma. Intenta nuevamente.';
      });
    } catch (e) {
      setState(() {
        _isSuccess = false;
        _statusMessage = '❌ Error inesperado: $e';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ─────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Título
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text(
            'Firma aquí',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
        ),

        // Área de firma
        Container(
          height: 220,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade400, width: 1.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Signature(
              controller: _signatureController,
              backgroundColor: Colors.white,
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Botones: Limpiar | Guardar
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isLoading ? null : _limpiarFirma,
                icon: const Icon(Icons.refresh),
                label: const Text('Limpiar'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _guardarFirma,
                icon: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_alt),
                label: Text(_isLoading ? 'Enviando...' : 'Guardar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),

        // Mensaje de estado (éxito / error / validación)
        if (_statusMessage != null) ...[
          const SizedBox(height: 12),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _isSuccess
                  ? Colors.green.shade50
                  : Colors.red.shade50,
              border: Border.all(
                color: _isSuccess ? Colors.green : Colors.red,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _statusMessage!,
              style: TextStyle(
                color: _isSuccess ? Colors.green.shade800 : Colors.red.shade800,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ],
    );
  }
}