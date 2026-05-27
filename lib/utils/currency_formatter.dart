import 'package:intl/intl.dart';

// ─── Currency ─────────────────────────────────────────────────────────────────

final _currencyFmt = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

/// Formats [value] as a BRL currency string.
/// Example: `formatBRL(1234.5)` → `'R$ 1.234,50'`
String formatBRL(double value) => _currencyFmt.format(value);

/// Formats a signed amount: prefixes '+' for positive values.
/// Example: `formatBRLSigned(128.40)` → `'+R$ 128,40'`
String formatBRLSigned(double value) =>
    '${value >= 0 ? '+' : ''}${_currencyFmt.format(value.abs())}';

// ─── Dates ────────────────────────────────────────────────────────────────────

final _dateFmt = DateFormat('dd/MM', 'pt_BR');
final _monthYearFmt = DateFormat('MMMM yyyy', 'pt_BR');
final _fullDateFmt = DateFormat('dd/MM/yyyy', 'pt_BR');

/// Returns short date string. Example: `'08/05'`
String formatDate(DateTime d) => _dateFmt.format(d);

/// Returns full date string. Example: `'08/05/2025'`
String formatFullDate(DateTime d) => _fullDateFmt.format(d);

/// Returns month and year. Example: `'Maio 2025'`
String formatMonthYear(DateTime d) {
  final raw = _monthYearFmt.format(d);
  // Capitalize first letter for pt_BR locale
  return raw[0].toUpperCase() + raw.substring(1);
}
