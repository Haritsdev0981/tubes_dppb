import 'package:intl/intl.dart';

/// Helper formatting harga Rupiah dan tanggal untuk tampilan UI TELOVED.
class Formatters {
  Formatters._();

  static final NumberFormat _rupiahFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  /// Memformat angka menjadi string Rupiah, contoh: `Rp 75.000`.
  static String formatRupiah(num amount) {
    return _rupiahFormatter.format(amount);
  }

  /// Memformat [DateTime] menjadi format singkat `dd MMM yyyy, HH:mm`.
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('dd MMM yyyy, HH:mm').format(dateTime.toLocal());
  }

  /// Memformat [DateTime] menjadi tanggal `dd MMM yyyy`.
  static String formatDate(DateTime dateTime) {
    return DateFormat('dd MMM yyyy').format(dateTime.toLocal());
  }
}
