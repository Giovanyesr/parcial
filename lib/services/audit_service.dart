import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/audit_log_model.dart';

class AuditService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get auditLogsRef => _db.collection('audit_logs');

  Future<String> registrarCambio({
    required String modulo,
    required String accion,
    required String itemId,
    required String itemNombre,
    required Map<String, dynamic> cambios,
    required String detalles,
  }) async {
    try {
      final log = AuditLog(
        id: '',
        modulo: modulo,
        accion: accion,
        itemId: itemId,
        itemNombre: itemNombre,
        timestamp: DateTime.now(),
        cambios: cambios,
        detalles: detalles,
      );

      final docRef = await auditLogsRef.add(log.toMap());
      await docRef.update({'id': docRef.id});
      return docRef.id;
    } catch (e) {
      print('Error registrando auditoría: $e');
      rethrow;
    }
  }

  Stream<List<AuditLog>> obtenerHistorial({String? modulo, String? itemId}) {
    Query query = auditLogsRef.orderBy('timestamp', descending: true);

    if (modulo != null) {
      query = query.where('modulo', isEqualTo: modulo);
    }

    if (itemId != null) {
      query = query.where('itemId', isEqualTo: itemId);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return AuditLog.fromMap(data);
      }).toList();
    });
  }

  Future<void> limpiarAuditoria(String itemId) async {
    try {
      final docs = await auditLogsRef.where('itemId', isEqualTo: itemId).get();
      for (var doc in docs.docs) {
        await doc.reference.delete();
      }
    } catch (e) {
      print('Error limpiando auditoría: $e');
    }
  }

  Future<List<AuditLog>> obtenerEstadisticas() async {
    try {
      final snapshot = await auditLogsRef
          .orderBy('timestamp', descending: true)
          .limit(100)
          .get();
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return AuditLog.fromMap(data);
      }).toList();
    } catch (e) {
      print('Error obteniendo estadísticas: $e');
      return [];
    }
  }
}
