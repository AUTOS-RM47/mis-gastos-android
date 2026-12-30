import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static const List<String> _monthsFull = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  static const List<String> _monthsShort = [
    'Ene',
    'Feb',
    'Mar',
    'Abr',
    'May',
    'Jun',
    'Jul',
    'Ago',
    'Sep',
    'Oct',
    'Nov',
    'Dic',
  ];

  static const List<String> _weekdaysShort = [
    'Lun',
    'Mar',
    'Mié',
    'Jue',
    'Vie',
    'Sáb',
    'Dom',
  ];

  static final NumberFormat _intFormat = NumberFormat('#,##0', 'es_AR');
  static final NumberFormat _decFormat = NumberFormat('#,##0.00', 'es_AR');

  static String currency(
    double value, {
    String symbol = r'$',
    bool showSign = false,
  }) {
    final absVal = value.abs();
    final hasDecimals = (absVal - absVal.truncateToDouble()).abs() > 0.005;
    final formatted = hasDecimals
        ? _decFormat.format(absVal)
        : _intFormat.format(absVal.round());
    final prefix = value < 0
        ? '-'
        : (showSign && value > 0 ? '+' : '');
    return '$prefix$symbol $formatted';
  }

  static String compactCurrency(double value, {String symbol = r'$'}) {
    final abs = value.abs();
    final sign = value < 0 ? '-' : '';
    if (abs >= 1000000) {
      return '$sign$symbol ${(abs / 1000000).toStringAsFixed(1)}M';
    }
    if (abs >= 10000) {
      return '$sign$symbol ${(abs / 1000).toStringAsFixed(0)}k';
    }
    return currency(value, symbol: symbol);
  }

  static String monthYear(DateTime date) {
    return '${_monthsFull[date.month - 1]} ${date.year}';
  }

  static String shortMonth(DateTime date) {
    return '${_monthsShort[date.month - 1]} ${date.year.toString().substring(2)}';
  }

  static String shortMonthOnly(DateTime date) {
    return _monthsShort[date.month - 1];
  }

  static String dayHeader(DateTime date, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Hoy';
    if (diff == 1) return 'Ayer';
    final wd = _weekdaysShort[date.weekday - 1];
    final m = _monthsShort[date.month - 1];
    return '$wd ${date.day} $m';
  }

  static String shortDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  static String percent(double pct) {
    if (pct > 0 && pct < 1) return '<1%';
    return '${pct.toStringAsFixed(pct >= 10 ? 0 : 1)}%';
  }
}
