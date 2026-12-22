import 'package:flutter/services.dart';

/// Format angka, tanggal, dan nomor HP untuk ditampilkan.
class Formatter {
  /// 100000 -> "100.000"
  static String ribuan(num value) {
    final digits = value.round().abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
      buf.write(digits[i]);
    }
    return buf.toString();
  }

  /// 100000 -> "Rp. 100.000"
  static String rupiah(num value) =>
      '${value < 0 ? '-' : ''}Rp. ${ribuan(value.abs())}';

  /// "10.000" -> 10000
  static int angka(String text) =>
      int.tryParse(text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  static const _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  /// "30/Nov/2026"
  static String tanggal(DateTime d) =>
      '${_dua(d.day)}/${_bulan[d.month - 1]}/${d.year}';

  /// "01/05/26"
  static String tanggalPendek(DateTime d) =>
      '${_dua(d.day)}/${_dua(d.month)}/${_dua(d.year % 100)}';

  static String _dua(int n) => n.toString().padLeft(2, '0');

  /// "812..." / "62812..." / "0812..." -> "0812..."
  static String noHp(String input) {
    var d = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('62')) d = '0${d.substring(2)}';
    if (d.startsWith('8')) d = '0$d';
    return d;
  }
}

/// Titik ribuan otomatis saat mengetik: 10000 -> 10.000
class RibuanInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();
    if (digits.length > 12) return oldValue; // batas 12 digit
    final text = Formatter.ribuan(int.parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}