import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/pelanggan_model.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/page_frame.dart';
import '../widgets/title_pill.dart';
import '../controllers/list_pelanggan_controller.dart';

class ListPelangganView extends GetView<ListPelangganController> {
  const ListPelangganView({super.key});

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      onAdd: controller.goTambah,
      addTooltip: 'Tambah pelanggan',
      child: Column(
        children: [
          const SizedBox(height: 28),
          const TitlePill(
            text: 'Daftar Pelanggan',
            icon: Icons.people_alt_outlined,
          ),
          const SizedBox(height: 6),
          Text(
            'Ketuk kartu untuk melihat detail',
            style: GoogleFonts.lora(
              fontSize: 12,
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
      padding: const EdgeInsets.fromLTRB(28, 4, 28, 130),
      itemCount: list.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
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
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.navy,
      );

  Widget _row(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          Text(label, style: _textStyle),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: _textStyle.copyWith(color: valueColor),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = pelanggan;
    final warnaHutang = p.lunas
        ? AppColors.success
        : (p.terlambat ? AppColors.danger : null);

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.navy, width: 2),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 10),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 28),
                    Expanded(
                      child: Text(
                        p.nama,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.lora(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                    const SizedBox(width: 2),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              _row('Nomor tlp:', p.noHp),
              const SizedBox(height: 6),
              _row(
                'Hutang:',
                p.lunas ? 'Lunas' : Formatter.rupiah(p.jumlahHutang),
                valueColor: warnaHutang,
              ),
            ],
          ),
        ),
      ),
    );
  }
}