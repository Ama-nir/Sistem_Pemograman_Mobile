import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/menu_controller.dart';
import '../utils/app_theme.dart';
import 'app_menu.dart';

/// Bingkai biru + latar ungu muda + menu logo, dipakai semua halaman utama.
/// [showBack] = tampilkan tombol kembali di kiri atas
/// (untuk halaman selain daftar pelanggan, yang merupakan halaman utama).
class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.child,
    this.onAdd,
    this.addTooltip = 'Tambah',
    this.showBack = false,
  });

  final Widget child;
  final VoidCallback? onAdd;
  final String addTooltip;
  final bool showBack;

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
                  if (showBack) const _BackRow(),
                  Expanded(child: child),
                ],
              ),
              AppMenu(onAdd: onAdd, addTooltip: addTooltip),
            ],
          ),
        ),
      ),
    );
  }
}

/// Baris berisi tombol kembali bulat navy di kiri atas.
class _BackRow extends StatelessWidget {
  const _BackRow();

  @override
  Widget build(BuildContext context) {
    final menu = Get.find<AppMenuController>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Tooltip(
          message: 'Kembali',
          child: Material(
            color: AppColors.navy,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: menu.kembali,
              child: const SizedBox(
                width: 42,
                height: 42,
                child: Icon(Icons.arrow_back_rounded, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
