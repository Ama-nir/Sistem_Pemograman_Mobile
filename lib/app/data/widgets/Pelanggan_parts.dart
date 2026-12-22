import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/pelanggan_model.dart';
import '../utils/app_theme.dart';

/// Pil navy berisi nama pelanggan (header kartu edit & detail).
class NamaHeader extends StatelessWidget {
  const NamaHeader(this.nama, {super.key});

  final String nama;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        nama,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.lora(
          fontSize: 21,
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
            height: 1.4,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            color: Colors.black87,
          ),
        ),
      ),
    );
  }
}

/// Tombol bersudut bulat (Tambahkan, Simpan, Edit, Hapus, Lunaskan).
/// [lebar] = true → tombol memenuhi lebar kartu.
class NavyButton extends StatelessWidget {
  const NavyButton({
    super.key,
    required this.label,
    required this.onTap,
    this.loading = false,
    this.icon,
    this.color = AppColors.navy,
    this.lebar = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool loading;
  final IconData? icon;
  final Color color;
  final bool lebar;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: loading ? null : onTap,
        child: Container(
          width: lebar ? double.infinity : null,
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          alignment: Alignment.center,
          child: loading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: Colors.white, size: 24),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      label,
                      style: GoogleFonts.lora(
                        fontSize: 19,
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

/// Label status berwarna: Lunas (hijau), Aktif (oranye), Terlambat (merah).
class StatusChip extends StatelessWidget {
  const StatusChip(this.pelanggan, {super.key, this.besar = false});

  final Pelanggan pelanggan;
  final bool besar;

  /// Warna sesuai status, dipakai juga untuk teks keterangan.
  static Color warna(Pelanggan p) => p.lunas
      ? AppColors.success
      : (p.terlambat ? AppColors.danger : AppColors.warning);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: besar ? 18 : 12,
        vertical: besar ? 6 : 4,
      ),
      decoration: BoxDecoration(
        color: warna(pelanggan),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        pelanggan.status,
        style: GoogleFonts.lora(
          fontSize: besar ? 17 : 14,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}
