import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../services/auth.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_theme.dart';

/// Logika halaman login & daftar.
/// View hanya menampilkan; semua keputusan ada di sini.
class LoginController extends GetxController {
  final AuthService _auth = Get.find<AuthService>();

  final formKey = GlobalKey<FormState>();
  final emailC = TextEditingController();
  final passwordC = TextEditingController();
  final confirmC = TextEditingController();

  /// false = mode Log-in, true = mode daftar (Sign-in)
  final isRegister = false.obs;
  final isLoading = false.obs;
  final hidePassword = true.obs;

  void toggleMode() {
    isRegister.value = !isRegister.value;
    confirmC.clear();
  }

  void toggleHidePassword() {
    hidePassword.value = !hidePassword.value;
  }

  Future<void> submit() async {
    // Tutup keyboard
    FocusManager.instance.primaryFocus?.unfocus();

    // Jalankan semua validator di form; berhenti kalau ada yang salah
    final valid = formKey.currentState?.validate() ?? false;
    if (!valid) return;

    isLoading.value = true;
    try {
      if (isRegister.value) {
        await _auth.register(emailC.text, passwordC.text);
      } else {
        await _auth.login(emailC.text, passwordC.text);
      }
      // Berhasil: buka halaman pelanggan dan hapus halaman login
      // dari riwayat, supaya tombol back tidak kembali ke login.
      Get.offAllNamed(Routes.pelangganList);
    } on AuthException catch (e) {
      isLoading.value = false;
      _showError(e.message);
    } catch (_) {
      isLoading.value = false;
      _showError('Terjadi kesalahan. Coba lagi.');
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Gagal',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.danger,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
    );
  }

  @override
  void onClose() {
    emailC.dispose();
    passwordC.dispose();
    confirmC.dispose();
    super.onClose();
  }
}