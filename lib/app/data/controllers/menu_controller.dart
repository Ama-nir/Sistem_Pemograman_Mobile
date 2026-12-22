import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../services/auth.dart';

/// Logika menu yang sama di semua halaman: Home dan Logout.
class AppMenuController extends GetxController {
  final AuthService _auth = Get.find<AuthService>();

  /// Kembali ke halaman utama (daftar pelanggan).
  void goHome() {
    if (Get.currentRoute == Routes.pelangganList) return; // sudah di sana
    Get.offAllNamed(Routes.pelangganList);
  }

  /// Kembali ke halaman sebelumnya (tombol back di atas).
  void kembali() => Get.back();

  void confirmLogout() {
    Get.dialog(
      AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              await _auth.logout();
              Get.offAllNamed(Routes.login);
            },
            child: const Text('Keluar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}