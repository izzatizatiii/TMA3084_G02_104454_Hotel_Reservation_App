import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/validators.dart';

void main() {
  group('validateName', () {
    test('empty gives required message', () {
      expect(validateName(''), 'Please enter your name');
      expect(validateName(null), 'Please enter your name');
    });
    test('too short gives length message', () {
      expect(validateName('Al'), 'Name must have at least 3 characters');
    });
    test('valid name returns null', () {
      expect(validateName('Izzat'), isNull);
    });
  });

  group('validatePhone', () {
    test('empty gives required message', () {
      expect(validatePhone(''), 'Please enter your phone number');
    });
    test('letters or wrong length give error', () {
      expect(validatePhone('12345'), 'Use 10 or 11 digits, numbers only');
      expect(validatePhone('01234abcde'), 'Use 10 or 11 digits, numbers only');
    });
    test('10 and 11 digits are valid', () {
      expect(validatePhone('0123456789'), isNull);
      expect(validatePhone('01234567890'), isNull);
    });
  });

  group('validateCheckIn', () {
    test('null gives error', () {
      expect(validateCheckIn(null), 'Choose a check-in date');
    });
    test('a date is valid', () {
      expect(validateCheckIn(DateTime(2026, 12, 1)), isNull);
    });
  });
}
