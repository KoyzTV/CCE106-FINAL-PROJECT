// Unit tests for the shared form validators and password strength meter.
// Pure Dart — no Firebase, no widget pumping.

import 'package:flutter_test/flutter_test.dart';

import 'package:mini_market_pos/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('accepts well-formed addresses', () {
      expect(Validators.email('juan@example.com'), isNull);
      expect(Validators.email('a.b-c+tag@sub.domain.ph'), isNull);
    });

    test('rejects malformed addresses and blanks', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email(null), isNotNull);
      expect(Validators.email('no-at-sign'), isNotNull);
      expect(Validators.email('missing@tld'), isNotNull);
    });
  });

  group('Validators.username', () {
    test('accepts letters, numbers, dots, dashes and underscores', () {
      expect(Validators.username('juan.delacruz'), isNull);
      expect(Validators.username('cashier_01'), isNull);
    });

    test('rejects short names and illegal characters', () {
      expect(Validators.username('ab'), isNotNull);
      expect(Validators.username('has space'), isNotNull);
      expect(Validators.username('bang!'), isNotNull);
    });
  });

  group('Validators.phone', () {
    test('is optional when left blank', () {
      expect(Validators.phone(''), isNull);
      expect(Validators.phone(null), isNull);
    });

    test('accepts common formats and rejects junk', () {
      expect(Validators.phone('+63 917 123 4567'), isNull);
      expect(Validators.phone('(02) 8123-4567'), isNull);
      expect(Validators.phone('12345'), isNotNull); // too short
      expect(Validators.phone('abcdefgh'), isNotNull);
    });
  });

  group('Validators.password', () {
    test('requires length plus letters and numbers', () {
      expect(Validators.password('Str0ngPass'), isNull);
      expect(Validators.password('short1'), isNotNull); // < 8
      expect(Validators.password('alphabetsonly'), isNotNull); // no digit
      expect(Validators.password('12345678'), isNotNull); // no letter
    });
  });

  group('Validators.confirmPassword', () {
    test('must match the original', () {
      expect(Validators.confirmPassword('Str0ngPass', 'Str0ngPass'), isNull);
      expect(Validators.confirmPassword('Str0ngPass', 'Other1234'), isNotNull);
      expect(Validators.confirmPassword('', 'Str0ngPass'), isNotNull);
    });
  });

  group('PasswordStrength', () {
    test('grades passwords from weak to strong', () {
      expect('short'.passwordStrength, PasswordStrength.weak);
      expect('abcdefgh1'.passwordStrength, PasswordStrength.fair);
      expect('Abcdefgh1!'.passwordStrength, PasswordStrength.strong);
      expect('Abcdefghijkl1!'.passwordStrength, PasswordStrength.strong);
    });

    test('never grades a policy-failing password above weak', () {
      // The meter must not contradict the validator that gates submission.
      for (final candidate in ['short1', 'alphabetsonly', '12345678']) {
        expect(Validators.password(candidate), isNotNull,
            reason: '$candidate should fail the policy');
        expect(candidate.passwordStrength, PasswordStrength.weak,
            reason: '$candidate should read as weak');
      }
    });
  });
}
