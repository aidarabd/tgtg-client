import 'package:flutter_test/flutter_test.dart';
import 'package:tgtg_core/tgtg_core.dart';

void main() {
  test('local digits become E.164 only when complete', () {
    expect(KgPhone.fromLocal('555 123 456'), '+996555123456');
    expect(KgPhone.fromLocal('555 123 45'), isNull);
  });

  test('format groups the digits', () {
    expect(KgPhone.format('+996555123456'), '+996 555 123 456');
    expect(KgPhone.format('+7999'), '+7999');
  });

  String typed(String text) =>
      KgPhoneInputFormatter().formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: text)).text;

  test('input formatter groups, limits and strips pasted prefixes', () {
    expect(typed('555123456'), '555 123 456');
    expect(typed('5551'), '555 1');
    expect(typed('+996 555 123 456'), '555 123 456');
    expect(typed('0555123456'), '555 123 456');
    expect(typed('5551234567'), '555 123 456');
    expect(typed('55a5'), '555');
  });
}
