import 'package:flutter/material.dart';
import '../models/digi_zone_model.dart';
import '../services/firebase_service.dart';

class DigiZoneController extends ChangeNotifier {
  final FirebaseService _service = FirebaseService();
  List<DigiZone> _items = [];
  final bool _isLoading = false;

  List<DigiZone> get items => _items;
  bool get isLoading => _isLoading;

  void loadItems() {
    _service.digiZoneRef.snapshots().listen((snapshot) {
      _items = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return DigiZone.fromMap(data);
      }).toList();
      notifyListeners();
    });
  }

  Future<String?> create(DigiZone item) async {
    try {
      final id = await _service.create('digi_zone', item.toMap());
      return id;
    } catch (e) {
      debugPrint('Error creating DigiZone: $e');
      return null;
    }
  }

  Future<bool> update(DigiZone item) async {
    try {
      await _service.update('digi_zone', item.id, item.toMap());
      return true;
    } catch (e) {
      debugPrint('Error updating DigiZone: $e');
      return false;
    }
  }

  Future<bool> delete(String id) async {
    try {
      await _service.delete('digi_zone', id);
      return true;
    } catch (e) {
      debugPrint('Error deleting DigiZone: $e');
      return false;
    }
  }
}
