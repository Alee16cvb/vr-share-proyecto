import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/visor_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // HU-C1 & HU-E4: Leer visores en tiempo real
  Stream<List<Visor>> getVisores() {
    return _db.collection('visores').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Visor.fromMap(doc.data(), doc.id)).toList();
    });
  }

  // HU-C4: Ver historial de préstamos (Filtrado por usuario)
  Stream<QuerySnapshot> getHistorialUsuario(String usuarioId) {
    return _db.collection('reservas')
        .where('usuario_id', isEqualTo: usuarioId)
        .orderBy('fecha_inicio', descending: true)
        .snapshots();
  }

  // HU-C1: Reservar (RF1)
  Future<void> reservarVisor(String visorId, String usuarioId) async {
    await _db.collection('reservas').add({
      'visor_id': visorId,
      'usuario_id': usuarioId,
      'fecha_inicio': Timestamp.now(),
      'estado_reserva': 'Activa'
    });
    await _db.collection('visores').doc(visorId).update({'estado': 'Prestado'});
  }

  // HU-C3: Reportar Fallas (RF3)
  Future<void> crearTicket(String visorId, String descripcion) async {
    await _db.collection('tickets').add({
      'visor_id': visorId,
      'descripcion': descripcion,
      'fecha': Timestamp.now(),
      'estado': 'Pendiente',
      'evidencia': 'url_imagen_dummy' // Simulación de adjuntar evidencia
    });
    // Opcional: Cambiar estado del visor a Mantenimiento
    await _db.collection('visores').doc(visorId).update({'estado': 'Mantenimiento'});
  }

  // HU-E1: Registrar Apps (RF1, RF6)
  Future<void> instalarApp(String visorId, String nombreApp) async {
    await _db.collection('visores').doc(visorId).update({
      'software_instalado': FieldValue.arrayUnion([nombreApp])
    });
  }

  // HU-E2: Validar Limpieza y Devolución (RF2)
  Future<void> validarLimpiezaYDevolucion(String visorId) async {
    await _db.collection('visores').doc(visorId).update({
      'estado': 'Disponible', // Vuelve a estar listo
    });
  }

  // HU-E3: Bloquear por Firmware (RF4)
  Future<void> bloquearPorFirmware(String visorId) async {
    await _db.collection('visores').doc(visorId).update({
      'estado': 'Bloqueado',
      'firmware_status': 'Pendiente'
    });
  }

  // NUEVO: Función para Desbloquear (Valor Agregado para Admin)
  Future<void> desbloquearVisor(String visorId) async {
    await _db.collection('visores').doc(visorId).update({
      'estado': 'Disponible', // Lo regresa a la circulación
      'firmware_status': 'Ok' // Asumimos que ya se arregló
    });
  }
}