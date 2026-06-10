import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Usuario actual
  User? get currentUser => _auth.currentUser;

  // Stream para escuchar cambios de sesión
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Registrar técnico
  Future<void> registerTechnician({
    required String email,
    required String password,
    required String name,
    required String specialty,
    required String phone,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await _db.collection('technicians').doc(credential.user!.uid).set({
      'id': credential.user!.uid,
      'name': name,
      'email': email,
      'specialty': specialty,
      'phone': phone,
      'role': 'technician',
      'status': 'active',
      'created_at': FieldValue.serverTimestamp(),
    });
  }

  // Login
  Future<void> login({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Obtener rol del usuario actual
  Future<String?> getCurrentUserRole() async {
    if (currentUser == null) return null;

    final doc = await _db
        .collection('technicians')
        .doc(currentUser!.uid)
        .get();

    if (doc.exists) return doc.data()?['role'];
    return null;
  }
}