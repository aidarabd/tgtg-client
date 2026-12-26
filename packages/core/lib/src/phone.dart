import 'package:flutter/services.dart';

/// Kyrgyz mobile numbers, the same rules as the backend: +996 and 9 digits.
abstract final class KgPhone {
  static const prefix = '+996';
  static const localLength = 9;

  /// The 9 local digits typed by the user → +996XXXXXXXXX, or null if incomplete.
  static String? fromLocal(String input) {
    final d = input.replaceAll(RegExp(r'\D'), '');
    return d.length == localLength ? '$prefix$d' : null;
  }

  /// +996555123456 → +996 555 123 456. Anything else is returned unchanged.
  static String format(String e164) {
    final m = RegExp(r'^\+996(\d{3})(\d{3})(\d{3})$').firstMatch(e164);
    return m == null ? e164 : '$prefix ${m[1]} ${m[2]} ${m[3]}';
  }
}

/// Keeps only digits (at most 9) and groups them as "555 123 456".
class KgPhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    // pasted with the country code
    if (digits.length > KgPhone.localLength && digits.startsWith('996')) digits = digits.substring(3);
    if (digits.length > KgPhone.localLength && digits.startsWith('0')) digits = digits.substring(1);
    if (digits.length > KgPhone.localLength) digits = digits.substring(0, KgPhone.localLength);

    final b = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 3 || i == 6) b.write(' ');
      b.write(digits[i]);
    }
    final text = b.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
