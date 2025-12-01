class Visor {
  final String id;
  final String modelo;
  final String estado; // Disponible, Prestado, Mantenimiento, Bloqueado
  final List<String> software;
  final String firmwareStatus; // Ok, Pendiente
  final String aula; // REQUISITO HU-E4

  Visor({
    required this.id,
    required this.modelo,
    required this.estado,
    required this.software,
    required this.firmwareStatus,
    required this.aula,
  });

  factory Visor.fromMap(Map<String, dynamic> data, String documentId) {
    return Visor(
      id: documentId,
      modelo: data['modelo'] ?? 'Modelo Genérico',
      estado: data['estado'] ?? 'Disponible',
      software: List<String>.from(data['software_instalado'] ?? []),
      firmwareStatus: data['firmware_status'] ?? 'Ok',
      aula: data['aula'] ?? 'General',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'modelo': modelo,
      'estado': estado,
      'software_instalado': software,
      'firmware_status': firmwareStatus,
      'aula': aula,
    };
  }
}