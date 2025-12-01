import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/visor_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // HU-C1 & RF1: Obtener visores disponibles (tiempo real)
  Stream<List<Visor>> getVisores() {
    return _db.collection('visores').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Visor.fromMap(doc.data(), doc.id)).toList();
    });
  }

  // HU-C1: Crear Reserva
  Future<void> crearReserva(String visorId, String usuarioId, DateTime fecha) async {
    await _db.collection('reservas').add({
      'visor_id': visorId,
      'usuario_id': usuarioId,
      'fecha_inicio': Timestamp.fromDate(fecha),
      'checklist_limpieza_validado': false,
    });
    // Actualizar estado del visor a Prestado
    await _db.collection('visores').doc(visorId).update({'estado': 'Prestado'});
  }

  // HU-C3 & RF3: Crear Ticket de Falla
  Future<void> reportarFalla(String visorId, String descripcion) async {
    await _db.collection('tickets').add({
      'visor_id': visorId,
      'descripcion': descripcion,
      'fecha': Timestamp.now(),
      'estado': 'Abierto',
    });
  }

  // HU-E1: Asignar Software (Técnico)
  Future<void> agregarSoftware(String visorId, String nuevoSoftware) async {
    await _db.collection('visores').doc(visorId).update({
      'software_instalado': FieldValue.arrayUnion([nuevoSoftware])
    });
  }

  // HU-E3: Bloquear por Firmware
  Future<void> bloquearVisor(String visorId) async {
    await _db.collection('visores').doc(visorId).update({
      'estado': 'Bloqueado',
      'firmware_status': 'Pendiente'
    });
  }
  
  // HU-E2: Validar limpieza y finalizar préstamo
  Future<void> validarDevolucion(String visorId) async {
    // 1. Buscamos la reserva activa (esto es simplificado para el MVP)
    // En un sistema real buscaríamos la reserva específica por ID.
    
    // 2. Liberamos el visor
    await _db.collection('visores').doc(visorId).update({
      'estado': 'Disponible',
      'aula': 'Almacén Central' // Retorna al almacén
    });
  }
}