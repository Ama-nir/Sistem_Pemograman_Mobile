import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Warna-warna dari desain. Ubah di sini kalau mau menyesuaikan.
class AppColors {
  // Latar belakang halaman (biru terang -> biru gelap)
  static const bgTop = Color(0xFF2563EB);
  static const bgBottom = Color(0xFF1E1B6B);

  // Kartu login (biru muda -> biru keabuan)
  static const cardTop = Color(0xFFB0CDF3);
  static const cardBottom = Color(0xFF6B82AE);

  // Kotak logo
  static const logoTop = Color(0xFF2E5BE0);
  static const logoBottom = Color(0xFF1A1F6E);

  static const hint = Color(0xFFB8B8B8);
  static const textDark = Color(0xFF2E3A59);
  static const link = Color(0xFF4F46E5);
  static const danger = Color(0xFFC62828);

    // Halaman daftar pelanggan
  static const navy = Color(0xFF1B1464);
  static const frameBlue = Color(0xFF1E33A8);
  static const panelTop = Color(0xFFC3C2D8);
  static const panelBottom = Color(0xFFC9D1F2);
  static const success = Color(0xFF2E7D32);

  static const formCard = Color(0xFFC8C4DE); // kartu Catatan baru
  static const fieldGrey = Color(0xFFD6D6D6); // kolom isian halaman edit
  static const noteGrey = Color(0xFFC9D0DA); // kotak catatan tambahan
  static const warning = Color(0xFFEF6C00); // oranye untuk status Aktif
}

class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.bgTop),
        // Font serif seperti di desain
        fontFamily: GoogleFonts.lora().fontFamily,
      );
}