import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/config/account_rules.dart';

void main() {
  test('normalizes country codes and phones like the backend', () {
    expect(AccountRules.normalizeCountryCode('+20'), '+20');
    expect(AccountRules.normalizeCountryCode('0020'), '+20');
    expect(AccountRules.normalizeCountryCode(' 966 '), '+966');
    expect(AccountRules.normalizePhone('0100 123 4567'), '1001234567');
    expect(AccountRules.normalizePhone('0100-123'), '100123');
  });

  test('password policy: 8+ characters with letters and digits', () {
    expect(AccountRules.isValidPassword('abcd1234'), isTrue);
    expect(AccountRules.isValidPassword('abcdefgh'), isFalse);
    expect(AccountRules.isValidPassword('12345678'), isFalse);
    expect(AccountRules.isValidPassword('abc123'), isFalse);
  });

  test('birth date must be between 1900 and today', () {
    final now = DateTime(2026, 12, 1, 15);
    expect(AccountRules.isValidBirthDate(DateTime(2026, 12, 1), now: now), isTrue);
    expect(AccountRules.isValidBirthDate(DateTime(2026, 12, 2), now: now), isFalse);
    expect(AccountRules.isValidBirthDate(DateTime(1899, 12, 31), now: now), isFalse);
  });

  test('phone and name checks', () {
    expect(AccountRules.isValidPhone(countryCode: '+20', phone: '01001234567'), isTrue);
    expect(AccountRules.isValidPhone(countryCode: '', phone: '01001234567'), isFalse);
    expect(AccountRules.isValidPhone(countryCode: '+20', phone: '000'), isFalse);
    expect(AccountRules.isValidName('a' * 50), isTrue);
    expect(AccountRules.isValidName('a' * 51), isFalse);
    expect(AccountRules.isValidName('   '), isFalse);
  });
}
