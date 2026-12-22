import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../utils/validators.dart';
import '../widgets/page_frame.dart';
import '../widgets/pelanggan_parts.dart';
import '../widgets/title_pill.dart';
import '../controllers/form_pelanggan_controller.dart';

class FormPelangganView extends GetView<FormPelangganController> {
  const FormPelangganView({super.key});

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      showBack: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
        child: Form(
          key: controller.formKey,
          child: controller.isEdit
              ? _EditCard(controller)
              : _TambahCard(controller),
        ),
      ),
    );
  }
}

// ==================== Mode Catatan baru ====================
class _TambahCard extends StatelessWidget {
  const _TambahCard(this.c);

  final FormPelangganController c;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        color: AppColors.formCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.navy, width: 2),
      ),
      child: Column(
        children: [
          const TitlePill(text: 'Catatan baru', icon: Icons.add),
          const SizedBox(height: 18),
          const _Label('Masukan nama:'),
          _PillField(
            controller: c.namaC,
            hint: '(Nama) e.g: John doe',
            textCapitalization: TextCapitalization.words,
            validator: (v) => Validators.wajib(v, 'Nama'),
          ),
          const SizedBox(height: 12),
          const _Label('Nomor telepon:'),
          _PillField(
            controller: c.noHpC,
            hint: 'e.g: 0812345678910',
            badge: '+62',
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(14),
            ],
            validator: Validators.noHp,
          ),
          const SizedBox(height: 12),
          const _Label('Jumlah hutang'),
          _PillField(
            controller: c.jumlahC,
            hint: 'e.g: 10.000',
            badge: 'RP',
            keyboardType: TextInputType.number,
            inputFormatters: [RibuanInputFormatter()],
            validator: (v) => Validators.jumlah(v),
          ),
          const SizedBox(height: 16),
          _TanggalRow(
            c: c,
            labelMasuk: 'Tanggal',
            labelTenggat: 'Tenggat',
            fill: Colors.white,
            labelColor: Colors.black,
            labelSize: 15,
            pendek: true,
          ),
          const SizedBox(height: 40),
          Align(
            alignment: Alignment.centerRight,
            child: Obx(() => NavyButton(
                  label: 'Tambahkan',
                  loading: c.isSaving.value,
                  onTap: c.simpan,
                )),
          ),
        ],
      ),
    );
  }
}

// ==================== Mode Edit ====================
class _EditCard extends StatelessWidget {
  const _EditCard(this.c);

  final FormPelangganController c;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.navy, width: 6),
      ),
      child: Column(
        children: [
          NamaHeader(c.namaLama),
          const SizedBox(height: 18),
          const _Label('Nomor tlp:', color: AppColors.navy),
          _PillField(
            controller: c.noHpC,
            hint: '08xxxxxxxxxx',
            fill: AppColors.fieldGrey,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(14),
            ],
            validator: Validators.noHp,
          ),
          const SizedBox(height: 10),
          const _Label('Jumlah hutang:', color: AppColors.navy),
          _PillField(
            controller: c.jumlahC,
            hint: '0',
            prefixText: 'Rp. ',
            fill: AppColors.fieldGrey,
            keyboardType: TextInputType.number,
            inputFormatters: [RibuanInputFormatter()],
            validator: (v) => Validators.jumlah(v, bolehNol: true),
          ),
          const SizedBox(height: 12),
          _TanggalRow(
            c: c,
            labelMasuk: 'Tanggal masuk',
            labelTenggat: 'Tanggal tenggat',
            fill: AppColors.fieldGrey,
            labelColor: AppColors.navy,
            labelSize: 12,
          ),
          const SizedBox(height: 14),
          const GarisPutus(),
          const SizedBox(height: 10),
          const _Label('Catatan tambahan', color: AppColors.navy),
          TextFormField(
            controller: c.catatanC,
            minLines: 5,
            maxLines: 8,
            keyboardType: TextInputType.multiline,
            style: GoogleFonts.lora(fontSize: 15, color: AppColors.navy),
            decoration: InputDecoration(
              hintText: 'Contoh: 5 Des bayar cicilan Rp20.000',
              hintStyle: GoogleFonts.lora(fontSize: 14, color: Colors.grey),
              filled: true,
              fillColor: AppColors.noteGrey,
              contentPadding: const EdgeInsets.all(10),
              border: const OutlineInputBorder(
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: Obx(() => NavyButton(
                  label: 'Simpan',
                  loading: c.isSaving.value,
                  onTap: c.simpan,
                )),
          ),
        ],
      ),
    );
  }
}

// ==================== Bagian-bagian kecil ====================
class _Label extends StatelessWidget {
  const _Label(this.text, {this.color = Colors.black});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: GoogleFonts.lora(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

/// Kolom isian berbentuk pil, dengan lencana (+62 / RP) atau awalan teks.
class _PillField extends StatelessWidget {
  const _PillField({
    required this.controller,
    required this.hint,
    this.badge,
    this.prefixText,
    this.fill = Colors.white,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String hint;
  final String? badge;
  final String? prefixText;
  final Color fill;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final TextCapitalization textCapitalization;

  OutlineInputBorder _border([Color? color]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: color == null
            ? BorderSide.none
            : BorderSide(color: color, width: 1.5),
      );

  @override
  Widget build(BuildContext context) {
    final style = GoogleFonts.lora(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: AppColors.navy,
    );

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      textCapitalization: textCapitalization,
      textAlign: TextAlign.center,
      style: style,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.lora(fontSize: 14, color: Colors.grey),
        filled: true,
        fillColor: fill,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        prefixText: prefixText,
        prefixStyle: style,
        prefixIcon: badge == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    badge!,
                    style: GoogleFonts.lora(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        border: _border(),
        enabledBorder: _border(),
        focusedBorder: _border(AppColors.bgTop),
        errorBorder: _border(AppColors.danger),
        focusedErrorBorder: _border(AppColors.danger),
        errorStyle: GoogleFonts.lora(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.danger,
        ),
      ),
    );
  }
}

/// Dua pil tanggal (masuk & tenggat) yang membuka kalender saat diketuk.
class _TanggalRow extends StatelessWidget {
  const _TanggalRow({
    required this.c,
    required this.labelMasuk,
    required this.labelTenggat,
    required this.fill,
    required this.labelColor,
    required this.labelSize,
    this.pendek = false,
  });

  final FormPelangganController c;
  final String labelMasuk;
  final String labelTenggat;
  final Color fill;
  final Color labelColor;
  final double labelSize;
  final bool pendek;

  String _format(DateTime d) =>
      pendek ? Formatter.tanggalPendek(d) : Formatter.tanggal(d);

  Widget _kolom(String label, String teks, bool kosong, VoidCallback onTap) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.lora(
              fontSize: labelSize,
              fontWeight: FontWeight.w700,
              color: labelColor,
            ),
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: onTap,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                teks,
                style: GoogleFonts.lora(
                  fontSize: 13,
                  fontWeight: kosong ? FontWeight.w400 : FontWeight.w700,
                  color: kosong ? Colors.grey : AppColors.navy,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final masuk = c.tanggalMasuk.value;
      final tenggat = c.tanggalTenggat.value;
      final error = c.tanggalError.value;

      return Column(
        children: [
          Row(
            children: [
              _kolom(labelMasuk, _format(masuk), false, c.pilihTanggalMasuk),
              const SizedBox(width: 16),
              _kolom(
                labelTenggat,
                tenggat == null ? 'e.g: 01/05/26' : _format(tenggat),
                tenggat == null,
                c.pilihTanggalTenggat,
              ),
            ],
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                error,
                style: GoogleFonts.lora(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.danger,
                ),
              ),
            ),
        ],
      );
    });
  }
}