import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// Logo aplikasi: huruf Mandarin 欠 (qiàn = berutang) di kotak biru.
/// HP Android sudah punya font Mandarin bawaan, jadi tidak perlu file gambar.
class LogoWarung extends StatelessWidget {
  const LogoWarung({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.24),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.logoTop, AppColors.logoBottom],
        ),
      ),
      child: Text(
        '欠',
        style: TextStyle(
          fontSize: size * 0.6,
          height: 1.1,
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
      ),
    );
  }
}
