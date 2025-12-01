import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/cliente_screen.dart';
import 'screens/empleado_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VRShare - Alexander Hilario',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('VRShare - Menú Principal')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.view_in_ar, size: 100, color: Colors.deepPurple),
            const SizedBox(height: 20),
            const Text("Bienvenido Alexander", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            SizedBox(
              width: 250,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.person),
                label: const Text("Soy Cliente (Estudiante)"),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(15)),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ClienteScreen())),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 250,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.admin_panel_settings),
                label: const Text("Soy Empleado/Admin"),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(15), backgroundColor: Colors.blueGrey, foregroundColor: Colors.white),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EmpleadoScreen())),
              ),
            ),
          ],
        ),
      ),
    );
  }
}