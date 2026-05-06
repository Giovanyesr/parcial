import 'package:flutter/material.dart';
import '../models/eco_fresh_model.dart';
import '../services/firebase_service.dart';

class EcoFreshController extends ChangeNotifier {
  final FirebaseService _service = FirebaseService();
  List<EcoFresh> _items = [];
  final bool _isLoading = false;

  List<EcoFresh> get items => _items;
  bool get isLoading => _isLoading;

  void loadItems() {
    _service.ecoFreshRef.snapshots().listen((snapshot) {
      _items = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return EcoFresh.fromMap(data);
      }).toList();
      notifyListeners();
    });
  }

  Future<String?> create(EcoFresh item) async {
    try {
      final id = await _service.create('eco_fresh', item.toMap());
      return id;
    } catch (e) {
      debugPrint('Error creating EcoFresh: $e');
      return null;
    }
  }

  Future<bool> update(EcoFresh item) async {
    try {
      await _service.update('eco_fresh', item.id, item.toMap());
      return true;
    } catch (e) {
      debugPrint('Error updating EcoFresh: $e');
      return false;
    }
  }

  Future<bool> delete(String id) async {
    try {
      await _service.delete('eco_fresh', id);
      return true;
    } catch (e) {
      debugPrint('Error deleting EcoFresh: $e');
      return false;
    }
  }
}
