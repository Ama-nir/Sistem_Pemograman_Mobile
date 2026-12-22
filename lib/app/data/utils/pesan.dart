import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app_theme.dart';

/// Snackbar yang seragam di seluruh aplikasi.
class Pesan {
  static void sukses(String pesan) =>
      _tampil('Berhasil', pesan, AppColors.success);
  static void info(String pesan) => _tampil('Info', pesan, AppColors.navy);
  static void gagal(String pesan) =>
      _tampil('Gagal', pesan, AppColors.danger);

  static void _tampil(String judul, String pesan, Color warna) {
    Get.snackbar(
      judul,
      pesan,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: warna,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
    );
  }
}