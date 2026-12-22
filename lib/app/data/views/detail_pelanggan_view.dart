import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/detail_pelanggan_controller.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/page_frame.dart';
import '../widgets/pelanggan_parts.dart';

/// Halaman detail satu pelanggan.
class DetailPelangganView extends GetView<DetailPelangganController> {
  const DetailPelangganView({super.key});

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
            child: IntrinsicHeight(child: Obx(_buildCard)),
          ),
        ),
      ),
    );
  }

  Widget _buildCard() {
    final p = controller.pelanggan.value;
    final sibuk = controller.isUpdating.value || controller.isDeleting.value;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.navy, width: 6),
      ),
      child: Column(
        children: [
          NamaHeader(p.nama),
          const SizedBox(height: 16),
          // Status + keterangan tenggat
          StatusChip(p, besar: true),
          const SizedBox(height: 6),
          Text(
            p.keteranganTenggat,
            textAlign: TextAlign.center,
            style: GoogleFonts.lora(
              fontSize: 16,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w600,
              color: StatusChip.warna(p),
            ),
          ),
          const SizedBox(height: 18),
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
          const SizedBox(height: 18),
          const GarisPutus(),
          const SizedBox(height: 12),
          Text(
            'Catatan tambahan',
            style: GoogleFonts.lora(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.noteGrey,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              p.catatan.isEmpty ? 'Tidak ada catatan' : p.catatan,
              style: GoogleFonts.lora(
                fontSize: 17,
                fontStyle:
                    p.catatan.isEmpty ? FontStyle.italic : FontStyle.normal,
                color: p.catatan.isEmpty ? Colors.grey : AppColors.navy,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Spacer(), // dorong tombol ke bawah kartu
          // Lunaskan (kalau belum lunas) / Batalkan lunas (kalau sudah lunas)
          p.lunas
              ? NavyButton(
                  label: 'Batalkan lunas',
                  icon: Icons.undo_rounded,
                  color: AppColors.warning,
                  lebar: true,
                  loading: controller.isUpdating.value,
                  onTap: sibuk ? () {} : controller.konfirmasiBatalkanLunas,
                )
              : NavyButton(
                  label: 'Lunaskan',
                  icon: Icons.check_circle_outline,
                  color: AppColors.success,
                  lebar: true,
                  loading: controller.isUpdating.value,
                  onTap: sibuk ? () {} : controller.konfirmasiLunaskan,
                ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: NavyButton(
                  label: 'Edit',
                  icon: Icons.edit_outlined,
                  lebar: true,
                  onTap: sibuk ? () {} : controller.edit,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: NavyButton(
                  label: 'Hapus',
                  icon: Icons.delete_outline,
                  color: AppColors.danger,
                  lebar: true,
                  loading: controller.isDeleting.value,
                  onTap: sibuk ? () {} : controller.konfirmasiHapus,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Label besar + nilai di bawahnya.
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
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.lora(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            textAlign: TextAlign.center,
            style: GoogleFonts.lora(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Info tanggal (tanggal masuk / batas tenggat).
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
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.lora(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
