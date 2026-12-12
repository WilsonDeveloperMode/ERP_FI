import 'package:intl/intl.dart';

/// Rupiah with Indonesian separators: `Rp 1.250.000.000,00`.
final _rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 2,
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

/// Reads an amount typed as "Rp 1.250.000.000,50", "1250000000" or "200,5".
/// Dots are thousands separators; the comma starts the decimals (max 2).
double? parseRupiahInput(String text) {
  final comma = text.indexOf(',');
  final whole = (comma < 0 ? text : text.substring(0, comma)).replaceAll(
    RegExp(r'[^0-9]'),
    '',
  );
  var decimals = comma < 0
      ? ''
      : text.substring(comma + 1).replaceAll(RegExp(r'[^0-9]'), '');
  if (decimals.length > 2) {
    decimals = decimals.substring(0, 2);
  }
  if (whole.isEmpty && decimals.isEmpty) {
    return null;
  }
  return double.parse(
    '${whole.isEmpty ? '0' : whole}.${decimals.isEmpty ? '0' : decimals}',
  );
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

/// Capitalises each word of a person's name, so "wilson sugiharto" shows as
/// "Wilson Sugiharto". The rest of each word is left as typed.
String formatPersonName(String? name) {
  final trimmed = (name ?? '').trim();
  if (trimmed.isEmpty) return '';
  return trimmed
      .split(RegExp(r'\s+'))
      .map((w) => w[0].toUpperCase() + w.substring(1))
      .join(' ');
}
