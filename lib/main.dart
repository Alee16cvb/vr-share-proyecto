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
      title: 'VRShare Pro',
      theme: ThemeData(
        // Usamos solo la semilla de color, el resto lo dejamos automático
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
        // HE ELIMINADO EL 'cardTheme' PARA EVITAR EL ERROR.
        // Material 3 ya trae tarjetas bonitas por defecto.
      ),
      home: const LoginSelectorScreen(),
    );
  }
}

class LoginSelectorScreen extends StatelessWidget {
  const LoginSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // Logo y Título
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.indigo.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))
                    ]
                  ),
                  child: const Icon(Icons.view_in_ar, size: 60, color: Colors.indigo),
                ),
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text("VRShare", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.indigo)),
              ),
              const Center(
                child: Text("Sistema de Gestión Universitaria", style: TextStyle(color: Colors.grey)),
              ),
              const SizedBox(height: 40),
              const Text("Seleccione su Perfil:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              
              // Grilla de Botones (Los 4 Roles)
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2, // 2 columnas
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  children: [
                    // Botón 1: Estudiante
                    _buildLoginCard(context, "Estudiante", Icons.school, Colors.blue, 
                      () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ClienteScreen()))),
                    
                    // Botón 2: Técnico
                    _buildLoginCard(context, "Técnico", Icons.build, Colors.orange, 
                      () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EmpleadoScreen(rol: 'Técnico')))),
                    
                    // Botón 3: Gestor
                    _buildLoginCard(context, "Gestor", Icons.analytics, Colors.purple, 
                      () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EmpleadoScreen(rol: 'Gestor')))),
                    
                    // Botón 4: Admin
                    _buildLoginCard(context, "Admin", Icons.security, Colors.redAccent, 
                      () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EmpleadoScreen(rol: 'Admin')))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget auxiliar para crear las tarjetas
  Widget _buildLoginCard(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Card(
        color: Colors.white,
        surfaceTintColor: color.withOpacity(0.1),
        elevation: 4, // Ponemos la elevación aquí directamente, es más seguro
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1), 
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: color),
            ),
            const SizedBox(height: 15),
            Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}