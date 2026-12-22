import 'package:flutter/material.dart';

import '../utils/app_theme.dart';
import 'app_menu.dart';

/// Bingkai biru + latar ungu muda + menu logo, dipakai semua halaman utama.
class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.child,
    this.onAdd,
    this.addTooltip = 'Tambah',
  });

  final Widget child;
  final VoidCallback? onAdd;
  final String addTooltip;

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
              child,
              AppMenu(onAdd: onAdd, addTooltip: addTooltip),
            ],
          ),
        ),
      ),
    );
  }
}