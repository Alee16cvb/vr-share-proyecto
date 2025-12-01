import 'package:flutter/material.dart';
import '../models/visor_model.dart';
import '../services/firestore_service.dart';

class EmpleadoScreen extends StatelessWidget {
  final String rol; // Recibimos el rol: 'Técnico', 'Gestor' o 'Admin'
  
  const EmpleadoScreen({super.key, required this.rol});

  @override
  Widget build(BuildContext context) {
    final FirestoreService _service = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: Text('Panel $rol'),
        backgroundColor: _getColorRol(),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Visor>>(
        stream: _service.getVisores(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          var visores = snapshot.data!;

          // VISTA EXCLUSIVA GESTOR (HU-E4)
          if (rol == 'Gestor') {
            return _buildDashboardGestor(visores);
          }

          // VISTA OPERATIVA (Técnico y Admin)
          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: visores.length,
            itemBuilder: (context, index) {
              final v = visores[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getEstadoColor(v.estado).withOpacity(0.2),
                    child: Icon(Icons.headset, color: _getEstadoColor(v.estado)),
                  ),
                  title: Text(v.modelo, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Estado: ${v.estado} | Aula: ${v.aula}"),
                  onTap: () {
                    // VALOR AGREGADO: Ver detalle completo al tocar
                    Navigator.push(context, MaterialPageRoute(builder: (_) => DetalleVisorScreen(visor: v)));
                  },
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // --- ACCIONES TÉCNICO ---
                      if (rol == 'Técnico') ...[
                        if (v.estado == 'Prestado')
                          IconButton(
                            icon: const Icon(Icons.cleaning_services, color: Colors.green),
                            tooltip: "Validar Limpieza (HU-E2)",
                            onPressed: () => _service.validarLimpiezaYDevolucion(v.id),
                          ),
                        IconButton(
                          icon: const Icon(Icons.add_to_queue, color: Colors.blue),
                          tooltip: "Instalar App (HU-E1)",
                          onPressed: () => _service.instalarApp(v.id, "App Educativa"),
                        ),
                      ],

                      // --- ACCIONES ADMIN (BLOQUEAR / DESBLOQUEAR) ---
                      if (rol == 'Admin') ...[
                        if (v.estado == 'Bloqueado')
                          // Botón Desbloquear (Valor Agregado)
                          IconButton(
                            icon: const Icon(Icons.lock_open, color: Colors.green),
                            tooltip: "Desbloquear Dispositivo",
                            onPressed: () {
                               _service.desbloquearVisor(v.id);
                               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Dispositivo Desbloqueado")));
                            },
                          )
                        else
                          // Botón Bloquear
                          IconButton(
                            icon: const Icon(Icons.block, color: Colors.red),
                            tooltip: "Bloquear por Seguridad (HU-E3)",
                            onPressed: () {
                              _service.bloquearPorFirmware(v.id);
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Dispositivo Bloqueado")));
                            },
                          ),
                      ],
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

  // Dashboard Visual para el Gestor
  Widget _buildDashboardGestor(List<Visor> visores) {
    int disp = visores.where((v) => v.estado == 'Disponible').length;
    int prest = visores.where((v) => v.estado == 'Prestado').length;
    int bloq = visores.where((v) => v.estado == 'Bloqueado').length;
    int mant = visores.where((v) => v.estado == 'Mantenimiento').length;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          const Text("Métricas de Uso (Tiempo Real)", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Row(
            children: [
              _statCard("Disponibles", disp, Colors.green),
              _statCard("En Uso", prest, Colors.orange),
            ],
          ),
          Row(
            children: [
              _statCard("Bloqueados", bloq, Colors.red),
              _statCard("Mantenimiento", mant, Colors.grey),
            ],
          ),
          const Divider(height: 40),
          const Text("Inventario por Aula:", style: TextStyle(fontWeight: FontWeight.bold)),
          Expanded(
            child: ListView(
              children: visores.map((v) => ListTile(
                leading: const Icon(Icons.place, size: 16),
                title: Text(v.aula),
                trailing: Text(v.modelo),
                dense: true,
              )).toList(),
            ),
          )
        ],
      ),
    );
  }

  Widget _statCard(String label, int count, Color color) {
    return Expanded(
      child: Card(
        elevation: 2,
        color: color.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Text(count.toString(), style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: color)),
              Text(label, style: TextStyle(color: color)),
            ],
          ),
        ),
      ),
    );
  }

  Color _getColorRol() {
    switch (rol) {
      case 'Gestor': return Colors.purple;
      case 'Técnico': return Colors.orange;
      case 'Admin': return Colors.redAccent;
      default: return Colors.blue;
    }
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'Disponible': return Colors.green;
      case 'Prestado': return Colors.orange;
      case 'Bloqueado': return Colors.red;
      default: return Colors.grey;
    }
  }
}

// PANTALLA DE DETALLE (VALOR AGREGADO EXTRA)
class DetalleVisorScreen extends StatelessWidget {
  final Visor visor;
  const DetalleVisorScreen({super.key, required this.visor});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Ficha: ${visor.modelo}")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Icon(Icons.headset_mic, size: 100, color: Colors.blueGrey[200])),
            const SizedBox(height: 20),
            _infoRow("ID Sistema:", visor.id),
            _infoRow("Estado Actual:", visor.estado),
            _infoRow("Firmware:", visor.firmwareStatus),
            _infoRow("Ubicación:", visor.aula),
            const Divider(),
            const Text("Software Instalado:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: visor.software.map((app) => Chip(
                label: Text(app),
                avatar: const Icon(Icons.apps, size: 16),
                backgroundColor: Colors.blue[50],
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}