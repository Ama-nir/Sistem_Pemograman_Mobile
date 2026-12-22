import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../modules/pelanggan_model.dart';
import 'auth.dart';

/// Semua akses Firestore untuk data pelanggan.
/// Lokasi data: users/{uid}/pelanggan/{idPelanggan}
/// (tiap pemilik warung hanya melihat pelanggannya sendiri)
class PelangganService extends GetxService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final AuthService _auth = Get.find<AuthService>();

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('pelanggan');

  /// Daftar pelanggan yang otomatis ter-update (realtime),
  /// diurutkan berdasarkan nama.
  Stream<List<Pelanggan>> streamPelanggan() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.error('Belum login');

    return _col(uid).orderBy('nama').snapshots().map(
          (snap) => snap.docs.map(Pelanggan.fromFirestore).toList(),
        );
  }

  // Tambah, edit, dan hapus pelanggan ditambahkan
  // saat membuat halaman Form pelanggan.
}