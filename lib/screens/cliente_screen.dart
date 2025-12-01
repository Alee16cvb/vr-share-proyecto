import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/visor_model.dart';
import '../services/firestore_service.dart';

class ClienteScreen extends StatefulWidget {
  const ClienteScreen({super.key});
  @override
  State<ClienteScreen> createState() => _ClienteScreenState();
}

class _ClienteScreenState extends State<ClienteScreen> {
  final FirestoreService _service = FirestoreService();
  int _selectedIndex = 0; // 0 = Catálogo, 1 = Historial

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_selectedIndex == 0 ? "Catálogo VR (HU-C1)" : "Mis Préstamos (HU-C4)")),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.earbuds_sharp), label: "Reservar"),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: "Historial"),
        ],
      ),
      body: _selectedIndex == 0 ? _buildCatalogo() : _buildHistorial(),
    );
  }

  // VISTA 1: Catálogo y Acciones (HU-C1, C2, C3)
  Widget _buildCatalogo() {
    return StreamBuilder<List<Visor>>(
      stream: _service.getVisores(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        var visores = snapshot.data!;
        
        return ListView.builder(
          itemCount: visores.length,
          itemBuilder: (context, index) {
            final v = visores[index];
            return Card(
              margin: const EdgeInsets.all(8),
              child: ListTile(
                leading: Icon(Icons.headset, size: 40, 
                  color: v.estado == 'Disponible' ? Colors.green : Colors.red),
                title: Text(v.modelo),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Apps: ${v.software.join(', ')}"), // Ver Licencias (HU-C1)
                    Text("Estado: ${v.estado} | Aula: ${v.aula}"),
                  ],
                ),
                trailing: PopupMenuButton(
                  onSelected: (opcion) {
                    if (opcion == 'reservar') {
                      // HU-C1: Reservar
                      if (v.estado == 'Disponible') {
                        _service.reservarVisor(v.id, 'alumno_alex');
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Reserva Exitosa")));
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No disponible")));
                      }
                    } else if (opcion == 'instrucciones') {
                      // HU-C2: Instrucciones y Checklist
                      _mostrarInstrucciones(context);
                    } else if (opcion == 'falla') {
                      // HU-C3: Reportar Falla
                      _service.crearTicket(v.id, "Falla reportada por alumno");
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Ticket Creado (Evidencia adjunta)")));
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'reservar', child: Text("Reservar (HU-C1)")),
                    const PopupMenuItem(value: 'instrucciones', child: Text("Ver Guía (HU-C2)")),
                    const PopupMenuItem(value: 'falla', child: Text("Reportar Falla (HU-C3)")),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // VISTA 2: Historial (HU-C4)
  Widget _buildHistorial() {
    return StreamBuilder<QuerySnapshot>(
      stream: _service.getHistorialUsuario('alumno_alex'),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        if (snapshot.data!.docs.isEmpty) return const Center(child: Text("Sin historial"));

        return ListView(
          children: snapshot.data!.docs.map((doc) {
            return ListTile(
              leading: const Icon(Icons.history_edu),
              title: const Text("Préstamo VR"),
              subtitle: Text("Fecha: ${doc['fecha_inicio'].toDate().toString().substring(0,16)}"),
            );
          }).toList(),
        );
      },
    );
  }

  void _mostrarInstrucciones(BuildContext context) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text("Guía de Uso (HU-C2)"),
      content: const Text("1. Limpiar lentes.\n2. Ajustar correas.\n3. Encender.\n\nCHECKLIST LIMPIEZA:\n- Lentes sin manchas.\n- Mandos secos."),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Entendido"))],
    ));
  }
}