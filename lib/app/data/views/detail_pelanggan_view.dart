import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/detail_pelanggan_controller.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/page_frame.dart';
import '../widgets/pelanggan_parts.dart';

class DetailPelangganView extends GetView<DetailPelangganController> {
  const DetailPelangganView({super.key});

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      showBack: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
        child: Obx(() {
          final p = controller.pelanggan.value;
          final warnaStatus = StatusChip.warna(p);

          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.navy, width: 6),
            ),
            child: Column(
              children: [
                NamaHeader(p.nama),
                const SizedBox(height: 10),
                // Status + keterangan tenggat
                StatusChip(p),
                const SizedBox(height: 4),
                Text(
                  p.keteranganTenggat,
                  style: GoogleFonts.lora(
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w600,
                    color: warnaStatus,
                  ),
                ),
                const SizedBox(height: 16),
                _Info(label: 'Nomor tlp:', value: p.noHp),
                _Info(
                  label: 'Jumlah hutang:',
                  value: Formatter.rupiah(p.jumlahHutang),
                  color: p.lunas ? AppColors.success : AppColors.navy,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _InfoKecil(
                      label: 'Tanggal masuk',
                      value: Formatter.tanggal(p.tanggalMasuk),
                    ),
                    const SizedBox(width: 12),
                    _InfoKecil(
                      label: 'Batas tenggat',
                      value: Formatter.tanggal(p.tanggalTenggat),
                      color: p.terlambat ? AppColors.danger : AppColors.navy,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const GarisPutus(),
                const SizedBox(height: 10),
                Text(
                  'Catatan tambahan',
                  style: GoogleFonts.lora(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    p.catatan.isEmpty ? 'Tidak ada catatan' : p.catatan,
                    style: GoogleFonts.lora(
                      fontSize: 15,
                      fontStyle:
                          p.catatan.isEmpty ? FontStyle.italic : FontStyle.normal,
                      color: p.catatan.isEmpty ? Colors.grey : AppColors.navy,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    NavyButton(
                      label: 'Edit',
                      icon: Icons.edit_outlined,
                      onTap: controller.edit,
                    ),
                    NavyButton(
                      label: 'Hapus',
                      icon: Icons.delete_outline,
                      color: AppColors.danger,
                      loading: controller.isDeleting.value,
                      onTap: controller.konfirmasiHapus,
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

/// Label besar + nilai di bawahnya (tanpa kotak abu-abu).
class _Info extends StatelessWidget {
  const _Info({
    required this.label,
    required this.value,
    this.color = AppColors.navy,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.lora(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            textAlign: TextAlign.center,
            style: GoogleFonts.lora(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Info tanggal kecil (tanggal masuk / batas tenggat).
class _InfoKecil extends StatelessWidget {
  const _InfoKecil({
    required this.label,
    required this.value,
    this.color = AppColors.navy,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.lora(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.lora(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}