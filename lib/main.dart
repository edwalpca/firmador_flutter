import 'package:flutter/material.dart';
import 'screens/firma_screen.dart';

void main() => runApp(const FirmaApp());

class FirmaApp extends StatelessWidget {
  const FirmaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firma Digital',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const FirmaScreen(),
    );
  }
}











// ## 📂 Estructura de archivos
// ```
// lib/
// ├── main.dart
// ├── screens/
// │   └── firma_screen.dart
// ├── services/
// │   └── firma_service.dart
// └── widgets/
//     └── signature_widget.dart