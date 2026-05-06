import 'package:flutter/material.dart';
import '../models/audit_log_model.dart';
import '../services/audit_service.dart';

class AuditController extends ChangeNotifier {
  final AuditService _service = AuditService();
  List<AuditLog> _logs = [];
  String? _filtroModulo;
  String? _filtroItemId;

  List<AuditLog> get logs => _logs;
  String? get filtroModulo => _filtroModulo;
  String? get filtroItemId => _filtroItemId;

  Stream<List<AuditLog>> obtenerHistorial() {
    return _service.obtenerHistorial(
      modulo: _filtroModulo,
      itemId: _filtroItemId,
    );
  }

  Future<void> registrarCreacion({
    required String modulo,
    required String itemId,
    required String itemNombre,
    required Map<String, dynamic> datos,
  }) async {
    await _service.registrarCambio(
      modulo: modulo,
      accion: 'CREATE',
      itemId: itemId,
      itemNombre: itemNombre,
      cambios: datos,
      detalles: 'Se creó nuevo registro: $itemNombre',
    );
  }

  Future<void> registrarActualizacion({
    required String modulo,
    required String itemId,
    required String itemNombre,
    required Map<String, dynamic> datosAnteriores,
    required Map<String, dynamic> datosNuevos,
  }) async {
    final cambios = <String, dynamic>{};
    datosNuevos.forEach((key, value) {
      if (datosAnteriores[key] != value) {
        cambios[key] = {
          'anterior': datosAnteriores[key],
          'nuevo': value,
        };
      }
    });

    if (cambios.isEmpty) return;

    await _service.registrarCambio(
      modulo: modulo,
      accion: 'UPDATE',
      itemId: itemId,
      itemNombre: itemNombre,
      cambios: cambios,
      detalles: 'Se actualizaron ${cambios.length} campo(s) en $itemNombre',
    );
  }

  Future<void> registrarEliminacion({
    required String modulo,
    required String itemId,
    required String itemNombre,
    required Map<String, dynamic> datos,
  }) async {
    await _service.registrarCambio(
      modulo: modulo,
      accion: 'DELETE',
      itemId: itemId,
      itemNombre: itemNombre,
      cambios: datos,
      detalles: 'Se eliminó el registro: $itemNombre',
    );
  }

  void setFiltroModulo(String? modulo) {
    _filtroModulo = modulo;
    notifyListeners();
  }

  void setFiltroItemId(String? itemId) {
    _filtroItemId = itemId;
    notifyListeners();
  }

  void limpiarFiltros() {
    _filtroModulo = null;
    _filtroItemId = null;
    notifyListeners();
  }

  Future<void> obtenerEstadisticas() async {
    _logs = await _service.obtenerEstadisticas();
    notifyListeners();
  }
}
