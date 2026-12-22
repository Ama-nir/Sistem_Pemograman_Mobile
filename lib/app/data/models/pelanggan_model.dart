import 'package:cloud_firestore/cloud_firestore.dart';

/// Satu pelanggan beserta catatan hutangnya.
class Pelanggan {
  final String id;
  final String nama;
  final String noHp;
  final int jumlahHutang;
  final DateTime tanggalMasuk;
  final DateTime tanggalTenggat;
  final String catatan; // opsional: cicilan, keterangan, dll.

  /// Jumlah hutang sebelum ditandai lunas lewat tombol "Lunaskan".
  /// Dipakai untuk mengembalikan hutang saat lunas dibatalkan.
  final int hutangSebelumLunas;

  const Pelanggan({
    required this.id,
    required this.nama,
    required this.noHp,
    required this.jumlahHutang,
    required this.tanggalMasuk,
    required this.tanggalTenggat,
    this.catatan = '',
    this.hutangSebelumLunas = 0,
  });

  bool get lunas => jumlahHutang <= 0;

  /// Sudah lewat tanggal tenggat dan belum lunas.
  bool get terlambat => !lunas && sisaHari < 0;

  /// Status hutang: Lunas, Aktif (belum lewat tenggat), atau Terlambat.
  String get status => lunas ? 'Lunas' : (terlambat ? 'Terlambat' : 'Aktif');

  /// Selisih hari dari hari ini ke tanggal tenggat (negatif = sudah lewat).
  int get sisaHari {
    final now = DateTime.now();
    final hariIni = DateTime(now.year, now.month, now.day);
    final tenggat = DateTime(
        tanggalTenggat.year, tanggalTenggat.month, tanggalTenggat.day);
    return tenggat.difference(hariIni).inDays;
  }

  /// Keterangan singkat untuk pemilik warung.
  String get keteranganTenggat {
    if (lunas) return 'Sudah lunas';
    final h = sisaHari;
    if (h < 0) return 'Lewat ${-h} hari dari tenggat';
    if (h == 0) return 'Jatuh tempo hari ini';
    return 'Jatuh tempo $h hari lagi';
  }

  /// Salinan dengan beberapa nilai diganti.
  Pelanggan copyWith({
    int? jumlahHutang,
    int? hutangSebelumLunas,
    String? catatan,
  }) {
    return Pelanggan(
      id: id,
      nama: nama,
      noHp: noHp,
      jumlahHutang: jumlahHutang ?? this.jumlahHutang,
      tanggalMasuk: tanggalMasuk,
      tanggalTenggat: tanggalTenggat,
      catatan: catatan ?? this.catatan,
      hutangSebelumLunas: hutangSebelumLunas ?? this.hutangSebelumLunas,
    );
  }

  //  Firestore 
  factory Pelanggan.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Pelanggan(
      id: doc.id,
      nama: data['nama'] as String? ?? '',
      noHp: data['noHp'] as String? ?? '',
      jumlahHutang: (data['jumlahHutang'] as num? ?? 0).toInt(),
      tanggalMasuk:
          (data['tanggalMasuk'] as Timestamp?)?.toDate() ?? DateTime.now(),
      tanggalTenggat:
          (data['tanggalTenggat'] as Timestamp?)?.toDate() ?? DateTime.now(),
      catatan: data['catatan'] as String? ?? '',
      hutangSebelumLunas: (data['hutangSebelumLunas'] as num? ?? 0).toInt(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'nama': nama,
        'noHp': noHp,
        'jumlahHutang': jumlahHutang,
        'tanggalMasuk': Timestamp.fromDate(tanggalMasuk),
        'tanggalTenggat': Timestamp.fromDate(tanggalTenggat),
        'catatan': catatan,
        'hutangSebelumLunas': hutangSebelumLunas,
      };

  //  SQLite 
  Map<String, Object?> toSql(String uid) => {
        'id': id,
        'uid': uid,
        'nama': nama,
        'no_hp': noHp,
        'jumlah_hutang': jumlahHutang,
        'tanggal_masuk': tanggalMasuk.millisecondsSinceEpoch,
        'tanggal_tenggat': tanggalTenggat.millisecondsSinceEpoch,
        'catatan': catatan,
        'hutang_sebelum_lunas': hutangSebelumLunas,
      };

  factory Pelanggan.fromSql(Map<String, Object?> row) => Pelanggan(
        id: row['id'] as String,
        nama: row['nama'] as String? ?? '',
        noHp: row['no_hp'] as String? ?? '',
        jumlahHutang: row['jumlah_hutang'] as int? ?? 0,
        tanggalMasuk: DateTime.fromMillisecondsSinceEpoch(
            row['tanggal_masuk'] as int? ?? 0),
        tanggalTenggat: DateTime.fromMillisecondsSinceEpoch(
            row['tanggal_tenggat'] as int? ?? 0),
        catatan: row['catatan'] as String? ?? '',
        hutangSebelumLunas: row['hutang_sebelum_lunas'] as int? ?? 0,
      );
}
