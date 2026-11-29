import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/validators.dart';

void main() {
  group('validateName', () {
    test('rejects null', () {
      expect(validateName(null), 'Please enter your name');
    });
    test('rejects an empty or blank name', () {
      expect(validateName(''), 'Please enter your name');
      expect(validateName('   '), 'Please enter your name');
    });
    test('rejects a name with fewer than 3 characters', () {
      expect(validateName('Al'), 'Name must have at least 3 characters');
    });
    test('accepts a name with 3 or more characters', () {
      expect(validateName('Ali'), isNull);
      expect(validateName('  Siti Aminah  '), isNull);
    });
  });

  group('validateEmail', () {
    test('rejects an empty email', () {
      expect(validateEmail(''), 'Please enter your email');
    });
    test('rejects an email without @ or a dot', () {
      expect(validateEmail('abc'), 'Enter a valid email address');
      expect(validateEmail('abc@mail'), 'Enter a valid email address');
    });
    test('accepts a normal email', () {
      expect(validateEmail('ali@mail.com'), isNull);
    });
  });

  group('validatePhone', () {
    test('rejects an empty phone number', () {
      expect(validatePhone(''), 'Please enter your phone number');
    });
    test('rejects fewer than 10 digits', () {
      expect(validatePhone('12345'), 'Use 10 or 11 digits, numbers only');
    });
    test('rejects letters', () {
      expect(validatePhone('01234abcde'), 'Use 10 or 11 digits, numbers only');
    });
    test('accepts 10 and 11 digits', () {
      expect(validatePhone('0123456789'), isNull);
      expect(validatePhone('01234567890'), isNull);
    });
  });

  group('validateCheckIn', () {
    test('rejects no date', () {
      expect(validateCheckIn(null), 'Choose a check-in date');
    });
    test('accepts a date', () {
      expect(validateCheckIn(DateTime(2026, 12, 1)), isNull);
    });
  });

  group('validateAgreement', () {
    test('rejects an unticked box', () {
      expect(validateAgreement(false), 'Please accept the hotel policy');
    });
    test('accepts a ticked box', () {
      expect(validateAgreement(true), isNull);
    });
  });
}
