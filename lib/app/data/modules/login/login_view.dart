import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../utils/app_theme.dart';
import '../../utils/validators.dart';
import '../login/login_controllers.dart';

/// Tampilan halaman login & daftar (satu halaman, dua mode).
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
          // LayoutBuilder + ScrollView: kartu memenuhi layar,
          // tapi tetap bisa digulir saat keyboard muncul.
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 32),
              child: ConstrainedBox(
                constraints:
                    BoxConstraints(minHeight: constraints.maxHeight - 64),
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
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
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

          return Column(
            children: [
              const _Logo(),
              const SizedBox(height: 80),
              _RoundedField(
                controller: controller.emailC,
                hint: 'Email',
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              const SizedBox(height: 28),
              _RoundedField(
                controller: controller.passwordC,
                hint: 'Password',
                obscure: hide,
                validator: Validators.password,
                suffix: GestureDetector(
                  onTap: controller.toggleHidePassword,
                  child: Icon(
                    hide ? Icons.visibility_off : Icons.visibility,
                    size: 20,
                    color: AppColors.hint,
                  ),
                ),
              ),
              if (isRegister) ...[
                const SizedBox(height: 28),
                _RoundedField(
                  controller: controller.confirmC,
                  hint: 'Confirm password',
                  obscure: hide,
                  validator: (v) =>
                      Validators.confirmPassword(v, controller.passwordC.text),
                ),
              ],
              const SizedBox(height: 40),
              const Spacer(),
              _buildBottomRow(isRegister),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildBottomRow(bool isRegister) {
    final loading = controller.isLoading.value;

    return Row(
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isRegister ? 'Sudah punya akun?' : 'Belum punya akun?',
                textAlign: TextAlign.center,
                style: GoogleFonts.lora(
                  fontSize: 13,
                  color: AppColors.textDark,
                ),
              ),
              GestureDetector(
                onTap: loading ? null : controller.toggleMode,
                child: Text(
                  isRegister ? 'masuk disini' : 'daftar disini',
                  style: GoogleFonts.lora(
                    fontSize: 13,
                    color: AppColors.link,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _GradientButton(
          label: isRegister ? 'Sign-in' : 'Log-in',
          isLoading: loading,
          onTap: controller.submit,
        ),
      ],
    );
  }
}

/// Kotak logo. Ganti isinya dengan Image.asset kalau sudah ada file logo.
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 70,
      height: 66,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.logoTop, AppColors.logoBottom],
        ),
      ),
      child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 38),
    );
  }
}

/// Input putih berbentuk pil seperti di desain.
class _RoundedField extends StatelessWidget {
  const _RoundedField({
    required this.controller,
    required this.hint,
    this.validator,
    this.obscure = false,
    this.keyboardType,
    this.suffix,
  });

  final TextEditingController controller;
  final String hint;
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
      style: GoogleFonts.lora(fontSize: 17, color: Colors.black87),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.lora(fontSize: 18, color: AppColors.hint),
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        suffixIcon: suffix,
        suffixIconConstraints:
            const BoxConstraints(minWidth: 40, minHeight: 24),
        border: _border(),
        enabledBorder: _border(),
        focusedBorder: _border(AppColors.bgTop),
        errorBorder: _border(AppColors.danger),
        focusedErrorBorder: _border(AppColors.danger),
        errorStyle: GoogleFonts.lora(
          fontSize: 12,
          color: AppColors.danger,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Tombol kotak dengan gradasi abu-abu ke putih (Log-in / Sign-in).
class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.label,
    required this.isLoading,
    required this.onTap,
  });

  final String label;
  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : onTap,
        child: Ink(
          width: 116,
          height: 42,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFA6A6A6), Colors.white],
            ),
          ),
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.black54,
                    ),
                  )
                : Text(
                    label,
                    style: GoogleFonts.lora(fontSize: 20, color: Colors.black),
                  ),
          ),
        ),
      ),
    );
  }
}