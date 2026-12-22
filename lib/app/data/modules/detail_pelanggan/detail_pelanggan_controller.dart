import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../pelanggan_model.dart';
import '../../routes/app_routes.dart';
import '../../services/pelanggan_services.dart';
import '../../utils/pesan.dart';

class DetailPelangganController extends GetxController {
  final PelangganService _service = Get.find<PelangganService>();

  /// Pelanggan yang dikirim dari halaman daftar.
  final pelanggan = (Get.arguments as Pelanggan).obs;
  final isDeleting = false.obs;

  /// Buka halaman edit; kalau disimpan, tampilkan data terbaru.
  Future<void> edit() async {
    final hasil =
        await Get.toNamed(Routes.formPelanggan, arguments: pelanggan.value);
    if (hasil is Pelanggan) pelanggan.value = hasil;
  }

  void konfirmasiHapus() {
    Get.dialog(
      AlertDialog(
        title: const Text('Hapus pelanggan'),
        content: Text(
          'Yakin hapus ${pelanggan.value.nama} beserta catatan hutangnya? '
          'Data yang dihapus tidak bisa dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Get.back(); // tutup dialog
              _hapus();
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _hapus() async {
    isDeleting.value = true;
    try {
      final online = await _service.hapus(pelanggan.value.id);
      Get.back(); // kembali ke daftar
      if (online) {
        Pesan.sukses('Pelanggan dihapus.');
      } else {
        Pesan.info('Dihapus di HP, akan disinkronkan saat online.');
      }
    } catch (_) {
      isDeleting.value = false;
      Pesan.gagal('Gagal menghapus. Coba lagi.');
    }
  }
}