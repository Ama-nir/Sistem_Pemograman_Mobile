import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/list_pelanggan_controller.dart';
import '../models/pelanggan_model.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/page_frame.dart';
import '../widgets/pelanggan_parts.dart';
import '../widgets/title_pill.dart';

/// Halaman utama: daftar semua pelanggan.
class ListPelangganView extends GetView<ListPelangganController> {
  const ListPelangganView({super.key});

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      onAdd: controller.goTambah,
      addTooltip: 'Tambah pelanggan',
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: TitlePill(
              text: 'Daftar Pelanggan',
              icon: Icons.people_alt_outlined,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ketuk kartu untuk melihat detail',
            style: GoogleFonts.lora(
              fontSize: 14,
              fontStyle: FontStyle.italic,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(child: Obx(_buildContent)),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (controller.isLoading.value) return const LoadingView();

    final error = controller.errorMessage.value;
    if (error != null) {
      return ErrorView(message: error, onRetry: controller.fetchPelanggan);
    }

    final list = controller.pelanggan;
    if (list.isEmpty) {
      return EmptyView(
        message: 'Belum ada pelanggan',
        actionLabel: 'Tambah pelanggan',
        onAction: controller.goTambah,
      );
    }

    return ListView.separated(
      // bawah diberi ruang supaya kartu terakhir tidak tertutup menu logo
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 140),
      itemCount: list.length,
      separatorBuilder: (context, index) => const SizedBox(height: 14),
      itemBuilder: (context, index) => _PelangganCard(
        pelanggan: list[index],
        onTap: () => controller.openDetail(list[index]),
      ),
    );
  }
}

/// Kartu satu pelanggan. Panah di kanan menandakan kartu bisa diketuk.
class _PelangganCard extends StatelessWidget {
  const _PelangganCard({required this.pelanggan, required this.onTap});

  final Pelanggan pelanggan;
  final VoidCallback onTap;

  TextStyle get _textStyle => GoogleFonts.lora(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: AppColors.navy,
      );

  Widget _row(String label, Widget value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Text(label, style: _textStyle),
          const SizedBox(width: 8),
          const Spacer(),
          value,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = pelanggan;

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.navy, width: 2.5),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 14),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 34),
                    Expanded(
                      child: Text(
                        p.nama,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.lora(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _row('Nomor tlp:', Text(p.noHp, style: _textStyle)),
              const SizedBox(height: 8),
              _row(
                'Hutang:',
                Text(Formatter.rupiah(p.jumlahHutang), style: _textStyle),
              ),
              const SizedBox(height: 8),
              _row('Status:', StatusChip(p)),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    p.keteranganTenggat,
                    style: GoogleFonts.lora(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w600,
                      color: StatusChip.warna(p),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
