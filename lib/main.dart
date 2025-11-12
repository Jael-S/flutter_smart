import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Cargamos el .env
  await dotenv.load(fileName: ".env");

  // Imprimimos en la consola el valor leído
  // ignore: avoid_print
  print("✅ BASE_URL leída desde .env: ${dotenv.env['BASE_URL']}");

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseUrl = dotenv.env['BASE_URL'];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text('Prueba .env')),
        body: Center(
          child: Text(
            baseUrl == null
                ? '❌ BASE_URL no se cargó'
                : '✅ BASE_URL:\n$baseUrl',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }
}
