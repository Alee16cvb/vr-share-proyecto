import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Necesario para el historial
import '../models/visor_model.dart';
import '../services/firestore_service.dart';
import 'package:intl/intl.dart'; // Asegúrate de tener intl en pubspec.yaml, si no, borra el formato de fecha

class ClienteScreen extends StatelessWidget {
  const ClienteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FirestoreService _service = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Cliente'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: "Mis Préstamos (HU-C4)",
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const HistorialScreen()));
            },
          )
        ],
      ),
      body: StreamBuilder<List<Visor>>(
        stream: _service.getVisores(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          var visores = snapshot.data!;

          return ListView.builder(
            itemCount: visores.length,
            itemBuilder: (context, index) {
              final visor = visores[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: Icon(Icons.headset, 
                    color: visor.estado == 'Disponible' ? Colors.green : Colors.red, size: 40),
                  title: Text(visor.modelo),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Apps: ${visor.software.join(', ')}"),
                      Text("Estado: ${visor.estado}", style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  trailing: PopupMenuButton(
                    onSelected: (value) {
                      if (value == 'reservar') {
                        if (visor.estado == 'Disponible') {
                          _service.crearReserva(visor.id, 'alumno_alex', DateTime.now());
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('¡Reservado! (HU-C1)')));
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No disponible')));
                        }
                      } else if (value == 'reportar') {
                        _service.reportarFalla(visor.id, "Falla reportada por usuario");
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ticket Creado (HU-C3)')));
                      } else if (value == 'checklist') {
                         showDialog(context: context, builder: (_) => AlertDialog(
                           title: const Text("Instrucciones & Limpieza (HU-C2)"),
                           content: const Text("CHECKLIST LIMPIEZA:\n1. Lentes con microfibra.\n2. Mandos desinfectados.\n3. Correa seca."),
                           actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Entendido"))],
                         ));
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'reservar', child: Text("Reservar")),
                      const PopupMenuItem(value: 'checklist', child: Text("Ver Instrucciones")),
                      const PopupMenuItem(value: 'reportar', child: Text("Reportar Falla")),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// Nueva Pantalla interna para HU-C4
class HistorialScreen extends StatelessWidget {
  const HistorialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Historial de Préstamos (HU-C4)")),
      body: StreamBuilder<QuerySnapshot>(
        // Filtramos solo las reservas de este usuario
        stream: FirebaseFirestore.instance.collection('reservas')
            .where('usuario_id', isEqualTo: 'alumno_alex') 
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          return ListView(
            children: snapshot.data!.docs.map((doc) {
              return ListTile(
                leading: const Icon(Icons.history_edu),
                title: const Text("Reserva de Visor"),
                subtitle: Text("Fecha: ${DateFormat('dd/MM/yyyy HH:mm').format(doc['fecha_inicio'].toDate())}"),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}