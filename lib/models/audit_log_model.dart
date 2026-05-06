class AuditLog {
  final String id;
  final String modulo; // digi_zone, eco_fresh, credix
  final String accion; // CREATE, UPDATE, DELETE
  final String itemId;
  final String itemNombre;
  final DateTime timestamp;
  final Map<String, dynamic> cambios; // Detalles de qué cambió
  final String detalles; // Descripción legible del cambio

  AuditLog({
    required this.id,
    required this.modulo,
    required this.accion,
    required this.itemId,
    required this.itemNombre,
    required this.timestamp,
    required this.cambios,
    required this.detalles,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'modulo': modulo,
      'accion': accion,
      'itemId': itemId,
      'itemNombre': itemNombre,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'cambios': cambios,
      'detalles': detalles,
    };
  }

  factory AuditLog.fromMap(Map<dynamic, dynamic> map) {
    return AuditLog(
      id: map['id'] ?? '',
      modulo: map['modulo'] ?? '',
      accion: map['accion'] ?? '',
      itemId: map['itemId'] ?? '',
      itemNombre: map['itemNombre'] ?? '',
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] ?? 0),
      cambios: Map<String, dynamic>.from(map['cambios'] ?? {}),
      detalles: map['detalles'] ?? '',
    );
  }

  String get accionColor {
    switch (accion) {
      case 'CREATE':
        return 'Creación';
      case 'UPDATE':
        return 'Actualización';
      case 'DELETE':
        return 'Eliminación';
      default:
        return accion;
    }
  }
}
