import 'package:flutter/services.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart' as lib;

class PhoneCountry {
  const PhoneCountry(this.iso, this.dialCode);

  final String iso;
  final String dialCode;
}

abstract final class PhoneNumber {
  static const _maxDigits = 15; // E.164

  static final List<PhoneCountry> countries = [
    for (final iso in lib.IsoCode.values) PhoneCountry(iso.name, lib.PhoneNumber(isoCode: iso, nsn: '').countryCode),
  ];

  static String digits(String text) => text.replaceAll(RegExp(r'\D'), '');

  static String _intlDigits(String text) {
    final d = digits(text);
    return text.trimLeft().startsWith('00') ? d.substring(2) : d;
  }

  static lib.PhoneNumber? _parseIntl(String d) {
    if (d.isEmpty) return null;
    try {
      return lib.PhoneNumber.parse('+$d');
    } on lib.PhoneNumberException {
      return null;
    }
  }

  static lib.PhoneNumber? _parse(String text) {
    final raw = text.trimLeft();
    final d = _intlDigits(raw);
    if (raw.startsWith('+') || raw.startsWith('00') || d.length > 9) return _parseIntl(d);
    if (d.isEmpty) return null;
    try {
      return lib.PhoneNumber.parse(d, destinationCountry: lib.IsoCode.UZ);
    } on lib.PhoneNumberException {
      return null;
    }
  }

  static String normalize(String text) {
    final number = _parse(text);
    if (number != null) return '+${number.countryCode}${number.nsn}';
    final d = digits(text);
    return d.isEmpty ? '' : '+$d';
  }

  static bool isComplete(String text) => _parse(text)?.isValid() ?? false;

  static String format(String text) {
    final number = _parse(text);
    if (number == null) return text;
    final nsn = number.formatNsn(format: lib.NsnFormat.international);
    return nsn.isEmpty ? '+${number.countryCode}' : '+${number.countryCode} $nsn';
  }

  static String formatInput(String text) {
    var d = _intlDigits(text);
    if (d.length > _maxDigits) d = d.substring(0, _maxDigits);
    final number = _parseIntl(d);
    if (number == null) return '+$d';
    final nsn = number.formatNsn(format: lib.NsnFormat.international);
    return nsn.isEmpty ? '+${number.countryCode}' : '+${number.countryCode} $nsn';
  }

  static String? dialCode(String iso) {
    for (final c in countries) {
      if (c.iso == iso) return c.dialCode;
    }
    return null;
  }

  static String? countryOf(String text, {String? current}) {
    final number = _parseIntl(_intlDigits(text));
    if (number == null) return null;
    if (number.isValid()) return number.isoCode.name;
    if (current != null && dialCode(current) == number.countryCode) return current;
    return number.isoCode.name;
  }

  static String withCountry(String text, String iso) {
    final nsn = _parseIntl(_intlDigits(text))?.nsn ?? '';
    return formatInput('+${dialCode(iso) ?? ''}$nsn');
  }

  static int caretAfterDigits(String text, int digitCount) {
    if (digitCount == 0) return text.startsWith('+') ? 1 : 0;
    var seen = 0;
    for (var i = 0; i < text.length; i++) {
      if (RegExp(r'\d').hasMatch(text[i]) && ++seen == digitCount) return i + 1;
    }
    return text.length;
  }
}

class PhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final formatted = PhoneNumber.formatInput(newValue.text);
    final caret = newValue.selection.isValid ? newValue.selection.extentOffset.clamp(0, newValue.text.length) : newValue.text.length;
    var before = PhoneNumber.digits(newValue.text.substring(0, caret)).length;
    if (newValue.text.trimLeft().startsWith('00')) before = (before - 2).clamp(0, before);
    final offset = caret >= newValue.text.length ? formatted.length : PhoneNumber.caretAfterDigits(formatted, before);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
