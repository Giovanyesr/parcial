import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get digiZoneRef => _db.collection('digi_zone');
  CollectionReference get ecoFreshRef => _db.collection('eco_fresh');
  CollectionReference get credixRef => _db.collection('credix');

  Future<String> create(String collection, Map<String, dynamic> data) async {
    final docRef = await _db.collection(collection).add(data);
    await docRef.update({'id': docRef.id});
    return docRef.id;
  }

  Future<void> update(String collection, String id, Map<String, dynamic> data) async {
    await _db.collection(collection).doc(id).update(data);
  }

  Future<void> delete(String collection, String id) async {
    await _db.collection(collection).doc(id).delete();
  }

  Stream<QuerySnapshot> getList(String collection) {
    return _db.collection(collection).snapshots();
  }

  DocumentReference getById(String collection, String id) {
    return _db.collection(collection).doc(id);
  }
}
