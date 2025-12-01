import 'package:flutter/material.dart';
import '../models/visor_model.dart';
import '../services/firestore_service.dart';

class EmpleadoScreen extends StatelessWidget {
  const EmpleadoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FirestoreService _service = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text('Panel Técnico (RF5)'), backgroundColor: Colors.blueGrey),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text("Gestión: Validación y Firmware", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: StreamBuilder<List<Visor>>(
              stream: _service.getVisores(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                var visores = snapshot.data!;
            
                return ListView.builder(
                  itemCount: visores.length,
                  itemBuilder: (context, index) {
                    final visor = visores[index];
                    return Card(
                      color: Colors.grey[100],
                      child: ListTile(
                        title: Text(visor.modelo),
                        subtitle: Text("Estado: ${visor.estado}\nFirmware: ${visor.firmwareStatus}"),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // HU-E2: Botón para Validar Limpieza (Solo si está Prestado)
                            if (visor.estado == 'Prestado')
                              IconButton(
                                icon: const Icon(Icons.cleaning_services, color: Colors.green),
                                tooltip: "Validar Limpieza (HU-E2)",
                                onPressed: () {
                                  showDialog(context: context, builder: (_) => AlertDialog(
                                    title: const Text("Validar Devolución"),
                                    content: const Text("¿El visor cumple con el checklist de limpieza y está listo para entregarse?"),
                                    actions: [
                                      TextButton(onPressed: () {
                                        _service.validarDevolucion(visor.id);
                                        Navigator.pop(context);
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Limpieza Validada. Visor Disponible.')));
                                      }, child: const Text("APROBAR"))
                                    ],
                                  ));
                                },
                              ),
                            
                            // HU-E1: Botón Agregar App
                            IconButton(
                              icon: const Icon(Icons.add_to_queue, color: Colors.blue),
                              onPressed: () {
                                _service.agregarSoftware(visor.id, "Nueva App");
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Licencia Asignada (HU-E1)')));
                              },
                            ),
                            
                            // HU-E3: Botón Bloquear
                            IconButton(
                              icon: const Icon(Icons.block, color: Colors.red),
                              onPressed: () {
                                _service.bloquearVisor(visor.id);
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bloqueado por Firmware (HU-E3)')));
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}