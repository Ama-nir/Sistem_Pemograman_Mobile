import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/pelanggan_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/app_menu.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../controllers/list_pelanggan_controller.dart';

class ListPelangganView extends GetView<ListPelangganController> {
  const ListPelangganView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.frameBlue, width: 8),
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [AppColors.panelTop, AppColors.panelBottom],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Column(
                children: [
                  const SizedBox(height: 28),
                  const _TitlePill(),
                  const SizedBox(height: 18),
                  Expanded(child: Obx(_buildContent)),
                ],
              ),
              // Menu bersama: cukup satu baris ini
              AppMenu(
                onAdd: controller.goTambah,
                addTooltip: 'Tambah pelanggan',
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Memilih tampilan: loading / error / kosong / daftar.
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
      // bawah diberi ruang supaya kartu terakhir tidak tertutup menu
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

/// Judul "Daftar & Edit" berbentuk pil.
class _TitlePill extends StatelessWidget {
  const _TitlePill();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [AppColors.navy, AppColors.bgTop],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(
              Icons.edit_outlined,
              size: 16,
              color: AppColors.navy,
            ),
          ),
          Expanded(
            child: Text(
              'List Pelanggan',
              textAlign: TextAlign.center,
              style: GoogleFonts.lora(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 24),
        ],
      ),
    );
  }
}

/// Kartu satu pelanggan.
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
    final lunas = pelanggan.jumlahHutang <= 0;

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
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  pelanggan.nama,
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
              const SizedBox(height: 8),
              _row('Nomor tlp:', pelanggan.noHp),
              const SizedBox(height: 6),
              _row(
                'Hutang:',
                lunas ? 'Lunas' : Formatter.rupiah(pelanggan.jumlahHutang),
                valueColor: lunas ? AppColors.success : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}