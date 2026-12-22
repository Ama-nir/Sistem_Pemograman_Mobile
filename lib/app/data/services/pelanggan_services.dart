import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../models/pelanggan_model.dart';
import 'auth.dart';
import 'local_db.dart';
import 'notifikasi.dart';

/// Data pelanggan: online di Firestore, salinan offline di SQLite,
/// plus pengingat jatuh tempo lewat notifikasi lokal.
/// Lokasi Firestore: users/{uid}/pelanggan/{idPelanggan}
class PelangganService extends GetxService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final AuthService _auth = Get.find<AuthService>();
  final LocalDbService _local = Get.find<LocalDbService>();
  final NotifikasiService _notif = Get.find<NotifikasiService>();

  /// Batas tunggu server. Lewat dari ini dianggap offline:
  /// Firestore tetap menyimpan di HP dan mengirimnya saat online.
  static const _batasTunggu = Duration(seconds: 8);

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('Belum login');
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('pelanggan');

  /// 1) Kirim data SQLite dulu (tampil walau offline).
  /// 2) Dengarkan Firestore; setiap ada data baru, simpan ke SQLite.
  Stream<List<Pelanggan>> streamPelanggan() async* {
    final uid = _uid;

    final lokal = await _local.getPelanggan(uid);
    if (lokal.isNotEmpty) yield lokal;

    await for (final snap in _col(uid).orderBy('nama').snapshots()) {
      final list = snap.docs.map(Pelanggan.fromFirestore).toList();

      // Cache Firestore bisa kosong saat offline padahal SQLite berisi.
      // Lewati hanya kalau kosongnya BUKAN karena perubahan dari HP ini
      // (misalnya baru menghapus pelanggan terakhir).
      final cacheKosong = snap.metadata.isFromCache &&
          !snap.metadata.hasPendingWrites &&
          list.isEmpty &&
          lokal.isNotEmpty;
      if (cacheKosong) continue;

      await _local.replacePelanggan(uid, list);
      yield list;
    }
  }

  /// true = sudah sampai server, false = tersimpan di HP (offline).
  Future<bool> tambah(Pelanggan p) async {
    final ref = _col(_uid).doc();
    await _aturNotif(() => _notif.jadwalkan(p, id: ref.id));
    return _tulis(ref.set({
      ...p.toFirestore(),
      'createdAt': FieldValue.serverTimestamp(),
    }));
  }

  Future<bool> update(Pelanggan p) async {
    await _aturNotif(() => _notif.jadwalkan(p)); // lunas = otomatis dibatalkan
    return _tulis(_col(_uid).doc(p.id).update({
      ...p.toFirestore(),
      'updatedAt': FieldValue.serverTimestamp(),
    }));
  }

  Future<bool> hapus(String id) async {
    await _aturNotif(() => _notif.batalkan(id));
    return _tulis(_col(_uid).doc(id).delete());
  }

  Future<bool> _tulis(Future<void> proses) async {
    try {
      await proses.timeout(_batasTunggu);
      return true;
    } on TimeoutException {
      return false;
    }
  }

  /// Notifikasi gagal tidak boleh membatalkan penyimpanan data.
  Future<void> _aturNotif(Future<void> Function() aksi) async {
    try {
      await aksi();
    } catch (_) {}
  }
}