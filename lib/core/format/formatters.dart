import 'package:flutter/services.dart';

import 'phone.dart';

const String kGroupSeparator = '\u00A0';

String formatNumber(num value, [int maxDecimals = 2]) {
  final raw = value.abs().toStringAsFixed(maxDecimals);
  final fixed = raw.contains('.') ? raw.replaceFirst(RegExp(r'\.?0+$'), '') : raw;
  final parts = fixed.split('.');
  final grouped = parts[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => kGroupSeparator);
  final sign = value < 0 && fixed != '0' ? '−' : '';
  return '$sign$grouped${parts.length > 1 ? '.${parts[1]}' : ''}';
}

String formatMoney(num value) => formatNumber(value, 2);

/// "+998901234567" -> "+998 90 123 45 67"
String formatPhone(String value) => value.isEmpty ? value : PhoneNumber.format(value);

/// "Dilshod Karimov" -> "DK"
String initialsOf(String name) =>
    name.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).take(2).map((w) => String.fromCharCode(w.runes.first).toUpperCase()).join();

double parseNumber(String text) => double.tryParse(text.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.')) ?? 0;

class NumberInputFormatter extends TextInputFormatter {
  NumberInputFormatter({this.decimals = 2});

  final int decimals;

  static String format(String text, {int decimals = 2}) {
    final s = text.replaceAll(',', '.').replaceAll(RegExp(r'[^\d.]'), '');
    if (s.isEmpty) return '';
    final dot = s.indexOf('.');
    var whole = dot >= 0 ? s.substring(0, dot) : s;
    final frac = dot >= 0 && decimals > 0 ? s.substring(dot + 1).replaceAll('.', '') : null;
    whole = whole.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final grouped = whole.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ' ');
    if (frac == null) return grouped;
    return '$grouped.${frac.length > decimals ? frac.substring(0, decimals) : frac}';
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = format(newValue.text, decimals: decimals);
    final tail = newValue.text.substring(newValue.selection.end.clamp(0, newValue.text.length)).replaceAll(RegExp(r'[^\d.,]'), '').length;
    var offset = text.length;
    for (var seen = 0; offset > 0 && seen < tail; offset--) {
      if (text[offset - 1] != ' ') seen++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
