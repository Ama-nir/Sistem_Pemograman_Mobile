/// Format angka untuk ditampilkan.
class Format {
  /// 100000 -> "Rp. 100.000"
  static String rupiah(num value) {
    final digits = value.round().abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
      buf.write(digits[i]);
    }
    return '${value < 0 ? '-' : ''}Rp. $buf';
  }
}