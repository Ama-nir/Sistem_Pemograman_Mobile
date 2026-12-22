import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../utils/app_theme.dart';
import '../models/pelanggan_model.dart';

/// Label status berwarna: Lunas (hijau), Aktif (oranye), Terlambat (merah).
class StatusChip extends StatelessWidget {
  const StatusChip(this.pelanggan, {super.key});

  final Pelanggan pelanggan;

  /// Warna sesuai status, dipakai juga untuk teks keterangan.
  static Color warna(Pelanggan p) => p.lunas
      ? AppColors.success
      : (p.terlambat ? AppColors.danger : AppColors.warning);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      decoration: BoxDecoration(
        color: warna(pelanggan),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        pelanggan.status,
        style: GoogleFonts.lora(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Pil navy berisi nama pelanggan (header kartu edit & detail).
class NamaHeader extends StatelessWidget {
  const NamaHeader(this.nama, {super.key});

  final String nama;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        nama,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.lora(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Garis putus-putus pemisah.
class GarisPutus extends StatelessWidget {
  const GarisPutus({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        30,
        (_) => Expanded(
          child: Container(
            height: 1.2,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            color: Colors.black87,
          ),
        ),
      ),
    );
  }
}

/// Tombol kotak bersudut bulat (Tambahkan, Simpan, Edit, Hapus).
class NavyButton extends StatelessWidget {
  const NavyButton({
    super.key,
    required this.label,
    required this.onTap,
    this.loading = false,
    this.icon,
    this.color = AppColors.navy,
  });

  final String label;
  final VoidCallback onTap;
  final bool loading;
  final IconData? icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: loading ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: Colors.white, size: 20),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      label,
                      style: GoogleFonts.lora(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}