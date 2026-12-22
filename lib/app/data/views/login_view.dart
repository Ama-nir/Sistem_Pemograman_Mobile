import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/login_controller.dart';
import '../utils/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/logo_warung.dart';

/// Tampilan halaman masuk & daftar (satu halaman, dua mode).
class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [AppColors.bgTop, AppColors.bgBottom],
          ),
        ),
        child: SafeArea(
          // Kartu memenuhi layar, tetap bisa digulir saat keyboard muncul
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      (constraints.maxHeight - 32).clamp(0.0, double.infinity),
                ),
                child: IntrinsicHeight(child: _buildCard()),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 40, 22, 26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.cardTop, AppColors.cardBottom],
        ),
      ),
      child: Form(
        key: controller.formKey,
        child: Obx(() {
          final isRegister = controller.isRegister.value;
          final hide = controller.hidePassword.value;
          final loading = controller.isLoading.value;

          return Column(
            children: [
              const LogoWarung(size: 104),
              const SizedBox(height: 14),
              Text(
                'Warung Utang',
                style: GoogleFonts.lora(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isRegister
                    ? 'Buat akun baru untuk warungmu'
                    : 'Masuk untuk melihat catatan utang',
                textAlign: TextAlign.center,
                style: GoogleFonts.lora(fontSize: 16, color: AppColors.textDark),
              ),
              const SizedBox(height: 36),
              _RoundedField(
                controller: controller.emailC,
                hint: 'Email',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              const SizedBox(height: 18),
              _RoundedField(
                controller: controller.passwordC,
                hint: 'Password',
                icon: Icons.lock_outline,
                obscure: hide,
                validator: Validators.password,
                suffix: IconButton(
                  onPressed: controller.toggleHidePassword,
                  icon: Icon(
                    hide ? Icons.visibility_off : Icons.visibility,
                    color: AppColors.hint,
                  ),
                ),
              ),
              if (isRegister) ...[
                const SizedBox(height: 18),
                _RoundedField(
                  controller: controller.confirmC,
                  hint: 'Konfirmasi password',
                  icon: Icons.lock_reset,
                  obscure: hide,
                  validator: (v) =>
                      Validators.confirmPassword(v, controller.passwordC.text),
                ),
              ],
              const SizedBox(height: 32),
              const Spacer(),
              // Tombol utama: Masuk / Daftar
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: loading ? null : controller.submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: loading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          isRegister ? 'Daftar' : 'Masuk',
                          style: GoogleFonts.lora(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 14),
              // Tombol kedua: pindah mode (lebih besar dari teks biasa)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: loading ? null : controller.toggleMode,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white.withAlpha(150),
                    side: const BorderSide(color: AppColors.navy, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    isRegister
                        ? 'Sudah punya akun? Masuk'
                        : 'Belum punya akun? Daftar',
                    style: GoogleFonts.lora(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

/// Input putih berbentuk pil, dengan ikon di kiri.
class _RoundedField extends StatelessWidget {
  const _RoundedField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.validator,
    this.obscure = false,
    this.keyboardType,
    this.suffix,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final String? Function(String?)? validator;
  final bool obscure;
  final TextInputType? keyboardType;
  final Widget? suffix;

  OutlineInputBorder _border([Color? color]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: color == null
            ? BorderSide.none
            : BorderSide(color: color, width: 1.5),
      );

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      style: GoogleFonts.lora(fontSize: 18, color: Colors.black87),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.lora(fontSize: 18, color: AppColors.hint),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        prefixIcon: Icon(icon, color: AppColors.navy),
        suffixIcon: suffix,
        border: _border(),
        enabledBorder: _border(),
        focusedBorder: _border(AppColors.bgTop),
        errorBorder: _border(AppColors.danger),
        focusedErrorBorder: _border(AppColors.danger),
        errorStyle: GoogleFonts.lora(
          fontSize: 13,
          color: AppColors.danger,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
