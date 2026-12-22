import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/form_pelanggan_controller.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../utils/validators.dart';
import '../widgets/page_frame.dart';
import '../widgets/pelanggan_parts.dart';
import '../widgets/title_pill.dart';

/// Halaman "Catatan baru" (tambah) dan "Edit pelanggan".
class FormPelangganView extends GetView<FormPelangganController> {
  const FormPelangganView({super.key});

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      showBack: true,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
          child: ConstrainedBox(
            // Kartu minimal setinggi layar (dikurangi padding atas-bawah)
            constraints: BoxConstraints(
              minHeight:
                  (constraints.maxHeight - 114).clamp(0.0, double.infinity),
            ),
            child: IntrinsicHeight(
              child: Form(
                key: controller.formKey,
                child: controller.isEdit
                    ? _EditCard(controller)
                    : _TambahCard(controller),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

//  Mode Catatan baru 
class _TambahCard extends StatelessWidget {
  const _TambahCard(this.c);

  final FormPelangganController c;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        color: AppColors.formCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.navy, width: 2.5),
      ),
      child: Column(
        children: [
          const TitlePill(text: 'Catatan baru', icon: Icons.add),
          const SizedBox(height: 24),
          const _Label('Masukan nama:'),
          _PillField(
            controller: c.namaC,
            hint: '(Nama) e.g: John doe',
            textCapitalization: TextCapitalization.words,
            validator: (v) => Validators.wajib(v, 'Nama'),
          ),
          const SizedBox(height: 18),
          const _Label('Nomor telepon:'),
          _PillField(
            controller: c.noHpC,
            hint: 'e.g: 081234567890',
            badge: '+62',
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(14),
            ],
            validator: Validators.noHp,
          ),
          const SizedBox(height: 18),
          const _Label('Jumlah hutang:'),
          _PillField(
            controller: c.jumlahC,
            hint: 'e.g: 10.000',
            badge: 'RP',
            keyboardType: TextInputType.number,
            inputFormatters: [RibuanInputFormatter()],
            validator: (v) => Validators.jumlah(v),
          ),
          const SizedBox(height: 22),
          _TanggalRow(
            c: c,
            labelMasuk: 'Tanggal',
            labelTenggat: 'Tenggat',
            fill: Colors.white,
            labelColor: Colors.black,
            pendek: true,
          ),
          const SizedBox(height: 28),
          const Spacer(), // dorong tombol ke bawah kartu
          Obx(() => NavyButton(
                label: 'Tambahkan',
                icon: Icons.add,
                lebar: true,
                loading: c.isSaving.value,
                onTap: c.simpan,
              )),
        ],
      ),
    );
  }
}

//  Mode Edit 
class _EditCard extends StatelessWidget {
  const _EditCard(this.c);

  final FormPelangganController c;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.navy, width: 6),
      ),
      child: Column(
        children: [
          NamaHeader(c.namaLama),
          const SizedBox(height: 22),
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
          const SizedBox(height: 16),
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
          const SizedBox(height: 18),
          _TanggalRow(
            c: c,
            labelMasuk: 'Tanggal masuk',
            labelTenggat: 'Tanggal tenggat',
            fill: AppColors.fieldGrey,
            labelColor: AppColors.navy,
          ),
          const SizedBox(height: 18),
          const GarisPutus(),
          const SizedBox(height: 14),
          const _Label('Catatan tambahan', color: AppColors.navy),
          TextFormField(
            controller: c.catatanC,
            minLines: 5,
            maxLines: 8,
            keyboardType: TextInputType.multiline,
            style: GoogleFonts.lora(fontSize: 17, color: AppColors.navy),
            decoration: InputDecoration(
              hintText: 'Contoh: 5 Des bayar cicilan Rp20.000',
              hintStyle: GoogleFonts.lora(fontSize: 16, color: Colors.grey),
              filled: true,
              fillColor: AppColors.noteGrey,
              contentPadding: const EdgeInsets.all(14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Spacer(), // dorong tombol ke bawah kartu
          Obx(() => NavyButton(
                label: 'Simpan',
                icon: Icons.save_outlined,
                lebar: true,
                loading: c.isSaving.value,
                onTap: c.simpan,
              )),
        ],
      ),
    );
  }
}

//  Bagian-bagian kecil 
class _Label extends StatelessWidget {
  const _Label(this.text, {this.color = Colors.black});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: GoogleFonts.lora(
          fontSize: 24,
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
      fontSize: 19,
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
        hintStyle: GoogleFonts.lora(fontSize: 16, color: Colors.grey),
        filled: true,
        fillColor: fill,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        prefixText: prefixText,
        prefixStyle: style,
        prefixIcon: badge == null
            ? null
            : Padding(
                padding: const EdgeInsets.fromLTRB(5, 5, 6, 5),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    badge!,
                    style: GoogleFonts.lora(
                      fontSize: 17,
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
          fontSize: 14,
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
    this.pendek = false,
  });

  final FormPelangganController c;
  final String labelMasuk;
  final String labelTenggat;
  final Color fill;
  final Color labelColor;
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
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: labelColor,
            ),
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: onTap,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_today_outlined,
                      size: 18, color: AppColors.navy),
                  const SizedBox(width: 6),
                  Text(
                    teks,
                    style: GoogleFonts.lora(
                      fontSize: 16,
                      fontWeight: kosong ? FontWeight.w400 : FontWeight.w700,
                      color: kosong ? Colors.grey : AppColors.navy,
                    ),
                  ),
                ],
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
              const SizedBox(width: 14),
              _kolom(
                labelTenggat,
                tenggat == null ? 'Pilih' : _format(tenggat),
                tenggat == null,
                c.pilihTanggalTenggat,
              ),
            ],
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                error,
                style: GoogleFonts.lora(
                  fontSize: 14,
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
