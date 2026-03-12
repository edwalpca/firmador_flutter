# Flutter Signature Capture Widget

![License](https://img.shields.io/badge/license-MIT-green)
![Flutter](https://img.shields.io/badge/flutter-3.x-blue)
![Platform](https://img.shields.io/badge/platform-iOS%20%7C%20Android-lightgrey)

Widget en **Flutter** para capturar la firma de un usuario en dispositivos móviles, convertirla a **Base64** y enviarla a un **endpoint API en Laravel** mediante una solicitud **HTTP POST**.

Este componente está diseñado para integrarse fácilmente en aplicaciones móviles que requieren **firma digital simple**, como confirmaciones, contratos, entregas o validaciones de usuario.

---

# Preview

<p align="center">
  <img src="assets/images/signature_example.jpeg" width="350"/>
</p>

Captura del widget de firma funcionando en dispositivo móvil.

---

# Características

* Área táctil para dibujar la firma con el dedo.
* Botón para **limpiar la firma**.
* Botón para **guardar y enviar la firma**.
* Conversión automática de la firma a **Base64**.
* Envío al backend mediante **POST request**.
* Indicador de carga durante el envío.
* Validación para evitar enviar firmas vacías.
* Optimizado para **dispositivos móviles**.

---

# Requisitos

* Flutter **3.x o superior**
* Dart **2.17+**
* Conexión a una API REST

---

# Dependencias

Agregar las siguientes dependencias en el archivo **pubspec.yaml**:

```yaml
dependencies:
  flutter:
    sdk: flutter

  signature: ^5.4.0
  http: ^1.1.0
```

Luego ejecutar:

```bash
flutter pub get
```

---

# Estructura recomendada del proyecto

```
lib/
 ├── widgets/
 │    └── signature_widget.dart
 │
 ├── services/
 │    └── signature_service.dart
 │
 └── screens/
      └── signature_screen.dart

assets/
 └── images/
      └── signature_example.png
```

---

# Endpoint API

El widget enviará la firma al siguiente endpoint:

```
POST https://api.dominio.com/captura
```

### Body JSON

```json
{
  "firma": "BASE64_ENCODED_IMAGE"
}
```

---

# Uso del Widget

Ejemplo simple de cómo integrar el widget dentro de una pantalla:

```dart
import 'package:flutter/material.dart';
import '../widgets/signature_widget.dart';

class SignatureScreen extends StatelessWidget {
  const SignatureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Captura de Firma"),
      ),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: SignatureWidget(),
      ),
    );
  }
}
```

---

# Flujo de funcionamiento

1. El usuario dibuja su firma en el área táctil.
2. La firma se convierte en una **imagen PNG**.
3. La imagen se transforma a **Base64**.
4. Se realiza una petición **HTTP POST** al backend.
5. El servidor Laravel almacena la firma.

---

# Conversión de Firma a Base64

Ejemplo de función utilizada para convertir la firma:

```dart
Future<String?> exportSignatureBase64() async {
  final image = await controller.toPngBytes();
  if (image == null) return null;

  return base64Encode(image);
}
```

---

# Envío al Backend

Ejemplo de función para enviar la firma a la API:

```dart
Future<bool> enviarFirma(String base64) async {
  final response = await http.post(
    Uri.parse("https://api.alba.com/captura"),
    headers: {
      "Content-Type": "application/json"
    },
    body: jsonEncode({
      "firma": base64
    }),
  );

  return response.statusCode == 200;
}
```

---

# Validación de firma

Antes de enviar la firma se recomienda validar que el usuario haya dibujado algo:

```dart
if (controller.isEmpty) {
  // Mostrar mensaje de error
}
```

---

# Mejores prácticas

* Limitar el tamaño de la imagen antes de enviarla.
* Implementar **timeout en la petición HTTP**.
* Manejar correctamente errores del servidor.
* Mostrar feedback visual al usuario (loading / éxito / error).

---

# Posibles mejoras

* Compresión de imagen antes del envío.
* Firma con soporte para stylus.
* Guardado local offline.
* Reintento automático si falla la conexión.
* Vista previa de la firma antes de enviar.

---

# Licencia

Este proyecto está distribuido bajo la **Licencia MIT**.

Puedes usar, modificar y distribuir el código libremente manteniendo el aviso de copyright.

Ver el archivo `LICENSE` para más detalles.
