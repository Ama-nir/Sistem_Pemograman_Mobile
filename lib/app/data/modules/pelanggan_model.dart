import 'package:cloud_firestore/cloud_firestore.dart';

/// Bentuk data satu pelanggan.
class Pelanggan {
  final String id;
  final String nama;
  final String noHp;
  final String alamat;

  /// Total sisa utang dari semua utang pelanggan ini.
  /// Disimpan langsung supaya daftar tidak perlu menghitung ulang.
  final int totalSisa;
  final DateTime? createdAt;

  Pelanggan({
    required this.id,
    required this.nama,
    required this.noHp,
    this.alamat = '',
    this.totalSisa = 0,
    this.createdAt,
  });

  /// Dokumen Firestore -> objek Pelanggan
  factory Pelanggan.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Pelanggan(
      id: doc.id,
      nama: data['nama'] as String? ?? '',
      noHp: data['noHp'] as String? ?? '',
      alamat: data['alamat'] as String? ?? '',
      totalSisa: (data['totalSisa'] as num? ?? 0).toInt(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Objek Pelanggan -> data untuk disimpan ke Firestore
  Map<String, dynamic> toMap() => {
        'nama': nama,
        'noHp': noHp,
        'alamat': alamat,
        'totalSisa': totalSisa,
      };
}