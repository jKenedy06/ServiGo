import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/client.dart';
import '../models/repair.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  // ── CLIENTES ──────────────────────────────────────────

  Stream<List<Client>> getClients() {
    return _db
        .collection('clients')
        .where('technician_id', isEqualTo: _uid)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Client.fromJson({...d.data(), 'id': d.id})).toList());
  }

  Future<void> addClient(Client client) async {
    await _db.collection('clients').add({
      ...client.toJson(),
      'created_at': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateClient(String id, Map<String, dynamic> data) async {
    await _db.collection('clients').doc(id).update(data);
  }

  Future<void> deleteClient(String id) async {
    await _db.collection('clients').doc(id).delete();
  }

  // ── REPARACIONES ──────────────────────────────────────

Stream<List<Repair>> getRepairs({String? clientId}) {
  var query = _db
      .collection('repairs')
      .where('technician_id', isEqualTo: _uid)
      .orderBy('created_at', descending: true);

  return query.snapshots().map((snap) => snap.docs
      .map((d) => Repair.fromJson({...d.data(), 'id': d.id}))
      .toList());
}

  Future<void> addRepair(Repair repair) async {
    await _db.collection('repairs').add({
      ...repair.toJson(),
      'technician_id': _uid,
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateRepairStatus(String id, String status) async {
    await _db.collection('repairs').doc(id).update({
      'status': status,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteRepair(String id) async {
    await _db.collection('repairs').doc(id).delete();
  }
}