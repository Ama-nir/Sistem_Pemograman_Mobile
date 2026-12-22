import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/pelanggan_model.dart';
import '../routes/app_routes.dart';
import '../services/pelanggan_services.dart';
import '../utils/format.dart';
import '../utils/pesan.dart';

class DetailPelangganController extends GetxController {
  final PelangganService _service = Get.find<PelangganService>();

  /// Pelanggan yang dikirim dari halaman daftar.
  final pelanggan = (Get.arguments as Pelanggan).obs;
  final isDeleting = false.obs;
  final isUpdating = false.obs;

  /// Buka halaman edit; kalau disimpan, tampilkan data terbaru.
  Future<void> edit() async {
    final hasil =
        await Get.toNamed(Routes.formPelanggan, arguments: pelanggan.value);
    if (hasil is Pelanggan) pelanggan.value = hasil;
  }

  //  Lunaskan / batalkan lunas 

  void konfirmasiLunaskan() {
    final p = pelanggan.value;
    _konfirmasi(
      judul: 'Tandai lunas',
      isi: 'Hutang ${p.nama} sebesar ${Formatter.rupiah(p.jumlahHutang)} '
          'akan ditandai lunas.',
      tombol: 'Lunaskan',
      aksi: _lunaskan,
    );
  }

  void konfirmasiBatalkanLunas() {
    final p = pelanggan.value;
    if (p.hutangSebelumLunas <= 0) {
      // Lunas karena jumlahnya diedit jadi 0: jumlah lama tidak tersimpan
      Pesan.info('Isi lagi jumlah hutangnya lewat tombol Edit.');
      edit();
      return;
    }
    _konfirmasi(
      judul: 'Batalkan lunas',
      isi: 'Hutang ${p.nama} akan dikembalikan menjadi '
          '${Formatter.rupiah(p.hutangSebelumLunas)}.',
      tombol: 'Batalkan lunas',
      aksi: _batalkanLunas,
    );
  }

  /// Hutang jadi Rp0; jumlah lama disimpan supaya bisa dikembalikan.
  Future<void> _lunaskan() async {
    final p = pelanggan.value;
    await _simpanPerubahan(
      p.copyWith(jumlahHutang: 0, hutangSebelumLunas: p.jumlahHutang),
      'Hutang ditandai lunas.',
    );
  }

  /// Kembalikan jumlah hutang sebelum ditandai lunas.
  Future<void> _batalkanLunas() async {
    final p = pelanggan.value;
    await _simpanPerubahan(
      p.copyWith(jumlahHutang: p.hutangSebelumLunas, hutangSebelumLunas: 0),
      'Status lunas dibatalkan.',
    );
  }

  Future<void> _simpanPerubahan(Pelanggan baru, String pesanBerhasil) async {
    isUpdating.value = true;
    try {
      await _service.update(baru); // notifikasi ikut diatur di service
      pelanggan.value = baru;
      Pesan.sukses(pesanBerhasil);
    } catch (_) {
      Pesan.gagal('Gagal menyimpan. Coba lagi.');
    } finally {
      isUpdating.value = false;
    }
  }

  //  Hapus 

  void konfirmasiHapus() {
    _konfirmasi(
      judul: 'Hapus pelanggan',
      isi: 'Yakin hapus ${pelanggan.value.nama} beserta catatan hutangnya? '
          'Data yang dihapus tidak bisa dikembalikan.',
      tombol: 'Hapus',
      warnaTombol: Colors.red,
      aksi: _hapus,
    );
  }

  Future<void> _hapus() async {
    isDeleting.value = true;
    try {
      await _service.hapus(pelanggan.value.id);
      Get.back(); // kembali ke daftar
      Pesan.sukses('Pelanggan dihapus.');
    } catch (_) {
      isDeleting.value = false;
      Pesan.gagal('Gagal menghapus. Coba lagi.');
    }
  }

  /// Dialog konfirmasi yang dipakai lunaskan, batalkan, dan hapus.
  void _konfirmasi({
    required String judul,
    required String isi,
    required String tombol,
    required Future<void> Function() aksi,
    Color? warnaTombol,
  }) {
    Get.dialog(
      AlertDialog(
        title: Text(judul),
        content: Text(isi),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Get.back(); // tutup dialog
              aksi();
            },
            child: Text(tombol, style: TextStyle(color: warnaTombol)),
          ),
        ],
      ),
    );
  }
}
