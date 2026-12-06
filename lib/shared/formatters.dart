import 'package:intl/intl.dart';

final _rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);
final _date = DateFormat('dd MMM yyyy');

String formatRupiah(num value) => _rupiah.format(value);

String formatDate(DateTime value) => _date.format(value);

/// `2026-12-06` for Supabase `date` columns.
String toDateColumn(DateTime value) => DateTime(
  value.year,
  value.month,
  value.day,
).toIso8601String().split('T').first;

double parseNumeric(Object? value) => switch (value) {
  null => 0,
  num n => n.toDouble(),
  String s => double.tryParse(s) ?? 0,
  _ => 0,
};

/// Reads digits from text like "Rp 1.250.000.000" or "1250000000".
double? parseRupiahInput(String text) {
  final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) {
    return null;
  }
  return double.parse(digits);
}

/// Short Indonesian form for big numbers: "Rp 1,25 M" (miliar), "Rp 250 jt".
String formatRupiahCompact(num value) {
  final abs = value.abs();
  String trim(double v) {
    final text = NumberFormat('#,##0.##', 'id_ID').format(v);
    return text;
  }

  if (abs >= 1e12) {
    return 'Rp ${trim(value / 1e12)} T';
  }
  if (abs >= 1e9) {
    return 'Rp ${trim(value / 1e9)} M';
  }
  if (abs >= 1e6) {
    return 'Rp ${trim(value / 1e6)} jt';
  }
  return formatRupiah(value);
}

String formatLongDate(DateTime value) =>
    DateFormat('EEEE, d MMMM yyyy').format(value);
