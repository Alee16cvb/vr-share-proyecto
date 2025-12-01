class Visor {
  final String id;
  final String modelo;
  final String estado;
  final List<String> software;
  final String firmwareStatus;

  Visor({
    required this.id,
    required this.modelo,
    required this.estado,
    required this.software,
    required this.firmwareStatus,
  });

  // Convertir de Firestore a Objeto
  factory Visor.fromMap(Map<String, dynamic> data, String documentId) {
    return Visor(
      id: documentId,
      modelo: data['modelo'] ?? '',
      estado: data['estado'] ?? 'Disponible',
      software: List<String>.from(data['software_instalado'] ?? []),
      firmwareStatus: data['firmware_status'] ?? 'Ok',
    );
  }

  // Convertir de Objeto a Firestore
  Map<String, dynamic> toMap() {
    return {
      'modelo': modelo,
      'estado': estado,
      'software_instalado': software,
      'firmware_status': firmwareStatus,
    };
  }
}