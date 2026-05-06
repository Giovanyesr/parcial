import 'package:flutter/material.dart';
import '../models/credix_model.dart';
import '../services/firebase_service.dart';

class CredixController extends ChangeNotifier {
  final FirebaseService _service = FirebaseService();
  List<Credix> _items = [];
  final bool _isLoading = false;

  List<Credix> get items => _items;
  bool get isLoading => _isLoading;

  void loadItems() {
    _service.credixRef.snapshots().listen((snapshot) {
      _items = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return Credix.fromMap(data);
      }).toList();
      notifyListeners();
    });
  }

  Future<String?> create(Credix item) async {
    try {
      final id = await _service.create('credix', item.toMap());
      return id;
    } catch (e) {
      debugPrint('Error creating Credix: $e');
      return null;
    }
  }

  Future<bool> update(Credix item) async {
    try {
      await _service.update('credix', item.id, item.toMap());
      return true;
    } catch (e) {
      debugPrint('Error updating Credix: $e');
      return false;
    }
  }

  Future<bool> delete(String id) async {
    try {
      await _service.delete('credix', id);
      return true;
    } catch (e) {
      debugPrint('Error deleting Credix: $e');
      return false;
    }
  }

  double calcularPagoMensual(double capital, double tasaInteres, int cuotas) {
    if (cuotas <= 0) return 0;
    double tasaMensual = tasaInteres / 100 / 12;
    if (tasaMensual == 0) return capital / cuotas;
    double factor = (1 + tasaMensual);
    double factorCuotas = 1.0;
    for (int i = 0; i < cuotas; i++) {
      factorCuotas *= factor;
    }
    return capital * tasaMensual * factorCuotas / (factorCuotas - 1);
  }
}
